"""FW132 RAW Light drafts: wrap existing main-size, readback and card calls."""
import struct

SITES = (
    (0x3d356c, '2a9eff97', 'rate_option_boot'),
    (0x3d358c, '1d310094', 'rate_option_tick'),
    (0x7846ac, '00023fd6', 'rate_main_set'),
    (0x7a4e24, '00023fd6', 'rate_main_set'),
    (0x7a2474, '95000094', 'rate_finish_apply'),
    (0x7a2194, 'c7010094', 'rate_discard'),
    (0x7a1d80, 'c0035fd6', 'rate_preview_end'),
)

def offset(pc):
    if 0x3af790<=pc<0x3ff790:
        return 0x148000+pc-0x3af790
    if 0x780000<=pc<0x785000:
        return 0x88000+pc-0x780000
    if 0x7a0000<=pc<0x7a8000:
        return 0xb4000+pc-0x7a0000
    raise ValueError(hex(pc))

def patch(main_bytearray,symbols):
    edits=[]
    for pc,expected,name in SITES:
        target=symbols[name]
        if isinstance(target,str):target=int(target,0)
        delta=target-pc
        if delta % 4 or not -(1<<27)<=delta<1<<27:
            raise ValueError((pc,target))
        at=offset(pc)
        if main_bytearray[at:at+4]!=bytes.fromhex(expected):
            raise ValueError(f'Unexpected V7.4.3 hook {pc:#x}')
        op=0x14000000 if name=='rate_preview_end' else 0x94000000
        after=struct.pack('<I',op|((delta>>2)&0x3ffffff))
        main_bytearray[at:at+4]=after
        edits.append(dict(offset=at,size=4,pc=hex(pc),purpose=name,
                          prior=expected,current=after.hex()))
    return edits
