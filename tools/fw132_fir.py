"""Extract only V7.3.1 build inputs from the exact EOS R5 Mark II 1.3.2 FIR.

All work is on the host computer. Plaintext firmware segments stay in memory.
"""
from pathlib import Path
import hashlib
import struct

from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes


FIR_SHA256 = "1992d085a6eae7413731659775b762b926e1fa07cb40059dcfec396a30207e4f"
FIR_SIZE = 261348560
MODEL = 0x80000496

# Version-bound AES keys established by local analysis of the official updater.
# This file contains no firmware image or camera write path.
AES_KEYS = {0: bytes.fromhex("ee7f25e6cd4f74b52a641cb9c41b54d1"), 2: bytes.fromhex("553eaf71aaa59ca3dc06fc102fbebb11")}
TARGETS = {
    0: (0xe0500000, 44463200, "0502431b2839edf98daf5094bc7c484c53beb7178c85fc7bf2d38702194f0019"),
    2: (0xe0100000, 13169808, "1f44602e16ee94755f96e4aa2d18d9d6b972975deafdc3db9db645e8da52af31"),
}


def digest_file(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def _read_at(stream, offset, length, end):
    if offset < 0 or length < 0 or offset + length > end:
        raise ValueError("Invalid FIR part bounds")
    stream.seek(offset)
    value = stream.read(length)
    if len(value) != length:
        raise ValueError("Truncated FIR part")
    return value


def _body(stream, base, part_size, body_offset, key):
    end = base + part_size
    envelope = _read_at(stream, base + body_offset, 16, end)
    if struct.unpack_from("<I", envelope)[0] != 16:
        raise ValueError("Unexpected firmware envelope")
    block = base + body_offset + 16
    header = _read_at(stream, block, 32, end)
    cipher_size, plain_size = struct.unpack_from("<2I", header)
    iv = header[8:24]
    if cipher_size % 16 or plain_size > cipher_size or block + 32 + cipher_size > end:
        raise ValueError("Invalid encrypted body length")
    if int.from_bytes(iv[12:], "big") + cipher_size // 16 > 2**32:
        raise ValueError("FIR counter overflow")
    ciphertext = _read_at(stream, block + 32, cipher_size, end)
    decryptor = Cipher(algorithms.AES(key), modes.CTR(iv)).decryptor()
    plain = decryptor.update(ciphertext) + decryptor.finalize()
    if len(plain) != cipher_size:
        raise ValueError("Incomplete FIR decryption")
    return plain


def _segment(body, target, size, expected):
    stored = struct.unpack_from("<I", body)[0]
    if stored != (~sum(body[4:])) & 0xffffffff:
        raise ValueError("FIR plaintext checksum mismatch")
    count, table, stride, _ = struct.unpack_from("<4I", body, 0x10)
    if stride != 24 or count > 256 or table + count * stride > len(body):
        raise ValueError("Invalid FIR segment table")
    matches = []
    for index in range(count):
        _, _, start, length, address, _ = struct.unpack_from("<6I", body, table + index * stride)
        if start < table + count * stride or start + length > len(body):
            raise ValueError("Invalid FIR segment range")
        if address == target and length == size:
            matches.append(body[start:start + length])
    if len(matches) != 1 or hashlib.sha256(matches[0]).hexdigest() != expected:
        raise ValueError("FW132 processor segment mismatch")
    return matches[0]


def extract(path):
    """Return exact Main and Diva bytes from one user-supplied official FIR."""
    path = Path(path)
    if path.stat().st_size != FIR_SIZE or digest_file(path) != FIR_SHA256:
        raise ValueError("需要原版 R5 Mark II 1.3.2 的 R5213200.FIR，当前文件校验不符。")
    result = {}
    with path.open("rb") as stream:
        header = _read_at(stream, 0, 0x50, FIR_SIZE)
        if struct.unpack_from("<I", header, 4)[0] != 3 or struct.unpack_from("<I", header, 0x10)[0] != MODEL:
            raise ValueError("Unknown FIR layout")
        offsets = struct.unpack_from("<3I", header, 0x30)
        for part in TARGETS:
            base = offsets[part]
            if base < 0x50 or base + 0x100 > FIR_SIZE:
                raise ValueError("Invalid FIR part offset")
            fields = struct.unpack("<6I", _read_at(stream, base + 0x24, 24, FIR_SIZE))
            body_offset, part_size = fields[3], fields[5]
            if part_size < body_offset + 48 or base + part_size > FIR_SIZE:
                raise ValueError("Invalid FIR part size")
            plain = _body(stream, base, part_size, body_offset, AES_KEYS[part])
            result[part] = _segment(plain, *TARGETS[part])
    return result[0], result[2]
