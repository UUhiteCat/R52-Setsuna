"""In-memory Win32 failure injection. No real volume, process launch or filesystem writes."""

import ctypes
import subprocess
import sys
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import Mock, patch

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent)]
import card
import card_boot as boot
import card_files
import windows_volume as win
from check_offline import fixture

bind_signatures = win.bind_win32
GUID = "\\\\?\\Volume{00000000-0000-0000-0000-000000000001}\\"
OTHER = GUID.replace("1}", "2}")
SECTORS = [12, 23, 0, 11]
META = dict(
    disk=8,
    partition=1,
    offset=2048 * 512,
    partition_bytes=4096 * 512,
    disk_bytes=8192 * 512,
    serial="fixture",
    disk_id="fixture-id",
    logical=512,
    physical=4096,
    readonly=False,
)
IDENTITY = {"mode": "usb_exfat", **{k: META[k] for k in card._IDENTITY}}
ORIGINAL = bytes(fixture()[: boot.SIZE])
MARKED = boot.with_fields(ORIGINAL, (boot.MAGIC, boot.MAGIC))


class PrivateErrors:
    """Separate ctypes' private error copy from the process thread's stale value."""

    byref = staticmethod(ctypes.byref)
    POINTER = staticmethod(ctypes.POINTER)
    c_longlong = ctypes.c_longlong
    c_size_t = ctypes.c_size_t
    create_unicode_buffer = staticmethod(ctypes.create_unicode_buffer)
    sizeof = staticmethod(ctypes.sizeof)
    string_at = staticmethod(ctypes.string_at)
    memmove = staticmethod(ctypes.memmove)

    def __init__(self):
        self.code = 87
        self.WinDLL = Mock(side_effect=AssertionError("live DLL binding"))

    def set_last_error(self, value):
        old, self.code = self.code, value
        return old

    def get_last_error(self):
        return self.code

    @staticmethod
    def GetLastError():
        raise AssertionError("unexpected use of system thread error")


class Kernel:
    """Only a fixed 24-sector bytearray and a ctypes buffer are accessible."""

    def __init__(self, errors, original=ORIGINAL):
        self.errors = errors
        self.data = bytearray(original)
        self.buffer = ctypes.create_string_buffer(boot.SIZE)
        self.events = []
        self.fail = self.short = None
        self.code = 1117
        self.pos = 0
        self.writes, self.flushes = [], []
        self.locked = False
        self.corrupt_verify = False
        self.backup_guid = OTHER
        self.card_guid = GUID
        self.extent = dict(disk=META["disk"], start=META["offset"], length=META["partition_bytes"])
        self.count = 1
        # Unlike a bound Python method, this callable accepts argtypes and restype.
        self.GetVolumeInformationW = Mock(side_effect=self.serial)

    def event(self, name):
        self.events.append(name)
        if self.fail == (name, self.events.count(name)):
            self.errors.set_last_error(self.code)
            return False
        return True

    def GetVolumeNameForVolumeMountPointW(self, mount, out, n):
        if not self.event("guid"):
            return 0
        out.value = self.backup_guid if mount == "P:\\" else self.card_guid
        return 1

    def GetVolumePathNameW(self, path, out, n):
        if not self.event("backup"):
            return 0
        out.value = "P:\\"
        return 1

    def serial(self, guid, label, length, out, *args):
        if not self.event("serial"):
            return 0
        out._obj.value = 81
        return 1

    def CreateFileW(self, path, access, share, flags, disposition, mode, template):
        return 42 if self.event("open") else win.INVALID_HANDLE

    def DeviceIoControl(self, handle, op, inp, n, out, length, used, overlap):
        if op == win.FSCTL_LOCK_VOLUME:
            self.locked = self.event("lock")
            return self.locked
        if op != win.IOCTL_VOLUME_GET_VOLUME_DISK_EXTENTS:
            raise AssertionError("unexpected volume control")
        if not self.event("extents"):
            return 0
        out._obj.count = self.count
        for key, value in self.extent.items():
            setattr(out._obj.first, key, value)
        used._obj.value = ctypes.sizeof(out._obj)
        return 1

    def VirtualAlloc(self, addr, size, flags, protection):
        if size != boot.SIZE:
            raise AssertionError("unexpected buffer size")
        return self.buffer if self.event("allocate") else None

    def SetFilePointerEx(self, handle, pos, result, origin):
        self.pos = pos
        return self.event("seek")

    def transfer(self, name, n, completed):
        if not self.event(name):
            return None
        if (name, self.events.count(name)) == self.short:
            n //= 2
            self.errors.set_last_error(87)  # Success with a stale status is still a short transfer.
        if self.pos < 0 or self.pos + n > len(self.data):
            raise AssertionError("out of bounds")
        completed._obj.value = n
        return n

    def ReadFile(self, handle, buf, size, done, overlap):
        n = self.transfer("read", size, done)
        if n is None:
            return False
        data = self.data[self.pos : self.pos + n]
        if self.corrupt_verify and self.writes:
            data[128] ^= 1
        ctypes.memmove(buf, bytes(data), n)
        return True

    def WriteFile(self, handle, buf, size, done, overlap):
        if not self.locked:
            raise AssertionError("write without lock")
        self.writes.append(self.pos // boot.SECTOR)
        n = self.transfer("write", size, done)
        if n is None:
            return False
        self.data[self.pos : self.pos + n] = ctypes.string_at(buf, n)
        return True

    def FlushFileBuffers(self, handle):
        self.flushes.append(self.pos // boot.SECTOR)
        return self.event("flush")

    def VirtualFree(self, *args):
        self.events.append("free")
        self.errors.set_last_error(112)
        return 1

    def CloseHandle(self, handle):
        self.events.append("close")
        self.errors.set_last_error(6)
        self.locked = False
        return 1


class VolumeErrors(unittest.TestCase):
    def setUp(self):
        self.errors = PrivateErrors()
        self.enterContext(patch.object(win, "c", self.errors))
        self.enterContext(patch.object(win, "os", SimpleNamespace(name="nt")))
        self.enterContext(patch.object(card_files, "os", SimpleNamespace(name="nt")))
        self.enterContext(patch.object(win, "bind_win32", side_effect=lambda: self.api))
        self.meta = self.enterContext(patch.object(win, "metadata", return_value=META))
        self.enterContext(patch.object(subprocess, "run", side_effect=AssertionError("process launch")))
        self.enterContext(patch.object(card, "_find_backup", return_value=None))
        self.backup = Mock()
        self.enterContext(patch.object(boot, "backup_on_host", return_value=self.backup))
        self.save = self.enterContext(patch.object(boot, "save_backup"))
        self.load = self.enterContext(patch.object(boot, "load_backup", return_value=ORIGINAL))
        self.api = Kernel(self.errors)

    def exercise(self, restoring=False, unbacked=False):
        data = bytes(self.api.data)
        identity = {**IDENTITY, "geometry": boot.regions(data, IDENTITY)}
        row = dict(
            drive="X",
            guid=GUID,
            volume_id=card._selection(IDENTITY, GUID, 81),
            boot_id=card._hash(identity),
            boot_hash=boot.digest(boot.canonical(data)),
        )
        if restoring:
            return card.clear(
                row, "fixture", backup=None if unbacked else "original.json", allow_unbacked=unbacked
            )
        return card.mark(row, "fixture")

    def test_cleanup_error_after_verification(self):
        for name in ("VirtualFree", "CloseHandle"):
            self.api = Kernel(self.errors)
            with patch.object(self.api, name, return_value=0):
                with self.assertRaises(win.VolumeError) as caught:
                    self.exercise()
            self.assertEqual(caught.exception.api, name)
            self.assertTrue(caught.exception.details["verified"])
            self.assertEqual(self.api.data, MARKED)

    def test_cleanup_error_preserves_lock_error(self):
        with (
            patch.object(self.api, "CloseHandle", return_value=0),
            patch.object(self.api, "DeviceIoControl", return_value=0),
        ):
            with self.assertRaises(win.VolumeError) as caught:
                self.exercise()
        self.assertEqual(caught.exception.stage, "extents")
        self.assertEqual(caught.exception.details["cleanup"], "CloseHandle")

    def test_private_slot_enabled_on_bind(self):
        self.errors.WinDLL.side_effect = None
        self.errors.WinDLL.return_value = Mock()
        api = bind_signatures()
        self.errors.WinDLL.assert_called_once_with("kernel32", use_last_error=True)
        self.assertIs(api.CreateFileW.restype, win.w.HANDLE)

    def test_checked_uses_private_code_and_clears_stale_value(self):
        for code in (5, 19, 21, 32, 33, 87, 1117, 1167, 0):
            with self.subTest(code=code):
                self.errors.code = 123

                def failure(code=code):
                    self.assertEqual(self.errors.code, 0)
                    if code:
                        self.errors.set_last_error(code)
                    return False

                with self.assertRaises(win.VolumeError) as cm:
                    win.checked("read", "ReadFile", failure)
                self.assertEqual((cm.exception.code, cm.exception.winerror), (code, code))
                self.assertNotIsInstance(cm.exception, PermissionError)
                self.assertNotIn("WinError 0", str(cm.exception))

    def test_checked_success_and_invalid_handle(self):
        def success():
            self.errors.set_last_error(32)
            return 42

        self.assertEqual(win.checked("open_write", "CreateFileW", success, handle=True), 42)
        with self.assertRaises(win.VolumeError) as cm:
            win.checked("open_write", "CreateFileW", lambda: win.INVALID_HANDLE, handle=True)
        self.assertEqual(cm.exception.code, 0)

    def test_open_failures_release_only_acquired_resources(self):
        for event, number, stage, code, opened in (
            ("guid", 1, "identify", 21, False),
            ("guid", 2, "identify", 1167, False),
            ("backup", 1, "backup_volume", 3, False),
            ("guid", 3, "backup_volume", 5, False),
            ("open", 1, "open_write", 19, False),
            ("open", 1, "open_read", 5, False),
            ("extents", 1, "extents", 87, True),
            ("lock", 1, "lock", 32, True),
            ("allocate", 1, "allocate", 8, True),
        ):
            with self.subTest(stage=stage, event=event, number=number):
                k = self.api = Kernel(self.errors)
                k.fail, k.code = (event, number), code
                with self.assertRaises(win.VolumeError) as cm:
                    with win.open_volume("X", stage != "open_read", self.backup):
                        self.fail("failed open yielded a volume")
                err = cm.exception
                self.assertEqual((err.stage, err.code, err.attempted), (stage, code, False))
                self.assertEqual(k.events.count("close"), int(opened))
                self.assertNotIn("free", k.events)
                self.assertFalse(k.writes)
                self.assertFalse(k.locked)
                if opened:
                    self.assertEqual(k.events[-1], "close")
                    self.assertEqual(err.details["physical"], 4096)

    def test_metadata_and_serial_fail_before_open(self):
        for error in (subprocess.TimeoutExpired("fixture", 1), OSError("fixture")):
            self.meta.side_effect = error
            with self.assertRaises(win.VolumeError) as cm:
                with win.open_volume("X", True, None):
                    self.fail("no metadata")
            self.assertEqual(cm.exception.stage, "metadata")
        self.api.fail, self.api.code = ("serial", 1), 21
        with self.assertRaises(win.VolumeError) as cm:
            self.exercise()
        self.assertEqual((cm.exception.stage, cm.exception.code), ("identify", 21))
        self.assertNotIn("open", self.api.events)

    def test_extent_and_backup_mismatch_never_lock_or_write(self):
        for key in ("count", "disk", "start", "length", "same_volume"):
            with self.subTest(key=key):
                k = self.api = Kernel(self.errors)
                if key == "count":
                    k.count = 2
                elif key == "same_volume":
                    k.backup_guid = GUID
                else:
                    k.extent[key] += 512
                with self.assertRaises(ValueError):
                    with win.open_volume("X", True, self.backup):
                        self.fail("mismatched target")
                self.assertNotIn("lock", k.events)
                self.assertNotIn("allocate", k.events)
                self.assertEqual(k.events.count("close"), int(key != "same_volume"))
                self.assertFalse(k.writes)

    def test_read_only_and_sector_bounds(self):
        with win.open_volume("X", False, None) as (volume, identity):
            self.assertEqual(identity, IDENTITY)
            self.assertEqual(volume.read(boot.SIZE), ORIGINAL)
            with self.assertRaises(ValueError):
                volume.read(boot.SECTOR)
            for pos in (-1, 1, boot.SIZE):
                with self.assertRaises(ValueError):
                    volume.seek(pos)
            volume.seek(512)
            with self.assertRaises(ValueError):
                volume.write(bytes(512))
        self.assertNotIn("lock", self.api.events)
        self.assertEqual(self.api.events[-2:], ["free", "close"])
        self.assertFalse(self.api.writes)

    def test_drive_remapped_during_lookup_stops_before_open(self):
        def changed(letter):
            self.api.card_guid = OTHER
            return META

        self.meta.side_effect = changed
        with self.assertRaises(ValueError):
            with win.open_volume("X", True, self.backup):
                self.fail("remapped drive")
        self.assertEqual(self.api.events, ["guid", "guid"])

    def test_round_trip_and_write_order(self):
        for restore in (False, True):
            k = self.api = Kernel(self.errors, MARKED if restore else ORIGINAL)
            result = self.exercise(restore)
            self.assertEqual(k.writes, SECTORS)
            self.assertEqual(k.flushes, SECTORS)
            self.assertEqual(k.events[-3:], ["read", "free", "close"])
            self.assertEqual(k.data, ORIGINAL if restore else MARKED)
            self.assertEqual(result["state"], "clear" if restore else "marked")

    def test_marker_failure_stages(self):
        # read #1 is preflight. Seek #2 is the first write. Seek #6 is readback.
        cases = (
            ("seek", 1, "read", "SetFilePointerEx", 0, 0),
            ("read", 1, "read", "ReadFile", 0, 0),
            ("seek", 2, "write", "SetFilePointerEx", 12, 0),
            ("write", 1, "write", "WriteFile", 12, 1),
            ("flush", 1, "flush", "FlushFileBuffers", 12, 1),
            ("seek", 3, "write", "SetFilePointerEx", 23, 1),
            ("write", 3, "write", "WriteFile", 0, 3),
            ("flush", 4, "flush", "FlushFileBuffers", 11, 4),
            ("seek", 6, "verify_read", "SetFilePointerEx", 0, 4),
            ("read", 2, "verify_read", "ReadFile", 0, 4),
        )
        for restore in (False, True):
            for event, number, stage, api, sector, attempts in cases:
                with self.subTest(restore=restore, stage=stage, api=api, call=number):
                    k = self.api = Kernel(self.errors, MARKED if restore else ORIGINAL)
                    k.fail, k.code = (event, number), 19 if stage == "write" else 1117
                    with self.assertRaises(win.VolumeError) as cm:
                        self.exercise(restore)
                    e = cm.exception
                    self.assertEqual((e.stage, e.api, e.code), (stage, api, k.code))
                    self.assertEqual(e.offset, sector * boot.SECTOR)
                    self.assertIs(e.attempted, attempts > 0)
                    self.assertEqual(k.writes, SECTORS[:attempts])
                    self.assertEqual(k.events[-2:], ["free", "close"])
                    if stage != "read":
                        self.assertEqual(e.details["backup"], "used" if restore else "saved")
                    self.assertEqual(e.details["logical"], 512)

    def test_short_io_is_not_a_stale_windows_error(self):
        for restore in (False, True):
            for event, n, stage, size in (
                ("read", 1, "read", boot.SIZE),
                ("write", 1, "write", 512),
                ("write", 4, "write", 512),
                ("read", 2, "verify_read", boot.SIZE),
            ):
                with self.subTest(restore=restore, event=event, n=n):
                    k = self.api = Kernel(self.errors, MARKED if restore else ORIGINAL)
                    k.short = (event, n)
                    with self.assertRaises(win.VolumeError) as cm:
                        self.exercise(restore)
                    e = cm.exception
                    self.assertEqual((e.stage, e.size, e.done, e.code), (stage, size, size // 2, None))
                    self.assertIs(e.attempted, stage != "read")
                    self.assertEqual(k.events[-2:], ["free", "close"])
                    if event == "write":
                        self.assertEqual(k.flushes, SECTORS[: n - 1])

    def test_verify_mismatch_and_unbacked_clear(self):
        for restore, no_backup, backup in (
            (False, False, "saved"),
            (True, False, "used"),
            (True, True, "none"),
        ):
            with self.subTest(backup=backup):
                k = self.api = Kernel(self.errors, MARKED if restore else ORIGINAL)
                k.corrupt_verify = True
                with self.assertRaises(win.VolumeError) as cm:
                    self.exercise(restore, no_backup)
                e = cm.exception
                self.assertEqual((e.stage, e.code, e.attempted), ("verify", None, True))
                self.assertEqual(e.details["backup"], backup)
                self.assertEqual(k.events[-2:], ["free", "close"])

    def test_readback_without_changes_does_not_claim_partial_write(self):
        # The medium already matches its backup, so restore verifies without writing.
        self.api.fail = ("read", 2)
        with self.assertRaises(win.VolumeError) as cm:
            self.exercise(restoring=True)
        self.assertFalse(cm.exception.attempted)
        self.assertEqual(cm.exception.code, self.api.code)
        self.assertEqual(self.api.data, ORIGINAL)
        self.assertFalse(self.api.writes)
        self.assertFalse(self.api.flushes)
        self.assertEqual(self.api.events[-2:], ["free", "close"])

    def test_matching_backup_finishes_interrupted_operation(self):
        for complete in (1, 2, 3):
            with self.subTest(complete=complete):
                k = self.api = Kernel(self.errors)
                for index in SECTORS[:complete]:
                    start = index * boot.SECTOR
                    k.data[start : start + boot.SECTOR] = boot.sector(MARKED, index)
                self.assertEqual(self.exercise(restoring=True)["state"], "clear")
                self.assertEqual(k.writes, SECTORS[:complete])
                self.assertEqual(k.flushes, k.writes)
                self.assertEqual(k.data, ORIGINAL)

    def test_host_backup_permission_error_precedes_writes(self):
        for restore, stage in ((False, "backup_save"), (True, "backup_read")):
            with self.subTest(stage=stage):
                k = self.api = Kernel(self.errors, MARKED if restore else ORIGINAL)
                err = PermissionError("fixture")
                err.winerror = 5
                (self.load if restore else self.save).side_effect = err
                with self.assertRaises(win.VolumeError) as cm:
                    self.exercise(restore)
                self.assertEqual(
                    (cm.exception.stage, cm.exception.code, cm.exception.attempted), (stage, 5, False)
                )
                self.assertFalse(k.writes)
                self.assertEqual(k.events[-2:], ["free", "close"])

    def test_post_install_volume_flush(self):
        for event, expected in (("open", "files_open"), ("flush", "files_flush")):
            with self.subTest(event=event):
                k = self.api = Kernel(self.errors)
                k.fail, k.code = (event, 1), 32
                with self.assertRaises(win.VolumeError) as cm:
                    card_files._flush(GUID)
                self.assertEqual((cm.exception.stage, cm.exception.code), (expected, 32))
                self.assertEqual(k.events.count("close"), int(event == "flush"))


if __name__ == "__main__":
    unittest.main()
