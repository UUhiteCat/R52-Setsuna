"""Local changes to the FW132 RAW size summary, before the pair stamp."""
import struct

# This span is mapped from AUTOEXEC.BIN + 0xAF800 to RAM 0x777800.
CAPTION = 0x777B60
CAPTION_BEFORE = bytes.fromhex('22018052 00033fd6')  # mov w2,#9 ; blr x24
ENTRY = 0x777BA0
FALLBACK = 0x777BFC
BIAS = 0x6C8000
PREVIEW_BEFORE = bytes.fromhex(
    '5f170071 a8018052 e802080a 0499457a 60020054 e8160050 08697a38 bf160071')
FALLBACK_BEFORE = bytes.fromhex(
    '20298052 61a80094 e303002a 08430391 e00313aa e1031f2a e203142a '
    '44018052 00013fd6 08c31291 e003142a 00013fd6 f403002a')


def patch(main, symbols):
    """Edit bytearray main and return the applied spans for the build report."""
    delta = symbols['raw_meter_caption'] - (CAPTION + 4)
    if delta % 4 or not -(1 << 27) <= delta < (1 << 27):
        raise ValueError('raw_meter_caption must be reachable by BL')
    caption = struct.pack('<2I', 0x2A1603E2,  # x0=view, w1=native ID, w2=w22 (draft quality)
                          0x94000000 | ((delta // 4) & 0x3ffffff))
    delta = symbols['raw_meter_pick'] - (ENTRY + 12)
    if delta % 4 or not -(1 << 27) <= delta < (1 << 27):
        raise ValueError('raw_meter_pick must be reachable by BL')
    preview = struct.pack('<8I',
        0x2A1503E0, 0x2A1703E1, 0x2A1603E2,   # w0=key, w1=cadence, w2=quality
        0x94000000 | ((delta // 4) & 0x3ffffff),
        0xB90003E0,    # str w0,[sp]    reuse the consumed 32-byte title buffer
        0x53002C15,    # ubfx w21,w0,#0,#12    target in Mbps
        0x910007F7,    # add x23,sp,#1   existing ldrb [x23,#2] reads overhead
        0x1400000C)    # b 777bec    existing route, space and duration logic
    # The original fallback rendered Canon's old Mbps before getting the
    # original clock. Retain the latter and rejoin our common text renderer.
    fallback = struct.pack('<13I',
        0x9112C308,    # add x8,x24,#0x4b0    Canon seconds getter E095C9C0
        0x2A1403E0,    # mov w0,w20 (native size ID)
        0xD63F0100,    # blr x8
        0x2A0003F4,    # mov w20,w0
        0x3100069F,    # cmn w20,#1
        0x54000680,    # b.eq 777ce0   keep Canon's unknown-time marker
        0xB94003E9,    # ldr w9,[sp]
        0x530C5D2A,    # ubfx w10,w9,#12,#12  stock + overhead
        0x0B4962A9,    # add w9,w21,w9,lsr #24  target + overhead
        0x9BAA7E88,    # umull x8,w20,w10
        0x9AC90908,    # udiv x8,x8,x9
        0x1400002A,    # b 777cd0    existing cap, Mbps and clock
        0xD503201F)
    changes = []
    for pc, old, new, role in ((CAPTION, CAPTION_BEFORE, caption, 'raw_meter_caption'),
                               (ENTRY, PREVIEW_BEFORE, preview, 'raw_meter_pick'),
                               (FALLBACK, FALLBACK_BEFORE, fallback, 'raw_meter_clock')):
        offset = pc - BIAS
        if len(old) != len(new) or main[offset:offset+len(old)] != old:
            raise ValueError(f'Unexpected V7.4.3 size summary at {pc:#x}')
        main[offset:offset+len(old)] = new
        changes.append(dict(cpu='Main', ram=hex(pc), file=hex(offset), length=len(new),
                            role=role, before_hex=old.hex(), after_hex=new.hex()))
    return changes
