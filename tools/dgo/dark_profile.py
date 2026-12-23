"""R5 Mark II RC2. Build an optional, zero-mean RAW flat-black map on a computer."""
import argparse, hashlib, json, struct, zlib
from pathlib import Path
import numpy as np

ISOS=(100,125,160,200,250,320)
MAGIC=b'R52BLK02'
TABLE=0x2d13d830
SIZE=24+4*21*32*2
CFA=('R','Gr','Gb','B')
PLAN="""EOS R5 Mark II FW 1.3.2 / RC2. Temporarily remove DGOBLK.CFG, DGOLOW.CFG and DGOAPS.CFG from CFG/DGO_CFG after backing them up.
Cold boot. Cap lens, cover viewfinder, dark room. DGO On, M, single mechanical
or EFCS, full-size lossless RAW, DPRAW / long exposure NR / HDR PQ off.
At EACH ISO 100, 125, 160, 200, 250, 320 shoot 2 x 1/125 s and 2 x 1/4 s.
Turn on DGO RAW before shooting. Copy these 24 original CR3s alone into a fresh PC folder.
Use build --uncorrected-fused only if every shot was fused without correction."""

def require(ok,why):
    if not ok: raise ValueError(why)

def encode(grid,mask=63):
    require(grid.shape==(4,21,32) and 0<mask<=63,'shape or ISO mask')
    q=np.rint(grid*16)
    require(np.isfinite(q).all() and np.abs(q).max()<=256,'offset outside +/-16 DN')
    payload=struct.pack('<8sIII',MAGIC,TABLE,mask,SIZE)+q.astype('<i2').tobytes()
    return payload+struct.pack('<I',zlib.crc32(payload))

def decode(b):
    require(len(b)==SIZE and struct.unpack_from('<I',b,SIZE-4)[0]==zlib.crc32(b[:-4]),'length/CRC')
    magic,pin,mask,n=struct.unpack_from('<8sIII',b)
    require((magic,pin,n)==(MAGIC,TABLE,SIZE) and 0<mask<=63,'header')
    q=np.frombuffer(b[20:-4],'<i2').reshape(4,21,32)
    require(q.min()>=-256 and q.max()<=256,'range')
    return q,mask

def measure(raw):
    # Keep centered 5376 rows. 128 x 128 samples per Bayer site and tile.
    maps=[]
    for c in range(4):
        p=raw[220+c//2:5596:2,272+c%2:8464:2]
        center=(866,839,839,890)[c]
        require(p.shape==(2688,4096),'wrong dimensions')
        require(np.mean((p<center-96)|(p>center+96))<.001,'light leak, unsupported RAW or excessive noise')
        tiles=np.clip(p,center-64,center+64).reshape(21,128,32,128).mean(axis=(1,3))
        require(abs(tiles.mean()-center)<5 and np.ptp(tiles)<28,'unexpected dark level or gradients')
        maps.append(tiles-tiles.mean())
    return np.array(maps)

def frame(path):
    import rawpy
    with path.open('rb') as stream:head=stream.read(100000).split(b'mdat',1)[0]
    require(b'Canon EOS R5m2\0' in head and head.count(b'trak')==4,'requires R5m2 without DPRAW')
    require(head.count(b'CMP1')==2 and head.rsplit(b'CMP1',1)[1].startswith(bytes.fromhex(
        'ff00003001000000000021200000161200002120000016120e400000')),'full lossless RAW only')
    with rawpy.imread(str(path)) as r:
        require(r.raw_image.shape==(5650,8480) and r.raw_pattern.tolist()==[[0,1],[3,2]],'not an R52 full RAW')
        iso=round(r.other.iso_speed)
        exp=r.other.shutter_speed
        require(iso in ISOS and min(abs(exp/.008-1),abs(exp/.25-1))<.06,'ISO or shutter outside plan')
        # Decoder black includes optical margins. Ordinary and historical double files
        # use a different pedestal. User confirmation is still required.
        mask=r.raw_image[162:,130:254]
        for c,target in enumerate((866,839,839,890+(iso>=250))):
            require(abs(mask[c//2::2,c%2::2].mean()-target)<3,'not an RC fused black reference')
        return iso, 'short' if exp<.1 else 'long', measure(r.raw_image)

def predict(q):
    # Mean over a 256x256 tile of the actual clamped interpolation grid.
    x=np.arange(8,8192,16)/256-.5
    y=np.arange(5376)/256-.5
    def weights(a,n):
        w=np.maximum(0,1-np.abs(np.clip(a[:,None],0,n-1)-np.arange(n)))
        return w.reshape(n,-1,n).mean(axis=1)
    return weights(y,21) @ (q.astype(float)/16) @ weights(x,32).T

def train(rows):
    def group(iso,kind):
        a=[m for i,k,m in rows if i==iso and k==kind]
        require(len(a)==2,f'ISO {iso} {kind}: expected 2, found {len(a)}')
        require(np.abs(a[0]-a[1]).mean()<1,'inconsistent repeats')
        return np.mean(a,axis=0)
    require(len(rows)==24,'expected 24 dark frames')
    train=np.stack([group(i,'short') for i in ISOS])
    held=np.stack([group(i,'long') for i in ISOS])
    field=train.mean(axis=0)
    # Compensate the smoothing of tile means by the bilinear interpolator.
    field+=field-predict(field*16)
    q,_=decode(encode(field))
    est=predict(q)
    metrics=[]
    for i,iso in enumerate(ISOS):
        before=held[i]; after=before-est
        rms=lambda a:np.sqrt(np.mean(a*a,axis=(-1,-2)))
        span=lambda a:np.diff(np.percentile(a,[1,99],axis=(-1,-2)),axis=0)[0]
        metrics.append(dict(iso=iso,rms_before=rms(before).tolist(),rms_after=rms(after).tolist(),
                            p1_p99_before=span(before).tolist(),p1_p99_after=span(after).tolist()))
        require(np.all(rms(after)<=rms(before)+.06) and rms(after).mean()<rms(before).mean()*.85,
                f'ISO {iso}: held-out dark frames do not validate this map')
    return encode(field),metrics

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    cmd=parser.add_subparsers(dest='op',required=True)
    cmd.add_parser('plan')
    build=cmd.add_parser('build')
    build.add_argument('folder',type=Path)
    build.add_argument('--uncorrected-fused',action='store_true',required=True)
    build.add_argument('--out',type=Path,required=True)
    cmd.add_parser('inspect').add_argument('file',type=Path)
    tune=cmd.add_parser('tune',help='create an attenuated copy of a verified profile')
    tune.add_argument('file',type=Path)
    tune.add_argument('--out',type=Path,required=True)
    tune.add_argument('--percent',type=int,default=100)
    tune.add_argument('--iso',nargs='+',type=int,choices=ISOS)
    args=parser.parse_args()
    if args.op=='plan': print(PLAN); return
    if args.op=='build':
        paths=sorted(p for p in args.folder.iterdir() if p.suffix.lower()=='.cr3')
        seen=set(); rows=[]
        for p in paths:
            digest=hashlib.sha256(p.read_bytes()).digest()
            require(digest not in seen,'duplicated exposure')
            seen.add(digest)
            try: row=frame(p)
            except Exception as exc: raise ValueError(f'{p.name}: {exc}') from exc
            rows.append(row);print(p.name,*row[:2])
        data,stats=train(rows)
        args.out.mkdir(parents=True,exist_ok=True)
        report=args.out/'black-validation.json'
        require(not report.exists(),'use an empty destination')
        with (args.out/'DGOBLK.CFG').open('xb') as f:f.write(data)
        report.write_text(json.dumps(stats,indent=2)+'\n',encoding='utf8')
    elif args.op=='tune':
        original=args.file.read_bytes()
        from adaptive import MAGIC3,decode3,encode3
        if original.startswith(MAGIC3):q,anchors,mask=decode3(original)
        else:q,mask=decode(original)
        require(0<args.percent<=100,'percent must be 1..100')
        if args.iso:mask &= sum(1<<ISOS.index(i) for i in set(args.iso))
        if original.startswith(MAGIC3):
            data=encode3(np.rint(q.astype(float)*(args.percent/100)),anchors*2048,mask)
        else:data=encode(q.astype(float)*(args.percent/1600),mask)
        args.out.mkdir(parents=True,exist_ok=True)
        with (args.out/'DGOBLK.CFG').open('xb') as f:f.write(data)
    else:data=args.file.read_bytes()
    if data.startswith(b'R52BLK03'):
        from adaptive import decode3
        q,anchors,mask=decode3(data)
        print('reference DN (R, -B)',(anchors/8).tolist())
    else:q,mask=decode(data)
    print('ISO',*[i for k,i in enumerate(ISOS) if mask>>k&1])
    print('RGGB, range (DN)',q.min()/16,q.max()/16,'SHA256',hashlib.sha256(data).hexdigest())

if __name__=='__main__':main()
