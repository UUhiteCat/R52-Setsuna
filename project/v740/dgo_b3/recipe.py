"""Generate sparse in-memory DPP recipe constants for the nine supported exposure steps."""

import struct
from struct import pack


def require(value, message):
    if not value:
        raise ValueError(message)


def canon_recipe(thirds):
    """One DR4 directory. Separate consumers read the basic and style curves.
    The Standard style defaults and starting white point are from DPP 4.22.10
    for Camera Standard. No user file or saved camera profile is required.
    """
    require(isinstance(thirds, int) and 1 <= thirds <= 9, "invalid DGO exposure")
    gain = 2.0 ** (thirds / 3)
    g = [14.0, 0.0, 20630.797096898492 / gain, 1200.0 / gain, 0.0, 16383.0]
    basic = pack("<11d", *g, 2.0, 0.0, 0.0, 16383.0, 16383.0) + bytes(28 * 8)
    style = pack("<II16d", 0xFFFFFFFF, 0, 0.0, 0.0, 0.0, 0.0, 4.0, 2.0, 3.0, 4.0, 0.0, 0.0, *g)
    # Versions, field count and total length of the directory after its header.
    dr = pack("<4s8I", b"IIII", 0x40004, 7, 0x80000496, 3, 4, 5, 2, 504)
    dr += pack("<7I", 0x20302, 38, 1, 1, 1, 92, len(basic))
    dr += pack("<7I", 0x20A00, 255, 1, 1, 1, 92 + len(basic), len(style))
    dr += basic + style
    require(len(dr) == 540, "DR4 size")
    tag = b"CANON OPTIONAL DATA\x00"
    payload = pack(">III", 0xFFFF00F7, len(dr) + 8, len(dr)) + dr + bytes(4)
    cnop = tag + pack(">II", 65536, len(payload)) + payload
    cnop += tag + pack(">I", len(payload)) + bytes(38) + b"\xff\xd9"
    uid = bytes.fromhex("210f1687914911e4811100242131fce4")
    box = pack(">I4s16sI4s", 32 + len(cnop), b"uuid", uid, 8 + len(cnop), b"CNOP") + cnop
    require(len(box) == 680, "CNOP size")
    return box


def gen(path):
    base = bytearray(canon_recipe(9))
    base[180:196] = base[580:596] = bytes(16)
    words = struct.unpack("<170I", base)

    def fmt(values):
        return ",".join(map(hex, values))

    a = "static const byte where[]={" + fmt([i for i, v in enumerate(words) if v]) + "};\n"
    a += "static const u fixed[]={" + fmt([i for i in words if i]) + "};\n"
    a += (
        "static const byte gain[9][16]={"
        + ",".join("{" + fmt(canon_recipe(n)[180:196]) + "}" for n in range(1, 10))
        + "};\n"
    )
    path.write_bytes(a.encode())
