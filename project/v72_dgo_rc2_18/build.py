"""Build the RC2.18 overlay on the immutable RC2.17 Main CPU module."""
from pathlib import Path
import argparse,hashlib,json,struct,subprocess
from elftools.elf.elffile import ELFFile
import sys
HERE=Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent/'v70_source'))
from fw132 import verified
VERSION='V7.2-DGO-RC2.18'
PARENT='V7.2-DGO-RC2.17'
PIN='2eb0d4dfbb17597021ab028be795299f5ad9fd454132018226bb4228c61c339e'
PEER='b30884921cf538874ff7a2ba2d3308d4f43f1547ad56537c7fcc0af04540ecae'
SITE=0xe0e579f0
SHADOW=0x3cf000
CODE=0x3ff000
TRACE=0x3ff740
STAMP=0x3df7c0
DESC=0x3cc840
def off(a):return a-0x3af790+0x148000
def sha(data):return hashlib.sha256(data).hexdigest()
def load(p):return json.loads(p.read_bytes())
def save(p,doc):p.write_text(json.dumps(doc,ensure_ascii=False,indent=2)+'\n',encoding='utf8',newline='\n')
def main():
    p=argparse.ArgumentParser(description=__doc__)
    for name in ('out','llvm','main-image'):p.add_argument('--'+name,type=Path,required=True)
    p.add_argument('--base',type=Path,required=True)
    a=p.parse_args();base=a.base.resolve();out=a.out.resolve();llvm=a.llvm.resolve()
    assert __debug__ and not out.exists(), 'Use a fresh output directory'
    meta=load(base/'build.json')
    main=bytearray((base/'AUTOEXEC.BIN').read_bytes());s1=(base/'S1_AUTOEXEC.BIN').read_bytes()
    assert sha(main)==meta['files']['AUTOEXEC.BIN']==PIN and sha(s1)==PEER and meta['version']==PARENT
    rom=verified(a.main_image.read_bytes())
    src=rom[SITE-0xe0500000:SITE-0xe0500000+16]
    assert src.hex()=='201440b9600000352000805280ea00b9'
    assert not any(main[off(CODE):off(TRACE)+48]) and not any(main[off(SHADOW):off(SHADOW)+4096])
    sy=meta['symbols']
    assert sy['dgo_pages']==hex(DESC) and sy['dgo_patches']=='0x3cc990'
    out.mkdir(parents=True)
    def run(*cmd):subprocess.run([llvm/(cmd[0]+'.exe'),*cmd[1:]],cwd=out,check=True)
    run('clang','--target=aarch64-none-elf','-Oz','-ffixed-x18','-mgeneral-regs-only','-mno-outline-atomics',
        '-ffreestanding','-fno-builtin','-fno-stack-protector','-fno-unwind-tables','-fno-pie','-Wall','-Wextra','-Werror',
        '-c',HERE/'handoff.c','-o','handoff.o')
    run('clang','--target=aarch64-none-elf','-c',HERE/'entry.S','-o','entry.o')
    links={k:int(sy[k],16) for k in ('room_again','dgo','saved_ae','saved_po','ap_owner','dcs_owner','drain_files')}
    links.update(incident=TRACE,first_continue=0x3ba0e4,first_register=0x3b9504,first_pressure=0x3b9500,
                 retry_continue=0x3bbe78,retry_timeout=0x3bbe3c)
    (out/'handoff.ld').write_text('\n'.join(f'{n} = {v:#x};' for n,v in links.items())+
        f"""\nSECTIONS {{
        . = {CODE:#x};
        .capture : {{ *(.handoff) *(.text*) *(.rodata*) }}
        ASSERT(. <= {TRACE:#x}, "capture code overflow")
        /DISCARD/ : {{ *(.comment*) *(.note*) *(.eh_frame*) }}
        }}\n""",encoding='utf8')
    run('ld.lld','--no-undefined','--entry=evf_repeat','-T','handoff.ld','entry.o','handoff.o','-o','handoff.elf')
    with (out/'handoff.elf').open('rb') as f:
        elf=ELFFile(f);s=elf.get_section_by_name('.capture');code=s.data()
        assert s['sh_addr']==CODE and len(code)<=TRACE-CODE
        assert [s.name for s in elf.iter_sections() if s['sh_flags']&2 and s['sh_size']]==['.capture']
        labels={i.name:hex(i['st_value']) for i in elf.get_section_by_name('.symtab').iter_symbols()
                if i.name and not i.name.startswith('$') and CODE<=i['st_value']<=TRACE}
    assert labels['evf_repeat']==hex(CODE) and labels['incident']==hex(TRACE)
    assert not set(labels)&set(sy)
    sy.update(labels)
    edits={}
    def patch(addr,expected,new):
        assert struct.unpack_from('<I',main,off(addr))[0]==expected,hex(addr)
        struct.pack_into('<I',main,off(addr),new);edits[hex(addr)]=[hex(expected),hex(new)]
    def branch(addr,expected,target):
        delta=int(sy[target],16)-addr
        assert delta%4==0 and abs(delta)<0x8000000
        patch(addr,expected,0x14000000|((delta//4)&0x3ffffff))
    branch(0x3b94fc,0x34005f48,'first_ready')
    branch(0x3bbe74,0x94000025,'retry_ready')
    main[off(CODE):off(CODE)+len(code)]=code
    # Existing DGO publisher, same root 4. Append one non-E04 RAM shadow,
    # keep the original first-instruction comparison and table validation.
    addr=off(DESC);table=bytes(main[addr:addr+744])
    assert len(meta['dgo']['pages'])==14 and len(meta['dgo']['gateways'])==17
    assert not any(main[addr+744:addr+792])
    page=struct.pack('<QQII',SITE&~4095,SHADOW,4,0)
    gateway=struct.pack('<QQII',SITE,CODE,int.from_bytes(src[:4],'little'),0)
    main[addr:addr+792]=table[:336]+page+table[336:]+gateway
    sy['dgo_patches']=hex(DESC+360)
    patch(0x3bab78,0x91264021,0x91264021+(24<<10))
    patch(0x3bac54,0xf10662bf,0xf10662bf+(24<<10))
    patch(0x3baca4,0xf10030bf,0xf10034bf)
    patch(0x3bacb0,0xf10038ff,0xf1003cff)
    patch(0x3bacb8,0xf10034bf,0xf10038bf)
    patch(0x3bacc0,0x528001ca,0x528001ea)
    desc=next(s for s in meta['sections'] if s['name']=='.dgo_desc');assert desc['bytes']==744
    desc['bytes']=792
    # Expose the new publication separately from the frozen legacy gateway
    # list used by the earlier per-feature differential test harnesses.
    meta['capture_extension']=dict(page=dict(va=hex(SITE&~4095),pa=hex(SHADOW),root=4),
        gateway=dict(site=hex(SITE),address=hex(CODE),bytes=int(sy['first_ready'],16)-CODE,
                     original16=src.hex(),mode='pending_evf_repeat'),edits=edits,total_pages=15,total_sites=18)
    meta['sections']+=[dict(name='.capture',address=hex(CODE),bytes=len(code)),dict(name='.incident',address=hex(TRACE),bytes=48)]
    main[off(STAMP):off(STAMP)+16]=bytes(16)
    stamp=hashlib.sha256(VERSION.encode()+main+s1).digest()[:16]
    main[off(STAMP):off(STAMP)+16]=stamp;meta['volume']['stamp']=stamp.hex()
    meta.update(version=VERSION,base_version=PARENT,parent_main_sha256=PIN)
    meta['files']['AUTOEXEC.BIN']=sha(main)
    for name,data in [('AUTOEXEC.BIN',main),('S1_AUTOEXEC.BIN',s1)]: (out/name).write_bytes(data)
    for name in ('R52SW0.CFG','R52SW1.CFG'):
        data=(base/name).read_bytes()
        assert sha(data)==meta['files'][name];(out/name).write_bytes(data)
    meter=main[0x140000:0x148000];assert sha(meter)==meta['meter']['payload_sha256']
    (out/'meter').mkdir();(out/'meter/payload.bin').write_bytes(meter)
    save(out/'build.json',meta);print(VERSION,sha(main),len(code),labels)
if __name__=='__main__':main()
