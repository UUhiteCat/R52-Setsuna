"""One folder of uncorrected CFG2 dark frames -> three coupled card profiles."""
from collections import Counter, defaultdict
from pathlib import Path

import numpy as np
import rawpy

import adaptive
import dark_profile as dark
import low_profile as low
import optical_profile as opt

ISOS=dark.ISOS
TOTAL=64
DEFAULTS=Path(__file__).resolve().parents[2]/'project/cfg_layout/defaults'


def requirements(base,small,middle,wide):
    # Actual aperture values are determined from the shots, never a lens database.
    need={(False,base,i,s):4 for i in ISOS for s in (125,4)}
    need.update({(True,small,i,125):2 if i==250 else 1 for i in ISOS})
    need.update({(True,wide,i,125):2 if i==200 else 1 for i in ISOS if i!=250})
    need.update({(True,middle,250,125):2,(False,wide,200,125):1})
    return need


def describe(key):
    crop,ap,iso,s=key
    return f'{"1.6×" if crop else "FF"} · F{ap:g} · ISO {iso} · 1/{s} s'


def identify(path,header):
    crop=header(path,crop=None)
    with rawpy.imread(str(path)) as f:
        info=f.other
        mm=round(info.focal_length,1)
        ap=round(info.aperture,1)
        iso=round(info.iso_speed)
        speed=next((v for v in (125,4) if abs(v*info.shutter_speed-1)<.06),None)
        if not speed or iso not in ISOS or ap<=0 or (crop and speed!=125):
            raise ValueError('请检查 ISO、快门、光圈和画幅 / Check ISO, shutter, aperture and crop')
        return mm,(crop,ap,iso,speed)


def group_frames(paths,header):
    groups=defaultdict(list)
    zooms=set()
    for p in paths:
        try:
            mm,key=identify(p,header)
        except Exception as exc:
            raise ValueError(f'{p.name} · {exc}') from exc
        if mm>0:
            zooms.add(mm)
        groups[key].append(p)
    if len(zooms)>1:
        raise ValueError('请全程固定焦距 / Keep one focal length throughout')
    apertures=sorted({ap for crop,ap,_,_ in groups if crop})
    reference={ap for crop,ap,_,s in groups if not crop and s==4}
    if len(apertures)!=3 or len(reference)!=1:
        raise ValueError('裁切组需三个光圈，全幅 1/4 秒组使用同一小光圈 / Use three crop apertures and one full-frame reference aperture')
    wide,middle,small=apertures
    base=reference.pop()
    if base<=wide:
        raise ValueError('全幅参考组需使用小光圈 / Stop down for the full-frame reference set')
    need=requirements(base,small,middle,wide)
    counts=Counter({k:len(v) for k,v in groups.items()})
    errors=[f'{describe(k)} · {counts[k]}/{need.get(k,0)}'
            for k in sorted(need.keys()|counts.keys()) if counts[k]!=need.get(k,0)]
    if errors:
        raise ValueError('拍摄数量不符（实际/需要） / Actual vs required\n'+'\n'.join(errors))
    return groups,(base,small,middle,wide)


def read_sample(path,key,base):
    crop,ap,iso,speed=key
    with rawpy.imread(str(path)) as f:
        raw=f.raw_image
        if raw.shape!=((3574,5376) if crop else (5650,8480)) or f.raw_pattern.tolist()!=[[0,1],[3,2]]:
            raise ValueError('RAW 尺寸或 Bayer 排列异常 / Invalid RAW geometry')
        if crop:
            if iso==250:
                return (*opt.refs(raw),*opt.region(raw))
            return (*opt.refs(raw),*low.region(raw,iso))
        if ap==base:
            for c,ref in enumerate(low.black(iso)):
                stripe=raw[162+c//2::2,130+c%2:254:2]
                if abs(stripe.mean()-ref)>=3:
                    raise ValueError('请检查 DGO RAW 是否开启 / Check DGO RAW and black reference')
            return adaptive.samples(raw),dark.measure(raw)
        return adaptive.samples(raw),*low.full_stats(raw)


def split_focus(groups,base):
    # In spatial.h the secondary residual uses the weight of the second
    # endpoint. The high red / far reference must be first.
    batches=[[],[]]
    observations=[[],[]]
    for iso in ISOS:
        for speed,kind in ((125,'short'),(4,'long')):
            rows=sorted(groups[False,base,iso,speed],key=lambda r:-int(r[0][0]))
            for index,group in enumerate((rows[:2],rows[2:])):
                for sums,tiles in group:
                    batches[index].append((iso,kind,tiles))
                    observations[index].append(sums)
    centers=np.median(observations,axis=1)
    spread=np.max(abs(np.asarray(observations)-centers[:,None,:]))
    if spread>=2*16384:
        raise ValueError('全幅遮光参考不稳定，请检查每档近远焦张数 / Unstable full-frame focus groups')
    return batches,centers


def fit_spatial(batches,centers):
    fields=[];validation=[]
    for rows in batches:
        data,metrics=dark.train(rows)
        fields.append(dark.decode(data)[0])
        validation.append(metrics)
    data=adaptive.encode3(fields,centers)
    adaptive.decode3(data)
    return data,validation


def common_residual(groups,base,reference):
    # A single cluster cannot define two new endpoints. Only update their
    # shared offset if the independent long exposures support it.
    residuals={}
    for i in ISOS:
        for speed in (125,4):
            samples=groups[False,base,i,speed]
            residuals[i,speed]=np.stack([tile-dark.predict(adaptive.grid(reference,total))
                                          for total,tile in samples])
    train=np.mean([residuals[i,125] for i in ISOS],axis=(0,1))
    train-=train.mean(axis=(1,2),keepdims=True)
    delta=np.rint((2*train-dark.predict(16*train))*16).astype('i8')
    q,anchors,mask=adaptive.decode3(reference)
    fit=dark.predict(delta)
    rms=lambda a:np.sqrt(np.mean(a*a,axis=(-2,-1)))
    metrics=[]
    passed=True
    for i in ISOS:
        held=residuals[i,4].mean(axis=0)
        a,b=rms(held),rms(held-fit)
        metrics.append(dict(iso=i,rms_before=a.tolist(),rms_candidate=b.tolist()))
        passed &= bool(np.all(b<=a+.06) and b.mean()<a.mean()*.85)
    if passed and (q+delta).min()>=-128 and (q+delta).max()<=127:
        return adaptive.encode3(q+delta,anchors*2048,mask),'common_residual',metrics
    return reference,'reference',metrics


def spatial_stats(data,totals):
    """Mean correction in DN for the full active area and R/B tiles.

    Reproduce spatial.h's Q8 interpolation, Q4 rounding, row clamps and
    one horizontal weight per 16 sites. For low ISO dark frames the fusion
    plateau subtracts offset/16 before final RAW14 rounding. The original
    unrounded H/L samples are unavailable in a fused file, so the remaining
    sub-DN rounding is modelled at the level of regional averages.
    """
    q=np.rint(adaptive.grid(data,totals)*256).astype('i8')
    x=np.clip(np.arange(8,8192,16)-128,0,7936)
    j=x>>8
    frac=x&255
    means=[];tiles=[]
    for c in range(4):
        v=np.clip(np.arange(176+c//2,5640,2)-348,0,5120)
        k=v>>8
        r=(v&255)[:,None]
        cols=(q[c,k]*(256-r)+q[c,np.minimum(k+1,20)]*r+128)>>8
        packet=((cols[:,j]*(256-frac)+cols[:,np.minimum(j+1,31)]*frac+32768)>>16)
        means.append(packet.mean()/16)
        if c in (0,3):
            tiles.append(packet[22:-22].reshape(21,128,32,16).mean((1,3))/16)
    return np.asarray(means),np.asarray(tiles)


def residual(sample,spatial):
    totals,green,means,tiles=sample
    bias,field=spatial_stats(spatial,totals)
    return low.residual_axes(green,means-bias,tiles-field)


def inherit_secondary(primary,ref_aps,ref_low):
    # No second lens is requested. Preserve the reference-only residual, not
    # the original primary field: the two share a single crop node.
    g,r,sh,ff,nodes,axes,_,_=low.decode(primary)
    a=opt.decode(ref_aps)[3]
    rg,_,_,_,rn,_,second,mid=low.decode(ref_low)
    if not rg[0]<mid<rg[1]:
        raise ValueError('Invalid reference profile')
    nodes[0]+=rn[0]-a[0]
    fraction=(int(mid)-int(rg[0]))/(int(rg[1])-int(rg[0]))
    anchor=int(g[0])+int(np.floor(.5+fraction*(int(g[1])-int(g[0]))))
    return low.encode(g,r,sh,ff,nodes,axes,second,anchor)


def solve(groups,settings):
    base,small,middle,wide=settings
    defaults={n:(DEFAULTS/n).read_bytes() for n in ('DGOBLK.CFG','DGOAPS.CFG','DGOLOW.CFG')}
    ref=defaults['DGOBLK.CFG']
    ref_aps=defaults['DGOAPS.CFG']
    ref_low=defaults['DGOLOW.CFG']
    _,preset,_=adaptive.decode3(ref)
    opt.decode(ref_aps)
    target=low.decode(ref_low)[0]
    batches,centers=split_focus(groups,base)
    get=lambda ap,i:groups[True,ap,i,125]
    small250=sorted(get(small,250),key=lambda x:x[1])
    mid250=sorted(get(middle,250),key=lambda x:x[1])
    large200=sorted(get(wide,200),key=lambda x:x[1])
    whole=groups[False,wide,200,125][0]
    greens=np.array([np.mean([r[0] for r in pair]) for pair in (small250,mid250,large200)])
    reds=np.array([pair[1][1]-pair[0][1] for pair in (small250,mid250,large200)])
    bins=(target[:-1]+target[1:])/32
    relative=greens-greens[0]+target[0]/16
    full_span=whole[1]-greens[0]+target[0]/16
    reasons=[]
    if np.any(centers[0]-centers[1]<16384):
        reasons.append('focus_span')
    if min(reds)<.5:
        reasons.append('crop_focus_span')
    if not (bins[0]<relative[1]<bins[1]<relative[2] and full_span>bins[1]):
        reasons.append('optical_span')
    report=dict(frames=TOTAL,aperture=dict(full=base,small=small,middle=middle,wide=wide),
                focus_dn=(centers/16384).tolist(),green_dn=greens.tolist(),crop_red_spans_dn=reds.tolist(),
                reasons=reasons,secondary='reference')
    # Optical references can collapse even when the full-frame focus states
    # remain distinct. Keep a measured V3 if its endpoints match the inherited
    # optical family's reference range to within one DN per channel.
    compatible=np.max(np.abs(centers-preset*2048))<16384
    if reasons and ('focus_span' in reasons or not compatible):
        spatial,source,metrics=common_residual(groups,base,ref)
        result={**defaults,'DGOBLK.CFG':spatial}
        report.update(spatial=source,optical='reference',validation=[metrics])
    else:
        spatial,metrics=fit_spatial(batches,centers)
        result={**defaults,'DGOBLK.CFG':spatial}
        report.update(spatial='measured',optical='reference',validation=metrics,
                      spatial_order=['far','near'])
    if not reasons:
        legacy=opt.assemble(small250+mid250)
        lo={i:get(small,i)[0] for i in ISOS if i!=250}
        hi={i:max(get(wide,i),key=lambda x:x[1]) for i in ISOS if i!=250}
        data=low.prepare(legacy,lo,hi,large200[0],residual(whole,spatial))
        data=inherit_secondary(data,ref_aps,ref_low)
        result={'DGOBLK.CFG':spatial,'DGOAPS.CFG':legacy,'DGOLOW.CFG':data}
        report.update(optical='measured',full_reference='spatial compensation of uncorrected regional means')
    adaptive.decode3(result['DGOBLK.CFG'])
    opt.decode(result['DGOAPS.CFG'])
    low.decode(result['DGOLOW.CFG'])
    return result,report


def fit(paths,header,unique):
    if len(paths)!=TOTAL:
        raise ValueError(f'需要 {TOTAL} 张原始 CR3，找到 {len(paths)} 张。 / Expected {TOTAL} CR3s, found {len(paths)}.')
    grouped,settings=group_frames(paths,header)
    unique(paths,set())
    measurements=defaultdict(list)
    for key,items in grouped.items():
        for path in items:
            try:
                measurements[key].append(read_sample(path,key,settings[0]))
            except Exception as exc:
                raise ValueError(f'{path.name} · {exc}') from exc
    return solve(measurements,settings)
