"""Relocate the native Diva routine inside the V7.0 S1 HQ repair module."""
import struct

if __package__:
    from .fw132 import verified
else:
    from fw132 import verified

import capstone
import keystone

DIVA_BASE = 0xe0100000
DIVA_SHA = "1f44602e16ee94755f96e4aa2d18d9d6b972975deafdc3db9db645e8da52af31"
NATIVE = 0xe0d180b0
SIZE = 0x800
# Destinations relative to the cloned body. The S1 installer allocates the
# whole repair component, so branches between its parts are position-independent.
VENEER_OFFSETS = {
    0xdfd62614: 0x1000, 0xdfd6262c: 0x1008, 0xdfd62634: 0x1010,
    0xe0d131ac: 0x1018, 0xe0d131ba: 0x1028, 0xe0d131c0: 0x1030,
    0xe0d131c8: 0x1038, 0xe0d131ce: 0x1040, 0xe0d131d6: 0x1048,
    0xe0d17f72: 0x1050, 0xe0d18a9a: 0x1058, 0xe0d19628: 0x1060,
    0xe0d1a632: 0x1068, 0xe0d1a644: 0x1070, 0xe0d29c68: 0x1078,
    0xe0d2b2b4: 0x1080, 0xe0d131b2: 0xc80,
}
# Thumb entries carry bit 0. ARM callees use their existing raw entry.
VENEER_TARGETS = (
    0x0304fb6c, 0x0304fb84, 0x0304fb8d, 0x04000705, 0x0400070b, 0x04000713,
    0x04000719, 0x04000721, 0x04000727, 0x0400072f, 0x040054cb, 0x04005ff3,
    0x04006b81, 0x04007b8b, 0x04007b9d, 0x040171c0, 0x0401880c,
)


def build(rom):
    rom = verified(rom, DIVA_SHA)
    offset = NATIVE - DIVA_BASE
    original = rom[offset:offset + SIZE]
    body = bytearray(original)
    decoder = capstone.Cs(capstone.CS_ARCH_ARM, capstone.CS_MODE_THUMB)
    decoder.detail = True
    decoder.skipdata = True
    assembler = keystone.Ks(keystone.KS_ARCH_ARM, keystone.KS_MODE_THUMB)

    def branch(at, mnemonic, target):
        return bytes(assembler.asm(f"{mnemonic} #{target:#x}", addr=at)[0])

    # The SDK body has an embedded literal pool. Capstone's linear sweep is
    # bounded to this region and every relocation is checked by the final hash.
    instructions = list(decoder.disasm(original[:0x50a], NATIVE))
    for instruction in instructions:
        if instruction.mnemonic not in ("bl", "blx") or instruction.op_str[0] != "#":
            continue
        before = instruction.operands[0].imm & 0xffffffff
        if before not in VENEER_OFFSETS:
            continue
        at = instruction.address - NATIVE
        body[at:at + 4] = branch(instruction.address, "bl", NATIVE + VENEER_OFFSETS[before])
    # The scoped HQ repair helper returns to this native continuation.
    body[0xdc:0xe0] = branch(NATIVE + 0xdc, "b.w", NATIVE + 0xc00)
    load_pc = bytes(assembler.asm("ldr.w pc, [pc]", addr=0)[0])
    vectors = b"".join(load_pc + struct.pack("<I", target) for target in VENEER_TARGETS)
    return {"s1-repair-native-clone.bin": body, "s1-repair-call-veneers.bin": vectors}
