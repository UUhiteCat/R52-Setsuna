"""Generate normalized RGB diagnostic LUTs, sRGB transfer curves and photo CFGs."""
from pathlib import Path
import argparse,hashlib,json,math,struct,zlib
def clip(x):return max(0.,min(1.,x))
def luminance(r,g,b):return .299*r+.587*g+.114*b
LOOKS=[
('Black and White',lambda r,g,b:(luminance(r,g,b),)*3),
('Red Blue Swap',lambda r,g,b:(b,g,r)),
('Warm',lambda r,g,b:(r*1.12,g*1.02,b*.78)),
('Cool',lambda r,g,b:(r*.8,g,b*1.15)),
('Sepia',lambda r,g,b:(luminance(r,g,b)*1.12,luminance(r,g,b)*.87,luminance(r,g,b)*.62)),
('Cyan',lambda r,g,b:(r*.6,g*1.05,b*1.12)),
('Magenta',lambda r,g,b:(r*1.1,g*.6,b*1.1)),
('Golden',lambda r,g,b:(r*1.1,g*.98,b*.48)),
('Deep Blue',lambda r,g,b:(r*.48,g*.72,b*1.15)),
('Pastel',lambda r,g,b:(.2+.8*r,.2+.8*g,.2+.8*b)),
('Hard Contrast',lambda r,g,b:tuple((x-.5)*1.55+.5 for x in (r,g,b))),
('Negative',lambda r,g,b:(1-r,1-g,1-b)),
('RGB Cycle',lambda r,g,b:(g,b,r)),
('Green Red Swap',lambda r,g,b:(g,r,b)),
('Faded Green',lambda r,g,b:(.12+.65*r,.12+.88*g,.12+.65*b)),
('Split Warm Cool',lambda r,g,b:(r+.16*luminance(r,g,b),g,b+.18*(1-luminance(r,g,b))))]
def cfg(filenames,generation=0,selected=''):
    body=struct.pack('<4I64s',0x314c5052,0x00710002,generation,len(filenames),selected.encode())
    body+=b''.join(struct.pack('<64s3i',name.encode(),0,0,0) for name in filenames)
    body+=bytes((32-len(filenames))*76)
    assert len(body)==2512
    return body+struct.pack('<I',zlib.crc32(body))

def build(out,preload=False):
    out.mkdir(parents=True,exist_ok=False)
    root=out/'PHOTO_LUT';cache=root/'Cache';library=root/'Library'
    cache.mkdir(parents=True);library.mkdir()
    records=[];filenames=[]
    for name,fn in sorted(LOOKS,key=lambda x:x[0]):
        raw=b''.join(struct.pack('<3f',*(float(f'{clip(v):.9f}') for v in fn(r/16,g/16,b/16)))
                     for b in range(17) for g in range(17) for r in range(17))
        blob=struct.pack('<8s6I',b'PLUTC01\0',1,17,len(raw),1,1,0)+raw
        filename=name+'.BIN'
        cube='TITLE "'+name+'"\nLUT_3D_SIZE 17\nDOMAIN_MIN 0 0 0\nDOMAIN_MAX 1 1 1\n'
        cube+=''.join(' '.join(f'{x:.9f}' for x in rgb)+'\n' for rgb in struct.iter_unpack('<3f',raw))
        (library/(name+'.cube')).write_text(cube,encoding='ascii',newline='\n')
        if not preload:continue
        (cache/filename).write_bytes(blob);filenames.append(filename)
        records.append(struct.pack('<64s4I',filename.encode(),17,len(raw),len(blob),0))
    (root/'PHOTO_LUT.CAT').write_bytes(struct.pack('<8s6I',b'PLUTCAT2',2,len(records),80,len(records)*80,0,0)+b''.join(records))
    decode=lambda x:x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4
    encode=lambda x:12.92*x if x<=.0031308 else 1.055*x**(1/2.4)-.055
    (root/'PLUTXFER.BIN').write_bytes(b''.join(struct.pack('<f',clip(fn(i/4096))) for fn in (decode,encode) for i in range(4097)))
    for i in range(2):
        (root/f'PLPF{i}.CFG').write_bytes(cfg(filenames,i))
        q=struct.pack('<4I12s',0x314c5150,1,i,0,bytes(12))
        (root/f'PLQ{i}.CFG').write_bytes(q+struct.pack('<I',zlib.crc32(q)))
    (cache/'README.txt').write_text('Imported BIN files are stored here. Capacity: 16.\n',encoding='ascii')
    report={p.relative_to(out).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted(out.rglob('*')) if p.is_file()}
    return report
if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('--out',type=Path,required=True);p.add_argument('--preload',action='store_true')
    a=p.parse_args();print(json.dumps(build(a.out,a.preload),indent=2))
