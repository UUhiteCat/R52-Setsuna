"""Windows direct volume IO for the exFAT card tool."""
from contextlib import contextmanager
import ctypes as c
from ctypes import wintypes as w
import json
import os
import re
import subprocess

SECTOR = 512
MAX_BOOT_BYTES = 24 * SECTOR
FSCTL_LOCK_VOLUME = 0x00090018
IOCTL_VOLUME_GET_VOLUME_DISK_EXTENTS = 0x00560000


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
        "label=[string]$v.FileSystemLabel; system=$system"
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


class WinVolume:
    def __init__(self, api, handle, buffer):
        self.api = api
        self.handle = handle
        self.buffer = buffer
        self.offset = 0

    def seek(self, offset):
        if offset < 0 or offset % SECTOR or offset >= MAX_BOOT_BYTES:
            raise ValueError("Card IO is limited to the boot regions")
        self.offset = offset

    def transfer(self, fn, count):
        if count <= 0 or count % SECTOR or self.offset + count > MAX_BOOT_BYTES:
            raise ValueError("Card IO is limited to the boot regions")
        check(self.api.SetFilePointerEx(self.handle, self.offset, None, 0))
        completed = w.DWORD()
        check(fn(self.handle, self.buffer, count, c.byref(completed), None))
        if completed.value != count:
            raise OSError("Short transfer in the card boot area")
        self.offset += count
        return count

    def read(self, count):
        return c.string_at(self.buffer, self.transfer(self.api.ReadFile, count))

    def write(self, contents):
        if len(contents) != SECTOR or self.offset // SECTOR not in (0, 11, 12, 23):
            raise ValueError("Only the marker and checksum sectors may be written")
        c.memmove(self.buffer, contents, len(contents))
        return self.transfer(self.api.WriteFile, len(contents))

    def flush(self):
        check(self.api.FlushFileBuffers(self.handle))


def check(result):
    if not result:
        raise c.WinError()
    return result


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


def volume_name(api, mount):
    guid = c.create_unicode_buffer(1024)
    check(api.GetVolumeNameForVolumeMountPointW(mount, guid, len(guid)))
    return guid.value


@contextmanager
def open_volume(letter, write, backup_path):
    if os.name != "nt" or not re.fullmatch("[A-Z]", letter):
        raise ValueError("Physical-card IO requires Windows and an exact drive letter")
    api = bind_win32()
    mount = letter + ":\\"
    before = volume_name(api, mount)
    lookup = metadata(letter)
    if before != volume_name(api, mount):
        raise ValueError("Drive mapping changed during lookup")
    if backup_path is not None:
        backup_mount = c.create_unicode_buffer(1024)
        check(api.GetVolumePathNameW(str(backup_path.parent), backup_mount, len(backup_mount)))
        if before.casefold() == volume_name(api, backup_mount.value).casefold():
            raise ValueError("Boot-region backup must be on a different volume")

    access = 0x80000000 | (0x40000000 if write else 0)
    mode = 0x20000000 | (0x80000000 if write else 0)
    device = api.CreateFileW(before.rstrip("\\"), access, 3, None, 3, mode, None)
    if device == c.c_void_p(-1).value:
        raise c.WinError()
    try:
        count = w.DWORD()
        extents = VolumeExtents()
        check(api.DeviceIoControl(device, IOCTL_VOLUME_GET_VOLUME_DISK_EXTENTS, None, 0,
                                  c.byref(extents), c.sizeof(extents), c.byref(count), None))
        if (extents.count != 1 or extents.first.disk != lookup["disk"] or
                extents.first.start != lookup["offset"] or extents.first.length != lookup["partition_bytes"] or
                extents.first.length < MAX_BOOT_BYTES):
            raise ValueError("Opened volume differs from the selected card partition")
        if write:
            check(api.DeviceIoControl(device, FSCTL_LOCK_VOLUME, None, 0, None, 0, c.byref(count), None))
        aligned_buffer = check(api.VirtualAlloc(None, MAX_BOOT_BYTES, 0x3000, 0x04))
        try:
            identity = {key: lookup[key] for key in (
                "partition", "offset", "partition_bytes", "disk_bytes", "serial", "disk_id"
            )}
            # Drive letter and current disk number may change after ejecting.
            yield WinVolume(api, device, aligned_buffer), {"mode": "usb_exfat", **identity}
        finally:
            api.VirtualFree(aligned_buffer, 0, 0x8000)
    finally:
        api.CloseHandle(device)
