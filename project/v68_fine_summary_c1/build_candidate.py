"""Build the native Fine summary row."""
import hashlib
from pathlib import Path
import struct
import subprocess
import sys

HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE.parent/'v67_release'))
import build as core
ROM_SHA='0502431b2839edf98daf5094bc7c484c53beb7178c85fc7bf2d38702194f0019'
ROW_SHA='7c0145f66f718a3b4eb96d0d3c640f39c727567c00d99a8208844c5f77f6ed57'
ROW_START,ROW_LIMIT,ROW_FILE=0x7a4800,0x7a4a00,0xb8800
sha=lambda b:hashlib.sha256(b).hexdigest()


def native_row(work,tc,rom,items):
    raw=rom[0xe083cb00-0xe0500000:0xe083ccbc-0xe0500000]
    assert len(raw)==444 and sha(raw)==ROW_SHA
    calls={0xe0b85a80:'native_property',0xe085b160:'movie_fine_summary_items',
           0xe0b8b330:'native_rtl',0xe085af50:'native_icon_metrics'}
    lines=['.text','.global movie_fine_native_row','movie_fine_native_row:']
    relocated=[]
    for offset in range(0,len(raw),4):
        word=struct.unpack_from('<I',raw,offset)[0]
        if word&0xfc000000==0x94000000:
            displacement=word&0x3ffffff
            if displacement&0x2000000:displacement-=0x4000000
            target=0xe083cb00+offset+4*displacement
            assert target in calls,hex(target)
            lines.append('bl '+calls[target]);relocated.append({'offset':hex(offset),'native_target':hex(target),'target_symbol':calls[target]})
        else:
            # No ADR/ADRP/literal loads: internal branch displacements can
            # stay identical. The unmodified native loops and RTL path remain.
            assert word&0x1f000000!=0x10000000
            assert word&0x3b000000!=0x18000000
            lines.append(f'.inst 0x{word:08x}')
    assembly=work/'native_row.S';assembly.write_text('\n'.join(lines)+'\n')
    obj=work/'native_row.o';elf=work/'native_row.elf';binary=work/'native_row.bin';ld=work/'native_row.ld'
    subprocess.run([tc/'clang','--target=aarch64-none-elf','-c',assembly,'-o',obj],check=True)
    core.check_target_object(obj,expected_imports=calls.values())
    ld.write_text(f'''native_property = 0xe0b85a80;
native_rtl = 0xe0b8b330;
native_icon_metrics = 0xe085af50;
movie_fine_summary_items = {items:#x};
SECTIONS {{ . = {ROW_START:#x}; .text : {{ *(.text*) }}
ASSERT(. <= {ROW_LIMIT:#x}, "native summary row exceeds registered reserve")
/DISCARD/ : {{ *(.comment) *(.note*) *(.eh_frame*) }} }}
''')
    subprocess.run([tc/'ld.lld','-T',ld,'-e','movie_fine_native_row',obj,'-o',elf],check=True)
    subprocess.run([tc/'ld.lld','-T',ld,'-e','movie_fine_native_row','--oformat=binary',obj,'-o',binary],check=True)
    data=binary.read_bytes()
    assert len(data)<=ROW_LIMIT-ROW_START
    # The final ELF contains three literal address pools. Check those veneers
    # as code+data instead of mistaking their .word bytes for instructions.
    thunks=core.symbols(elf)
    expected_thunks={'native_property':0xe0b85a80,'native_rtl':0xe0b8b330,'native_icon_metrics':0xe085af50}
    for name,target in expected_thunks.items():
        _,address,length=thunks['__AArch64AbsLongThunk_'+name]
        assert length==16
        assert data[address-ROW_START:address-ROW_START+16]==struct.pack('<IIQ',0x58000050,0xd61f0200,target)
    return data,{'original_function':'0xE083CB00..0xE083CCBC','original_sha256':ROW_SHA,
                 'ram':hex(ROW_START),'file':hex(ROW_FILE),'bytes':len(data),'limit':hex(ROW_LIMIT),'calls':relocated,
                 'validated_absolute_veneers':3,'native_instruction_count':111}
