"""Patch the existing primary RAW handler branches. No new mapped pages."""
from struct import pack

def patch(main, symbols):
    changes = []
    for pc, before, name, link in (
        (0x7a36a8, 0x94000183, 'quality_parent', True),
        (0x7a3898, 0x94000107, 'quality_child_entry', True),
        (0x7a3a70, 0xd63f0100, 'quality_choice', True),
        (0x7a3804, 0x97ff5068, 'quality_refresh', True),
        (0x7a4fd0, 0x17ff4a75, 'quality_refresh', False),
        (0x7a3bd0, 0x2a1f03e0, 'quality_leave', True),
        (0x7a3c00, 0xd63f0100, 'quality_confirm', True),
        (0x7a3c10, 0x97ff4f65, 'quality_refresh', True),
    ):
        offset = pc-0x6ec000
        old = pack('<I', before)
        delta = symbols[name]-pc
        if main[offset:offset+4]!=old or delta&3 or not -(1<<27)<=delta<1<<27:
            raise ValueError(f'Unexpected RAW editor branch at {pc:#x}')
        new = pack('<I', (0x94000000 if link else 0x14000000)|((delta//4)&0x3ffffff))
        main[offset:offset+4] = new
        changes.append(dict(cpu='Main',ram=hex(pc),file=hex(offset),length=4,
                            role=name,before_hex=old.hex(),after_hex=new.hex()))
    return changes
