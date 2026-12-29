"""Exercise the V7.4.2-dev menu through the original GUI entry and card service."""
from pathlib import Path
import struct
import sys
import unittest

if __package__:
    from .test_sound import Camera, CONFIG, ROOT, wav
else:
    from test_sound import Camera, CONFIG, ROOT, wav

OUT = Path("dist/dev")
FRAME, ENTRY, PTR, COUNT, LANG = 0x500000, 0x500400, 0x500800, 0x500808, 0x520000
ROWS, SOUND, LUT, DGO = 0x265140, 0x4C550002, 0x4C550001, 0x4C550004


class MenuTest(unittest.TestCase):
    def setUp(self):
        self.c = Camera(OUT, {ROOT + "click.wav": wav(), ROOT + "bad.wav": b"invalid"})
        self.c.stub(0xE064D8D0, lambda _, widget, p, __: self.titles.append((widget, self.c.cstring(p).decode())))
        self.c.stub(0xE064DD50, lambda _, widget, i, __: self.values.append((widget, i)))
        self.titles, self.values = [], []

    def language(self, code):
        self.c.write(0x255650, struct.pack("<Q", LANG))
        self.c.write(LANG, struct.pack("<Q", LANG + 8))
        self.c.write(LANG + 8 + 0xA58, bytes([code]))

    def dispatch(self, site, *args, phase=0, page=0):
        self.c.write(FRAME, struct.pack("<4Q", *args, *([0] * (4 - len(args)))) + bytes(768))
        self.c.write(ENTRY, struct.pack("<Q", page))
        handled = self.c.call(0x78081C, site, phase, FRAME, ENTRY)
        self.assertEqual(handled, int(phase == 0))
        return struct.unpack("<Q", self.c.read(FRAME + 792, 8))[0]

    def options(self):
        view = self.dispatch(0xE088B9B0, SOUND, 0, PTR, COUNT)
        addr, count = struct.unpack("<QI", self.c.read(PTR, 12))
        self.assertEqual(view, addr)
        result = []
        for i in range(count):
            value, resource, text, icon, pad = struct.unpack("<IIQII", self.c.read(addr + i*24, 24))
            self.assertEqual((value, resource, icon, pad), (i, 0, 0, 0))
            result.append(self.c.cstring(text).decode())
        return result

    def test_rows_and_resource(self):
        for last, page in [(1, 0), (SOUND, 0), (80, 0), (1, 1)]:
            rows = [10, 12, 25, 230, 1, 1, last]
            self.c.write(ROWS, b"".join(struct.pack("<IHH", v, i+9, 0) for i, v in enumerate(rows)))
            self.dispatch(0xE083A630, phase=2, page=page)
            if page == 0:
                rows[4:6] = [LUT, DGO]
                if last == 1:
                    rows[6] = SOUND
            self.assertEqual(list(struct.iter_unpack("<IHH", self.c.read(ROWS, 56))),
                             [(v, i+9, 0) for i, v in enumerate(rows)])
        for func, resource in [(LUT, 241), (DGO, 242), (SOUND, 244)]:
            self.assertEqual(self.dispatch(0xE0839750, func), resource)
            self.assertEqual(self.dispatch(0xE0839620, resource, PTR, 32), 0)
            self.assertEqual(struct.unpack("<I", self.c.read(PTR, 4))[0], func)

    def test_locales_and_long_names(self):
        self.assertEqual(self.options(), ["Loading..."])
        self.c.files[ROOT + "快门" * 10 + ".WAV"] = wav()
        self.c.tick()
        for code, title, first, second in [(12, "电子快门音", "自动", "原声"),
                                           (13, "電子快門音", "自動", "原聲"),
                                           (2, "Electronic shutter sound", "Auto", "Canon")]:
            self.language(code)
            self.dispatch(0xE0838620, 0, 15, SOUND)
            self.assertEqual(self.titles[-1], (15, title))
            names = self.options()
            self.assertEqual(names[:4], [first, second, "bad.wav", "click.wav"])
            self.assertTrue(names[4].startswith("3 快门") and names[4].endswith("..."))
            self.assertLess(len(names[4].encode()), 40)
        self.assertEqual(self.dispatch(0xE088B9B0, SOUND, 0, 0, 0), 0)

    def test_selection_and_failure(self):
        self.language(12)
        self.assertEqual(self.dispatch(0xE083AB40, SOUND, 0), 1)
        self.c.tick()
        self.assertEqual(self.dispatch(0xE083AB40, SOUND, 4), 1)
        self.assertEqual(self.dispatch(0xE083AB40, SOUND, 3), 0)
        self.dispatch(0xE083E240, 0, 15, SOUND)
        self.assertEqual(self.values[-1], (15, 3))
        self.assertNotIn(CONFIG, self.c.files)
        self.c.tick()
        self.c.tick()
        self.assertEqual(self.c.files[CONFIG].split(b"\0")[0], b"click.wav")
        self.assertEqual(self.dispatch(0xE083AB40, SOUND, 2), 0)
        self.c.tick()
        self.dispatch(0xE0838620, 0, 15, SOUND)
        self.assertIn("切换失败", self.titles[-1][1])
        self.dispatch(0xE083E240, 0, 15, SOUND)
        self.assertEqual(self.values[-1], (15, 3))
        self.c.readonly = True
        self.assertEqual(self.dispatch(0xE083AB40, SOUND, 1), 0)
        self.c.tick()
        self.c.tick()
        self.dispatch(0xE0838620, 0, 15, SOUND)
        self.assertIn("未保存", self.titles[-1][1])


if __name__ == "__main__":
    if len(sys.argv) > 1 and not sys.argv[1].startswith("-"):
        OUT = Path(sys.argv.pop(1))
    unittest.main()
