"""Windows USB exFAT cards for the desktop installer.

Enumeration never opens a writable volume. Card markers use the CLI's sector
limits and backup format. Only a separately confirmed mark can use shared
access, with strict checks before and after every sector.
"""
from contextlib import contextmanager
import ctypes
from ctypes import wintypes
from datetime import datetime, timezone
import json
import os
from pathlib import Path
import re
import subprocess

import card_boot as boot
import windows_volume as win


_CHANGED = "存储卡或盘符已变化，请刷新并重新选择目标卡。"
_NO_BACKUP = "未找到匹配的原始启动区备份，请选择此卡对应的 JSON 文件。"
_GUID = re.compile(r"\\\\\?\\Volume\{[0-9a-fA-F-]{36}\}\\", re.IGNORECASE)
_IDENTITY = ("partition", "offset", "partition_bytes", "disk_bytes", "serial", "disk_id")
_ENUMERATE = r"""
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$rows = foreach ($d in Get-Disk) {
    if ($d.BusType -ne 'USB' -or $d.IsBoot -or $d.IsSystem -or $d.IsOffline -or
        $d.LogicalSectorSize -ne 512 -or $d.PhysicalSectorSize -notin 512,1024,2048,4096) { continue }
    foreach ($p in Get-Partition -DiskNumber $d.Number -ErrorAction SilentlyContinue) {
        if ($p.IsBoot -or $p.IsSystem -or $p.DriveLetter -notmatch '^[a-zA-Z]$') { continue }
        $v = Get-Volume -DriveLetter $p.DriveLetter -ErrorAction SilentlyContinue
        if ($v.FileSystem -ne 'exFAT' -or $v.Size -le 0) { continue }
        [PSCustomObject]@{
            drive=[string]$p.DriveLetter
            label=[string]$v.FileSystemLabel
            disk=$d.Number
            capacity=$v.Size
            free=$v.SizeRemaining
            partition=$p.PartitionNumber
            offset=$p.Offset
            partition_bytes=$p.Size
            disk_bytes=$d.Size
            serial=([string]$d.SerialNumber).Trim()
            disk_id=([string]$d.UniqueId).Trim()
        }
    }
}
ConvertTo-Json -InputObject @($rows) -Compress
"""


def _hash(record):
    return boot.digest(json.dumps(record, sort_keys=True).encode("utf-8"))


def _selection(identity, guid, serial):
    # The drive letter and disk number are transient. The GUID plus filesystem
    # serial also distinguishes two cards inserted into the same USB reader.
    return _hash({**identity, "guid": guid.casefold(), "volume_serial": serial})


def _volume_name(drive):
    if not re.fullmatch("[A-Z]", drive):
        raise ValueError("请选择一个读卡器盘符。")
    guid = win.volume_name(win.bind_win32(), drive + ":\\")
    if not _GUID.fullmatch(guid):
        raise ValueError("无法确认存储卡卷路径。")
    return guid


def _volume_serial(guid):
    api = win.bind_win32()
    query = api.GetVolumeInformationW
    query.argtypes = (wintypes.LPCWSTR, wintypes.LPWSTR, wintypes.DWORD,
                      ctypes.POINTER(wintypes.DWORD), ctypes.POINTER(wintypes.DWORD),
                      ctypes.POINTER(wintypes.DWORD), wintypes.LPWSTR, wintypes.DWORD)
    query.restype = wintypes.BOOL
    serial = wintypes.DWORD()
    win.checked("identify", "GetVolumeInformationW", query,
                guid, None, 0, ctypes.byref(serial), None, None, None, 0)
    return serial.value


def list_cards():
    """Return only compatible partitions. The user must explicitly pick a row."""
    ps = Path(os.environ["SystemRoot"]) / "System32/WindowsPowerShell/v1.0/powershell.exe"
    try:
        result = subprocess.run(
            [str(ps), "-NoProfile", "-NonInteractive", "-Command", _ENUMERATE],
            capture_output=True, encoding="utf-8-sig", errors="replace", timeout=20,
            creationflags=subprocess.CREATE_NO_WINDOW,
        )
        if result.returncode:
            raise OSError("无法列出读卡器，请检查读卡器状态和管理员权限。")
        rows = json.loads(result.stdout)
    except (subprocess.TimeoutExpired, json.JSONDecodeError) as exc:
        raise OSError("获取存储卡信息失败，请重新插入读卡器后刷新。") from exc
    items = []
    first_error = None
    for row in rows:
        identity = {"mode": "usb_exfat", **{k: row[k] for k in _IDENTITY}}
        if not (row["serial"] or row["disk_id"]) or row["offset"] % boot.SECTOR:
            continue
        drive = row["drive"].upper()
        try:
            guid = _volume_name(drive)
            selection = _selection(identity, guid, _volume_serial(guid))
        except OSError as exc:
            if first_error is None:
                first_error = exc
            continue  # Still offer the other accessible cards.
        items.append(dict(drive=drive, label=row["label"], disk=row["disk"],
                          capacity=row["capacity"], free=row["free"],
                          guid=guid, volume_id=selection))
    if not items and first_error is not None:
        raise first_error
    return sorted(items, key=lambda item: item["drive"])


@contextmanager
def _open(item, *, write=False, backup=None, allow_unlocked=False):
    drive = item["drive"]
    guid = _volume_name(drive)
    if guid.casefold() != item["guid"].casefold():
        raise ValueError(_CHANGED)
    # Compare the Windows serial to Windows, and the on-disk serial to the
    # inspected boot geometry. This does not assume the two encodings agree.
    serial = _volume_serial(guid)
    # open_volume checks the actual volume extent, disk, USB bus, system/boot
    # status, filesystem and sector geometry again, and first tries the lock.
    with win.open_volume(drive, write, backup, allow_unlocked=allow_unlocked) as (handle, identity):
        # A locked filesystem may refuse mount-point queries. Once locked,
        # only use the already checked handle and its on-disk serial.
        if handle.lock_mode != "locked" and _volume_name(drive).casefold() != guid.casefold():
            raise ValueError(_CHANGED)
        if handle.lock_mode == "unlocked" and (allow_unlocked is not True or _volume_serial(guid) != serial):
            raise ValueError(_CHANGED)
        current = handle.read(boot.SIZE)
        geometry = boot.regions(current, identity)
        if item["volume_id"] != _selection(identity, guid, serial):
            raise ValueError(_CHANGED)
        identity = {**identity, "geometry": geometry}
        if write or "boot_id" in item:
            if item.get("boot_id") != _hash(identity):
                raise ValueError(_CHANGED)
        if write and item.get("boot_hash") != boot.digest(boot.canonical(current)):
            raise ValueError("启动区已发生变化，请重新检查卡标记。")
        yield handle, identity, current, Path(guid)


def _backup_target(path, current, identity):
    try:
        return boot.restore_target(current, boot.load_backup(path, identity), identity)
    except (ValueError, KeyError, TypeError, AttributeError) as exc:
        raise ValueError("备份损坏，或与当前卡及其启动区不匹配。") from exc


def _find_backup(folder, current, identity):
    # Prefer recent installer backups, while accepting CLI-created JSON files.
    for path in sorted(Path(folder).glob("*.json"), reverse=True):
        try:
            _backup_target(path, current, identity)
            return str(path.resolve())
        except (OSError, ValueError):
            continue
    return None


def _describe(item, backup_dir, data, identity):
    values = boot.fields(data)
    fields = [value == boot.MAGIC for value in values]
    if all(fields):
        state, detail = "marked", "主、备启动区均已标记"
    elif any(v[:8] == boot.MAGIC[:8] or v[8:] == boot.MAGIC[8:] for v in values):
        state, detail = "partial", "标记不完整，请使用此卡原始备份恢复"
    else:
        state, detail = "clear", "未设置启动标记"
    try:
        boot.check_boot(data, identity)
    except ValueError:
        state, detail = "damaged", "启动区校验异常，请使用此卡原始备份恢复"
    backup = None if state == "clear" else _find_backup(backup_dir, data, identity)
    return {**item, "state": state, "fields": fields, "detail": detail,
            "backup": backup, "boot_id": _hash(identity),
            "boot_hash": boot.digest(boot.canonical(data)), "bins": item.get("bins", -1)}


def _bin_count(root):
    import stat
    count = 0
    for name in ("AUTOEXEC.BIN", "S1_AUTOEXEC.BIN"):
        try:
            attrs = (root / name).stat(follow_symlinks=False)
        except FileNotFoundError:
            continue
        except OSError:
            return -1
        count += int(stat.S_ISREG(attrs.st_mode))
    return count


def inspect(item, backup_dir):
    """Read both boot regions, including recoverable interrupted edits."""
    with _open(item) as (_, identity, current, root):
        info = _describe(item, backup_dir, current, identity)
        info["bins"] = _bin_count(root) if info["state"] in ("marked", "clear") else -1
        return info


@contextmanager
def _backup_io(stage):
    try:
        yield
    except OSError as exc:
        raise win.VolumeError(stage, "PC / CardBackups", getattr(exc, "winerror", None)) from exc


def _apply_marker(handle, current, target, identity, backup):
    # install_plan still enforces 12,23,0,11 ordering and boot-sector readback.
    try:
        _, verified = boot.install_plan(current, target, handle, strict=handle.lock_mode == "unlocked")
        boot.check_boot(verified, identity)
        if isinstance(handle, win.WinVolume):
            handle.boot_verified = True
        return verified
    except win.VolumeError as exc:
        exc.details["backup"] = backup
        raise
    except (OSError, ValueError) as exc:
        stage = "changed" if isinstance(exc, boot.BootRegionChanged) else "verify"
        error = win.VolumeError(stage, "exFAT", getattr(exc, "winerror", None),
                                attempted=getattr(handle, "write_attempted", None))
        error.details["backup"] = backup
        raise error from exc


def _verify_saved_backup(path, identity, current):
    try:
        if boot.load_backup(path, identity) != current:
            raise ValueError("Backup differs from the card snapshot")
    except (OSError, ValueError, TypeError, AttributeError, KeyError) as exc:
        raise win.VolumeError("backup_verify", "PC / CardBackups", getattr(exc, "winerror", None)) from exc


def mark(info, backup_dir, *, allow_unlocked=False):
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ")
    with _backup_io("backup_save"):
        path = boot.backup_on_host(Path(backup_dir) / (stamp + ".json"), info["drive"])
        path.parent.mkdir(parents=True, exist_ok=True)
    with _open(info, write=True, backup=path, allow_unlocked=allow_unlocked) as (handle, identity, current, _):
        if _describe(info, backup_dir, current, identity)["state"] != "clear":
            raise ValueError("本卡已有标记或启动区异常，请重新检查。")
        target = boot.with_fields(current, (boot.MAGIC, boot.MAGIC))
        boot.check_boot(target, identity)
        with _backup_io("backup_save"):
            boot.save_backup(path, current, identity)
        unlocked = handle.lock_mode == "unlocked"
        if unlocked:
            _verify_saved_backup(path, identity, current)
            # Keep the same volume handle and refuse a remapped drive or a new
            # Windows volume serial before allowing the first marker write.
            guid = _volume_name(info["drive"])
            base = {k: v for k, v in identity.items() if k != "geometry"}
            if (guid.casefold() != info["guid"].casefold() or
                    _selection(base, guid, _volume_serial(guid)) != info["volume_id"]):
                raise ValueError(_CHANGED)
            handle.can_write = True
        try:
            verified = _apply_marker(handle, current, target, identity, "saved")
        finally:
            if unlocked:
                handle.can_write = False
        return {**_describe(info, backup_dir, verified, identity), "backup": str(path),
                "lock_attempts": handle.lock_attempts, "lock_mode": handle.lock_mode}


def clear(info, backup_dir, backup=None, *, allow_unbacked=False):
    """Use an original backup when available. Zeroing must be explicitly chosen."""
    chosen = backup or info.get("backup")
    with _backup_io("backup_read"):
        path = boot.backup_on_host(Path(chosen), info["drive"]) if chosen else None
    with _open(info, write=True, backup=path) as (handle, identity, current, _):
        if path:
            with _backup_io("backup_read"):
                target = _backup_target(path, current, identity)
        elif allow_unbacked:
            # Only a healthy, fully marked card can have its two 19-byte fields
            # cleared without a backup. This is not an original-byte restore.
            boot.check_boot(current, identity)
            if boot.fields(current) != (boot.MAGIC, boot.MAGIC):
                raise ValueError(_NO_BACKUP)
            target = boot.with_fields(current, (bytes(len(boot.MAGIC)),) * 2)
        else:
            raise ValueError(_NO_BACKUP)
        boot.check_boot(target, identity)
        verified = _apply_marker(handle, current, target, identity, "used" if path else "none")
        return {**_describe(info, backup_dir, verified, identity),
                "lock_attempts": handle.lock_attempts, "lock_mode": handle.lock_mode}


@contextmanager
def file_root(info):
    """Pin filesystem operations to the verified volume, never a reused letter."""
    if not info.get("boot_id"):
        raise ValueError("请先检查所选存储卡。")
    with _open(info) as (_, identity, current, root):
        boot.check_boot(current, identity)
        if info.get("boot_hash") != boot.digest(boot.canonical(current)):
            raise ValueError("启动区已变化，请重新检查存储卡。")
        if info.get("state") not in ("clear", "marked"):
            raise ValueError("请先恢复存储卡启动区，再操作卡包文件。")
        yield root
