"""Slim4 S1 installer bindings, also usable in the stdlib-only ZIP verifier."""
from functools import reduce
from operator import xor
import struct

# (module, final file offset, installer MOVW/MOVT fields for sum and XOR).
MODULES = (('getters', 0x2200, (0x1d66, 0x1d74)),
           ('repair', 0x4200, (0x1ddc, 0x1dea)))

def load_r0(value):
    """Thumb-2 MOVW/MOVT r0, as used by the project's existing S1 installer."""
    def half(op, imm):
        return struct.pack('<HH', op | ((imm >> 1) & 0x400) | ((imm >> 12) & 15),
                           ((imm & 0x700) << 4) | (imm & 0xff))
    return half(0xf240, value & 0xffff) + half(0xf2c0, value >> 16)

def bindings(peer):
    if len(peer) != 0xc800:
        raise ValueError('Wrong S1 image length')
    for name, start, fields in MODULES:
        words = struct.unpack_from('<2048I', peer, start)
        values = sum(words) & 0xffffffff, reduce(xor, words)
        for offset, value in zip(fields, values):
            yield name, offset, load_r0(value)

def verify(peer):
    for name, offset, expected in bindings(peer):
        if peer[offset:offset+8] != expected:
            raise ValueError(f'Outdated S1 {name} integrity field at {offset:#x}')
