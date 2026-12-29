"""V7.4.4 card file operations. The caller pins a USB exFAT volume before use."""
import hashlib
import io
import json
import os
from pathlib import Path
import secrets
import shutil
import stat
import struct
import zipfile


PACKAGE_SHA256 = "5dbc895aba686f62ecd1bdccf1221786189cd874bd3ac344a902c5eec90d19c7"
BOOT = ("S1_AUTOEXEC.BIN", "AUTOEXEC.BIN")
CURVE = "CFG/PHOTO_LUT/PLUTXFER.BIN"
CATALOG = "CFG/PHOTO_LUT/PHOTO_LUT.CAT"
RAW_RATE = "CFG/RAWRATE.CFG"
DGO_SWITCH = "CFG/DGO_CFG/DGORAW.CFG"
DIRECTORIES = ("CFG", "CFG/DGO_CFG", "CFG/PHOTO_LUT", "CFG/PHOTO_LUT/Cache", "CFG/PHOTO_LUT/Library", "CFG/SOUND")
CALIBRATION = ("CFG/DGO_CFG/DGO28.TBL", "CFG/DGO_CFG/DGOBLK.CFG",
               "CFG/DGO_CFG/DGOLOW.CFG", "CFG/DGO_CFG/DGOAPS.CFG")


def _sha(data):
    return hashlib.sha256(data).hexdigest()


def _package(archive, manifest):
    # Snapshot the small PC archive once. Never extract paths from an untrusted ZIP.
    archive = Path(archive)
    if archive.stat().st_size != 4617750:
        raise ValueError("V7.4.4 完整卡包大小不符，请检查安装程序。")
    raw = archive.read_bytes()
    if _sha(raw) != PACKAGE_SHA256:
        raise ValueError("V7.4.4 完整卡包校验失败，请检查安装程序。")
    meta = json.loads(Path(manifest).read_bytes())
    if (meta.get("version") != "V7.4.4" or meta.get("firmware") != "1.3.2"
            or meta.get("runtime") != "V7.4.4-Slim" or meta.get("package_sha256") != PACKAGE_SHA256
            or meta.get("package") != "R52_V7_4_4_FW132.zip"
            or meta.get("empty_directories") != []
            or meta.get("package_bytes") != len(raw)):
        raise ValueError("安装清单与 V7.4.4 完整卡包不匹配。")
    with zipfile.ZipFile(io.BytesIO(raw)) as z:
        hashes = meta["files"]
        if len(hashes) != 40 or sorted(z.namelist()) != sorted(hashes):
            raise ValueError("卡包文件清单不完整或存在多余文件。")
        files = {name: z.read(name) for name in hashes}
    if any(_sha(data) != hashes[name] for name, data in files.items()):
        raise ValueError("卡包内部文件校验失败。")
    if files.get(RAW_RATE) != bytes(4):
        raise ValueError("RAW 码率默认配置不正确。")
    return files


def verify_package(archive, manifest):
    return {"version": "V7.4.4", "sha256": PACKAGE_SHA256,
            "files": len(_package(archive, manifest))}


def _stat(path, directory=False):
    try:
        info = path.lstat()
    except FileNotFoundError:
        return None
    kind = stat.S_ISDIR if directory else stat.S_ISREG
    if (not kind(info.st_mode) or getattr(info, "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT
            or (not directory and info.st_nlink > 1)):
        raise ValueError(f"路径类型冲突或存在链接，请先移走 {path.name}")
    return info


def _identity(info):
    if info is None:
        return None
    return (info.st_dev, info.st_ino, info.st_size, info.st_mtime_ns,
            getattr(info, "st_file_attributes", 0))


def _check_dirs(root, name):
    parent = root
    for part in Path(name).parts[:-1]:
        parent /= part
        if _stat(parent, True) is None:
            raise ValueError(f"目录已经变化，请重新检查 {parent.name}")


def _catalog(path, size):
    # Read only the non-BIN index. Never trust a catalog name as a path.
    if not 32 <= size <= 32 + 16 * 80:
        return None
    data = path.read_bytes()
    if len(data) != size:
        return None
    magic, version, count, stride, length, _, _ = struct.unpack_from("<8s6I", data)
    if ((magic, version, stride) != (b"PLUTCAT2", 2, 80)
            or count * stride != length or length + 32 != size):
        return None
    files = {}
    for filename, grid, payload, n, _ in struct.iter_unpack("<64s4I", data[32:]):
        try:
            name = filename.split(b"\0")[0].decode("utf-8")
        except UnicodeDecodeError:
            return None
        if (not name.lower().endswith(".bin") or len(name) <= 4
                or any(c in name for c in "/\\:") or name in files or grid not in (17, 33)
                or payload != grid**3 * 12 or n != payload + 32):
            return None
        files[name] = n
    return files


def _legacy(root, files, info, result):
    """Plan non-overwriting moves of known files on pre-CFG1 cards."""
    records = ('R52SW0.CFG','R52SW1.CFG')
    if not any((st := _stat(root / n)) and st.st_size == 32 and
               (root / n).read_bytes()[:8] == b"RGCF\x01\x00 \x00" for n in records):
        return
    # Use the card's actual spelling for CUBEs. exFAT resolves aliases by
    # case, while Photo LUT remembers the exact original filename.
    paths = {n[4:]:n for n in files if n.startswith("CFG/") and n != RAW_RATE and
             not n.startswith(("CFG/DGO_CFG/","CFG/PHOTO_LUT/Library/"))}
    paths.update({"PHOTO_LUT/"+Path(n).name:n for n in (*CALIBRATION,DGO_SWITCH)})
    for name in ("HQ600.CFG","HQ601.CFG"):
        paths[name]="CFG/"+name
    for parent in ("PHOTO_LUT","PHOTO_LUT/Cache","PHOTO_LUT/Library","SOUND"):
        if not _stat(root / parent,True):
            continue
        suffix={"SOUND":".wav","PHOTO_LUT/Cache":".bin","PHOTO_LUT/Library":".cube"}.get(parent)
        if suffix:
            for f in (root / parent).iterdir():
                if f.suffix.lower()==suffix:
                    paths[parent+"/"+f.name]="CFG/"+parent+"/"+f.name
    planned=set()
    creates={os.path.normcase(n):n for n in result["create"]}
    for old,new in sorted(paths.items(),key=lambda p:p[0] in records):
        entry=_stat(root / old)
        key=os.path.normcase(new)
        if not entry or key in planned or _stat(root / new):
            continue
        planned.add(key)
        info[old]=entry
        result['moves'].append([old,new])
        result['migrate'].append(old+'  →  '+new)
        if key in creates:
            original=creates[key]
            result['create'].remove(original)
            result['bytes']-=len(files[original])


def _move_legacy(root, fresh, info):
    for old,new in fresh['moves']:
        _check_dirs(root,old)
        _check_dirs(root,new)
        if _identity(_stat(root / old))!=_identity(info[old]) or _stat(root / new):
            raise ValueError(f"文件已变化，请重新检查 {old}")
        (root / old).rename(root / new)
    if fresh['moves']:
        for name in ('PHOTO_LUT/Cache','PHOTO_LUT/Library','PHOTO_LUT','SOUND'):
            path=root/name
            if _stat(path, True) and not any(path.iterdir()):
                path.rmdir()


def _preview(root, files, action, purge):
    if action not in ("install", "remove") or (action == "install" and purge):
        raise ValueError("操作类型无效。")
    root_stat = _stat(root, True)
    if not root_stat:
        raise ValueError("找不到目标存储卡。")
    info = {}
    result = dict(action=action, purge=bool(purge), create=[], replace=[], remove=[],
                  preserve=[], conflicts=[], mkdir=[], moves=[], migrate=[], bytes=0)
    # Do not descend through an invalid parent, including a directory junction.
    for folder in DIRECTORIES:
        try:
            if not _stat(root / folder, True) and action == "install":
                result["mkdir"].append(folder)
        except ValueError as exc:
            result["conflicts"].append(str(exc))
            return result, info

    names = set(files) | {DGO_SWITCH, *CALIBRATION, "CFG/SOUND/R52SND0.CFG", "CFG/SOUND/R52SND1.CFG"}
    listed = {os.path.normcase(name) for name in names}
    # Only enumerate the top level of the plugin's three resource folders.
    for folder, ext in (("CFG/PHOTO_LUT/Cache", ".bin"), ("CFG/PHOTO_LUT/Library", ".cube"),
                        ("CFG/SOUND", ".wav")):
        directory = root / folder
        if _stat(directory, True):
            for item in directory.iterdir():
                name = folder + "/" + item.name
                if item.suffix.lower() == ext and os.path.normcase(name) not in listed:
                    names.add(name)

    for name in sorted(names):
        try:
            entry = _stat(root / name)
        except ValueError as exc:
            result["conflicts"].append(str(exc))
            continue
        if entry:
            info[name] = entry
        if action == "install" and name in files and (not entry or name in BOOT):
            result["replace" if entry else "create"].append(name)
            result["bytes"] += len(files[name])

    if action == "install":
        result["preserve"] = sorted(set(info) - set(result["replace"]))
        try:
            _legacy(root, files, info, result)
        except ValueError as exc:
            result["conflicts"].append(str(exc))
        # Keep existing and migrated custom clips reachable in the 8-file picker.
        # Names already in use take priority, even if this is a modified example.
        def sound_path(name):
            return name.lower().startswith("cfg/sound/") and name.lower().endswith(".wav")
        occupied = {n.lower() for n in info if sound_path(n)}
        occupied.update(n.lower() for _, n in result["moves"] if sound_path(n))
        for name in list(result["create"]):
            if sound_path(name):
                if len(occupied) >= 8:
                    result["create"].remove(name)
                    result["bytes"] -= len(files[name])
                else:
                    occupied.add(name.lower())
        if shutil.disk_usage(root).free < result["bytes"]:
            result["conflicts"].append("卡上可用空间不足，无法暂存完整写入内容。")
    else:
        # Generic AUTOEXEC names alone do not identify a CrazyLantern card.
        present = [n for n in BOOT if n in info]
        identified = len(present) == 2
        if not identified:
            identified = any(n in info and info[n].st_size == 32
                             and (root / n).read_bytes()[:8] == b"RGCF\x01\x00 \x00"
                             for n in ("CFG/R52SW0.CFG", "CFG/R52SW1.CFG"))
        if any(info[n].st_size != len(files[n]) for n in present):
            identified = False
        if present and not identified:
            result["conflicts"].append("无法确认现有启动 BIN 属于 R52 插件，已停止删除。")

        catalog = _catalog(root / CATALOG, info[CATALOG].st_size) if purge and CATALOG in info else None
        for name, entry in info.items():
            if name in BOOT:
                delete = identified
            elif name in CALIBRATION:
                # Preserve custom data even when purge is requested. Only a
                # byte-identical bundled reference may be purged.
                delete = purge and entry.st_size == len(files[name]) and (root / name).read_bytes() == files[name]
            elif name == CURVE:
                delete = identified and entry.st_size == len(files[name])
            elif name == CATALOG:
                delete = purge and catalog is not None
            elif name in ("CFG/SOUND/R52SND0.CFG", "CFG/SOUND/R52SND1.CFG"):
                # Only remove a valid preference record when explicitly clearing settings.
                import zlib
                raw = (root / name).read_bytes() if purge and entry.st_size == 116 else b""
                delete = bool(raw and raw[:4] == b"SND1" and
                              zlib.crc32(raw[:-4]) == int.from_bytes(raw[-4:], "little"))
            elif name == RAW_RATE:
                # Only clear a recognized Light / S1 / S2 / S3 selection.
                delete = (purge and entry.st_size == 4 and
                          struct.unpack("<I", (root / name).read_bytes())[0] <= 3)
            elif name.endswith(".CFG") and name not in CALIBRATION:
                delete = purge
            elif name.startswith("CFG/PHOTO_LUT/Cache/") and name.lower().endswith(".bin"):
                delete = bool(catalog) and catalog.get(Path(name).name) == entry.st_size
            elif name in files:
                # User-modified examples and text always survive removal.
                delete = entry.st_size == len(files[name]) and (root / name).read_bytes() == files[name]
            else:
                delete = False
            result["remove" if delete else "preserve"].append(name)

    for name in result["remove"] + result["replace"]:
        if getattr(info[name], "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_READONLY:
            result["conflicts"].append(f"文件设置为只读，请先处理 {name}")
    return result, info


def _inspect(root, files, action, purge):
    result, info = _preview(root, files, action, purge)
    identity = {n: _identity(s) for n, s in info.items()}
    signed = [str(root), _identity(_stat(root, True))[:2], result, identity]
    result["fingerprint"] = _sha(json.dumps(signed, sort_keys=True).encode())
    return result, info


def plan(root, archive, manifest, action, purge=False):
    """Return the exact filenames to show before confirmation."""
    return _inspect(Path(root), _package(archive, manifest), action, purge)[0]


def _flush(root):
    # The installer supplies a pinned volume GUID. Tests use ordinary directories.
    if os.name != "nt" or not str(root).lower().startswith("\\\\?\\volume{"):
        return
    from windows_volume import bind_win32, checked, cleanup
    api = bind_win32()
    handle = checked("files_open", "CreateFileW", api.CreateFileW,
                     str(root).rstrip("\\"), 0x40000000, 3, None, 3, 0, None, handle=True)
    try:
        checked("files_flush", "FlushFileBuffers", api.FlushFileBuffers, handle)
    finally:
        cleanup("CloseHandle", api.CloseHandle, handle)


def _install(root, files, fresh, info, written):
    staged = {}
    for folder in fresh["mkdir"]:
        _check_dirs(root, folder)
        (root / folder).mkdir()
    try:
        # Prepare and flush all content before replacing either startup file.
        for name in fresh["create"] + fresh["replace"]:
            _check_dirs(root, name)
            tmp = (root / name).with_name(".r52-" + secrets.token_hex(10) + ".tmp")
            with tmp.open("xb") as stream:
                staged[name] = tmp
                if stream.write(files[name]) != len(files[name]):
                    raise OSError(f"写入长度不完整 {name}")
                stream.flush()
                os.fsync(stream.fileno())
        _move_legacy(root, fresh, info)
        order = [n for n in staged if n not in BOOT] + list(BOOT)
        for name in order:
            _check_dirs(root, name)
            path = root / name
            if _identity(_stat(path)) != _identity(info.get(name)):
                raise ValueError(f"文件已变化，请重新检查 {name}")
            if name in fresh["replace"]:
                staged[name].replace(path)
            else:
                staged[name].rename(path)
            written.append(name)
            del staged[name]
    finally:
        for name, tmp in staged.items():
            try:
                _check_dirs(root, name)
                tmp.unlink(missing_ok=True)
            except (ValueError, OSError):
                pass


def _remove(root, fresh, info, removed):
    for name in fresh["remove"]:
        _check_dirs(root, name)
        path = root / name
        if _identity(_stat(path)) != _identity(info[name]):
            raise ValueError(f"文件已变化，请重新检查 {name}")
        path.unlink()
        removed.append(name)
    if removed:
        for folder in reversed(DIRECTORIES):
            if "/" in folder and not _stat((root / folder).parent, True):
                continue
            path = root / folder
            if _stat(path, True) and not any(path.iterdir()):
                path.rmdir()


def apply(root, archive, manifest, plan):
    """Recreate the preview and execute only the allowlisted operations it contains."""
    root = Path(root)
    files = _package(archive, manifest)
    fresh, info = _inspect(root, files, plan["action"], plan["purge"])
    if fresh != plan:
        raise ValueError("存储卡内容与预览不一致，请重新检查。")
    if fresh["conflicts"]:
        raise ValueError("\n".join(fresh["conflicts"]))
    written, removed = [], []
    try:
        if fresh["action"] == "install":
            _install(root, files, fresh, info, written)
        else:
            _remove(root, fresh, info, removed)
        if written or removed:
            _flush(root)
    except OSError as exc:
        # Keep the original OS error, including any captured volume failure.
        # Ordinary directories do not require the Windows volume module.
        exc.card_counts = (len(written), len(removed))
        raise
    except ValueError as exc:
        failure = OSError(f"操作未完成，已写入 {len(written)} 项，已移除 {len(removed)} 项。"
                          f"请勿装入相机，重新检查后再操作。{exc}")
        failure.card_counts = (len(written), len(removed))
        raise failure from exc
    return dict(action=fresh["action"], written=written, removed=removed,
                preserved=fresh["preserve"], bytes=fresh["bytes"])
