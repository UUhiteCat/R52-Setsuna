"""Compose the FW132 release from the earlier in-build Slim stage."""

import hashlib
import struct
import subprocess
import tempfile
from pathlib import Path

from project.v69_live_fine import build as fine
from project.v731_fine_alo_c21.fine_link import identity
from project.release_slim.s1_checks import verify as verify_s1
from . import geometry, language
from .dgo_b3.link import link as link_cr3

HERE = Path(__file__).resolve().parent
VERSION = "V7.4.0-Slim"
STAMP = 0x178030
SLOTS = (0xB20D0, 0xB20E0)
PARTS = [("pending", 0x407B40, 0x407C00), ("check", 0x407C50, 0x407D00)]


def sha(data):
    return hashlib.sha256(data).hexdigest()


def verify_link(image, peer, version):
    assert len(image) == 0x198000 and len(peer) == 0xC800
    verify_s1(peer)
    assert image[STAMP : STAMP + 16] == identity(version, image, peer)
    for pos, value in zip(SLOTS, fine.sampler_checksums(image)):
        assert image[pos : pos + 8] == fine.checksum_words(value)


def link(image, peer, lookup, llvm):
    if not __debug__:
        raise ValueError("Run with Python assertions enabled")
    verify_link(image, peer, "V7.3.1-FINE-Icons-C3-Slim")
    peer = geometry.display(peer)
    image, binned = geometry.geometry(image, llvm)
    image, locale = language.link(image, lookup, llvm)
    final, peer, rates = apply_rate(image, peer, llvm)
    final, peer, cr3 = link_cr3(final, peer, llvm)
    verify_link(final, peer, VERSION)
    return final, peer, dict(binned=binned, locale=locale, rates=rates, dgo_b3=cr3["tw"])


def offset(addr):
    assert 0x400000 <= addr < 0x408000
    return 0x40000 + addr - 0x400000


def assemble(llvm):
    with tempfile.TemporaryDirectory() as td:
        obj, elf = Path(td) / "p.o", Path(td) / "p.elf"
        subprocess.run(
            [llvm / "clang", "--target=aarch64-none-elf", "-c", HERE / "pending.S", "-o", obj], check=True
        )
        subprocess.run(
            [llvm / "ld.lld", "--no-undefined", "-T", HERE / "pending.ld", obj, "-o", elf], check=True
        )
        parts = {}
        for name, addr, limit in PARTS:
            binary = Path(td) / (name + ".bin")
            subprocess.run(
                [llvm / "llvm-objcopy", "-O", "binary", "--only-section=." + name, elf, binary], check=True
            )
            code = binary.read_bytes()
            assert len(code) % 4 == 0 and 0 < len(code) <= limit - addr
            parts[name] = code
    return parts


def apply_rate(image, peer, llvm):
    parts = assemble(llvm)
    data = bytearray(image)
    assert image[0x47B00:0x47B10].hex() == "090640b93f050071a80100540a2a40b9"
    # B.HI now checks the pending rate. All steady-path rejections stay intact.
    struct.pack_into("<I", data, 0x47B08, 0x54000008 | (((0x407B40 - 0x407B08) // 4) << 5))
    info = {}
    for name, addr, limit in PARTS:
        pos = offset(addr)
        assert not any(image[pos : pos + limit - addr])
        code = parts[name]
        data[pos : pos + len(code)] = code
        info[name] = dict(
            address=hex(addr), offset=hex(pos), size=len(code), capacity=limit - addr, sha256=sha(code)
        )
    for pos, word in zip(SLOTS, fine.sampler_checksums(data)):
        data[pos : pos + 8] = fine.checksum_words(word)
    data[STAMP : STAMP + 16] = identity(VERSION, data, peer)
    verify_link(data, peer, VERSION)
    return bytes(data), peer, info
