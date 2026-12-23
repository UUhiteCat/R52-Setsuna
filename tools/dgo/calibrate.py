"""DGO dark-frame calibration. PC files only, no device access."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import sys
import tempfile

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
DEFAULTS = HERE.parents[1] / "project/cfg_layout/defaults"
ISOS = (100, 125, 160, 200, 250, 320)
PLAN = """EOS R5 Mark II • FW 1.3.2 • CFG2 · 64 张暗场
将固件启动卡插入电脑后，先备份再移除 /CFG/DGO_CFG/ 中的 DGOBLK.CFG、DGOLOW.CFG、DGOAPS.CFG。
保留 DGO28.TBL 和 DGORAW.CFG。安全弹出，冷启动，在照片菜单开启 DGO RAW 后拍摄。
使用最常用的一支镜头，变焦镜头全程固定焦距。大光圈为全开，中光圈收一档，小光圈收至少两档。
盖严镜头盖，在暗室使用 M、MF、机械快门或电子前帘单拍、无损 RAW。关闭 HDR PQ、双核 RAW、
长曝光降噪和照片 LUT。远焦为无限远，近焦为最近对焦距离。六档 ISO 为 100、125、160、200、250、320。
01–24 全幅小光圈远焦，六档各拍 1/125 秒两张、1/4 秒两张。
25–48 全幅小光圈近焦，重复上面的 24 张。此后固定 1/125 秒。
49–51 1.6× 裁切 ISO 250，依次小光圈近、中光圈近、中光圈远各一张。
52–57 1.6× 小光圈远焦，六档各一张。
58–62 1.6× 大光圈远焦，ISO 100、125、160、200、320 各一张。
63–64 大光圈 ISO 200，先 1.6× 近焦，再全幅远焦。
所有 CR3 放在同一个文件夹，无需改名。全程不装回校正文件。"""


def check(ok, message):
    if not ok:
        raise ValueError(message)


def frames(folder):
    return sorted((p for p in folder.iterdir() if p.is_file() and p.suffix.lower()=='.cr3'),
                  key=lambda p: p.name.casefold())


def header(path, crop=False):
    with path.open('rb') as f:
        h=f.read(100000).split(b'mdat',1)[0]
    if crop is None:
        crop=h.rsplit(b'CMP1',1)[-1].startswith(bytes.fromhex('ff000030010000000000150000000df6'))
    dims='150000000df60000150000000df6' if crop else '2120000016120000212000001612'
    sig=bytes.fromhex('ff000030010000000000'+dims+'0e400000')
    check(b'Canon EOS R5m2\0' in h and h.count(b'trak')==4 and h.count(b'CMP1')==2 and
          h.rsplit(b'CMP1',1)[1].startswith(sig), f'{path.name}: expected R5 Mark II lossless RAW, crop={crop}')
    return crop


def unique(paths, seen):
    for path in paths:
        with path.open('rb') as f:
            h=hashlib.file_digest(f,'sha256').digest()
        check(h not in seen, f'{path.name}: duplicate exposure')
        seen.add(h)


def fit_set(paths,seen):
    import adaptive, dark_profile as dark, numpy as np
    check(len(paths)==24, f'Expected 24 full-frame CR3 files, found {len(paths)}')
    unique(paths, seen)
    rows=[]; anchors=[]
    for path in paths:
        header(path)
        try:
            rows.append(dark.frame(path))
            anchors.append(adaptive.read_samples(path))
        except Exception as exc:
            raise ValueError(f'{path.name}: {exc}') from exc
    data,metrics=dark.train(rows)
    return data,metrics,np.asarray(anchors)


def historical_pairs(paths, table_path):
    """Reproduce the full-frame measurement from archived CAL1 lossless H/L pairs."""
    import rawpy, numpy as np, dark_profile as dark
    check(len(paths)==48, 'Expected 24 archived H/L pairs')
    unique(paths,set())
    data=table_path.read_bytes()
    check(hashlib.sha256(data).hexdigest()=='173e953202b5f4122885dc1f584ce37273d6879dcd7c99fe8bccadcb1fdd806f',
          'DGO28.TBL does not match the runtime')
    lut=np.frombuffer(data,'<u2').reshape(28,4,16384,2)
    byname={p.name.casefold():p for p in paths}
    primaries=[p for p in paths if not p.stem.endswith('_')]
    check(len(primaries)==24,'Use the original CAL1 names with the trailing underscore on L')
    rows=[]
    for a in primaries:
        b=byname.get((a.stem+'_.cr3').casefold())
        check(b is not None, f'Missing pair for {a.name}')
        header(a);header(b)
        with rawpy.imread(str(a)) as h,rawpy.imread(str(b)) as l:
            iso=round(h.other.iso_speed)
            sec=h.other.shutter_speed
            check(iso in ISOS and abs(sec-l.other.shutter_speed)<.0001 and
                  min(abs(sec/.008-1),abs(sec/.25-1))<.06 and iso==round(l.other.iso_speed),
                  f'{a.name}: ISO/shutter mismatch')
            high,low=h.raw_image,l.raw_image
            check(high.shape==low.shape==(5650,8480) and h.raw_pattern.tolist()==l.raw_pattern.tolist()==[[0,1],[3,2]],
                  'Full frame Bayer geometry required')
            raw=np.empty_like(high)
            for c in range(4):
                tab=lut[ISOS.index(iso),c].astype('i8')
                for y in range(0,5650,256):
                    s=np.s_[y+c//2:y+256:2,c%2::2]
                    x=low[s].astype('i8')
                    z=tab[high[s]]
                    raw[s]=x+(((z[:,:,0]-8*x)*z[:,:,1]+65536)>>17)
            rows.append((iso,'short' if sec<.1 else 'long',dark.measure(raw)))
    return dark.train(rows)


def fit_optical(paths,seen):
    import rawpy, low_profile as low, optical_profile as opt
    check(len(paths) in (16,18), 'Optical requires 16 or 18 ordered CR3 files')
    unique(paths,seen)
    seq=[(250,f) for f in (8,8,1.8,1.8)]
    seq+=[(i,f) for f in (8,1.2) for i in ISOS if i!=250]
    seq+=[(200,1.2),(200,1.2),(200,8),(200,2.8)]
    for i,p in enumerate(paths):
        iso,ap=seq[i]
        header(p,crop=i not in (15,17))
        with rawpy.imread(str(p)) as r:
            check(round(r.other.iso_speed)==iso and abs(r.other.aperture-ap)<.12 and abs(r.other.shutter_speed-.008)<.0006,
                  f'{p.name}: expected ISO {iso}, F{ap}, 1/125 s')
    legacy=opt.fit(paths[:4])
    def group(start):
        return {iso:low.sample(paths[j],iso) for j,iso in enumerate((100,125,160,200,320),start)}
    extra=(low.sample(paths[16],200),low.full_reference(paths[17])) if len(paths)==18 else None
    data=low.prepare(legacy,group(4),group(9),low.sample(paths[14],200),low.full_reference(paths[15]),extra)
    low.decode(data)
    return {'DGOAPS.CFG':legacy,'DGOLOW.CFG':data}


def compute(folder, out, mode='complete', table=None, english=False):
    """Publish only validated, newly fitted files under a new local output tree."""
    folder=Path(folder).resolve(strict=True)
    out=Path(out).resolve()
    check(not out.exists(),'Choose a new output directory')
    check(folder.is_dir(),'Choose a CR3 directory')
    seen=set()
    report={'mode':mode,'table':'2d13d830','validation':[]}
    result={}
    if mode=='complete':
        import complete
        result,measured=complete.fit(frames(folder),header,unique)
        report.update(measured)
    elif mode=='optical':
        result=fit_optical(frames(folder),seen)
    elif mode=='pairs':
        data,metrics=historical_pairs(frames(folder),Path(table) if table else DEFAULTS/'DGO28.TBL')
        result['DGOBLK.CFG']=data
        report['validation'].append(metrics)
    elif mode in ('full','dual'):
        import adaptive, dark_profile as dark, numpy as np
        tables=[]; refs=[]
        for group in (['A','B'] if mode=='dual' else ['.']):
            data,metrics,anchors=fit_set(frames(folder/group),seen)
            tables.append(dark.decode(data)[0])
            report['validation'].append(metrics)
            if mode=='dual':
                center=np.median(anchors,axis=0)
                check(np.max(abs(anchors-center))<32768,'Optical reference changed within group')
                refs.append(center)
        if mode=='dual':
            data=adaptive.encode3(tables,refs)
            adaptive.decode3(data)
        result['DGOBLK.CFG']=data
    else:
        raise ValueError('Unknown calibration mode')
    report['files']={n:hashlib.sha256(b).hexdigest() for n,b in result.items()}
    if mode=='complete':
        report['source']={'DGOBLK.CFG':report['spatial'],'DGOAPS.CFG':report['optical'],
                          'DGOLOW.CFG':report['optical'],'supplement':'reference'}
    out.parent.mkdir(parents=True,exist_ok=True)
    with tempfile.TemporaryDirectory(dir=out.parent) as tmp:
        job=Path(tmp)/'result'
        target=job/'CFG/DGO_CFG'
        target.mkdir(parents=True)
        for n,b in result.items():
            (target/n).write_bytes(b)
        (job/'black-validation.json').write_text(json.dumps(report,indent=2,allow_nan=False)+'\n',encoding='utf8')
        job.rename(out)
    summary=''
    if mode=='complete':
        messages={
            'measured':('全幅双参考、裁切及低感主校正已重算。辅助参数沿用参考值。','Full-frame, crop and low-ISO corrections fitted. Auxiliary parameters use reference values.'),
            'common_residual':('参考分离不足。已更新全幅共用偏差，保留原双参考差异。裁切与低感光学校正沿用内置值。','Limited separation. Updated the shared full-frame residual and retained the reference optical profiles.'),
            'reference':('参考分离不足且未验证出改善。三份文件均为内置参考值，如已有个人校正，请恢复原备份。','Insufficient separation and no verified improvement. All files are reference copies. Restore your backups if you have personal corrections.')}
        if report['optical']=='reference' and report['spatial']=='measured':
            summary=('已重算全幅双参考。光学参考分离不足，裁切和低感光学校正沿用内置值。',
                     'Both full-frame endpoints fitted. Optical levels were too close. Crop and low-ISO corrections use the reference profiles.')[int(english)]
        else:
            summary=messages[report['spatial']][int(english)]
    return dict(folder=str(out), files=sorted(result), mode=mode, summary=summary)


def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--plan',action='store_true')
    # Preserve old automation without presenting users with multiple plans.
    p.add_argument('--mode',choices=('complete','full','dual','optical','pairs'),
                   default='complete',help=argparse.SUPPRESS)
    p.add_argument('--input',type=Path)
    p.add_argument('--out',type=Path)
    p.add_argument('--dgo-captured','--uncorrected-fused',action='store_true')
    a=p.parse_args()
    if a.plan:
        print(PLAN);return
    if not (a.input and a.out) or (a.mode!='pairs' and not a.dgo_captured):
        p.error('Provide --input, --out and confirm --dgo-captured')
    try:
        print(json.dumps(compute(a.input,a.out,a.mode),ensure_ascii=False))
    except (ValueError,RuntimeError,OSError,IndexError) as exc:
        p.error(str(exc))

if __name__=='__main__':
    main()
