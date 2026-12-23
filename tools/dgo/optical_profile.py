"""RC2.5, desktop only. Make one personal ISO 250 optical profile for a local test."""
from pathlib import Path
import struct, zlib, argparse
import numpy as np
import rawpy

MAGIC=b'R52APS01'
HEADER='<8sII2H4H8h'
TAG=0x2d13d830
SHAPE=(4,2,13,24)
def require(test,reason):
    if not test:raise ValueError(reason)

def decode(data):
    require(len(data)==2544,'wrong size')
    require(zlib.crc32(data[:-4])==struct.unpack_from('<I',data,2540)[0],'invalid CRC')
    magic,tag,iso,*values=struct.unpack_from(HEADER,data)
    require((magic,tag,iso)==(MAGIC,TAG,250),'wrong profile type')
    g=np.array(values[:2]);r=np.array(values[2:6]).reshape(2,2);shift=np.array(values[6:]).reshape(2,4)
    require(g[1]-g[0]>=16 and np.all(r[:,1]-r[:,0]>=8),'insufficient reference separation')
    require(shift.min()>=-160 and shift.max()<=320,'black shift out of range')
    return g,r,shift,np.frombuffer(data[44:-4],'i1').reshape(SHAPE).astype('i8')

def refs(raw):
    width={5376:5088,8480:8192}[raw.shape[1]]
    row=raw[64:128:2,272:272+width]
    green=row[:,1::4].mean()
    a=row[:,::4].astype('f8');k=a.shape[1]//8
    return green,np.hstack([a[:,:k],a[:,-k:]]).mean()-a[:,3*k:5*k].mean()

def region(raw):
    def interp(t,n):
        a=np.maximum(0,1-np.abs(np.clip(t[:,None],0,n-1)-np.arange(n)))
        return a.reshape(n,-1,n).mean(1)
    x=interp((np.arange(8,4992,16)/208)-.5,24)
    y=interp((np.arange(3328)+.5)/256-.5,13)
    a=raw[172:3564,272:5360]
    zeros=np.array([866,839,839,891])
    masks=raw[162:,130:254]
    means=[];q=[]
    for i in range(4):
        s=np.s_[i//2::2,i%2::2]
        require(abs(masks[s].mean()-zeros[i])<3,'unrecognized optical black')
        v=a[s].astype('i4')-zeros[i]
        require(np.mean(np.abs(v)>64)<.001,'scene is not dark')
        v=np.clip(v,-64,64)
        means.append(v.mean())
        if i in (0,3):
            f=v[16:-16,24:-24].reshape(13,128,24,104).mean((1,3))
            f-=f.mean()
            q.append(np.rint((2*f-y@f@x.T)*16))
    return np.array(means),np.array(q)

def fit(frames):
    # F8 near/far then F1.8 near/far. Only the optical measurements are consumed at runtime, not the filenames.
    records=[]
    for p,stop in zip(frames,[8.,8.,1.8,1.8],strict=True):
        with rawpy.imread(str(p)) as f:
            require(f.raw_image.shape==(3574,5376) and f.raw_pattern.tolist()==[[0,1],[3,2]],'requires RC2.4 APS-C')
            require(abs(f.other.aperture-stop)<.12 and round(f.other.iso_speed)==250 and abs(f.other.shutter_speed-.008)<.0006,'expected ISO 250, 1/125 and stated aperture order')
            records.append((*refs(f.raw_image),*region(f.raw_image)))
    return assemble(records)


def assemble(records):
    """F8 and F1.8, each ordered from the lower to the higher optical R reading."""
    require(len(records)==4,'expected four ISO 250 crop samples')
    green,red,shifts,fields=map(np.array,zip(*records))
    green=np.rint(green.reshape(2,2).mean(1)*16).astype(int)
    red=np.rint(red*16).astype(int)
    shifts=np.rint(shifts.reshape(2,2,4).mean(1)*16).astype(int)
    require(fields.min()>=-128 and fields.max()<=127,'spatial grid outside Q4 range')
    body=struct.pack(HEADER,MAGIC,TAG,250,*green,*red,*shifts.flat)+fields.astype('i1').tobytes()
    data=body+struct.pack('<I',zlib.crc32(body))
    decode(data)
    return data

def coefficients(data,raw,crop):
    g,r,shift,fields=decode(data)
    green,red=refs(raw)
    x=int(np.floor(green*16+.5))
    w=int(np.clip(np.floor((x-g[0])*256/(g[1]-g[0])+.5),0,256))
    side=int(x-g[0]>g[1]-x)
    weight=int(np.clip(np.floor(256*(red*16-r[side,0])/(r[side,1]-r[side,0])+.5),0,256)) if crop else 0
    q=((shift[1]-shift[0])*w+128)//256
    if crop:q+=shift[0]
    return q,side*2 if crop else 0,weight

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('frames',nargs=4,type=Path,help='RC2.4 uncorrected dark CR3s in order F8 near, far, F1.8 near, far')
    p.add_argument('--out',required=True,type=Path,help='new file on the computer')
    args=p.parse_args()
    payload=fit(args.frames)
    with args.out.open('xb') as f:f.write(payload)
    require(args.out.read_bytes()==payload,'local file differs')
    print(args.out,len(payload))
