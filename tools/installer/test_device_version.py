"""No WPD driver, USB connection or camera needed for these tests."""
import ctypes as C
import sys
from types import SimpleNamespace
import unittest
from unittest.mock import patch

if __package__:
    from . import device_version as version
else:
    import device_version as version


class Key(C.Structure):
    _fields_ = [("guid", C.c_char_p), ("pid", C.c_uint32)]

    def __init__(self, guid, pid):
        super().__init__(guid.encode(), pid)


class VersionTests(unittest.TestCase):
    def setUp(self):
        self.ids = ["mock-device"]
        self.model = "Canon EOS R5m2"
        self.firmware = "3-1.3.2"
        self.fail = None
        self.calls = []
        self.keys = []
        self.live = []
        test = self

        class Interface:
            def __init__(self, p):
                self.p = p.value if isinstance(p, C.c_void_p) else p

            def __enter__(self):
                test.live.append(self.p)
                return self

            def __exit__(self, *_):
                test.assertEqual(test.live.pop(), self.p)

            def call(self, slot, types, *args):
                test.calls.append((self.p, slot))
                if test.fail == (self.p, slot):
                    raise OSError("private details " + test.ids[0])
                if self.p == "keys":
                    test.assertEqual(slot, 5)
                    key = C.cast(args[0], C.POINTER(Key)).contents
                    test.keys.append((key.guid.decode(), key.pid))
                elif self.p == "device" and slot == 3:
                    test.assertEqual(args, (test.ids[0], "client"))
                elif self.p == "device" and slot == 8:
                    test.assertEqual(args, ())
                else:
                    target = {("device", 5): 10, (10, 4): 11, (11, 5): 12}[self.p, slot]
                    if self.p == 11:
                        test.assertEqual(args[:2], ("DEVICE","keys"))
                    C.cast(args[-1], C.POINTER(C.c_void_p))[0] = target

            def setstr(self, key, value):
                test.assertEqual((self.p, key.pid), ("client", 2))

            def set32(self, key, value):
                test.assertEqual((self.p, key.pid, value), ("client", 9, 0x80000000))

            def get(self, key):
                test.assertEqual(self.p, 12)
                return {8:test.model, 3:test.firmware}[key.pid]

        def init(*_):
            self.live.append("COM")

        def uninit():
            self.assertEqual(self.live.pop(), "COM")

        wpd = SimpleNamespace(
            P=C.c_void_p, COM=Interface, Values=Interface, KEY=Key, CLIENT="client-key",
            values=lambda: Interface("client"),
            create=lambda *args: Interface({version.PORTABLE_DEVICE:"device", version.KEY_COLLECTION:"keys"}[args]),
            ole=SimpleNamespace(CoInitializeEx=init, CoUninitialize=uninit))
        self.enterContext(patch.dict(sys.modules, {
            "wpd_probe":wpd, "wpd_factory":SimpleNamespace(device_ids=lambda:self.ids)
        }))

    def tearDown(self):
        self.assertEqual(self.live, [])

    def test_real_wpd_format_and_key_selection(self):
        self.assertEqual(version.read_version("mock-device"),
                         dict(device="mock-device", model="Canon EOS R5 Mark II",
                              version="1.3.2", compatible=True))
        self.assertEqual(self.keys, [(version.DEVICE_PROPERTIES, 8), (version.DEVICE_PROPERTIES, 3)])
        self.assertEqual(self.calls[-1], ("device", 8))
        self.model, self.firmware = "Canon EOS R5 Mark II", "1.3.2"
        self.assertTrue(version.read_version()["compatible"])
        self.firmware = "3-1.1.1"
        result = version.read_version()
        self.assertFalse(result["compatible"])
        self.assertEqual(result["version"], "1.1.1")

    def test_missing_or_ambiguous_version_and_model(self):
        for invalid in ("", "  ", "ver 1.3.2 or 1.3.1", "3-1.3.2a", "1.3.2.0", "1.3", None, 123):
            self.firmware = invalid
            with self.assertRaisesRegex(ValueError, "版本"):
                version.read_version()
            self.assertEqual(self.calls[-1], ("device", 8))
        self.firmware = "1.3.2"
        for invalid in ("", None, "Canon EOS R5", "Canon EOS R5 Mark II other"):
            self.model = invalid
            with self.assertRaisesRegex(ValueError, "机型"):
                version.read_version()

    def test_io_error_closes_open_session_only(self):
        for step in (("device", 3), ("device", 5), (11, 5), ("device", 8)):
            self.calls.clear()
            self.fail = step
            with self.assertRaisesRegex(RuntimeError, "USB") as error:
                version.read_version()
            self.assertNotIn(self.ids[0], str(error.exception))
            self.assertEqual(self.calls.count(("device", 8)), 0 if step == ("device",3) else 1)

    def test_no_device_multiple_and_swap_rejected_before_open(self):
        for ids in ([], ["one","two"], ["wrong"]):
            self.ids = ids
            with self.assertRaises(RuntimeError):
                version.read_version("mock-device")
            self.assertFalse(self.calls)


if __name__ == "__main__":
    unittest.main()
