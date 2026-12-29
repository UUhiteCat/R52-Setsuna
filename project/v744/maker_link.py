"""Compile only the new-CRM byte-count consumer into verified S1 tail space."""
from pathlib import Path
import subprocess
from elftools.elf.elffile import ELFFile
from . import s1_install as s1
HERE=Path(__file__).resolve().parent

def make(out,llvm,peer,s1_checks,rows):
    rates={k:v for k,*v in rows}
    rateset=[]
    for k in [2600,1670,1400,1340,840,700,420,350,330]:
        more={2600:1670,1670:1050,1400:875,1340:840}.get(k)
        rec=[k,*rates[k]] + ([more,*rates[more]] if more else [])
        assert len(set(rec))==len(rec)
        seq=sorted(rec)
        assert all(x*101<y*99 for x,y in zip(seq,seq[1:]))
        rateset.append(rec+[0])
    (out/'families.inc').write_bytes((''.join('.short '+','.join(map(str,x))+'\n' for x in rateset)+'.short 0\n').encode())
    obj,elf=out/'maker.o',out/'maker.elf'
    subprocess.run([llvm/'clang','--target=thumbv7a-none-eabi','-mcpu=cortex-a9','-mthumb','-I',out,'-c',HERE/'maker.S','-o',obj],check=True)
    subprocess.run([llvm/'ld.lld','--no-undefined','--build-id=none','-T',HERE/'maker.ld',obj,'-o',elf],check=True)
    with elf.open('rb') as f:
        image=ELFFile(f)
        entry=image.header.e_entry
        assert entry==0x2121fb1
        segments={sec['sh_addr']:(sec.name,sec.data()) for sec in image.iter_sections() if sec['sh_flags']&2 and sec['sh_size']}
    assert set(segments)=={a for _,a,_ in s1.WINDOWS}
    blob=bytearray(s1.install(peer,s1.SITE,entry))
    layout=[]
    for off,start,end in s1.WINDOWS:
        section,b=segments[start]
        assert len(b)<=end-start and not any(blob[off:off+end-start]),(section,hex(start))
        blob[off:off+len(b)]=b
        layout.append(dict(name=section,start=hex(start),offset=hex(off),length=len(b),limit=hex(end),sha256=s1.sha(b)))
    for name,off,b in s1_checks.bindings(blob):
        if name=='repair':blob[off:off+len(b)]=b
    s1_checks.verify(blob)
    return bytes(blob),dict(entry=hex(entry),site=hex(s1.SITE),shadow=hex(s1.PA),page=hex(s1.VA),
        slot=hex(s1.SLOT),before_user_end='0x2120000',after_user_end=hex(s1.PA),segments=layout,
        input=s1.sha(peer),linked=s1.sha(blob),file_field='CMT3.0034+0x98',rows=rateset)
