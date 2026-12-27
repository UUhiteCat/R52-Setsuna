"""Windows direct volume IO for the exFAT card tool."""
from contextlib import contextmanager
import ctypes as c
from ctypes import wintypes as w
import json
import os
import re
import subprocess
import sys
import time

SECTOR = 512
MAX_BOOT_BYTES = 24 * SECTOR
FSCTL_LOCK_VOLUME = 0x00090018
IOCTL_VOLUME_GET_VOLUME_DISK_EXTENTS = 0x00560000
# An importer or shell preview may still have the card open. Only the lock
# request is retried, on the same handle, before reading or changing sectors.
LOCK_DELAYS = (0.2, 0.4, 0.8, 1.2, 1.6)
LOCK_BUSY = frozenset((5, 32, 33, 170))
LOCK_COMPATIBLE = LOCK_BUSY | {1, 50}
LOCK_API = "DeviceIoControl / FSCTL_LOCK_VOLUME"


class DiskExtent(c.Structure):
    _fields_ = [
        ("disk", w.DWORD),
        ("start", c.c_longlong),
        ("length", c.c_longlong),
    ]


class VolumeExtents(c.Structure):
    _fields_ = [("count", w.DWORD), ("first", DiskExtent)]


def metadata(letter):
    script = (
        "$ErrorActionPreference='Stop';"
        "[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new($false);"
        f"$p=Get-Partition -DriveLetter '{letter}';"
        "$d=Get-Disk -Number $p.DiskNumber;"
        f"$v=Get-Volume -DriveLetter '{letter}';"
        "$system=($p.IsBoot -or $p.IsSystem -or $d.IsBoot -or $d.IsSystem);"
        "[PSCustomObject]@{"
        "disk=$p.DiskNumber; partition=$p.PartitionNumber; offset=$p.Offset;"
        "partition_bytes=$p.Size; disk_bytes=$d.Size; serial=([string]$d.SerialNumber).Trim();"
        "disk_id=([string]$d.UniqueId).Trim();"
        "logical=$d.LogicalSectorSize; physical=$d.PhysicalSectorSize;"
        "bus=[string]$d.BusType; filesystem=[string]$v.FileSystem;"
        "label=[string]$v.FileSystemLabel; system=$system;"
        "readonly=($p.IsReadOnly -or $d.IsReadOnly)"
        "}|ConvertTo-Json -Compress"
    )
    result = subprocess.run(
        [os.path.join(os.environ["SystemRoot"], "System32", "WindowsPowerShell", "v1.0", "powershell.exe"),
         "-NoProfile", "-NonInteractive", "-Command", script],
        capture_output=True, encoding="utf-8", timeout=15, creationflags=subprocess.CREATE_NO_WINDOW,
    )
    if result.returncode:
        raise OSError("Cannot identify the Windows card partition")
    data = json.loads(result.stdout)
    if (data["system"] or data["bus"] != "USB" or data["filesystem"].lower() != "exfat" or
            data["logical"] != SECTOR or data["physical"] not in (512, 1024, 2048, 4096) or
            not (data["serial"] or data["disk_id"]) or data["offset"] % SECTOR):
        raise ValueError("Use an identifiable USB-reader exFAT card with 512-byte logical sectors")
    return data


class VolumeError(OSError):
    """A captured failure. Never call GetLastError again when reporting it."""

    def __init__(self, stage, api, code=None, *, offset=None, size=None, done=None,
                 attempted=False):
        self.stage, self.api, self.code = stage, api, code
        self.offset, self.size, self.done = offset, size, done
        self.attempted = attempted
        self.details = {}
        if done is not None and size is not None:
            reason = f"short transfer ({done}/{size} bytes)"
        elif code:
            reason = f"WinError {code} (0x{code:08X})"
        elif code == 0:
            reason = "Windows did not provide an error code"
        else:
            reason = "operation failed"
        where = "" if offset is None else f" at byte {offset}"
        super().__init__(f"{stage} / {api}{where}: {reason}")
        if code is not None:
            self.winerror = code


def checked(stage, name, fn, *args, handle=False, offset=None, size=None, attempted=False):
    # WinDLL(use_last_error=True) swaps in ctypes' thread-local error slot.
    # Clear it before the call, then snapshot it before any cleanup/formatting.
    c.set_last_error(0)
    result = fn(*args)
    code = c.get_last_error()
    failed = result == INVALID_HANDLE if handle else not result
    if failed:
        raise VolumeError(stage, name, code, offset=offset, size=size, attempted=attempted)
    return result


INVALID_HANDLE = c.c_void_p(-1).value


def cleanup(name, fn, *args, volume=None):
    # A secondary error on release must not replace the original failure.
    primary = sys.exc_info()[1]
    try:
        checked("cleanup", name, fn, *args)
    except VolumeError as exc:
        if primary is not None:
            if isinstance(primary, VolumeError):
                primary.details.setdefault("cleanup", name)
            return
        if volume is not None:
            exc.attempted = volume.write_attempted
            exc.details["verified"] = volume.boot_verified
        raise


class WinVolume:
    def __init__(self, api, handle, buffer, *, lock_attempts=0, lock_mode="read"):
        self.api = api
        self.handle = handle
        self.buffer = buffer
        self.offset = 0
        self.boot_verified = False
        self.write_attempted = False
        self.last_write = None
        self.lock_attempts = lock_attempts
        self.lock_mode = lock_mode
        # An unlocked volume remains read-only until the installer has
        # verified a fresh host backup for this exact boot region.
        self.can_write = lock_mode == "locked" and lock_attempts > 0

    def seek(self, offset):
        if offset < 0 or offset % SECTOR or offset >= MAX_BOOT_BYTES:
            raise ValueError("Card IO is limited to the boot regions")
        self.offset = offset

    def _transfer(self, count, *, writing=False):
        if writing and not self.can_write:
            raise ValueError("This operation cannot write boot sectors")
        if count <= 0 or count % SECTOR or self.offset + count > MAX_BOOT_BYTES:
            raise ValueError("Card IO is limited to the boot regions")
        stage = "write" if writing else "verify_read" if self.write_attempted else "read"
        checked(stage, "SetFilePointerEx", self.api.SetFilePointerEx,
                self.handle, self.offset, None, 0, offset=self.offset, size=count,
                attempted=self.write_attempted)
        completed = w.DWORD()
        if writing:
            # Even a failed or short WriteFile can have altered the medium.
            self.write_attempted = True
            self.last_write = self.offset
        name = "WriteFile" if writing else "ReadFile"
        fn = self.api.WriteFile if writing else self.api.ReadFile
        checked(stage, name, fn, self.handle, self.buffer, count, c.byref(completed), None,
                offset=self.offset, size=count, attempted=self.write_attempted)
        if completed.value != count:
            raise VolumeError(stage, name, offset=self.offset, size=count,
                              done=completed.value, attempted=self.write_attempted)
        self.offset += count
        return count

    def read(self, count):
        return c.string_at(self.buffer, self._transfer(count))

    def write(self, contents):
        if not self.can_write:
            raise ValueError("This operation cannot write boot sectors")
        if len(contents) != SECTOR or self.offset // SECTOR not in (0, 11, 12, 23):
            raise ValueError("Only the marker and checksum sectors may be written")
        c.memmove(self.buffer, contents, len(contents))
        return self._transfer(len(contents), writing=True)

    def flush(self):
        if not self.can_write:
            raise ValueError("This operation cannot flush boot sectors")
        checked("flush", "FlushFileBuffers", self.api.FlushFileBuffers, self.handle,
                offset=self.last_write, attempted=self.write_attempted)


def bind_win32():
    api = c.WinDLL("kernel32", use_last_error=True)
    signatures = {
        "GetVolumeNameForVolumeMountPointW": (w.BOOL, w.LPCWSTR, w.LPWSTR, w.DWORD),
        "GetVolumePathNameW": (w.BOOL, w.LPCWSTR, w.LPWSTR, w.DWORD),
        "CreateFileW": (w.HANDLE, w.LPCWSTR, w.DWORD, w.DWORD, w.LPVOID, w.DWORD, w.DWORD, w.HANDLE),
        "CloseHandle": (w.BOOL, w.HANDLE),
        "DeviceIoControl": (w.BOOL, w.HANDLE, w.DWORD, w.LPVOID, w.DWORD, w.LPVOID,
                            w.DWORD, c.POINTER(w.DWORD), w.LPVOID),
        "VirtualAlloc": (w.LPVOID, w.LPVOID, c.c_size_t, w.DWORD, w.DWORD),
        "VirtualFree": (w.BOOL, w.LPVOID, c.c_size_t, w.DWORD),
        "SetFilePointerEx": (w.BOOL, w.HANDLE, c.c_longlong, c.POINTER(c.c_longlong), w.DWORD),
        "ReadFile": (w.BOOL, w.HANDLE, w.LPVOID, w.DWORD, c.POINTER(w.DWORD), w.LPVOID),
        "WriteFile": (w.BOOL, w.HANDLE, w.LPVOID, w.DWORD, c.POINTER(w.DWORD), w.LPVOID),
        "FlushFileBuffers": (w.BOOL, w.HANDLE),
    }
    for name, (result, *arguments) in signatures.items():
        fn = getattr(api, name)
        fn.restype = result
        fn.argtypes = arguments
    return api


def volume_name(api, mount, stage="identify"):
    guid = c.create_unicode_buffer(1024)
    checked(stage, "GetVolumeNameForVolumeMountPointW",
            api.GetVolumeNameForVolumeMountPointW, mount, guid, len(guid))
    return guid.value


def _check_extents(api, device, lookup):
    count = w.DWORD()
    extents = VolumeExtents()
    checked("extents", "DeviceIoControl / IOCTL_VOLUME_GET_VOLUME_DISK_EXTENTS",
            api.DeviceIoControl, device, IOCTL_VOLUME_GET_VOLUME_DISK_EXTENTS, None, 0,
            c.byref(extents), c.sizeof(extents), c.byref(count), None)
    if (extents.count != 1 or extents.first.disk != lookup["disk"] or
            extents.first.start != lookup["offset"] or extents.first.length != lookup["partition_bytes"] or
            extents.first.length < MAX_BOOT_BYTES):
        raise ValueError("Opened volume differs from the selected card partition")


def _lock_volume(api, device, readonly):
    errors = []
    for attempt, delay in enumerate((0, *LOCK_DELAYS), start=1):
        if delay:
            time.sleep(delay)
        try:
            checked("lock", LOCK_API, api.DeviceIoControl,
                    device, FSCTL_LOCK_VOLUME, None, 0, None, 0, c.byref(w.DWORD()), None)
        except VolumeError as exc:
            errors.append(exc.code)
            if readonly or exc.code not in LOCK_BUSY or attempt > len(LOCK_DELAYS):
                exc.details.update(lock_attempts=attempt, lock_errors=errors)
                raise
        else:
            return attempt
    raise AssertionError("Lock loop ended without a result")


def eligible_lock_failure(exc):
    """Only a rejected lock can qualify. A failed open, transfer or cleanup cannot."""
    return (isinstance(exc, VolumeError) and exc.stage == "lock" and exc.api == LOCK_API
            and exc.attempted is False and "cleanup" not in exc.details
            and exc.code in LOCK_COMPATIBLE
            and all(code in LOCK_COMPATIBLE for code in exc.details.get("lock_errors", ())))


@contextmanager
def open_volume(letter, write, backup_path, *, allow_unlocked=False):
    if allow_unlocked is not False and (allow_unlocked is not True or write is not True or backup_path is None):
        raise ValueError("An unlocked mark requires a host backup and explicit confirmation")
    if os.name != "nt" or not re.fullmatch("[A-Z]", letter):
        raise ValueError("Physical-card IO requires Windows and an exact drive letter")
    api = bind_win32()
    mount = letter + ":\\"
    before = volume_name(api, mount)
    try:
        lookup = metadata(letter)
    except (OSError, subprocess.TimeoutExpired, json.JSONDecodeError) as exc:
        raise VolumeError("metadata", "Get-Partition / Get-Disk / Get-Volume",
                          getattr(exc, "winerror", None)) from exc
    if before != volume_name(api, mount):
        raise ValueError("Drive mapping changed during lookup")
    if backup_path is not None:
        backup_mount = c.create_unicode_buffer(1024)
        checked("backup_volume", "GetVolumePathNameW", api.GetVolumePathNameW,
                str(backup_path.parent), backup_mount, len(backup_mount))
        if before.casefold() == volume_name(api, backup_mount.value, "backup_volume").casefold():
            raise ValueError("Boot-region backup must be on a different volume")

    access = 0x80000000 | (0x40000000 if write else 0)
    mode = 0x20000000 | (0x80000000 if write else 0)
    attempts = 0
    lock_mode = "read"
    lock_errors = []
    try:
        if allow_unlocked and lookup.get("readonly") is not False:
            raise VolumeError("metadata", "Get-Partition / Get-Disk")
        device = checked("open_write" if write else "open_read", "CreateFileW",
                         api.CreateFileW, before.rstrip("\\"), access, 3, None, 3, mode, None,
                         handle=True)
        volume = None
        try:
            _check_extents(api, device, lookup)
            if write:
                try:
                    attempts = _lock_volume(api, device, lookup.get("readonly") is True)
                    lock_mode = "locked"
                except VolumeError as failure:
                    if allow_unlocked is not True or not eligible_lock_failure(failure):
                        raise
                    attempts = failure.details["lock_attempts"]
                    lock_errors = failure.details["lock_errors"]
                    lock_mode = "unlocked"
                if attempts > 1 or lock_mode == "unlocked":
                    _check_extents(api, device, lookup)
            aligned_buffer = checked("allocate", "VirtualAlloc", api.VirtualAlloc,
                                     None, MAX_BOOT_BYTES, 0x3000, 0x04)
            try:
                identity = {key: lookup[key] for key in (
                    "partition", "offset", "partition_bytes", "disk_bytes", "serial", "disk_id"
                )}
                # Drive letter and current disk number may change after ejecting.
                volume = WinVolume(api, device, aligned_buffer, lock_attempts=attempts, lock_mode=lock_mode)
                yield volume, {"mode": "usb_exfat", **identity}
            finally:
                cleanup("VirtualFree", api.VirtualFree, aligned_buffer, 0, 0x8000, volume=volume)
        finally:
            cleanup("CloseHandle", api.CloseHandle, device, volume=volume)
    except VolumeError as exc:
        # Keep media flags out of saved card identity, so existing backups remain usable.
        exc.details.update({k: lookup.get(k) for k in ("logical", "physical", "readonly")})
        if attempts:
            exc.details["lock_attempts"] = attempts
            exc.details["lock_mode"] = lock_mode
        if lock_errors:
            exc.details["lock_errors"] = lock_errors
        raise
