"""Rebuild the vertical RAW recognition bounds and follow live EVF geometry."""

import hashlib
import struct
import subprocess
import tempfile
from pathlib import Path
from project.v69_live_fine.build import page_hash

HERE = Path(__file__).resolve().parent


def sha(b):
    return hashlib.sha256(b).hexdigest()


EVF = 0x6DAA


def display(prev):
    # display_choose_record, 02139BAA: only remove the boot HQ-bit test.
    # The installed/OG/row guards precede this; both playback checks follow.
    assert prev[0x6D82:0x6DC2] == bytes.fromhex(
        "dcf800000128e6d1022ce4d3052ce2d846f24419c0f20209cb4505d045f63470"
        "c0f2020083450bd1e007d4d0b8690028d1d145f6e060c0f2122000680028cad1"
    )
    return prev[:EVF] + bytes.fromhex("00bf00bf") + prev[EVF + 4 :]


def geometry(image, tools):
    with tempfile.TemporaryDirectory() as td:
        o, e, f = [Path(td) / ("eva." + s) for s in ("o", "elf", "bin")]
        subprocess.run(
            [
                tools / "clang",
                "--target=aarch64-none-elf",
                "-Oz",
                "-ffreestanding",
                "-fno-builtin",
                "-mgeneral-regs-only",
                "-mno-outline-atomics",
                "-c",
                HERE / "geometry.c",
                "-o",
                o,
            ],
            check=True,
        )
        subprocess.run(
            [tools / "ld.lld", "--no-undefined", "-T", HERE.parent / "v69_og_breathing/fix.ld", o, "-o", e],
            check=True,
        )
        subprocess.run([tools / "llvm-objcopy", "-O", "binary", "--only-section=.text", e, f], check=True)
        code = f.read_bytes()
    assert 0 < len(code) <= 0x800
    data = bytearray(image)
    assert image[0xC0000:0x100000] == image[0x100000:0x140000]
    before = int.from_bytes(page_hash(image[0xC0000:0x100000]), "little")
    for start in (0xC1000, 0x101000):
        assert (
            sha(image[start : start + 1216])
            == "5b45fca33df4320ac03c61019754907281f2f467b86176b6772969bdae8ff7f8"
        )
        assert not any(image[start + 1216 : start + 0x800])
        data[start : start + 0x800] = code.ljust(0x800, b"\0")
    after = int.from_bytes(page_hash(data[0xC0000:0x100000]), "little")
    for off, op, shift in ((0xA8C1C, 0x5280000B, 0), (0xA8C20, 0x72A0000B, 16)):
        assert struct.unpack_from("<I", image, off)[0] == op | (((before >> shift) & 65535) << 5)
        struct.pack_into("<I", data, off, op | (((after >> shift) & 65535) << 5))
    return bytes(data), dict(
        address="0x7c1000",
        size=len(code),
        capacity=2048,
        sha256=sha(code),
        bank_hash=hex(after),
        counter="0x7ef234",
    )
