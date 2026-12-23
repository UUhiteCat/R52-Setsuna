"""PC support for two optical-black references in an R52BLK03 file."""
from pathlib import Path
import argparse,struct,zlib
import numpy as np
from dark_profile import require, TABLE,SIZE,train,frame,decode,predict
MAGIC3=b'R52BLK03'

def samples(a):
    """Same sites as the camera, unpacked reference implementation."""
    require(a.shape==(5650,8480),'unexpected dimensions')
    sums=[]
    for c in (0,1):
        b=a[64+c:128:2,272+3*c:8464:4].astype('i8')
        assert b.shape==(32,2048)
        delta=(b[:,:256].sum()+b[:,-256:].sum()-b[:,768:1280].sum())
        sums.append(int(delta if c==0 else -delta))
    return np.array(sums)

def read_samples(path):
    import rawpy
    with rawpy.imread(str(path)) as r:return samples(r.raw_image)

def encode3(fields,measurements,mask=63):
    fields=np.asarray(fields);anchor=np.rint(np.asarray(measurements)/2048).astype(int)
    require(fields.shape==(2,4,21,32) and fields.min()>=-128 and fields.max()<=127,'dual-map range')
    require(anchor.shape==(2,2) and anchor.min()>=0 and anchor.max()<256,'reference range')
    require(abs(anchor[0]-anchor[1]).min()>=8,'references too close, keep single-map mode')
    require(0<mask<64,'invalid mask')
    data=struct.pack('<8sII4B',MAGIC3,TABLE,mask,*anchor.flat)+fields.astype('i1').tobytes()
    assert len(data)==SIZE-4
    return data+struct.pack('<I',zlib.crc32(data))

def decode3(b):
    require(len(b)==SIZE and struct.unpack_from('<I',b,SIZE-4)[0]==zlib.crc32(b[:-4]),'length/CRC')
    name,pin,mask=struct.unpack_from('<8sII',b)
    require(name==MAGIC3 and pin==TABLE and 0<mask<64,'header')
    anchor=np.frombuffer(b[16:20],np.uint8).astype('i8').reshape(2,2)
    require(abs(anchor[0]-anchor[1]).min()>=8,'references too close')
    return np.frombuffer(b[20:-4],'i1').reshape(2,4,21,32),anchor,mask

def weights(total,anchor):
    return np.clip(np.trunc((total-2048*anchor[0])/(8*(anchor[1]-anchor[0]))),0,256).astype('i8')

def grid(b,total):
    q,anchor,_=decode3(b)
    mix=weights(total,anchor)
    t=mix[[0,0,0,1]].reshape(4,1,1)
    return (q[0]*(256-t)+q[1]*t)/256.

def combine_user(first,second):
    # No private camera metadata is written to the profile.
    import hashlib
    tables=[];anchors=[];seen=set()
    for folder in (first,second):
        rows=[];v=[]
        for p in sorted(folder.iterdir()):
            if p.suffix.lower()!='.cr3':continue
            h=hashlib.sha256(p.read_bytes()).digest()
            require(h not in seen,'duplicate frame');seen.add(h)
            rows.append(frame(p));v.append(read_samples(p))
        file,_=train(rows)
        tables.append(decode(file)[0])
        center=np.median(v,axis=0)
        require(np.max(abs(np.asarray(v)-center))<2*16384,'unstable optical reference within a set')
        anchors.append(center)
    return encode3(tables,anchors)

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('first',type=Path);p.add_argument('second',type=Path)
    p.add_argument('--uncorrected-fused',action='store_true',required=True)
    p.add_argument('--out',type=Path,required=True)
    args=p.parse_args()
    b=combine_user(args.first,args.second)
    fields,anchor,mask=decode3(b)
    args.out.mkdir(parents=True,exist_ok=True)
    with (args.out/'DGOBLK.CFG').open('xb') as f:f.write(b)
    print('reference DN (R, -B)',(anchor/8).tolist(),'mask',mask)
