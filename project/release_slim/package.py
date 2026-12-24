"""Build a card kit from the matching development package. Never deploy the input kit."""
from pathlib import Path
import argparse,json,zipfile,importlib.util
HERE=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('slim_stage',HERE/'build.py')
stage=importlib.util.module_from_spec(spec);spec.loader.exec_module(stage)
ROOT=stage.ROOT
VERSION=stage.VERSION
PARENT=stage.PARENT
ARCHIVE='R52_V7_3_1_FW132.zip'
sha=stage.sha
require=stage.require
save=stage.save

def package(parent,origin,output,llvm,dev=False):
    parent=parent.resolve()
    output=output.resolve()
    require(not output.exists(),'Choose a new directory')
    with zipfile.ZipFile(parent/ARCHIVE) as z:
        items={n:z.read(n) for n in z.namelist()}
        infos=z.infolist()
    require(len(infos)==len(items)==33 and items['CFG/SOUND/']==b'', 'invalid card layout')
    require(all(n in stage.FILES or (n.startswith('CFG/') and '\\' not in n and '..' not in n.split('/')) for n in items),'unexpected resource path')
    for n in stage.FILES:require(items[n]==(origin/n).read_bytes(),'mismatched stage')
    old=json.loads((parent/'manifest.json').read_bytes())
    require(old['runtime']==PARENT and old['files']=={k:sha(v) for k,v in items.items() if not k.endswith('/')},'development kit mismatch')
    report=stage.build(origin,output,llvm)
    for n in stage.FILES:items[n]=(output/n).read_bytes()
    archive=output/ARCHIVE
    with zipfile.ZipFile(archive,'x') as z:
        for info in infos:
            z.writestr(info,items[info.filename],compress_type=zipfile.ZIP_DEFLATED,compresslevel=9)
    with zipfile.ZipFile(archive) as z:
        require(z.testzip() is None and {n:z.read(n) for n in z.namelist()}==items,'ZIP payload check')
    files={n:sha(b) for n,b in items.items() if not n.endswith('/')}
    rec={**old,'files':files,'runtime':VERSION,'package_bytes':archive.stat().st_size,
         'dgo_defaults':sorted(old['dgo_defaults']),
         'package_sha256':sha(archive.read_bytes()),
         'hardware_scope':'Operator confirmed 4K UHD 59.94p FINE icon retest on Icons C3 Slim. Other combinations have host checks only.'}
    save(output/'manifest.json',rec)
    (output/'SHA256SUMS.txt').write_text(rec['package_sha256']+'  '+ARCHIVE+'\n',encoding='ascii',newline='\n')
    for n,b in items.items():
        p=output/'card-root'/n
        p.parent.mkdir(parents=True,exist_ok=True)
        if n.endswith('/'):p.mkdir(exist_ok=True)
        else:p.write_bytes(b)
    if dev:
        cfg=json.loads((ROOT/'docs/development'/PARENT/'build.json').read_bytes())
        cfg.update(version=VERSION,base_version=PARENT,parent_main_sha256=stage.INPUT[0],
                   status='SLIM_HOST_VERIFICATION_REQUIRED',release_delta='slim.json')
        cfg['files'].update(report['files'])
        cfg['volume']['stamp']=report['stamp']
        cfg['hq_integrity']['values']=report['hq_checks']
        cfg['symbols']['dgo_patches']='0x3cc990'
        for name in ('photo_lut_log','photo_transfer_diag','photo_worker_diag','timed_pixels','dma_band','restore','compose_current','drive_snapshot'):
            cfg['symbols'].pop(name,None)
        cfg['reserved_inactive_diagnostics']=['quick_gain_status','quick_status','quick_tone_status','quick_grid_status','quick_white_status']
        cfg['release_sections']=report['changes']
        dg=cfg['dgo']
        ext=cfg['capture_extension']
        dg['pages']=[p for p in dg['pages'] if p['va']!='0xe0ea2000']+[ext['page']]
        dg['gateways']=[g for g in dg['gateways'] if g['site']!='0xe0ea2e64']+[ext['gateway']]
        ext.update(total_pages=len(dg['pages']),total_sites=len(dg['gateways']),included_in_dgo=True)
        ext['edits']={k:v for k,v in ext['edits'].items() if not k.startswith('0x3ba')}
        meter=cfg['meter']
        meter['symbols'].pop('timing_trace')
        meter.update(payload_sha256=sha(items[stage.FILES[0]][0x140000:0x148000]),controller_identical=False)
        next(s for s in cfg['sections'] if s['name']=='.dgo_desc')['bytes']=744
        save(output/'build.json',cfg)
        for n in ('R52SW0.CFG','R52SW1.CFG'):
            (output/n).write_bytes(items['CFG/'+n])
        (output/'PHOTO_LUT').mkdir()
        (output/'PHOTO_LUT/DGO28.TBL').write_bytes(items['CFG/DGO_CFG/DGO28.TBL'])
    print('card',rec['package_bytes'],rec['package_sha256'])
    return rec

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--out',type=Path,required=True)
    p.add_argument('--llvm',type=Path,required=True)
    a=p.parse_args()
    require((ROOT/'local').resolve() in a.out.resolve().parents,'Choose a new output in local/')
    origin=ROOT/'firmware'/PARENT
    package(origin,origin,a.out,a.llvm,True)
