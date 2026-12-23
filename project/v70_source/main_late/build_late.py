"""Build the final V7.0 Main late region without any application BIN input.

The three C/assembly subcomponents retain their accepted LTO call context.
Only their named output sections are selected. The current late publisher,
gateway code and metadata come from the final editable assembly source.
"""
from pathlib import Path
import argparse,hashlib,shutil,struct,subprocess,tempfile
from elftools.elf.elffile import ELFFile

HERE=Path(__file__).resolve().parent
EXPECTED='e8bc1e92d95931d9c65330cb1ee29810cba365164ab5dd9fefb7f8dee094005c'
NAMES=['entry.S','publisher.c','sampler_dispatch.S','lowres.c','lowres_entries.S',
 'length_dispatch.S','frame_display.c','frame_display_entry.S','standby.c',
 'standby_entries.S','postdev.c','postdev_entry.S','frame_crop.c','frame_crop_entry.S']

def build(zig: Path,llvm: Path,main_rom: bytes,work: Path)->bytes:
    zig=Path(zig).resolve();llvm=Path(llvm).resolve();work=Path(work).resolve()
    work.mkdir(parents=True,exist_ok=True)
    source=work/'source';source.mkdir(exist_ok=True)
    # Source includes the compiler's call context, not an older release image.
    for path in (HERE/'source').iterdir():
        if path.is_file() and path.suffix in ('.c','.h','.S','.ld'):
            shutil.copyfile(path,source/path.name)
    # Preserve the three original processed H-layer contracts from the
    # local FW132 image. No Canon ROM segment is shipped in this component.
    rows=b''.join(main_rom[a-0xe0500000:a-0xe0500000+96]
                  for a in (0xe2a903e8,0xe2a902c8,0xe2a90268))
    assert len(rows)==288
    (source/'processed_hlayer_profiles.h').write_text(
        'static const uint32_t processed_hlayer_records[72] '
        '__attribute__((used,aligned(16),section(".lowres.rodata"))) = {'+
        ','.join(hex(x)+'u' for x in struct.unpack('<72I',rows))+'};\n',encoding='ascii')
    context=work/'lowres_context.elf'
    subprocess.run([str(zig),'cc','-target','aarch64-freestanding-none','-Oz','-g',
        '-ffreestanding','-fno-builtin','-fno-stack-protector','-mgeneral-regs-only',
        '-mno-outline-atomics','-fno-pie','-nostdlib','-Wl,--entry=combined_main_entry',
        '-Wl,--no-gc-sections','-Wl,--script='+str(source/'module.ld'),
        *[str(source/n) for n in NAMES],'-o',str(context)],check=True,cwd=work)
    support=HERE/'support';obj=work/'late_support.o';elf=work/'late_support.elf'
    subprocess.run([str(llvm/'clang'),'--target=aarch64-none-elf','-c',
        str(support/'late_support.S'),'-o',str(obj)],check=True,cwd=work)
    subprocess.run([str(llvm/'ld.lld'),'-T',str(support/'late_support.ld'),
        str(obj),'-o',str(elf)],check=True,cwd=work)
    with elf.open('rb') as stream:
        section=ELFFile(stream).get_section_by_name('.text')
        assert section['sh_addr']==0x770000
        output=bytearray(section.data())
    assert len(output)==0x7800
    with context.open('rb') as stream:
        linked=ELFFile(stream)
        for name,address,size in (('.lowres',0x775800,6000),
                                  ('.sampler_dispatch',0x777000,96),
                                  ('.length_dispatch',0x777400,464)):
            section=linked.get_section_by_name(name)
            assert section['sh_addr']==address and section['sh_size']==size,name
            at=address-0x770000
            assert not any(output[at:at+size]),name
            output[at:at+size]=section.data()
    assert hashlib.sha256(output).hexdigest()==EXPECTED
    return bytes(output)

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--zig',type=Path,required=True)
    parser.add_argument('--llvm',type=Path,required=True)
    parser.add_argument('--main-image',type=Path,required=True)
    parser.add_argument('--out',type=Path,required=True)
    args=parser.parse_args()
    with tempfile.TemporaryDirectory(prefix='v70-late-') as work:
        data=build(args.zig,args.llvm,args.main_image.read_bytes(),Path(work))
    args.out.parent.mkdir(parents=True,exist_ok=True);args.out.write_bytes(data)
    print(f'{len(data)} bytes; sha256 {hashlib.sha256(data).hexdigest()}')

if __name__=='__main__':main()
