"""Verified FW132 byte ranges for offline builds. No camera or card I/O."""
from pathlib import Path
import hashlib
import json
import struct

MAIN = "0502431b2839edf98daf5094bc7c484c53beb7178c85fc7bf2d38702194f0019"
DIVA = "1f44602e16ee94755f96e4aa2d18d9d6b972975deafdc3db9db645e8da52af31"
SIZES = {MAIN: 44463200, DIVA: 13169808}
NAMES = {MAIN: "main", DIVA: "diva"}
CACHE_SIZE = 282910
CACHE_SHA = "910b99b1254232224a40e84007aa8128b6b8dd8d731f9f4508887dfdd822d0eb"
MAP_SHA = "35bba77eeb84346213d5a9243eaf18f0fc5b28817a0e499ea31c547590cd4708"


def ranges():
    # File offsets and byte counts, merged from a full V7.3.1 source build.
    # Bind both the bytes and their interpretation. The map contains no firmware bytes.
    raw = Path(__file__).with_name("fw132_ranges.json").read_bytes()
    if hashlib.sha256(raw).hexdigest() != MAP_SHA:
        raise ValueError("V7.3.1 firmware range map mismatch")
    layout = json.loads(raw)
    pos = 0
    for segment, name in NAMES.items():
        for start, size in layout[name]:
            yield segment, start, size, pos
            pos += size


def make_cache(main, diva):
    # Only the two complete, exact source segments can seed a new cache.
    for data, expected in ((main, MAIN), (diva, DIVA)):
        if hashlib.sha256(data).hexdigest() != expected:
            raise ValueError(f"FW 1.3.2 的 {NAMES[expected]}.bin 校验失败，请检查版本和文件。")
    images = {MAIN: main, DIVA: diva}
    cache = b"".join(images[k][start:start+size] for k, start, size, _ in ranges())
    check_cache(cache)
    return cache


def check_cache(data):
    if hashlib.sha256(data).hexdigest() != CACHE_SHA:
        raise ValueError("V7.3.1 本地缓存校验失败，请用 --firmware 重新指定原始分段目录。")


class Segment:
    """Expose only the exact source ranges present. Never fill gaps with zeros."""

    def __init__(self, data, expected):
        self.expected = expected
        self.data = data
        if len(data) == SIZES[expected]:
            if hashlib.sha256(data).hexdigest() != expected:
                raise ValueError(f"FW132 {NAMES[expected]} input hash mismatch")
            self.blocks = [(0, len(data), 0)]
        else:
            check_cache(data)
            self.blocks = [(start, start+size, pos) for k, start, size, pos in ranges()
                           if k == expected]

    def __len__(self):
        return SIZES[self.expected]

    def __getitem__(self, key):
        if not isinstance(key, slice) or key.step not in (None, 1):
            raise TypeError("Expected a contiguous firmware slice")
        first = 0 if key.start is None else key.start
        last = len(self) if key.stop is None else key.stop
        for start, end, pos in self.blocks:
            if start <= first < last <= end:
                return self.data[pos + first - start:pos + last - start]
        raise ValueError(f"Missing FW132 {NAMES[self.expected]} range [{first}, {last})")

    def unpack_from(self, fmt, offset):
        return struct.unpack(fmt, self[offset:offset + struct.calcsize(fmt)])


def verified(data, expected=MAIN):
    if isinstance(data, Segment):
        if data.expected != expected:
            raise ValueError("Unexpected FW132 segment")
        return data
    return Segment(data, expected)
