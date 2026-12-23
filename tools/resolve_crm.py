"""Optional R52 Open Gate CRM capacity repair for Windows. No DLL is shipped or loaded.

Run without a write action to inspect a Resolve installation. This changes
allocation sizes in one known SDK only. It does not edit media or Resolve.exe.
"""
import argparse
import csv
import hashlib
import json
import os
from pathlib import Path
import stat
import struct
import subprocess
import tempfile

SIZE = 7266632
DIGEST = {
    "original": "75481252ed5e12a699a5e9732207552baab3fe9233fd686b1eed1f9e47bda3dc",
    "cpu": "4cd365706573f9129014487c7925811d7a056cce3a1e8e4c0483e337ee6119df",
    "cuda": "dae6f0626608246b2f8f0c0fbec481fb1f8b0433880657529376f2193b1284da",
    "opencl": "89a9f0b904974aae25d623ac0fa3eb8e426fdfa44afc90d6df108d654e43cd15",
}
# Existing 2.10.0.22 capacity recipes. All addresses are file offsets.
HOST = [0x4a611, 0x4a628, 0x4a63f, 0x4a656, 0x4a67f, 0x4a696, 0x4a6ad,
        0x4a6c4, 0x4a6d7, 0x4a6ea, 0x4a6fd, 0x4a710, 0x4a726, 0x4c650]
CUDA = [(0x38e3d, 'bd', 72_000_000), (0x38e42, '41be', 288_000_000),
        (0x4a06f, 'bd', 72_000_000), (0x4a074, 'be', 288_000_000),
        (0x38d27, 'bb', 288_000_000), (0x90da7, '41be', 288_000_000)]
OPENCL = [(0x1f5aa, '41be', 288_000_000), (0x271b6, 'bb', 288_000_000),
          (0x272d2, 'bd', 144_000_000), (0x272d7, '41be', 288_000_000),
          (0x4a347, 'bd', 288_000_000), (0x4a34c, '41be', 144_000_000)]
NEW = {72_000_000: 96_000_000, 144_000_000: 192_000_000, 288_000_000: 384_000_000}

BACKUP = "CrmSdk.dll.R52-original.bak"
MODES = {"original": 0, "cpu": 14, "cuda": 20, "opencl": 26}
DEFAULT = Path(os.environ.get("ProgramW6432") or os.environ.get("ProgramFiles", r"C:\Program Files")) / "Blackmagic Design" / "DaVinci Resolve"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def identify(data):
    fingerprint = sha(data)
    return next((k for k, v in DIGEST.items() if v == fingerprint), "unknown")


def convert(data, target):
    """Validate the full input and every operand, then verify the exact output."""
    current = identify(data)
    if len(data) != SIZE or current not in MODES or target not in MODES:
        raise ValueError("不支持此 CRM SDK 文件，未作更改。")
    sites = [(at, "b9", 72_000_000) for at in HOST] + CUDA + OPENCL
    result = bytearray(data)
    for i, (offset, prefix, capacity) in enumerate(sites):
        opcode = bytes.fromhex(prefix)
        pos = offset + len(opcode)
        old = NEW[capacity] if i < MODES[current] else capacity
        new = NEW[capacity] if i < MODES[target] else capacity
        if data[offset:pos+4] != opcode + struct.pack("<I", old):
            raise ValueError("SDK 内容与修复规则不匹配。")
        struct.pack_into("<I", result, pos, new)
    if sha(result) != DIGEST[target]:
        raise ValueError("生成的 SDK 文件未通过校验。")
    return bytes(result)


def running():
    """Check only for Resolve. No termination or process injection."""
    import ctypes
    buf = ctypes.create_unicode_buffer(32768)
    n = ctypes.windll.kernel32.GetSystemDirectoryW(buf, len(buf))
    if not 0 < n < len(buf):
        raise OSError("无法确认达芬奇是否已经退出。")
    try:
        result = subprocess.run([str(Path(buf.value) / "tasklist.exe"), "/FI", "IMAGENAME eq Resolve.exe",
                                 "/FO", "CSV", "/NH"], stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                timeout=12, creationflags=subprocess.CREATE_NO_WINDOW)
    except (OSError, subprocess.TimeoutExpired) as exc:
        raise OSError("无法确认达芬奇是否已经退出。") from exc
    if result.returncode or not result.stdout.strip():
        raise OSError("无法确认达芬奇是否已经退出。")
    return any(row and row[0].casefold() == "resolve.exe"
               for row in csv.reader(result.stdout.decode("ascii", "replace").splitlines()))


def local_folder(value):
    folder = Path(value or DEFAULT)
    if folder.name.casefold() == "resolve.exe":
        folder = folder.parent
    if not folder.is_absolute() or ".." in folder.parts or folder.drive.startswith("\\\\"):
        raise ValueError("请选择本机的达芬奇安装目录。")
    if os.name == "nt":
        import ctypes
        if ctypes.windll.kernel32.GetDriveTypeW(str(folder.anchor)) != 3:
            raise ValueError("请选择本机的达芬奇安装目录。")
    for part in [*reversed(folder.parents), folder]:
        if part.is_symlink() or (os.name == "nt" and part.is_junction()):
            raise ValueError("请直接选择安装目录，不使用链接。")
    return folder


def regular(path):
    info = path.lstat()
    if not stat.S_ISREG(info.st_mode) or info.st_nlink != 1 or getattr(info, "st_file_attributes", 0) & 0x400:
        raise ValueError("请直接选择安装目录，不使用链接。")
    return info


def inspect(value=None):
    folder = local_folder(value)
    exe, dll, bak = folder/"Resolve.exe", folder/"CrmSdk.dll", folder/BACKUP
    state = dict(folder=str(folder), file=str(dll), backup=str(bak), mode="missing",
                 digest="", saved=False, conflict=False)
    try:
        regular(exe)
        info = regular(dll)
    except FileNotFoundError:
        return state
    if info.st_size != SIZE:
        return dict(state, mode="unknown")
    data = dll.read_bytes()
    state.update(mode=identify(data), digest=sha(data))
    if os.path.lexists(bak):
        state["saved"] = regular(bak).st_size == SIZE and sha(bak.read_bytes()) == DIGEST["original"]
        state["conflict"] = not state["saved"]
    return state


def write_verified(path, data, expected, replace_digest=None):
    """Publish only a verified local image. The backup is never overwritten."""
    with tempfile.NamedTemporaryFile(dir=path.parent, prefix="R52-CRM-", suffix=".tmp", delete=False) as out:
        stage = Path(out.name)
        try:
            out.write(data)
            out.flush()
            os.fsync(out.fileno())
        except BaseException:
            out.close()
            stage.unlink(missing_ok=True)
            raise
    try:
        if sha(stage.read_bytes()) != expected:
            raise OSError("临时文件校验失败。")
        if replace_digest is None:
            # Windows rename fails if the backup name was taken.
            if os.name == "nt":
                os.rename(stage, path)
            else:
                os.link(stage, path)
        else:
            if running():
                raise ValueError("请先完全退出达芬奇，再重试。")
            regular(path)
            if sha(path.read_bytes()) != replace_digest:
                raise ValueError("SDK 已发生变化，请重新检测。")
            os.replace(stage, path)
    finally:
        stage.unlink(missing_ok=True)
    if sha(path.read_bytes()) != expected:
        raise OSError("写入后校验失败，请检查原件备份。")


def change(value, target, expected, confirmed):
    if confirmed is not True or target not in ("original", "cuda", "opencl"):
        raise ValueError("需要在窗口中确认操作。")
    state = inspect(value)
    if state["mode"] not in MODES:
        raise ValueError("不支持此 CRM SDK 文件，未作更改。")
    if not expected or state["digest"] != expected:
        raise ValueError("SDK 已发生变化，请重新检测。")
    if state["mode"] == target:
        return dict(state, changed=False)
    if state["conflict"]:
        raise ValueError("备份文件与原版不符，请先将它移到其他目录。")
    if running():
        raise ValueError("请先完全退出达芬奇，再重试。")
    dll, backup = Path(state["file"]), Path(state["backup"])
    data = dll.read_bytes()
    if sha(data) != expected:
        raise ValueError("SDK 已发生变化，请重新检测。")
    original = convert(data, "original")
    desired = convert(original, target)
    if not state["saved"]:
        write_verified(backup, original, DIGEST["original"])
    if regular(backup).st_size != SIZE or sha(backup.read_bytes()) != DIGEST["original"]:
        raise ValueError("备份文件与原版不符，请先将它移到其他目录。")
    write_verified(dll, desired, DIGEST[target], expected)
    updated = inspect(value)
    if updated["digest"] != DIGEST[target] or not updated["saved"]:
        raise OSError("写入后校验失败，请检查原件备份。")
    return dict(updated, changed=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--folder", type=Path, default=DEFAULT, help="Resolve folder or Resolve.exe")
    action = parser.add_mutually_exclusive_group()
    action.add_argument("--apply", choices=("cuda", "opencl"), help="CPU+CUDA or CPU+CUDA+OpenCL")
    action.add_argument("--restore", action="store_true", help="Restore the exact original SDK")
    parser.add_argument("--confirm", action="store_true",
                        help="Confirm replacement. A modified DLL invalidates its original signature and may require more RAM/VRAM.")
    a = parser.parse_args()
    try:
        result = inspect(a.folder)
        target = "original" if a.restore else a.apply
        if target:
            if not a.confirm:
                parser.error("Use --confirm to change CrmSdk.dll. The patch invalidates the original signature and may use more RAM/VRAM.")
            result = change(a.folder, target, result["digest"], a.confirm)
        print(json.dumps(result, ensure_ascii=False, indent=2))
        if result["mode"] in ("unknown", "missing"):
            return 2
    except (ValueError, OSError, subprocess.TimeoutExpired) as exc:
        parser.error(str(exc))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
