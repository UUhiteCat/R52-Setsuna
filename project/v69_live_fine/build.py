"""Shared checksum and word encoders for live display and release validation."""
import struct


def word(value):
    return struct.pack('<I', value)


def page_hash(page):
    value = 2166136261
    for (item,) in struct.iter_unpack('<I', page):
        value = ((value ^ item) * 16777619) & 0xffffffff
    return word(value)


def sampler_checksums(image):
    items = memoryview(image)[0x2000:0x48000]
    total = rolling = 0
    for i, (item,) in enumerate(struct.iter_unpack('<I', items)):
        total = (total + item) & 0xffffffff
        rolling = (((rolling >> 5) | (rolling << 27)) ^ (item + len(items)//4 - i)) & 0xffffffff
    return (total, rolling)


def checksum_words(value):
    return struct.pack('<II', 0x52800004 | ((value & 65535) << 5),
                       0x72a00004 | ((value >> 16) << 5))
