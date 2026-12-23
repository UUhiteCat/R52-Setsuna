"""Generate the two V7.0 Binned OG banks' native shadow pages."""
from fw132 import verified
import json
import struct

import hq_pages
from main_shadow_pages import INPUT_MAP, OG_WORDS, RESTORE_X16_X17, SAVE_X16_X17, patched_pages

HANDOFF_JUMPS = {
    0xe0631380: 0x7d1f68, 0xe0631440: 0x7d2090, 0xe0631500: 0x7d21b8,
    0xe0c8c07c: 0x7d1080, 0xe0c8c178: 0x7d10b8, 0xe1513af8: 0x7d3bd0,
}
REGISTER_JUMPS = {
    0xe0625310: 0x443800, 0xe0625320: 0x443810, 0xe0625330: 0x443820,
    0xe0c41590: 0x7c1800, 0xe0c45a14: 0x414d00, 0xe0e11de0: 0x7d4100,
}
PRESERVED_LITERAL_JUMPS = {
    0xe060b700: 0x7eae90, 0xe060b870: 0x7e87cc, 0xe060bc60: 0x7e8018,
    0xe0625540: 0x7e8000, 0xe0625560: 0x7e8008, 0xe0625660: 0x7e8010,
    0xe06274b0: 0x7e8020, 0xe0c60210: 0x777000, 0xe0d94298: 0x7f0000,
    0xe0d943d0: 0x7f00a0, 0xe0d99efc: 0x7ec708, 0xe0d99fe4: 0x7ec700,
    0xe0d9e874: 0x7f0320, 0xe0da339c: 0x7f012c, 0xe0da3fd8: 0x7f01d0,
    0xe0da4410: 0x7f026c, 0xe0dbb7ac: 0x7e0000, 0xe0dbc1e8: 0x7e0008,
}
# Encoded-frame geometry, preview descriptors and six private profile pointers.
PROFILE_VALUES = {
    0xab8: (0xe16f9514, 0xe2a90bc0, 0xe2a90bf4, 0xe2a90c1c, 0xe2a90c2c),
    0xaab: (0xe16f9524,),
    0xaac: (0xe16f95d4,),
    0xaa5: (0xe16f95e4,),
    0x10: (0xe193bd10,),
    0x7c0d00: (0xe2a8fbc8,),
    0x7c0de0: (0xe2a8fbd0,),
    0x7c0e40: (0xe2a8fbd8,),
    0x7c0ea0: (0xe2a8fbe8,),
    0x7c0f10: (0xe2a8fbf8,),
    0x7c0f30: (0xe2a8fc00,),
    0x55c: (0xe2a8fefc, 0xe2a8ff54, 0xe2a8ffb4, 0xe2a901fc, 0xe2a90228, 0xe2a903ec,
            0xe2a90c54, 0xe2a90c64),
    0x556: (0xe2a9020c,),
    0x560002: (0xe2a90248,),
    0x6000f: (0xe2a90258,),
    0xa0000: (0xe2a9025c,),
    0x2ac: (0xe2a9026c, 0xe2a9028c, 0xe2a902b4, 0xe2a902cc, 0xe2a90434),
    0x2ab: (0xe2a9027c, 0xe2a902a4, 0xe2a902dc, 0xe2a90424),
    0x55b: (0xe2a903fc,),
    0x558: (0xe2a9040c,),
    0xb08: (0xe2a90bac, 0xe2a90be0),
    0x50: (0xe2a90bb8, 0xe2a90bec),
    0x5ac: (0xe2a90bc8,),
    0xab7: (0xe2a90c0c,),
}
DIMENSION_SITES = (
    0xe1922238, 0xe1923e40, 0xe1925428, 0xe19277f0, 0xe192a0e8,
    0xe192b380, 0xe192d960, 0xe1933818, 0xe1936d70,
)
UNIFORM_FILTER_ROWS = {
    0xe193ab80: 0x17c, 0xe193ae30: 0x59c, 0xe193b0e0: 0x6c, 0xe193b390: 0x17c,
    0xe193b640: 0x296, 0xe193b8f0: 0x6c, 0xe193bba0: 0x2582,
}


def data_patches():
    edits = {site: struct.pack("<I", value) for value, sites in PROFILE_VALUES.items() for site in sites}
    for value, sites in OG_WORDS.items():
        for site in sites:
            if site & -hq_pages.PAGE == 0xe16fe000:
                edits[site] = struct.pack("<I", value)
    for site in DIMENSION_SITES:
        edits[site] = struct.pack("<2I", 8480, 2824)
    edits[0xe192cd48] = struct.pack("<5I", 0xf, 0xb070050, 0xff0080, 0x211f0100, 0x1004)
    edits[0xe193a8d0] = struct.pack("<6H", 0x716, 0x87f, 0xe2c, 0x10fd, 0x11b7, 0)
    edits[0xe193a8e2] = struct.pack("<H", 0x11b2)
    for site, value in UNIFORM_FILTER_ROWS.items():
        edits[site] = struct.pack("<5H", *([value] * 5))
        edits[site + 18] = struct.pack("<H", value)
    return edits


def build(rom):
    rom = verified(rom, hq_pages.ROM_SHA)
    rows = json.loads(INPUT_MAP.read_text(encoding="utf-8"))["vertical_pages"]
    edits = data_patches()
    edits.update({site: hq_pages.register_jump(target) for site, target in REGISTER_JUMPS.items()})
    edits.update({site: SAVE_X16_X17 + struct.pack("<3IQ", 0x58000070, 0xd61f0200, 0xd503201f, target)
                  for site, target in PRESERVED_LITERAL_JUMPS.items()})
    for site, target in HANDOFF_JUMPS.items():
        edits[site] = (SAVE_X16_X17 + hq_pages.register_jump(target) + RESTORE_X16_X17 +
                       hq_pages.relative_branch(site + 20, site + 24))
    edits[0xe0c45d44] = hq_pages.relative_branch(0xe0c45d44, 0xe0c49b54, link=True)
    edits[0xe0c60304] = RESTORE_X16_X17 + hq_pages.relative_branch(0xe0c60308, 0xe0c60228)
    # Accept the original odd-mode policy while preserving its native reject target.
    edits[0xe0dc3988] = struct.pack("<2I", 0x7200001f, 0x540001e1)  # tst w0,#1; b.ne
    edits[0xe0dc39a0] = struct.pack("<2I", 0xd503201f, 0xd503201f)  # nop; nop
    pages = patched_pages(rom, (row["va"] for row in rows), edits)
    return {
        f"binned{mode}-{row['va']:08x}.bin": (base + row["pa"] - 0x7c0000, pages[row["va"]])
        for mode, base in enumerate((0xc0000, 0x100000)) for row in rows
    }
