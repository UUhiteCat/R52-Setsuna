"""Generate the V7.0 common menu and OG Full shadow-source pages."""
from fw132 import verified
import json
from pathlib import Path
import struct

import hq_pages

INPUT_MAP = Path(__file__).resolve().parents[1] / "main_v64_pal_c1/INPUT_MAP.json"
SAVE_X16_X17 = struct.pack("<I", 0xa9bf47f0)
RESTORE_X16_X17 = struct.pack("<I", 0xa8c147f0)
PRESERVE_HANDOFF = {
    0xe0631380: 0x7d1970, 0xe0631440: 0x7d1a98, 0xe0631500: 0x7d1bc0,
    0xe0c8c07c: 0x7d1068, 0xe0c8c178: 0x7d10a0, 0xe1513af8: 0x7d1f08,
}
PRESERVE_ENTRY = {
    0xe063e7d0: 0x7f814c, 0xe063ecf0: 0x7f8000, 0xe063ee20: 0x7e8000,
    0xe063f130: 0x7e80ac, 0xe0e2a580: 0x7f80a8, 0xe0ef4d14: 0x7f0000,
    0xe0ef4d64: 0x7f2000, 0xe0ef4d88: 0x7f20ac, 0xe0ef4fa0: 0x7f00ac,
}
REGISTER_JUMPS = {0xe0c41590: 0x7c1800, 0xe0e11de0: 0x7e0100}
MENU_JUMPS = {
    0xe06adc08: 0x774000, 0xe0837680: 0x774180, 0xe08376e0: 0x7742d0,
    0xe0837720: 0x774420, 0xe0838620: 0x774570, 0xe0839620: 0x7746c0,
    0xe08396b0: 0x774830, 0xe0839750: 0x7749a0, 0xe08397b0: 0x774b00,
    0xe0839d50: 0x774c60, 0xe083a630: 0x774db0, 0xe083ab40: 0x774f60,
    0xe083e240: 0x7750b0, 0xe088b9b0: 0x775220, 0xe115df00: 0x775370,
    0xe091ab50: 0x7845f0, 0xe091bea0: 0x784690, 0xe0b30c90: 0x7846e8,
    0xe091bf54: 0x7a4e00,  # Main+Proxy SET, then original proxy update
}
# Numeric source data for CRM geometry, allocation spans and profile bindings.
# These layouts use 32-bit values. No executable words are encoded here.
OG_WORDS = {
    0x1558: (0xe16f9514, 0xe2a90860, 0xe2a90894, 0xe2a908bc, 0xe2a908cc,
             0xe2a90bc0, 0xe2a90bf4, 0xe2a90c1c, 0xe2a90c2c),
    0x154b: (0xe16f9524,),
    0xaac: (0xe16f95d4, 0xe2a8fdfc, 0xe2a8fefc, 0xe2a8ff54, 0xe2a8ffb4,
            0xe2a901fc, 0xe2a90228, 0xe2a903ec, 0xe2a908f4, 0xe2a90904, 0xe2a90c54, 0xe2a90c64),
    0xaa5: (0xe16f95e4,),
    0x6b8000: (0xe16fe984,),
    0xac1580: (0xe16fe990,),
    0x12b8a80: (0xe16fe99c,),
    0x556c0: (0xe16fe9a8,),
    0x15780: (0xe16fe9b4,),
    0x180: (0xe16fe9c0,),
    0x3fc000: (0xe16fe9cc,),
    0x1: (0xe193bd10,),
    0x2000: (0xe1b314c8,),
    0x3: (0xe1b314cc,),
    0x284a0000: (0xe1b314d8,),
    0x12000001: (0xe1b314dc,),
    0x1630400: (0xe1b314e0,),
    0x12720000: (0xe1b314f0,),
    0x12000002: (0xe1b314f4,),
    0x55800: (0xe1b314f8,),
    0x292fd000: (0xe1b31508,),
    0x12000003: (0xe1b3150c,),
    0xc305000: (0xe1b31510,),
    0x220021: (0xe1b31548,),
    0xffff0042: (0xe1b3154c,),
    0x7764b0: (0xe2a8fb00, 0xe2a8fb08, 0xe2a8fcb0, 0xe2a8fcb8),
    0x776510: (0xe2a8fc20, 0xe2a8fc28),
    0x776570: (0xe2a8fc68, 0xe2a8fc70),
    0x554: (0xe2a9026c, 0xe2a9028c, 0xe2a902b4, 0xe2a902cc),
    0x553: (0xe2a9027c, 0xe2a902a4, 0xe2a902dc, 0xe2a90424),
    0xaab: (0xe2a903fc,),
    0xaa8: (0xe2a9040c,),
    0x8c: (0xe2a9042c,),
    0x15f8: (0xe2a9084c, 0xe2a90880, 0xe2a90bac, 0xe2a90be0),
    0xb4c: (0xe2a90868, 0xe2a90bc8),
    0x1557: (0xe2a908ac, 0xe2a90c0c),
}


def patched_pages(rom, virtual_addresses, edits):
    pages = {address: bytearray(rom[address - hq_pages.ROM_BASE:
                                    address - hq_pages.ROM_BASE + hq_pages.PAGE])
             for address in virtual_addresses}
    last = 0
    for site, code in sorted(edits.items()):
        addr = site & -hq_pages.PAGE
        start = site - addr
        end = start + len(code)
        if site < last or end > hq_pages.PAGE or addr not in pages:
            raise ValueError(f"Unregistered or overlapping V7.0 shadow edit at {site:#x}")
        pages[addr][start:end] = code
        last = site + len(code)
    return pages


def patch_pages(rom, rows, edits, prefix):
    pages = patched_pages(rom, (row["va"] for row in rows), edits)
    outputs = {}
    for row in rows:
        name = f"{prefix}-{row['va']:08x}.bin"
        source = row["source"]
        offset = 0xbc000 if source == 0x76b000 else source - 0x750000 + 0x8d000
        outputs[name] = (offset, pages[row["va"]])
    return outputs


def build(rom):
    rom = verified(rom, hq_pages.ROM_SHA)
    data = json.loads(INPUT_MAP.read_text(encoding="utf-8"))
    configure = {site: hq_pages.register_jump(target) for site, target in REGISTER_JUMPS.items()}
    for site, target in PRESERVE_ENTRY.items():
        configure[site] = SAVE_X16_X17 + hq_pages.register_jump(target)
    for site, target in PRESERVE_HANDOFF.items():
        configure[site] = (SAVE_X16_X17 + hq_pages.register_jump(target) + RESTORE_X16_X17 +
                           hq_pages.relative_branch(site + 20, site + 24))
    configure.update({site: struct.pack("<I", value) for value, sites in OG_WORDS.items() for site in sites})

    menu = {site: struct.pack("<2IQ", 0x58000050, 0xd61f0200, target)
            for site, target in MENU_JUMPS.items()}
    menu[0xe091a124] = hq_pages.register_jump(0x7a4bc8)
    for site in (0xe091a0c8, 0xe091afa8):
        menu[site] = hq_pages.relative_branch(site, 0xe091a124, link=True)
    return {
        **patch_pages(rom, data["OG_pages"], configure, "og-shadow"),
        **patch_pages(rom, data["menu_pages"], menu, "menu-shadow"),
    }
