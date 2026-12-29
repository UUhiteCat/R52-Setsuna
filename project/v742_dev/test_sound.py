"""Exercise the linked AArch64 sound code against an in-memory card and player.

Run python project/v742_dev/test_sound.py dist/dev with the unicorn package installed.
No firmware or host filesystem call is executed by the emulated camera.
"""
import json
import struct
import sys
import unittest
from pathlib import Path

from unicorn import Uc, UC_ARCH_ARM64, UC_HOOK_CODE, UC_MODE_ARM
from unicorn.arm64_const import UC_ARM64_REG_LR, UC_ARM64_REG_PC, UC_ARM64_REG_SP, UC_ARM64_REG_X0

OUT = Path("dist/dev")
ROOT = "A:/CFG/SOUND/"
CONFIG = "A:/CFG/SOUND.CFG"
TABLE, STOCK = 0x510000, 0x511000
SLOT = TABLE + 3 * 32
CANON = b"\x4a\x00" * 2700


def wav(sample=123, frames=3000, rate=24000):
    data = struct.pack("<h", sample) * frames
    return struct.pack("<4sI8sIHHIIHH4sI", b"RIFF", len(data) + 36, b"WAVEfmt ", 16, 1, 1,
                       rate, rate * 2, 2, 16, b"data", len(data)) + data


class Camera:
    def __init__(self, out, files=None, drive="A"):
        self.u = Uc(UC_ARCH_ARM64, UC_MODE_ARM)
        self.u.mem_map(0x10000, 0xAF0000)
        self.u.mem_map(0xE0000000, 0x2000000)
        self.symbols = json.loads((out / "slim.json").read_bytes())["symbols"]
        image = (out / "card-root/AUTOEXEC.BIN").read_bytes()
        for address, offset, size in [
            (0x3AF790, 0x148000, 0x50000), (0x400000, 0x40000, 0x8000),
            (0x770000, 0xA8000, 0x8000), (0x780000, 0x88000, 0x5000),
            (0x7A0000, 0xB4000, 0x8000), (0x7B0000, 0x140000, 0x8000),
        ]:
            self.write(address, image[offset:offset+size])
        self.write(0x3DF7E0 + 20, struct.pack("<I", ord(drive)))
        self.write(0x27AF10, struct.pack("<Q", TABLE))
        self.write(SLOT, struct.pack("<QQIII", STOCK, len(CANON), 24, 16, 1))
        self.write(STOCK, CANON)
        self.files = {} if files is None else files
        self.fd = {}
        self.attrs = {}
        self.dir = iter(())
        self.heap, self.buffers = 0x900000, {}
        self.readonly = self.oom = False
        self.ticks = 0
        self.hooks = {}
        for addr, callback in {
            0x3DF2A0: lambda *_: 77,
            0xE115DFE0: self._open, 0xE115E0A0: self._create, 0xE115E160: self._close,
            0xE115E2B0: self._read, 0xE115E4B0: self._write, 0xE115E6A0: self._remove,
            0xE115E760: self._seek, 0xE115EA50: self._first, 0xE115EB70: self._next,
            0xE115EC40: lambda *_: 0, 0xE144BA00: self._alloc, 0xE144BA20: self._free,
        }.items():
            self.stub(addr, callback)

    def write(self, address, data):
        self.u.mem_write(address, bytes(data))

    def read(self, address, count):
        return bytes(self.u.mem_read(address, count))

    def cstring(self, address):
        return self.read(address, 256).split(b"\0", 1)[0]

    def stub(self, address, callback):
        def invoke(u, pc, *_):
            args = [u.reg_read(UC_ARM64_REG_X0 + i) for i in range(4)]
            u.reg_write(UC_ARM64_REG_X0, self.hooks[pc](*args) or 0)

        if address not in self.hooks:
            self.write(address, bytes.fromhex("c0035fd6"))  # ret
            self.u.hook_add(UC_HOOK_CODE, invoke, begin=address, end=address)
        self.hooks[address] = callback

    def call(self, target, *args):
        address = self.symbols[target] if isinstance(target, str) else target
        for i, arg in enumerate(args):
            self.u.reg_write(UC_ARM64_REG_X0 + i, arg)
        self.u.reg_write(UC_ARM64_REG_SP, 0xB00000)
        self.u.reg_write(UC_ARM64_REG_LR, 0x10000)
        self.u.emu_start(address, 0x10000, count=10000000)
        assert self.u.reg_read(UC_ARM64_REG_PC) == 0x10000, target
        assert self.u.reg_read(UC_ARM64_REG_SP) == 0xB00000, target
        return self.u.reg_read(UC_ARM64_REG_X0)

    def tick(self):
        self.ticks += 1
        assert self.call("sound_tick", 0, self.ticks * 100) == 77
        assert not self.fd

    def slot(self):
        return struct.unpack("<QQ", self.read(SLOT, 16))

    def _alloc(self, size, *_):
        if self.oom:
            return 0
        addr = self.heap
        self.heap += (size + 15) & ~15
        assert self.heap < 0xAF0000
        self.write(addr, b"\xAA" * size)
        self.buffers[addr] = size
        return addr

    def _free(self, address, *_):
        self.write(address, b"\xDD" * self.buffers.pop(address))

    def _first(self, address, entry, *_):
        folder = self.cstring(address).decode()
        self.dir = (f for f in self.files if f.startswith(folder) and "/" not in f[len(folder):])
        return 0 if self._next(2, entry) else 2

    def _next(self, handle, entry, *_):
        name = next(self.dir, None)
        if name is None:
            return 1
        raw = name.split("/")[-1].encode()
        self.write(entry, struct.pack("<H30x104s", self.attrs.get(name, 0), raw))
        return 0

    def _open(self, address, *_):
        name = self.cstring(address).decode()
        if name not in self.files:
            return -1
        fd = 3 + len(self.fd)
        self.fd[fd] = [name, 0]
        return fd

    def _close(self, fd, *_):
        del self.fd[fd]
        return 0

    def _create(self, address, *_):
        if self.readonly:
            return -1
        self.files[self.cstring(address).decode()] = b""
        return self._open(address)

    def _remove(self, address, *_):
        if self.readonly:
            return -1
        del self.files[self.cstring(address).decode()]
        return 0

    def _seek(self, fd, pos, origin, *_):
        name, _ = self.fd[fd]
        self.fd[fd][1] = pos + (len(self.files[name]) if origin == 2 else 0)
        return self.fd[fd][1]

    def _read(self, fd, dest, size, *_):
        name, pos = self.fd[fd]
        data = self.files[name][pos:pos+size]
        self.write(dest, data)
        self.fd[fd][1] += len(data)
        return len(data)

    def _write(self, fd, source, size, *_):
        name, _ = self.fd[fd]
        self.files[name] += self.read(source, size)
        return size


class TestSound(unittest.TestCase):
    def test_empty_and_timeout(self):
        c = Camera(OUT)
        self.assertEqual(c.call("sound_count"), 0)
        c.tick()
        self.assertEqual(c.call("sound_count"), 2)
        self.assertEqual(c.call("sound_selected"), 0)
        self.assertEqual(c.slot(), (STOCK, len(CANON)))
        self.assertEqual(c.files, {})
        c = Camera(OUT)
        c.write(0x27AF10, bytes(8))
        for _ in range(31):
            c.tick()
        self.assertEqual(c.call("sound_status"), 2)
        self.assertEqual(c.call("sound_count"), 0)

    def test_switch_and_reboot(self):
        files = {ROOT + "long.WAV": wav(11, 48000), ROOT + "tiny.wav": wav(22, 120)}
        c = Camera(OUT, files)
        c.tick()
        self.assertEqual(c.slot(), (STOCK, 5400))  # multiple WAVs, no default
        c.call("sound_select", 2)
        self.assertEqual(c.call("sound_status"), 1)
        self.assertEqual(c.call("sound_selected"), 2)
        self.assertNotIn(CONFIG, files)
        c.tick()
        large, n = c.slot()
        self.assertEqual(n, 5400)
        c.tick()
        self.assertEqual(c.slot(), (large, 96000))
        c.call("sound_select", 3)
        c.tick()
        short, n = c.slot()
        self.assertEqual(n, 96000)
        self.assertEqual(c.read(short, n), b"\x16\0" * 120 + bytes(n - 240))
        c.tick()
        self.assertEqual(c.slot(), (short, 5400))
        self.assertEqual(c.read(large, 96000), b"\x0b\0" * 48000)
        self.assertEqual(files[CONFIG].split(b"\0")[0], b"tiny.wav")
        files[ROOT + "added.wav"] = wav()
        reboot = Camera(OUT, files)
        reboot.tick()
        reboot.tick()
        self.assertEqual(reboot.call("sound_selected"), 4)  # persisted by name
        c.oom = True
        for index in [1, 2, 3] * 5 + [1]:
            c.call("sound_select", index)
            c.tick()
            c.tick()
            self.assertEqual(c.call("sound_status"), 0)
        self.assertEqual(len(c.buffers), 4)
        self.assertEqual(c.read(c.slot()[0], 96000), CANON + bytes(96000 - 5400))
        self.assertEqual(files[CONFIG].split(b"\0")[0], b"CANON")

    def test_order_and_automatic_on_card_b(self):
        folder = "B:/CFG/SOUND/"
        names = [".hidden.wav", "ignore.wav", "a:b.wav", "dir.wav", "a.mp3", "n" * 100 + ".wav"]
        names += [f"{x}.WAV" for x in reversed(range(9))] + ["shutter.WaV"]
        c = Camera(OUT, {folder + n: wav() for n in names}, "B")
        c.attrs = {folder + "ignore.wav": 2, folder + "dir.wav": 16}
        c.tick()
        c.tick()
        self.assertEqual(c.call("sound_count"), 10)
        self.assertEqual([c.cstring(c.call("sound_name", i)) for i in range(2, 10)],
                         [b"shutter.WaV"] + [f"{x}.WAV".encode() for x in range(7)])
        self.assertEqual(c.slot()[1], 6000)
        c.call("sound_select", 8)
        c.tick()
        c.tick()
        self.assertEqual(c.files["B:/CFG/SOUND.CFG"].split(b"\0")[0], b"5.WAV")

    def test_bad_file_and_readonly(self):
        files = {ROOT + "a.wav": b"invalid", ROOT + "b.wav": wav(), ROOT + "c.wav": wav(frames=48001)}
        c = Camera(OUT, files)
        c.tick()
        c.call("sound_select", 99)
        self.assertEqual(c.call("sound_selected"), 0)
        for index in [2, 4]:
            c.call("sound_select", index)
            c.tick()
            self.assertEqual(c.call("sound_status"), 2)
            self.assertEqual(c.call("sound_selected"), 0)
            self.assertEqual(c.slot(), (STOCK, 5400))
            self.assertNotIn(CONFIG, files)
        c.readonly = True
        c.call("sound_select", 3)
        c.tick()
        c.tick()
        self.assertEqual(c.call("sound_status"), 3)
        self.assertEqual(c.call("sound_selected"), 3)
        c.readonly = False
        c.call("sound_select", 3)
        c.tick()
        self.assertEqual(c.call("sound_status"), 0)
        self.assertEqual(files[CONFIG].split(b"\0")[0], b"b.wav")

    def test_missing_saved_sound_and_low_memory(self):
        files = {ROOT + "one.wav": wav(), CONFIG: b"gone.wav".ljust(104, b"\0")}
        c = Camera(OUT, files)
        c.tick()
        self.assertEqual(c.call("sound_selected"), 1)
        self.assertEqual(c.slot(), (STOCK, 5400))
        c.oom = True
        c.call("sound_select", 2)
        c.tick()
        self.assertEqual(c.call("sound_status"), 2)
        self.assertEqual(c.call("sound_selected"), 1)
        self.assertEqual(c.slot(), (STOCK, 5400))
        self.assertEqual(files[CONFIG].split(b"\0")[0], b"gone.wav")
        c.oom = False
        c.call("sound_select", 2)
        c.tick()
        c.tick()
        self.assertEqual(c.call("sound_status"), 0)
        self.assertEqual(files[CONFIG].split(b"\0")[0], b"one.wav")

    def test_pending_request_and_table_change(self):
        c = Camera(OUT, {ROOT + "one.wav": wav()})
        c.tick()
        self.assertEqual(c.call("sound_status"), 1)
        c.call("sound_select", 1)
        c.tick()
        self.assertEqual(c.call("sound_status"), 1)
        c.tick()
        c.tick()
        self.assertEqual(c.call("sound_selected"), 1)
        c.call("sound_select", 0)
        c.tick()
        c.write(SLOT, struct.pack("<Q", STOCK))
        c.tick()
        self.assertEqual(c.call("sound_status"), 2)
        self.assertEqual(c.slot(), (STOCK, 5400))
        self.assertEqual(c.files[CONFIG].split(b"\0")[0], b"CANON")


if __name__ == "__main__":
    if len(sys.argv) > 1 and not sys.argv[1].startswith("-"):
        OUT = Path(sys.argv.pop(1))
    unittest.main()
