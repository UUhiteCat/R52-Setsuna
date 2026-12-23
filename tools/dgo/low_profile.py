"""Six low ISO optical profile. Local PC files only. No firmware or card access."""
import argparse,json,struct,zlib
from pathlib import Path
import numpy as np
import rawpy
from optical_profile import refs,require,TAG,decode as old_decode

ISOS=(100,125,160,200,250,320)
MAGIC=b'R52LOW02'
FILENAME='DGOLOW.CFG'
HEADER='<8sII3H6h'
SIZE=4240
assert struct.calcsize(HEADER)==34

def black(iso):
    return np.asarray([866,839,839,890+int(iso>=250)])
def region(raw,iso):
    """Read the existing crop grid, rejecting illuminated frames."""
    require(raw.shape==(3574,5376),'need an uncorrected 1.6x lossless RAW')
    a=raw[172:3564,272:5360]
    m=raw[162:,130:254]
    mu=[];tiles=[]
    for c,ref in enumerate(black(iso)):
        s=np.s_[c//2::2,c%2::2]
        require(abs(m[s].mean()-ref)<3,'not a low ISO DGO black reference')
        u=a[s].astype('i4')-ref
        require(np.mean(abs(u)>80)<.001,'illuminated or incompatible frame')
        v=np.clip(u,-64,64)
        mu.append(v.mean())
        if c in (0,3):
            grid=v[16:-16,24:-24].reshape(13,128,24,104).mean((1,3))
            tiles.append(grid-grid.mean())
    return np.array(mu),np.array(tiles)

def node_grid(f):
    def weight(t,n):
        a=np.maximum(0,1-np.abs(np.clip(t[:,None],0,n-1)-np.arange(n)))
        return a.reshape(n,-1,n).mean(1)
    x=weight((np.arange(8,4992,16)/208)-.5,24)
    y=weight((np.arange(3328)+.5)/256-.5,13)
    return np.rint((2*f-y@f@x.T)*16).astype('i8')
def sample(path,iso):
    with rawpy.imread(str(path)) as r:
        require(round(r.other.iso_speed)==iso and r.raw_pattern.tolist()==[[0,1],[3,2]],'ISO / Bayer mismatch')
        return (*refs(r.raw_image),*region(r.raw_image,iso))
def decode(data):
    require(len(data)==SIZE and zlib.crc32(data[:-4])==struct.unpack_from('<I',data,SIZE-4)[0],'length or CRC')
    magic,pin,mask,*vec=struct.unpack_from(HEADER,data)
    require((magic,pin,mask)==(MAGIC,TAG,63) and data[-8:-4]==bytes(4),'version or mode')
    g=np.array(vec[:3]);red=np.array(vec[3:]).reshape(3,2)
    require(np.all(np.diff(g)>=16) and np.all(np.diff(red,axis=1)>=8),'overlapping reference states')
    base=np.frombuffer(data,'<i2',72,34).reshape(6,3,4).astype('i8')
    ff=np.frombuffer(data,'<i2',48,178).reshape(6,2,4).astype('i8')
    require(min(base.min(),ff.min())>=-160 and max(base.max(),ff.max())<=640,'black correction outside domain')
    nodes=np.frombuffer(data,'i1',3744,274).reshape(6,2,13,24).astype('i8')
    axes=np.frombuffer(data,'i1',106,4018).reshape(2,53).astype('i8')
    second=np.frombuffer(data,'i1',106,4124).reshape(2,53).astype('i8')
    mid=struct.unpack_from('<H',data,4230)[0]
    require(not mid or g[0]<mid<g[1],'secondary anchor out of range')
    return g,red,base,ff,nodes,axes,second,mid
def encode(g,r,sh,ff,fields,axes,second,mid):
    require(sh.shape==(6,3,4) and ff.shape==(6,2,4) and fields.shape==(6,2,13,24),'shape')
    require(fields.min()>=-128 and fields.max()<=127,'spatial Q4 limits')
    require(min(sh.min(),ff.min())>=-160 and max(sh.max(),ff.max())<=640,'Q4 offset would overflow')
    payload=struct.pack(HEADER,MAGIC,TAG,63,*g,*r.flat)
    require(axes.shape==(2,53) and axes.min()>=-128 and axes.max()<=127,'full residual outside Q6')
    require(second.shape==(2,53) and second.min()>=-128 and second.max()<=127,'secondary Q6 range')
    payload+=sh.astype('<i2').tobytes()+ff.astype('<i2').tobytes()+fields.astype('i1').tobytes()+axes.astype('i1').tobytes()+second.astype('i1').tobytes()+struct.pack('<H',mid)+bytes(4)
    data=payload+struct.pack('<I',zlib.crc32(payload))
    decode(data)
    return data
def qfrac(x,a,b):
    return max(0,min(256,int(((int(x)-int(a))*256+(int(b)-int(a))//2)//(int(b)-int(a)))))
def coefficients(data,raw,idx,crop):
    g,red,sh,ff,_,_,_,mid=decode(data)
    require(0<=idx<6,'low ISO only')
    green,contrast=refs(raw)
    z=int(np.floor(16*green+.5))
    k=int(z>g[1])
    w=qfrac(z,g[k],g[k+1])
    q=sh[idx] if crop else np.vstack([np.zeros(4,'i8'),ff[idx]])
    result=q[k]+((w*(q[k+1]-q[k])+128)//256)
    if not crop:
        near=0 if k or not mid else qfrac(z,g[0],mid) if z<=mid else 256-qfrac(z,mid,g[1])
        return result,near,w if k else 0
    side=k+int(z-g[k]>g[k+1]-z)
    redsum=round(contrast*10176)
    return result,side*2,qfrac(redsum,636*red[side,0],636*red[side,1])

def new_ref(samples):
    refs_sorted=sorted(samples,key=lambda x:x[1])
    r=np.rint([v[1]*16 for v in refs_sorted]).astype('i8')
    require(r[1]-r[0]>=8,'the two focus samples need distinct optical references')
    return int(np.rint(np.mean([v[0] for v in refs_sorted])*16)),r,np.stack([node_grid(v[3]) for v in refs_sorted])
def full_stats(raw):
    """Keep full-area means and central tile means before computing any axes."""
    require(raw.shape==(5650,8480),'expected full frame')
    a=raw[176:5640,272:8464]
    mu=[];tiles=[]
    for c,ref in enumerate(black(200)):
        plane=a[c//2::2,c%2::2].astype('i4')-ref
        require(np.mean(abs(plane)>80)<.001 and
                abs(raw[162+c//2::2,130+c%2:254:2].mean()-ref)<3,'requires DGO dark frame')
        plane=np.clip(plane,-64,64)
        mu.append(plane.mean())
        if c in (0,3):
            tiles.append(plane[22:-22].reshape(21,128,32,128).mean((1,3)))
    return refs(raw)[0],np.asarray(mu),np.asarray(tiles)


def residual_axes(green,mu,tiles):
    fields=[]
    for tile in tiles:
        t=tile-tile.mean()
        axes=[]
        for v in (t.mean(0),t.mean(1)):
            # Adjacent cell means under linear interpolation weight 1/8.
            smooth=np.convolve(np.pad(v,1,mode='edge'),[.125,.75,.125],mode='valid')
            axes.extend(np.rint((2*v-smooth)*64))
        fields.append(axes)
    return green,mu,np.asarray(fields)


def full_reference(path):
    # Historical RC2.5 frames already have the V3 spatial correction.
    with rawpy.imread(str(path)) as f:
        require(round(f.other.iso_speed)==200 and f.raw_image.shape==(5650,8480)
                and f.raw_pattern.tolist()==[[0,1],[3,2]],'full frame ISO 200 required')
        return residual_axes(*full_stats(f.raw_image))

def prepare(legacy,low,wide,extra,full,aux=None):
    g0,r0,b0,n0=old_decode(legacy)
    _,r2,nn=new_ref([wide[200],extra])
    green_ff,bias_ff,axes=full
    g=np.r_[g0,round(green_ff*16)]
    red=np.vstack((r0,r2))
    nodes=np.concatenate([n0,nn])
    require(np.all(np.diff(g)>16),'three distinct rising optical states required')
    sh=np.empty((6,3,4),'i8')
    ff=np.empty((6,2,4),'i8')
    # The first six indices use near-identical slopes but distinct origins.
    # Normalize each pair to the same measured upper limit. Keep ISO 250
    # out of the new fit because the old firmware has already changed it.
    measured={}
    for i,iso in enumerate(ISOS):
        if iso==250:continue
        lo,hi=low[iso],wide[iso]
        require(hi[0]>lo[0]+8 and max(abs(lo[0]-g[0]/16),abs(hi[0]-g[2]/16))<24,
                'unexpected reference range')
        measured[i]=(hi[2]-lo[2])*(g[2]-g[0])/16/(hi[0]-lo[0])
        sh[i,0]=np.rint(lo[2]*16)
    measured[4]=np.median(np.stack(list(measured.values())),axis=0)
    sh[4,0]=b0[0]
    for i in range(6):
        sh[i,1]=sh[i,0]+b0[1]-b0[0]
        sh[i,2]=sh[i,0]+np.rint(measured[i]*16).astype('i8')
    for i in range(6):
        ff[i,0]=b0[1]-b0[0]
        ff[i,1]=np.rint(bias_ff*16).astype('i8')+sh[i,2]-sh[3,2]
    second=np.zeros_like(axes);mid=0
    if aux:
        # Two measured low-reference signatures overlap. Pool the lowest
        # red endpoint only. Never guess a lens identity from its focal length.
        near,mid_full=aux
        ng,nr,nmu,nfield=near
        require(abs(16*ng-g[0])<32 and abs(16*nr-red[0,0])<8,'auxiliary crop mismatch')
        origin=np.rint(nmu[[0,3]]*16)-sh[3,0,[0,3]]
        nodes[0]=np.rint((nodes[0]+node_grid(nfield)+origin[:,None,None])/2)
        sample_g,base,second=mid_full
        mid=round(sample_g*16)
        w=qfrac(mid,g[0],g[1])
        residual=base-((ff[3,0]*w+128)//256)/16
        second[:,:32]+=np.rint(residual[[0,3],None]*64)
    return encode(g,red,sh,ff,nodes,axes,second,mid)

def fit(cfg):
    root=cfg.resolve().parent
    plan=json.loads(cfg.read_text('utf-8-sig'))
    def records(key):
        return {i:sample(root/plan[key][str(i)],i) for i in ISOS if i!=250}
    aux=None
    if 'aux_crop200' in plan or 'aux_full200' in plan:
        aux=(sample(root/plan['aux_crop200'],200),full_reference(root/plan['aux_full200']))
    return prepare((root/plan['legacy']).read_bytes(),records('small'),records('wide'),
                   sample(root/plan['near200'],200),full_reference(root/plan['full200']),aux)
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('plan',type=Path)
    p.add_argument('--out',type=Path,required=True)
    a=p.parse_args()
    blob=fit(a.plan)
    with a.out.open('xb') as f:f.write(blob)
    require(a.out.read_bytes()==blob,'profile write failed')
    print(a.out,len(blob))
