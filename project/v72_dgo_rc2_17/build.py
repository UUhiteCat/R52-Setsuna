"""RC2.17 Main private drive decision. Input is the immutable RC2.16 package."""
from pathlib import Path
import argparse,hashlib,struct,json,subprocess
from elftools.elf.elffile import ELFFile
HERE=Path(__file__).resolve().parent
VERSION='V7.2-DGO-RC2.17'
PARENT='V7.2-DGO-RC2.16'
PIN='342899ccb881ec21dd7a153cd4c7295635701a7ffa0b7a459ac7871ba77a0cfb'
PEER='b30884921cf538874ff7a2ba2d3308d4f43f1547ad56537c7fcc0af04540ecae'
SITE=0x3bba80
NEXT=0x3bbac8
AUX=0x3df300
STATE=0x3df7a0
STAMP=0x3df7c0
def off(a):return a-0x3af790+0x148000
def sha(data):return hashlib.sha256(data).hexdigest()
def load(p):return json.loads(p.read_bytes())
def save(p,doc):p.write_text(json.dumps(doc,indent=2,ensure_ascii=False)+'\n',encoding='utf8',newline='\n')
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--llvm',type=Path,required=True)
    p.add_argument('--out',type=Path,required=True)
    p.add_argument('--base',type=Path,required=True)
    a=p.parse_args();base=a.base.resolve();out=a.out.resolve();llvm=a.llvm.resolve()
    assert __debug__ and not out.exists(), 'Use a fresh output directory'
    meta=load(base/'build.json')
    main=bytearray((base/'AUTOEXEC.BIN').read_bytes())
    s1=(base/'S1_AUTOEXEC.BIN').read_bytes()
    assert sha(main)==meta['files']['AUTOEXEC.BIN']==PIN and sha(s1)==PEER
    assert meta['version']==PARENT and meta['symbols']['shooting_guard']=='0x3bb9a4'
    assert struct.unpack_from('<II',main,off(SITE))==(0xb9400d2c,0xb940190b)
    assert struct.unpack_from('<I',main,off(NEXT))[0]==0xb4000041
    assert not any(main[off(AUX):off(STAMP)])
    assert main[off(STAMP):off(STAMP)+16].hex()==meta['volume']['stamp']
    out.mkdir(parents=True)
    def run(*cmd):subprocess.run([llvm/(cmd[0]+'.exe'),*cmd[1:]],cwd=out,check=True)
    run('clang','--target=aarch64-none-elf','-Oz','-ffixed-x18','-mgeneral-regs-only','-mno-outline-atomics','-ffreestanding',
        '-fno-builtin','-fno-stack-protector','-fno-unwind-tables','-fno-pie','-Wall','-Wextra','-Werror',
        '-c',HERE/'drive.c','-o','drive.o')
    run('clang','--target=aarch64-none-elf','-c',HERE/'entry.S','-o','entry.o')
    (out/'drive.ld').write_text(f"""drive_resume = {NEXT:#x};
drive_trace = {STATE:#x};
SECTIONS {{
 . = {AUX:#x};
 .gate : {{ *(.drive_entry) *(.text*) *(.rodata*) }}
 ASSERT(. <= {STATE:#x}, "drive code exceeds RC2.16 auxiliary gap")
 /DISCARD/ : {{ *(.comment*) *(.note*) *(.eh_frame*) }}
}}
""",encoding='utf8')
    run('ld.lld','--no-undefined','--entry=drive_entry','-T','drive.ld','entry.o','drive.o','-o','drive.elf')
    with (out/'drive.elf').open('rb') as f:
        elf=ELFFile(f);s=elf.get_section_by_name('.gate');code=s.data()
        assert s['sh_addr']==AUX and len(code)<=STATE-AUX
        assert [s.name for s in elf.iter_sections() if s['sh_flags']&2 and s['sh_size']]==['.gate']
        syms={i.name:hex(i['st_value']) for i in elf.get_section_by_name('.symtab').iter_symbols()
              if i.name in ('drive_entry','resolve_drive','drive_trace','drive_resume')}
    assert len(syms)==4 and syms['drive_entry']==hex(AUX)
    # Branch over only the drive predicate. The other 17 instructions and
    # the complete original tail, including its DCS check, stay byte-identical.
    struct.pack_into('<I',main,off(SITE),0x14000000|((AUX-SITE)//4))
    main[off(AUX):off(AUX)+len(code)]=code
    main[off(STAMP):off(STAMP)+16]=bytes(16)
    stamp=hashlib.sha256(VERSION.encode()+main+s1).digest()[:16]
    main[off(STAMP):off(STAMP)+16]=stamp
    meta['volume']['stamp']=stamp.hex()
    meta['symbols'].update(syms)
    meta['sections']+=[dict(name='.drive_gate',address=hex(AUX),bytes=len(code)),dict(name='.drive_trace',address=hex(STATE),bytes=16)]
    meta.update(version=VERSION,base_version=PARENT,parent_main_sha256=PIN,
        drive_gate=dict(site=hex(SITE),resume=hex(NEXT),icon='0x25fe10',source_slot='0x183',owner='DGO Main drive eligibility',
        extra_locks=0,extra_tasks=0,extra_barriers=0,extra_heap=0,extra_waits=0))
    meta['files']['AUTOEXEC.BIN']=sha(main)
    (out/'AUTOEXEC.BIN').write_bytes(main);(out/'S1_AUTOEXEC.BIN').write_bytes(s1)
    for name in ('R52SW0.CFG','R52SW1.CFG'):
        data=(base/name).read_bytes()
        assert sha(data)==meta['files'][name]
        (out/name).write_bytes(data)
    meter=main[0x140000:0x148000]
    assert sha(meter)==meta['meter']['payload_sha256']
    (out/'meter').mkdir();(out/'meter/payload.bin').write_bytes(meter)
    save(out/'build.json',meta)
    print(VERSION,sha(main),len(code),syms)
if __name__=='__main__':main()
