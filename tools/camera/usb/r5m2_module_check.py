"""Guarded original K494 module load and ROM metadata checkpoint.

Exact events and original payload only. No ROM writes, boot changes, property
setters, media operations, or SaveFromImage calls are allowed in this checkpoint.
"""
import argparse
import datetime
import hashlib
import json
import os
import threading
from pathlib import Path
from wpd_factory import Factory, open_camera, ole, EXT
from r5m2_service_check import encode, Journal

ROOT = Path(__file__).resolve().parent.parent
PAYLOAD = Path(__file__).resolve().parent / 'K494.original.bin'
EXPECTED_HASH = '3c1d90bbfeddbfc83aa46957d2f0a36fa4373df2b740121d79c0dd86dd70c565'
EVENTS = {
    'FA_AllActivate': (), 'IsFactoryMode': (),
    'TerminateAdjustmentSystem': (), 'InitializeAdjustmentSystem': (),
    'GetFromCountOfRom': (),
}


class ModuleCheck(Factory):
    def __init__(self, device, log, payload):
        super().__init__(device, log)
        if len(payload) != 944704 or hashlib.sha256(payload).hexdigest() != EXPECTED_HASH:
            raise ValueError('K494 original payload verification failed')
        self.payload = payload
        self.upload_body = b'FAEXE\0'.ljust(64, b'\0') + payload
    def command(self, command, fields):
        self.log.append({'stage_begin': command})
        return super().command(command, fields)
    def allowed_packet(self, opcode, data, params):
        allowed = opcode == 0x905c and not params and data in [encode('saitamatch', [v]) for v in ('gunmafukaya', 479572, 2564816)]
        if opcode == 0x9052 and params == (0, 0):
            packets = [encode(n, a) for n, a in EVENTS.items()]
            packets += [encode('GetFromDataSize', [i]) for i in (1, 2, 3)]
            allowed = data in packets
        if opcode == 0x905a:
            allowed = params == (0, len(self.payload)) and data == self.upload_body
        return allowed
    def data_out(self, opcode, data, params=()):
        if not self.allowed_packet(opcode, data, params):
            raise ValueError('Packet is outside the exact module-check allowlist')
        item = {'operation': hex(opcode), 'parameters': list(params), 'data_length': len(data)}
        if len(data) < 1024:
            item['data_hex'] = data.hex()
        else:
            item.update({'data_sha256': hashlib.sha256(data).hexdigest(), 'payload_sha256': hashlib.sha256(self.payload).hexdigest()})
        self.log.append(item)
        r = self.command(14, [(1001, 'u32', opcode), (1002, 'params', params), (1007, 'u64', len(data))])
        context = r.get(EXT + ':1006')
        if not context:
            raise RuntimeError('Missing transfer context')
        block = min(r.get(EXT + ':1013', 262144), 262144)
        if block <= 0:
            raise RuntimeError('Invalid transfer block size')
        for offset in range(0, len(data), block):
            chunk = data[offset:offset + block]
            r = self.command(16, [(1006, 'str', context), (1010, 'u32', len(chunk)), (1012, 'bytes', chunk)])
            if r.get(EXT + ':1011') != len(chunk):
                raise RuntimeError('Short write; no further device commands sent')
        r = self.command(17, [(1006, 'str', context)])
        if r.get(EXT + ':1003') != 0x2001:
            raise RuntimeError('Unexpected PTP result: ' + repr(r))
        return r
    def event(self, name, args=(), expected=None):
        print('Event:', name, list(args), flush=True)
        r = self.data_out(0x9052, encode(name, args), (0, 0))
        params = r.get(EXT + ':1004', [])
        self.log.append({'event': name, 'args': list(args), 'return_parameters': params})
        print('Return:', params, flush=True)
        if len(params) != 1:
            raise RuntimeError('Expected one scalar return parameter')
        if expected is not None and params[0] not in expected:
            raise RuntimeError('Unexpected event return; no further requests sent')
        return params[0]
    def no_data(self, opcode):
        if opcode != 0x905d:
            raise ValueError('Only service termination allowed')
        r = super().no_data(opcode)
        if r.get(EXT + ':1003') != 0x2001:
            raise RuntimeError('Service termination failed')
        return r

