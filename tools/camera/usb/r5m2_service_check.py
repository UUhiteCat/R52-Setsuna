"""Narrow service-handshake checkpoint, reconstructed offline from EVE/LST.

Two exact prerequisite events may be enabled. No FAEXE, memory upload, or
card operations are permitted.
"""
import argparse
import datetime
import json
import os
import struct
import threading
from pathlib import Path
from wpd_factory import Factory, open_camera, ole, EXT


def encode(name, args=()):
    records = []
    strings = []
    for value in args:
        if isinstance(value, int):
            if not 0 <= value <= 0xffffffff:
                raise ValueError('Expected unsigned 32-bit value')
            records.append(struct.pack('<IQII', 2, value, 0, 0))
        elif isinstance(value, str):
            if '\0' in value:
                raise ValueError('Embedded NUL')
            raw = value.encode('ascii') + b'\0'
            index = len(strings) + 1
            records.append(struct.pack('<IQII', 4, 0, index, len(raw)))
            strings.append(struct.pack('<I', index) + raw)
        else:
            raise TypeError(type(value))
    raw = name.encode('ascii') + b'\0' + struct.pack('<I', len(records))
    if records:
        raw += b''.join(records) + struct.pack('<I', len(strings)) + b''.join(strings)
    return raw


class Journal:
    def __init__(self, path):
        self.path = path
        self.lock = threading.Lock()
    def append(self, item):
        with self.lock:
            with self.path.open('a', encoding='utf8') as stream:
                stream.write(json.dumps({'time': datetime.datetime.now().isoformat(), **item}, ensure_ascii=False) + '\n')
                stream.flush()
                os.fsync(stream.fileno())


class ServiceCheck(Factory):
    def command(self, command, fields):
        self.log.append({'stage_begin': command})
        return super().command(command, fields)
    def data_out(self, opcode, data, params=()):
        service_packet = opcode == 0x905c and not params and data in [encode('saitamatch', [v]) for v in ('gunmafukaya', 479572, 2564816)]
        activation_packet = opcode == 0x9052 and params == (0, 0) and data in [encode(v) for v in ('FA_AllActivate', 'DisableWriteDataLogDump')]
        if not (service_packet or activation_packet):
            raise ValueError('Packet is outside the exact service/activation allowlist')
        self.log.append({'operation': hex(opcode), 'parameters': list(params), 'data_hex': data.hex()})
        r = self.command(14, [(1001, 'u32', opcode), (1002, 'params', params), (1007, 'u64', len(data))])
        context = r.get(EXT + ':1006')
        if not context:
            raise RuntimeError('Missing transfer context')
        r = self.command(16, [(1006, 'str', context), (1010, 'u32', len(data)), (1012, 'bytes', data)])
        if r.get(EXT + ':1011') != len(data):
            raise RuntimeError('Short write; abort without further device commands')
        r = self.command(17, [(1006, 'str', context)])
        if r.get(EXT + ':1003') != 0x2001:
            raise RuntimeError('Unexpected PTP result: ' + repr(r))
        return r
    def no_data(self, opcode):
        if opcode != 0x905d:
            raise ValueError('Only service termination allowed')
        r = super().no_data(opcode)
        if r.get(EXT + ':1003') != 0x2001:
            raise RuntimeError('Unexpected termination result: ' + repr(r))
        return r

