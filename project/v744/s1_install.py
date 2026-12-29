"""Build the CRM display metadata RAM overlay from a pinned FW132 S1 image.

Host-only transformation of a card image. Keep all of the original S1 publisher,
its byte checks, cache maintenance, and its existing E03 and E05 page tables.
The new page becomes private before the first allocation from the S1 heap.
"""
import hashlib
import struct

SITE = 0xe033e5b4
VA = SITE & ~4095
PA = 0x211f000
L2 = 0x212c000
SLOT = L2 + 4*((VA >> 12) & 255)
HOOK = 0xae28
PAGES = HOOK + 20
END = PAGES + 7 * 8
PREVIOUS = ((0xe0315000, 0x2128000), (0xe031c000, 0x2129000),
            (0xe037f000, 0x212a000), (0xe05eb000, 0x212b000),
            (0xe0317000, 0x212d000), (0xe0318000, 0x212e000))
# File offset, resident address, exclusive end. The first starts directly
# after the expanded page table. No new early-copy or heap-resident handlers.
WINDOWS = ((END, 0x2121674, 0x2121700), (0xb7b0, 0x2121fb0, 0x2122000),
           (0xb96c, 0x2125f6c, 0x2126000), (0x452c, 0x213e32c, 0x213e400),
           (0x5980, 0x213f780, 0x213f800), (0x99b4, 0x21201b4, 0x2120200))
# The heap initializer runs before allocation. The two guard words and three
# upper-bound checks must follow the same reduced limit. Keep all tests.
EDITS = (
    (0x1960, '40f20001c0f21221', '4ff20001c0f21121'),  # end = 0x211f000
    (0x1acc, '0070e500', '0060e500'),  # 0x12c9024 = heap bytes
    (0x1ad4, 'f0ff1102', 'f0ef1102'),  # 0x12c9010 = end - 16
    (0x1c44, '49f20001c0f21321', '4df20001c0f21121'),  # 8192-byte getter
    (0x1c8a, '49f20001c0f21321', '4df20001c0f21121'),  # 8192-byte repair
    (0x1cd0, '4af20001c0f21321', '4ef20001c0f21121'),  # 4096-byte lookup
    (0xbda0, 'bef1070f', 'bef1080f'),  # compare eight signatures
    (0xbdb4, '41f22863', '41f23c63'),  # pages now start at 0x212163c
    (0xbe6e, 'bef1070f', 'bef1080f'),  # apply up to eight entries
    (0xbe9e, '062a', '072a'),          # seven pages, index 3 is still E05
    (0xc032, '0621', '0721'),          # report seven installed pages
)

def sha(data):
    return hashlib.sha256(data).hexdigest()

def install(peer: bytes, site: int, target: int) -> bytes:
    if site != SITE or site % 4 or not target & 1:
        raise ValueError('Expected aligned C7 CRM site and Thumb entry')
    if not any(a <= (target & ~1) < end for off,a,end in WINDOWS):
        raise ValueError('Target outside the resident copy windows')
    if any(any(peer[off:off+end-a]) for off,a,end in WINDOWS):
        raise ValueError('Overlay would overlap a non-empty resident tail')
    # Expected eight-byte FW132 signature for the on-camera RAM publisher.
    # rsbs.w r1,r4,#-1 / add r5,r0 / movs r0,#0
    original = struct.pack('<4H',0xf1d4,0x31ff,0x4405,0x2000)
    old = b''.join(struct.pack('<II', *p) for p in PREVIOUS)
    if peer[HOOK:HOOK+len(old)] != old or any(peer[HOOK+len(old):END]):
        raise ValueError('Unexpected playback page map or occupied tail')
    result = bytearray(peer)
    # The installer validates each original signature before the first copy.
    # Index 7 uses the aligned eight-byte redirect path, with the LSB of
    # the absolute Thumb target preserved. It is not a function-pointer slot.
    result[HOOK:PAGES] = struct.pack('<IBB10sI', site, 8, 1, original, target)
    result[PAGES:END] = old + struct.pack('<II', VA, PA)
    for pos, before, after in EDITS:
        if result[pos:pos+len(before)//2] != bytes.fromhex(before):
            raise ValueError(f'Unexpected installer instruction at {pos:#x}')
        result[pos:pos+len(before)//2] = bytes.fromhex(after)
    if len(result) != len(peer) or result[END:0xbda0] != peer[END:0xbda0]:
        raise ValueError('Unexpected installer length')
    return bytes(result)
