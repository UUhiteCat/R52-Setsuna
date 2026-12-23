"""Build the FW132 RC2.19 Main-only private overlay on RC2.18. Computer only."""
from pathlib import Path
import argparse,hashlib,json,struct,subprocess
from elftools.elf.elffile import ELFFile
import sys
HERE=Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent/'v70_source'))
from fw132 import verified
VERSION='V7.2-DGO-RC2.19'
PARENT='V7.2-DGO-RC2.18'
PIN='306af0ae8fdd4c45c6c8699474641eb810923e4cdd9ecc8449a7b8a0bc940995'
PEER='b30884921cf538874ff7a2ba2d3308d4f43f1547ad56537c7fcc0af04540ecae'
SITE=0xe0e579f0
SHADOW=0x3cf000
CODE=0x3ff000
TRACE=0x3ff740
STAMP=0x3df7c0
OBS=0x3df540
STATE=0x3df760
ENTRY=0x3ff340
def off(a):return a-0x3af790+0x148000
def sha(data):return hashlib.sha256(data).hexdigest()
def load(p):return json.loads(p.read_bytes())
def save(p,doc):p.write_text(json.dumps(doc,ensure_ascii=False,indent=2)+'\n',encoding='utf8',newline='\n')
def main():
    p=argparse.ArgumentParser()
    for n in ('llvm','out','main-image'):p.add_argument('--'+n,required=True,type=Path)
    p.add_argument('--base',type=Path,required=True)
    args=p.parse_args();base=args.base.resolve();out=args.out.resolve();llvm=args.llvm.resolve()
    assert __debug__ and not out.exists(), 'Use a fresh output directory'
    b=bytearray((base/'AUTOEXEC.BIN').read_bytes());s1=(base/'S1_AUTOEXEC.BIN').read_bytes()
    meta=load(base/'build.json')
    assert sha(b)==meta['files']['AUTOEXEC.BIN']==PIN and sha(s1)==PEER
    rom=verified(args.main_image.read_bytes())
    # Native +20 publication, H mapping, nested selection hook and disabled
    # secondary dispatch. Pin these dependencies to the FW132 release.
    word=lambda a:rom.unpack_from('<I',a-0xe0500000)[0]
    assert word(0xe0e7a5fc)==word(0xe0e7a6cc)==0xb9001401 and word(0xe1a8d624)==0
    assert not any(b[off(OBS):off(STATE)+48]) and not any(b[off(ENTRY):off(TRACE)])
    assert b[off(STAMP):off(STAMP)+16].hex()==meta['volume']['stamp']
    out.mkdir(parents=True)
    def run(*cmd):subprocess.run([llvm/(cmd[0]+'.exe'),*cmd[1:]],cwd=out,check=True)
    links={n:int(meta['symbols'][n],16) for n in ('dgo','drive_trace','shooting_guard','resolve_drive','drain_files')}
    links.update(return_state=STATE,first_resume=0x3b9488,first_pressure=0x3b9500,first_register=0x3b9504)
    (out/'return.ld').write_text('\n'.join(f'{n} = {x:#x};' for n,x in links.items())+
        f"""\nSECTIONS {{
        . = {OBS:#x};
        .observe : {{ *(.observe) }}
        ASSERT(. <= {STATE:#x}, "observer overflow")
        . = {ENTRY:#x};
        .preflight : {{ *(.first) *(.text*) *(.rodata*) }}
        ASSERT(. <= {TRACE:#x}, "first gate overflow")
        /DISCARD/ : {{ *(.comment*) *(.note*) *(.eh_frame*) }}
        }}\n""",encoding='utf8')
    run('clang','--target=aarch64-none-elf','-Oz','-ffixed-x18','-mgeneral-regs-only','-mno-outline-atomics',
        '-ffreestanding','-fno-builtin','-fno-stack-protector','-fno-unwind-tables','-fno-pie','-Wall','-Wextra','-Werror',
        '-c',HERE/'drive_return.c','-o','return.o')
    run('clang','--target=aarch64-none-elf','-c',HERE/'entry.S','-o','entry.o')
    run('ld.lld','--no-undefined','--entry=first_drive','-T','return.ld','entry.o','return.o','-o','return.elf')
    with (out/'return.elf').open('rb') as f:
        elf=ELFFile(f)
        assert [s.name for s in elf.iter_sections() if s['sh_flags']&2 and s['sh_size']]==['.observe','.preflight']
        for name,addr,end in [('.observe',OBS,STATE),('.preflight',ENTRY,TRACE)]:
            s=elf.get_section_by_name(name);data=s.data()
            assert s['sh_addr']==addr and 0<len(data)<=end-addr
            b[off(addr):off(addr)+len(data)]=data
            meta['sections'].append(dict(name=name,address=hex(addr),bytes=len(data)))
        names={i.name:hex(i['st_value']) for i in elf.get_section_by_name('.symtab').iter_symbols()
               if i.name in ('observe_drive','return_guard','first_drive','return_state')}
    assert len(names)==4 and not set(names)&set(meta['symbols'])
    meta['symbols'].update(names)
    meta['sections'].append(dict(name='.return_state',address=hex(STATE),bytes=48))
    edits={}
    for site,old,target,call in [(0x3df310,0x94000007,'observe_drive',True),
                (0x3b9484,0x94000948,'first_drive',False),(0x3bbd9c,0x97ffff02,'return_guard',True)]:
        assert struct.unpack_from('<I',b,off(site))[0]==old
        delta=int(names[target],16)-site
        assert not delta%4 and abs(delta)<0x8000000
        ins=(0x94000000 if call else 0x14000000)|((delta>>2)&0x3ffffff)
        struct.pack_into('<I',b,off(site),ins)
        edits[hex(site)]=[hex(old),hex(ins),target]
    meta['drive_return']=dict(observer=hex(OBS),state=hex(STATE),entry=hex(ENTRY),native='0xe0e7a3d0',edits=edits)
    b[off(STAMP):off(STAMP)+16]=bytes(16)
    stamp=hashlib.sha256(VERSION.encode()+b+s1).digest()[:16]
    b[off(STAMP):off(STAMP)+16]=stamp;meta['volume']['stamp']=stamp.hex()
    meta.update(version=VERSION,base_version=PARENT,parent_main_sha256=PIN)
    meta['files']['AUTOEXEC.BIN']=sha(b)
    (out/'AUTOEXEC.BIN').write_bytes(b);(out/'S1_AUTOEXEC.BIN').write_bytes(s1)
    for name in ('R52SW0.CFG','R52SW1.CFG'):
        data=(base/name).read_bytes()
        assert sha(data)==meta['files'][name];(out/name).write_bytes(data)
    meter=b[0x140000:0x148000];assert sha(meter)==meta['meter']['payload_sha256']
    (out/'meter').mkdir();(out/'meter/payload.bin').write_bytes(meter)
    save(out/'build.json',meta);print(VERSION,sha(b),meta['sections'][-3:],names)
if __name__=='__main__':main()
