"""macOS direct volume IO for the exFAT card tool.

Port of windows_volume.py for macOS. Same safety model:
- only removable, non-internal block devices are accepted (the internal disk
  and DMG-backed virtual disks are rejected unless enforce_removable=False,
  which is intended for synthetic test media only)
- IO is limited to the first 24 KiB of the volume (the two exFAT boot regions)
- writes are restricted to sectors 0, 11, 12 and 23 (marker + checksums)
- writing requires the volume to be unmounted (no macOS cache coherency risk)

Usage (via card_boot.py):
    python3 tools/card_boot.py inspect --device /dev/disk4s1 --run
    python3 tools/card_boot.py mark    --device /dev/disk4s1 --run \
        --volume-id <id> --backup backup.json
"""
from contextlib import contextmanager
import os
import plistlib
import re
import subprocess

SECTOR = 512
MAX_BOOT_BYTES = 24 * SECTOR
DEVICE_RE = re.compile(r"^/dev/(r?disk\d+(s\d+)?)$")


def _diskutil_info(device):
    out = subprocess.run(["diskutil", "info", "-plist", device],
                         capture_output=True, timeout=15)
    if out.returncode:
        raise ValueError(f"diskutil info failed for {device}: {out.stderr.decode()[:200]}")
    return plistlib.loads(out.stdout)


def _whole_disk(device):
    info = _diskutil_info(device)
    if info.get("WholeDisk"):
        return info, info["DeviceIdentifier"], None
    parent = info.get("ParentWholeDisk")
    if not parent:
        raise ValueError(f"cannot resolve whole disk for {device}")
    return _diskutil_info(f"/dev/{parent}"), parent, info


def metadata(device, enforce_removable=True):
    """Collect identity/safety facts; mirrors windows_volume.metadata keys."""
    match = DEVICE_RE.match(device)
    if not match:
        raise ValueError(f"Expected a BSD disk device like /dev/disk4s1, got {device}")
    disk, disk_id, part = _whole_disk(device)

    # --- hard safety gate: removable external card, never the boot disk ---
    if enforce_removable:
        if disk.get("Internal"):
            raise ValueError("Refusing: device is an INTERNAL disk (system volume)")
        if not (disk.get("Removable") or disk.get("Ejectable")
                or disk.get("RemovableMediaOrExternalDevice")):
            raise ValueError("Refusing: device is not removable/ejectable media")

    offset = part.get("PartitionMapPartitionOffset", 0) if part else 0
    if offset % SECTOR:
        raise ValueError("Partition offset is not sector aligned")

    m = re.search(r"s(\d+)$", device)
    return {
        "mode": "usb_exfat",
        "partition": int(m.group(1)) if m else 0,
        "offset": offset,
        "partition_bytes": part.get("Size") if part else disk.get("Size"),
        "disk_bytes": disk.get("Size"),
        "serial": _usb_serial(),
        "disk_id": disk.get("VolumeUuid", disk_id),
        "bus": disk.get("BusProtocol", "unknown"),
    }


def _usb_serial():
    try:
        ioreg = subprocess.run(["ioreg", "-p", "IOUSB", "-r", "-l", "-w0"],
                               capture_output=True, timeout=15).stdout.decode()
        m = re.search(r'"USB Serial Number" = "([0-9A-Fa-f]+)"', ioreg)
        return m.group(1) if m else "unknown"
    except Exception:
        return "unknown"


class MacVolume:
    """pread/pwrite over a raw block device, WinVolume-compatible surface."""

    def __init__(self, fd):
        self.fd = fd
        self.offset = 0

    def seek(self, offset):
        if offset < 0 or offset % SECTOR or offset >= MAX_BOOT_BYTES:
            raise ValueError("Card IO is limited to the boot regions")
        self.offset = offset

    def _check(self, count):
        if count <= 0 or count % SECTOR or self.offset + count > MAX_BOOT_BYTES:
            raise ValueError("Card IO is limited to the boot regions")

    def read(self, count):
        self._check(count)
        buf = bytearray()
        while len(buf) < count:  # raw block devices may short-read
            chunk = os.pread(self.fd, count - len(buf), self.offset + len(buf))
            if not chunk:
                break
            buf += chunk
        if len(buf) != count:
            raise OSError("Short transfer in the card boot area")
        self.offset += count
        return bytes(buf)

    def write(self, contents):
        if len(contents) != SECTOR or self.offset // SECTOR not in (0, 11, 12, 23):
            raise ValueError("Only the marker and checksum sectors may be written")
        self._check(len(contents))
        sent = 0
        while sent < len(contents):  # short writes
            done = os.pwrite(self.fd, contents[sent:], self.offset + sent)
            if done <= 0:
                break
            sent += done
        if sent != len(contents):
            raise OSError("Short transfer in the card boot area")
        self.offset += len(contents)
        return len(contents)

    def flush(self):
        os.fsync(self.fd)


@contextmanager
def open_volume(device, write, backup_path, enforce_removable=True):
    if os.name != "posix":
        raise ValueError("macos_volume requires macOS")
    meta = metadata(device, enforce_removable=enforce_removable)
    if write:
        info = _diskutil_info(device)
        mount = info.get("MountPoint")
        if mount:
            raise ValueError("Volume is mounted; run `diskutil unmount %s` first" % mount)
        if backup_path is not None:
            resolved = os.path.realpath(backup_path)
            if mount and resolved.startswith(mount + "/"):
                raise ValueError("Boot-region backup must live outside the target card")
    raw = device if device.startswith("/dev/rdisk") else device.replace("/dev/disk", "/dev/rdisk", 1)
    # O_RDWR mirrors the Windows backend: mark/restore reads the boot regions
    # back for verification after writing them.
    fd = os.open(raw, os.O_RDWR if write else os.O_RDONLY)
    try:
        yield MacVolume(fd), dict(meta)
    finally:
        os.close(fd)
