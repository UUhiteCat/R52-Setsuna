"""Relocate the two native startup routines used in V7.0 Main."""
import argparse
import hashlib
from pathlib import Path
import struct
import zlib

if __package__:
    from .fw132 import verified
else:
    from fw132 import verified

import capstone
from capstone import arm64
import keystone

ROM_BASE = 0xe0500000
ROM_SHA = "0502431b2839edf98daf5094bc7c484c53beb7178c85fc7bf2d38702194f0019"
LOAD = 0x09000000
CSTART = 0xe0518800
ORIGINAL_INITIALIZER = 0xe05191c4
RELOCATIONS = ((ROM_BASE, 0x2d0, LOAD), (CSTART, 0x174, LOAD + 0x1000))
PATCH_WORDS = {
    # The final build reserves the Main application RAM at both heap boundaries.
    CSTART + 0xb0: "movz x0, #0xf790",
    CSTART + 0xb4: "movk x0, #0x3e, lsl #16",
    CSTART + 0xc4: "movz x10, #0xa000",
    CSTART + 0xc8: "movk x10, #0x2c, lsl #16",
    # The single late callback is the common Main publisher.
    CSTART + 0x144: "movz x1, #0",
    CSTART + 0x148: "movk x1, #0x77, lsl #16",
}
BRANCHES = {"b", "bl", "cbz", "cbnz", "tbz", "tbnz"}
EXPECTED = "3ecc03ace702fdd4d9dcf64bfff5be96052f9a73e70e08ea5d879ef9f1c6b272"
BOOTSTRAP_SHA = "55089461b21fbad568ac46f2094ab4d1ce3b9dfde8f1da19d9581e469a1b22f0"


def mapped(address):
    for start, size, target in RELOCATIONS:
        if start <= address < start + size:
            return target + address - start
    return None


def is_branch(instruction):
    return instruction.mnemonic in BRANCHES or instruction.mnemonic.startswith("b.")


def build(rom):
    rom = verified(rom, ROM_SHA)
    asm = keystone.Ks(keystone.KS_ARCH_ARM64, keystone.KS_MODE_LITTLE_ENDIAN)
    dis = capstone.Cs(capstone.CS_ARCH_ARM64, capstone.CS_MODE_ARM)
    dis.detail = True

    out = bytearray(0x1400)
    for start, size, target in RELOCATIONS:
        index = target - LOAD
        out[index:index + size] = rom[start - ROM_BASE:start - ROM_BASE + size]
    # The first routine contains a literal pool between these two ranges.
    instructions = []
    for start, stop in ((ROM_BASE, ROM_BASE + 0x264), (ROM_BASE + 0x278, ROM_BASE + 0x2cc),
                        (CSTART, CSTART + 0x174)):
        part = list(dis.disasm(rom[start - ROM_BASE:stop - ROM_BASE], start))
        if sum(item.size for item in part) != stop - start:
            raise ValueError(f"Undecoded instruction in startup routine at {start:#x}")
        instructions.extend(part)
    calls = sorted({item.operands[-1].imm for item in instructions
                    if is_branch(item) and mapped(item.operands[-1].imm) is None
                    and item.operands[-1].imm != ORIGINAL_INITIALIZER})
    veneers = {native: LOAD + 0x1180 + 16 * index for index, native in enumerate(calls)}
    if len(calls) != 6:
        raise ValueError("Unexpected external startup call layout")

    def write(address, code, size=4):
        if len(code) != size or not LOAD <= address <= LOAD + len(out) - size:
            raise ValueError(f"Incorrect startup instruction placement at {address:#x}")
        index = address - LOAD
        out[index:index + size] = code

    def encode(source, address):
        return bytes(asm.asm(source, addr=address)[0])

    for item in instructions:
        new = mapped(item.address)
        opcode = item.mnemonic
        word, = struct.unpack("<I", bytes(item.bytes))
        if item.address in PATCH_WORDS:
            write(new, encode(PATCH_WORDS[item.address], new))
        elif is_branch(item):
            native = item.operands[-1].imm
            dest = LOAD + 0x1400 if native == ORIGINAL_INITIALIZER else mapped(native)
            if dest is None:
                dest = veneers[native]
            operands = item.op_str.rsplit("#", 1)[0]
            if "#" not in item.op_str:
                operands = item.op_str.rsplit(",", 1)[0] + ", " if "," in item.op_str else ""
            code = encode(f"{opcode} {operands}{dest:#x}", new)
            decoded = next(dis.disasm(code, new))
            if decoded.operands[-1].imm != dest:
                raise ValueError("Incorrect relocated branch")
            write(new, code)
        elif opcode in ("adr", "adrp"):
            target = item.operands[-1].imm
            if opcode == "adr":
                disp = (mapped(target) or target) - new
            else:
                disp = (target >> 12) - (new >> 12)
            if not -(1 << 20) <= disp < 1 << 20:
                raise ValueError("Startup address load is out of range")
            imm = disp & 0x1fffff
            write(new, struct.pack("<I", (word & 0x9f00001f) | ((imm & 3) << 29) | ((imm >> 2) << 5)))
        elif opcode == "ldr" and item.operands[1].type == arm64.ARM64_OP_IMM:
            target = mapped(item.operands[1].imm)
            if target is None:
                raise ValueError("Unexpected external literal load in startup routine")
            disp = target - new
            if disp % 4 or not -(1 << 20) <= disp < 1 << 20:
                raise ValueError("Startup literal load is out of range")
            write(new, struct.pack("<I", (word & 0xff00001f) | (((disp // 4) & 0x7ffff) << 5)))

    for native, address in veneers.items():
        code = encode(f"movz x16, #{native & 0xffff}; movk x16, #{native >> 16}, "
                      "lsl #16; br x16; nop", address)
        write(address, code, 16)
    result = hashlib.sha256(out).hexdigest()
    if result != EXPECTED:
        raise ValueError(f"V7.0 Main startup prefix differs: {result}")
    return out


def control_record(magic, tag, file_size):
    prefix = struct.pack("<7I", magic, 0x200001, 0, 0xffffffff, 0, tag, file_size)
    return prefix + struct.pack("<I", zlib.crc32(prefix))


def bootstrap(rom):
    prefix = build(rom)
    branch_pc, publisher = LOAD + 0x1400, 0x090b2000
    entry = struct.pack("<I", 0x14000000 | ((publisher - branch_pc) // 4))
    main_control = control_record(0x42434752, 0x52474801, 0x148000)
    legacy_control = control_record(0x43493648, 0x3b30e903, 0x48000)
    result = prefix + entry + bytes(0x1fc0 - 0x1404) + main_control + legacy_control
    if hashlib.sha256(result).hexdigest() != BOOTSTRAP_SHA:
        raise ValueError("V7.0 Main bootstrap differs from reference")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--main-image", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True, help="New host output file")
    args = parser.parse_args()
    data = bootstrap(args.main_image.read_bytes())
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with args.out.open("xb") as stream:
        stream.write(data)
    print(f"{args.out}: {len(data)} bytes, {hashlib.sha256(data).hexdigest()}")


if __name__ == "__main__":
    main()
