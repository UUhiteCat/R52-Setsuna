"""Build final V7.0 HQ support from C/assembly, with no application BIN input.

Native shadows, page tables, menu runtime and four small ABI wrappers are
built by the enclosing V7.0 project. This module supplies their complement.
"""
from pathlib import Path
import argparse,hashlib,json,subprocess,tempfile
from elftools.elf.elffile import ELFFile

SOURCE=Path(__file__).resolve().parent
FLAGS=['cc','-target','aarch64-freestanding-none','-Oz','-g',
 '-Xclang','-target-feature','-Xclang','+reserve-x18',
 '-ffreestanding','-fno-builtin','-fno-pie','-fno-stack-protector',
 '-mgeneral-regs-only','-mstrict-align','-mno-outline-atomics','-fomit-frame-pointer']

def build(zig: Path,llvm: Path,work: Path):
    zig=Path(zig).resolve();llvm=Path(llvm).resolve();work=Path(work).resolve()
    work.mkdir(parents=True,exist_ok=True)
    def run(args):subprocess.run(list(map(str,args)),check=True,cwd=work)
    def group(name,source,names,base,size,entry):
        scratch=work/name;scratch.mkdir(exist_ok=True);objects=[]
        for n in names:
            obj=scratch/(n+'.o')
            run([zig,*FLAGS,'-include',source/'rate_contract.h','-c',source/n,'-o',obj]);objects.append(obj)
        script=scratch/'module.ld'
        script.write_text(f'''ENTRY({entry})
SECTIONS {{ . = {hex(base)};
 .text : {{ KEEP(*(.text*)) KEEP(*(.extra*)) }}
 .rodata : {{ KEEP(*(.rodata*)) }}
 .data : {{ *(.data*) *(.got*) }} .bss : {{ *(.bss*) *(COMMON) }}
 /DISCARD/ : {{ *(.comment*) *(.eh_frame*) *(.note*) }} }}
''',encoding='ascii')
        elf=scratch/'component.elf'
        run([zig,'build-exe','-target','aarch64-freestanding-none','-O','ReleaseSmall',
             '-fno-strip','-fno-entry','-T',script,'-femit-bin='+str(elf),*objects])
        result=bytearray(size)
        with elf.open('rb') as stream:
            for section in ELFFile(stream).iter_sections():
                if section['sh_flags']&2 and section['sh_type']!='SHT_NOBITS':
                    at=section['sh_addr']-base;data=section.data()
                    assert 0<=at and at+len(data)<=size
                    result[at:at+len(data)]=data
        return bytes(result)
    cp=bytearray(group('cp',SOURCE/'cp_sources',[
        'event.c','book.c','stage.c','fq.c','dci_key.c','dci_cp_key.c',
        'dci_bridge.c','record_trace.c'],0x404000,0x3000,'prequalify_event'))
    ring=group('ring',SOURCE/'ring_sources',['ring.c'],0x402000,0x2000,'dci_ring_origin_mint')
    initial=group('initial',SOURCE/'ring_sources',['initial_wrapper.c'],
                  0x4063e0,0x520,'initial_record_wrapper')
    cp[0x23e0:0x2900]=initial
    files={'hq-source-cp.bin':bytes(cp),'hq-source-ring.bin':ring}
    layout={
        'hq-source-cp.bin':(0x44000,0x3000,'aed140fd24bcc79b1c7390dd0a9e0343f32ca6ffc6b323d74e68301cfc708858'),
        'hq-source-ring.bin':(0x42000,0x2000,'c7e5f30d0421026bb062b4b5c39f6248089a210572ec525964c67fc096ad332f'),
    }
    source=SOURCE/'support';obj=work/'hq_support.o';elf=work/'hq_support.elf'
    run([llvm/'clang','--target=aarch64-none-elf','-c',source/'hq_support.S','-o',obj])
    run([llvm/'ld.lld','-e','0','-T',source/'hq_support.ld',obj,'-o',elf])
    with elf.open('rb') as stream:
        linked=ELFFile(stream)
        for rec in json.loads((source/'layout.json').read_text()):
            section=linked.get_section_by_name(rec['section'])
            assert section['sh_addr']==int(rec['address'],16)
            files[rec['name']]=section.data()
            layout[rec['name']]=(int(rec['offset'],16),rec['bytes'],rec['sha256'])
    for name,data in files.items():
        _,size,digest=layout[name]
        assert len(data)==size and hashlib.sha256(data).hexdigest()==digest,name
    return files,layout

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--zig',type=Path,required=True)
    parser.add_argument('--llvm',type=Path,required=True)
    parser.add_argument('--out',type=Path,required=True)
    args=parser.parse_args()
    with tempfile.TemporaryDirectory(prefix='v70-hq-') as temp:
        files,layout=build(args.zig,args.llvm,Path(temp))
    args.out.mkdir(parents=True,exist_ok=True)
    for name,data in files.items():(args.out/name).write_bytes(data)
    (args.out/'manifest.json').write_text(json.dumps(layout,indent=2)+'\n')
    print(f'{len(files)} V7.0 HQ regions verified, {sum(map(len,files.values()))} bytes')

if __name__=='__main__':main()
