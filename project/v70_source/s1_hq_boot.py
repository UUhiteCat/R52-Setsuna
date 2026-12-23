"""Rebuild the V7.0 S1 HQ loader and installer from Diva and Thumb source."""
from functools import reduce
import hashlib
import json
from pathlib import Path
import struct

if __package__:
    from .fw132 import verified
else:
    from fw132 import verified

import capstone
import keystone

HERE = Path(__file__).resolve().parent
BOOT = HERE.parents[1] / (
    "references/HQ_V3/Source/record/S1/boot"
)
DIVA_BASE = 0xe0100000
DIVA_SHA = "1f44602e16ee94755f96e4aa2d18d9d6b972975deafdc3db9db645e8da52af31"
RESIDENT = 0x213b000


def word_checks(data):
    if len(data) % 4:
        raise ValueError("S1 resident module must be word-aligned")
    words = tuple(value for value, in struct.iter_unpack("<I", data))
    return sum(words) & 0xffffffff, reduce(int.__xor__, words, 0)


def build(rom, getters, repair):
    rom = verified(rom, DIVA_SHA)
    manifest = json.loads((BOOT / "manifest.json").read_text(encoding="utf-8"))
    assembler = keystone.Ks(keystone.KS_ARCH_ARM, keystone.KS_MODE_THUMB)
    decoder = capstone.Cs(capstone.CS_ARCH_ARM, capstone.CS_MODE_THUMB)
    decoder.detail = True

    def assemble(text, address=0):
        return bytes(assembler.asm(text, addr=address)[0])

    def fetch(address, size):
        offset = address - DIVA_BASE
        if not 0 <= offset <= offset + size <= len(rom):
            raise ValueError(f"Diva ROM slice outside segment at {address:#x}")
        return rom[offset:offset + size]

    def move(register, value, address=0):
        return assemble(f"movw {register},#{value & 0xffff}; movt {register},#{value >> 16}", address)

    image = bytearray(0x1000)

    def place(address, data):
        relative = address - RESIDENT
        if not 0 <= relative < relative + len(data) <= len(image):
            raise ValueError(f"S1 HQ installer section outside resident at {address:#x}")
        image[relative:relative + len(data)] = data

    def update(address, before, after):
        relative = address - RESIDENT
        if len(before) != len(after) or image[relative:relative + len(before)] != before:
            raise ValueError(f"Unexpected S1 binding at {address:#x}")
        place(address, after)

    # Clone only the firmware's native startup and displaced instructions.
    source = manifest["source_regions"][0]
    original = fetch(int(source["address"], 16), source["bytes"])
    if hashlib.sha256(original).hexdigest() != source["sha256"]:
        raise ValueError("S1 native startup does not match the relocation manifest")
    place(RESIDENT, original)
    veneer_map = {int(row["target"], 16): int(row["address"], 16) for row in manifest["veneers"]}
    for target, address in veneer_map.items():
        place(address, assemble("ldr.w pc,[pc]", address) + struct.pack("<I", target))
    for patch in manifest["startup_patches"]:
        native = int(patch["native"], 16)
        address = RESIDENT + native - DIVA_BASE
        if patch["kind"] == "startup_literal":
            target = (0x213b023 if native == 0xe0100150 else 0x213b301)
            place(address, struct.pack("<I", target))
        else:
            target = veneer_map[int(patch["target"], 16)]
            if address == 0x213b202:
                target = 0x2139000  # Playback verifies the original kernel callback.
            place(address, assemble(f"bl #{target}", address))

    for rule in manifest["instruction_mapping"]:
        native, address = (int(rule[key], 16) for key in ("native", "resident"))
        found = next(decoder.disasm(fetch(native, 4), native))
        if rule["reason"] == "target native bytes retained":
            code = found.bytes
        elif rule["reason"] == "target native external call, interworking veneer":
            target = found.operands[0].imm & 0xffffffff
            target |= found.mnemonic == "bl"
            code = assemble(f"bl #{veneer_map[target]}", address)
        elif native == 0xe0100742:
            code = move("r1", 0x2120000, address)
        else:
            code = assemble(rule["assembly"], address)
        place(address, code + b"\x00\xbf" * ((16 - len(code)) // 2))
    tail = int(manifest["heap_tail"], 16)
    place(tail, assemble(f"bl #0x2139038; b.w #{veneer_map[0xe0100749]}", tail))

    guards = []
    for row in manifest["guards"]:
        address, expected = (int(row[key], 16) for key in ("address", "expected"))
        if address == 0x12c9024:
            expected = 0x2120000 - 0x12c9000
        elif address == 0x12c9010:
            expected = 0x2120000 - 16
        guards.append(struct.pack("<II", address, expected))
    place(int(manifest["guard_table"], 16), b"".join(guards) + bytes(8))
    place(int(manifest["metadata"]["version"], 16), struct.pack("<I", 0x132))

    installer_address = int(manifest["helper_entry"], 16) & ~1
    install = assemble((BOOT / "installer_132.S").read_text(encoding="utf-8"), installer_address)
    place(installer_address, install)
    previous_integrity = manifest["source_integrity_words"]
    for row, data in zip(previous_integrity, (getters, repair), strict=False):
        for key, value in zip(("word_sum32", "word_xor32"), word_checks(data), strict=True):
            before = move("r0", int(row[key], 16))
            if image.count(before) != 1:
                raise ValueError(f"Ambiguous S1 {row['component']} {key} immediate")
            update(RESIDENT + image.index(before), before, move("r0", value))

    loader_address = 0x801000
    loader = bytearray(assemble((BOOT / "loader_132.S").read_text(encoding="utf-8"), loader_address))
    previous = assemble("movw r0,#0x200", loader_address + 0x24)
    if loader[0x24:0x28] != previous or len(loader) > 0x98:
        raise ValueError("Unexpected S1 HQ loader placement")
    loader[0x24:0x28] = assemble("movw r0,#0x1200", loader_address + 0x24)
    return {"s1-hq-loader.bin": loader.ljust(0x98, b"\0"), "s1-hq-resident-boot.bin": image}
