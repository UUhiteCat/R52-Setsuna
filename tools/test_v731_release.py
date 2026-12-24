"""Offline regression of the C3 Slim bundle and both S1 integrity fields."""
from pathlib import Path
import sys
import unittest
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT/'tools'))
from verify_v731 import verify, verify_startup

ARCHIVE = ROOT/'dist/FINE-Icons-C3-Slim/R52_V7_3_1_FW132.zip'


class Release(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with zipfile.ZipFile(ARCHIVE) as z:
            cls.main = z.read('AUTOEXEC.BIN')
            cls.peer = z.read('S1_AUTOEXEC.BIN')

    def test_complete_kit(self):
        verify(ARCHIVE)

    def test_reject_stale_component_or_installer(self):
        # The retired S1 observer falls *inside* the checked repair module.
        for pos in (0x2200, 0x4200, 0x5f00, 0x60c0, 0x1d66, 0x1d74, 0x1ddc, 0x1dea):
            with self.subTest(offset=hex(pos)):
                changed = bytearray(self.peer)
                changed[pos] ^= 1
                with self.assertRaisesRegex(ValueError, 'Outdated S1'):
                    verify_startup(self.main, changed)

    def test_fine_components(self):
        for pos, reason in ((0x2c7a8,'colour page'), (0xab828,'colour page'),
                            (0x350d0,'HQ payload'), (0xb8a7c,'volume stamp')):
            with self.subTest(pos=hex(pos)):
                changed = bytearray(self.main)
                changed[pos] ^= 1
                with self.assertRaisesRegex(ValueError, reason):
                    verify_startup(changed, self.peer)

    def test_icon_pair(self):
        # Every live display and thumbnail component contributes to the pair identity.
        for stream, locations in (('main', (0x16c064, 0xba400, 0xbaa00, 0xb8aa0)),
                                  ('s1', (0x9940, 0x9980, 0xb730, 0xbae0, 0x7cf4, 0x7d74))):
            for offset in locations:
                with self.subTest(stream=stream, offset=hex(offset)):
                    main, peer = bytearray(self.main), bytearray(self.peer)
                    target = main if stream == 'main' else peer
                    target[offset] ^= 1
                    with self.assertRaisesRegex(ValueError, 'volume stamp'):
                        verify_startup(main, peer)

    def test_reject_stale_pair(self):
        changed = bytearray(self.main)
        changed[0x178030] ^= 1
        with self.assertRaisesRegex(ValueError, 'volume stamp'):
            verify_startup(changed, self.peer)


if __name__ == '__main__':
    unittest.main()
