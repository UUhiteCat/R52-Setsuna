"""V7.4.0 release checks on a local ZIP. No camera or card access."""

from pathlib import Path
import argparse
import runpy
import struct
import sys
import unittest
import zipfile

if __package__:
    from .verify_v740 import verify, verify_startup
else:
    from verify_v740 import verify, verify_startup

ARCHIVE = Path(__file__).resolve().parents[1] / "dist/V7.4.0/R52_V7_4_0_FW132.zip"


class Release(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        if not ARCHIVE.is_file():
            raise unittest.SkipTest("Build the V7.4.0 archive first")
        with zipfile.ZipFile(ARCHIVE) as z:
            cls.main = z.read("AUTOEXEC.BIN")
            cls.peer = z.read("S1_AUTOEXEC.BIN")

    def test_complete_kit(self):
        verify(ARCHIVE)

    def test_hq_and_ui(self):
        for pos, reason in (
            (0x47B08, "HQ payload"),
            (0x47B40, "HQ payload"),
            (0x47C50, "HQ payload"),
            (0x2C7A8, "colour page"),
            (0x147228, "volume stamp"),
            (0x178030, "volume stamp"),
        ):
            with self.subTest(offset=hex(pos)):
                image = bytearray(self.main)
                image[pos] ^= 1
                with self.assertRaisesRegex(ValueError, reason):
                    verify_startup(image, self.peer)

    def test_binned_banks(self):
        image = bytearray(self.main)
        image[0xC1000] ^= 1
        with self.assertRaisesRegex(ValueError, "Binned banks"):
            verify_startup(image, self.peer)
        image[0x101000] ^= 1
        with self.assertRaisesRegex(ValueError, "Binned payload"):
            verify_startup(image, self.peer)

    def test_peer_and_pair(self):
        for pos in (0x2200, 0x4200, 0x1D66, 0x1D74, 0x1DDC, 0x1DEA, 0x6DAA, 0x9940):
            with self.subTest(offset=hex(pos)):
                peer = bytearray(self.peer)
                peer[pos] ^= 1
                with self.assertRaises(ValueError):
                    verify_startup(self.main, peer)

    def test_cr3_components(self):
        for pos in (0x4320, 0x4E00, 0x5840, 0x5D10, 0x7D74, 0xB732):
            with self.subTest(peer=hex(pos)):
                peer = bytearray(self.peer)
                peer[pos] ^= 1
                with self.assertRaises(ValueError):
                    verify_startup(self.main, peer)
        for pos in (0xBAB00, 0x148000 + 0x3CCC00 - 0x3AF790, 0x148000 + 0x3CED40 - 0x3AF790):
            with self.subTest(main=hex(pos)):
                main = bytearray(self.main)
                main[pos] ^= 1
                with self.assertRaisesRegex(ValueError, "volume stamp"):
                    verify_startup(main, self.peer)

    def test_dgo_recipe_table(self):
        recipe = Path(__file__).resolve().parents[1] / "project/v740/dgo_b3/recipe.py"
        expected = runpy.run_path(str(recipe))["canon_recipe"]
        fixed = self.peer[0x5D10:0x5E00]
        where = self.peer[0x5E00:0x5E3C]
        self.assertEqual(len(set(where)), 60)
        for n in range(1, 10):
            out = bytearray(680)
            for i, slot in enumerate(where):
                out[4 * slot : 4 * slot + 4] = fixed[4 * i : 4 * i + 4]
            start = 0x5E3C + 16 * (n - 1)
            out[180:196] = out[580:596] = self.peer[start : start + 16]
            self.assertEqual(out, expected(n))

    def test_slim_dgo_map(self):
        offset = 0x148000 + 0x3CC840 - 0x3AF790
        records = list(struct.iter_unpack("<3Q", self.main[offset : offset + 33 * 24]))
        pages = {row[0] for row in records[:15]}
        sites = {row[0] for row in records[15:]}
        self.assertEqual((len(pages), len(sites)), (15, 18))
        self.assertTrue(all((site & ~4095) in pages for site in sites))
        self.assertIn(0xE0E64410, sites)
        self.assertNotIn(0xE0EA2E64, sites)

    def test_truncated_files(self):
        for main, peer in ((self.main[:-1], self.peer), (self.main, self.peer[:-1])):
            with self.assertRaisesRegex(ValueError, "file size"):
                verify_startup(main, peer)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(add_help=False)
    parser.add_argument("--archive", type=Path, default=ARCHIVE)
    args, rest = parser.parse_known_args()
    ARCHIVE = args.archive
    if not ARCHIVE.is_file():
        parser.error(f"Archive not found: {ARCHIVE}")
    unittest.main(argv=[sys.argv[0], *rest])
