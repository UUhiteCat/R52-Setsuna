"""Build the V7.0 HQ shadow pages and L3 lookup tables from FW132 Main."""
import json
from pathlib import Path
import struct

if __package__:
    from .fw132 import verified
else:
    from fw132 import verified

HERE = Path(__file__).resolve().parent
HQ = HERE.parent / "main_v64_pal_c1/hq_input/manifest.json"
ROM_BASE = 0xe0500000
ROM_SHA = "0502431b2839edf98daf5094bc7c484c53beb7178c85fc7bf2d38702194f0019"
PAGE = 0x1000
# V7.0 uses two entry-veneer forms. The first preserves a PC-relative
# literal target in the shadow page, the second materializes a fixed address.
LITERAL_JUMPS = {
    0xe06adc08: 0x428e40, 0xe0837680: 0x428fc0, 0xe08376e0: 0x429110,
    0xe0837720: 0x429260, 0xe0838620: 0x4293b0, 0xe0839620: 0x429500,
    0xe08396b0: 0x429670, 0xe0839750: 0x4297e0, 0xe08397b0: 0x429940,
    0xe0839d50: 0x429aa0, 0xe083a630: 0x429bf0, 0xe083ab40: 0x429da0,
    0xe083e240: 0x429ef0, 0xe088b9b0: 0x42a060, 0xe115df00: 0x42a1b0,
    0xe0c49a00: 0x7a4ad8,
}
REGISTER_JUMPS = {
    0xe0c60210: 0x416600, 0xe1511170: 0x443600, 0xe0625310: 0x443800,
    0xe0625320: 0x443810, 0xe0625330: 0x443820, 0xe0e481e0: 0x416800,
    0xe0e4a540: 0x443100, 0xe1639c70: 0x416a00, 0xe0c49194: 0x41a700,
    0xe0c49868: 0x414c00, 0xe0c4a504: 0x414c80, 0xe0c45a14: 0x414d00,
    0xe0c48890: 0x41a400, 0xe124e800: 0x419c00, 0xe124ec20: 0x419600,
    0xe1253cc0: 0x419000, 0xe1254df0: 0x419900, 0xe1255d70: 0x419300,
    0xe1416ae8: 0x41e700, 0xe1641e30: 0x41e900, 0xe1641e90: 0x41b400,
    0xe1641f50: 0x412ba0, 0xe1642058: 0x412aec, 0xe1642464: 0x412dec,
    0xe16427d4: 0x412d18, 0xe1642840: 0x412c60, 0xe123bca0: 0x410c00,
}


def register_jump(address):
    return struct.pack("<3I", 0xd2800010 | ((address & 0xffff) << 5),
                       0xf2a00010 | ((address >> 16) << 5), 0xd61f0200)


def relative_branch(pc, target, link=False):
    delta = target - pc
    if delta % 4 or not -(1 << 27) <= delta < 1 << 27:
        raise ValueError("HQ native branch is out of range")
    return struct.pack("<I", (0x94000000 if link else 0x14000000) | ((delta // 4) & 0x3ffffff))


def build(rom):
    rom = verified(rom, ROM_SHA)
    metadata = json.loads(HQ.read_text(encoding="utf-8"))
    memory = [(0x426000, 0x10000, 0x11000), (0x436000, 0xf000, 0x2000), (0x425000, PAGE, 0x21000)]
    for row in metadata["layout"].values():
        if isinstance(row, dict) and "file_offset" in row:
            memory.append(tuple(int(row[field], 16) for field in ("destination", "bytes", "file_offset")))

    def file_offset(address):
        matches = [offset + address - ram for ram, length, offset in memory
                   if ram <= address and address + PAGE <= ram + length]
        if len(matches) != 1:
            raise ValueError(f"Unexpected HQ page placement at {address:#x}")
        return matches[0]

    page_map = {int(virtual, 16): int(ram, 16) for virtual, ram in metadata["page_map"].items()}
    pages = {virtual: bytearray(rom[virtual - ROM_BASE:virtual - ROM_BASE + PAGE]) for virtual in page_map}
    patches = {site: struct.pack("<2IQ", 0x58000050, 0xd61f0200, address)
               for site, address in LITERAL_JUMPS.items()}
    patches.update({site: register_jump(address) for site, address in REGISTER_JUMPS.items()})
    # The same stock call enters the common capture-preparation routine via
    # its relocated code. Two existing incoming branches share the veneer.
    patches[0xe0c49b50] = relative_branch(0xe0c49b50, 0xe0c49b54) + register_jump(0x4062f8)
    patches[0xe0c45d44] = relative_branch(0xe0c45d44, 0xe0c49b54, link=True)
    last = 0
    for site, replacement in sorted(patches.items()):
        if site < last or site % 4:
            raise ValueError("Overlapping or unaligned HQ shadow edits")
        virtual = site & -PAGE
        at = site - virtual
        end = at + len(replacement)
        if end > PAGE or virtual not in pages:
            raise ValueError(f"HQ hook is outside its page: {site:#x}")
        pages[virtual][at:end] = replacement
        last = site + len(replacement)

    outputs = {}
    for virtual, contents in pages.items():
        outputs[f"hq-shadow-{virtual:08x}.bin"] = (file_offset(page_map[virtual]), contents)
    for name, ram in metadata["tables"].items():
        window = int(name, 16)
        entries = [page_map.get(page, page) | 0x703 for page in range(window, window + 0x200000, PAGE)]
        outputs[f"hq-l3-{window:08x}.bin"] = (file_offset(int(ram, 16)), struct.pack("<512Q", *entries))
    return outputs
