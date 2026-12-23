"""Build the final V7.0 Main Full OG bank from C, A64 assembly and constants.

No existing application BIN or Canon firmware is read by this component.
The enclosing V7.0 build supplies other banks and native ROM-derived clones.
Requires Zig 0.13.0 and pyelftools. build() returns the 256 KiB RAM image.
"""
from pathlib import Path
import argparse, hashlib, subprocess, tempfile
from elftools.elf.elffile import ELFFile

BASE=0x7c0000
SIZE=0x40000
SOURCE=Path(__file__).resolve().parent
FLAGS=['cc','-target','aarch64-freestanding-none','-Oz','-ffreestanding',
 '-fno-builtin','-fno-pie','-fno-stack-protector','-ffunction-sections',
 '-mgeneral-regs-only','-mstrict-align','-mno-outline-atomics',
 '-fno-omit-frame-pointer','-Wall','-Wextra','-Werror']

def build(zig: Path, work: Path) -> bytes:
    zig=Path(zig).resolve();work=Path(work).resolve();work.mkdir(parents=True,exist_ok=True)
    def run(args):
        subprocess.run([str(zig),*map(str,args)],cwd=work,check=True)
    def compile(source):
        obj=work/(source.name+'.full.o')
        run([*FLAGS,'-I'+str(SOURCE/'core'),'-c',source,'-o',obj])
        return obj
    def link(name,ld,objects):
        output=work/(name+'.elf')
        run(['build-exe','-target','aarch64-freestanding-none','-O','ReleaseSmall',
             '-fno-strip','-fno-entry','-T',ld,'-femit-bin='+str(output),*objects])
        return output
    core=SOURCE/'core';support=SOURCE/'support'
    core_elf=link('full_core',core/'full_core.ld',[
        compile(core/name) for name in ('rawog_boot.S','rawog_b5464_main.c','rawog_k1b_hook.S')])
    support_elf=link('full_support',support/'full_support.ld',[compile(support/'full_support.S')])
    result=bytearray(SIZE)
    with support_elf.open('rb') as stream:
        text=ELFFile(stream).get_section_by_name('.text')
        assert text['sh_addr']==BASE and text['sh_size']<=SIZE
        result[:text['sh_size']]=text.data()
    with core_elf.open('rb') as stream:
        elf=ELFFile(stream)
        for section in elf.iter_sections():
            if section['sh_flags']&2 and section['sh_type']!='SHT_NOBITS':
                offset=section['sh_addr']-BASE;data=section.data()
                assert 0<=offset and offset+len(data)<=0x10000
                result[offset:offset+len(data)]=data
    return bytes(result)

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--zig',type=Path,required=True)
    parser.add_argument('--out',type=Path,required=True)
    args=parser.parse_args()
    with tempfile.TemporaryDirectory(prefix='v70-full-') as work:
        result=build(args.zig,Path(work))
    args.out.parent.mkdir(parents=True,exist_ok=True)
    args.out.write_bytes(result)
    print(f'{len(result)} bytes; sha256 {hashlib.sha256(result).hexdigest()}')

if __name__=='__main__':main()
