"""One request per isolated host process. No device I/O on startup."""
from contextlib import redirect_stdout, redirect_stderr
from datetime import datetime
from pathlib import Path
import ctypes
import hashlib
import io
import json
import os
import sys
import tempfile
import uuid

HERE = Path(__file__).resolve().parent
TOOLS = HERE.parent
ROOT = TOOLS.parent
CAMERA = TOOLS / "camera"
sys.path[:0] = [str(HERE), str(TOOLS), str(CAMERA), str(CAMERA / "usb")]

import card
import card_files

PKG = ROOT / "release/R52_V7_4_3_FW132.zip"
MANIFEST = ROOT / "release/V7.4.3.json"
DATA = Path(os.environ["LOCALAPPDATA"]) / "CrazyLantern/R52"
BACKUPS = DATA / "CardBackups"


def verify_contents():
    return card_files.verify_package(PKG, MANIFEST)


def require_compatible(identity):
    if (not identity or identity.get("compatible") is not True or
            identity.get("version") != "1.3.2" or not identity.get("device")):
        raise ValueError("请在「机身 BOOT」页连接相机并读取机身版本。")
    return identity["device"]


def read_version(expected=None):
    # Storage-only commands do not import the camera back end.
    from device_version import read_version as read_usb
    return read_usb(expected=expected)


def camera_result(report, action, expected, rc=0):
    if rc or not report.get("completed") or not report.get("service_ended"):
        detail = str(report.get("error", "未收到完整的相机回执"))
        if "Camera changed" in detail:
            raise RuntimeError("检测到相机已更换，请重新查询状态。")
        if "exactly one" in detail.lower():
            raise RuntimeError("请仅连接一台 EOS R5 Mark II，并关闭正在占用 USB 的软件。")
        raise RuntimeError("相机操作未确认完成，请勿自动重试。请检查 USB 连接与操作记录。\n" + detail)
    if not report.get("wpd_device_id") or (expected and report["wpd_device_id"] != expected):
        raise RuntimeError("相机身份与上次查询不一致，请重新查询。")
    if report.get("action") != action:
        raise RuntimeError("机身操作回执不匹配。")
    last = report.get("after") or report["before"]
    main, sub = (last[side][1] for side in ("main", "s1"))
    if main != sub or main not in (0, 0xffffffff):
        raise RuntimeError("机身两侧的 BOOT 状态不一致或未知，请停止操作。")
    if action != "status" and bool(main) != (action == "enable"):
        raise RuntimeError("机身启动标志未达到预期状态，请查看操作记录。")
    device = report["wpd_device_id"]
    return dict(enabled=bool(main), device=device,
                label=hashlib.sha256(device.encode()).hexdigest()[:8].upper(),
                changed=bool(report.get('mutation_requested')))


def camera(job):
    action = job["action"]
    if action not in ("status", "enable", "disable") or job.get("idle") is not True:
        raise ValueError("请先确认相机已取卡、开机并处于空闲状态。")
    device = require_compatible(job.get('identity'))
    if action != "status" and (job.get("device") != device or job.get("confirmed") is not True):
        raise ValueError("请先查询相机并确认机身 BOOT 设置。")
    # The card can be prepared with the camera disconnected. Camera commands
    # always re-read the connected device before opening the BootDisk session.
    current = read_version(expected=device)
    if require_compatible(current) != device:
        raise RuntimeError("相机已更换，请重新读取机身版本。")
    import bootdisk
    run = DATA / "Camera" / (datetime.now().strftime("%Y%m%d-%H%M%S-") + uuid.uuid4().hex[:8])
    session = "WPD-" + hashlib.sha256(device.encode()).hexdigest()[:8]
    args = ["bootdisk.py", action, "--run", "--camera-id", session, "--out", str(run),
            "--camera-cardless-idle", "--expected-wpd-id", device]
    if action != "status":
        args += ["--confirm-boot-change"]
    old = sys.argv
    log = io.StringIO()
    code = 0
    try:
        sys.argv = args
        with redirect_stdout(log), redirect_stderr(log):
            bootdisk.main()
    except SystemExit as exc:
        code = exc.code
    finally:
        sys.argv = old
    receipt = run / "receipt.json"
    if not receipt.is_file():
        raise RuntimeError("未收到机身回执。\n" + log.getvalue()[-320:])
    result = camera_result(json.loads(receipt.read_bytes()), action, device, code)
    result["version"] = current["version"]
    result["receipt"] = str(receipt)
    return result


def execute(job):
    op = job["op"]
    if op == "resolve_crm":
        import resolve_crm
        folder = job.get("folder")
        if job["action"] == "inspect":
            return resolve_crm.inspect(folder)
        if job["action"] != "change" or job.get("confirmed") is not True:
            raise ValueError("需要在窗口中确认操作。")
        return resolve_crm.change(folder, job["target"], job["expected"], True)
    if op in ("calibrate", "offline") and (TOOLS/"dgo").is_dir():
        sys.path.insert(0, str(TOOLS/"dgo"))
        import calibrate
        if op == 'calibrate':
            if job.get("confirmed") is not True or job.get('mode','complete')!='complete':
                raise ValueError("需要在窗口中确认操作。")
            dest=DATA/'DGO'/datetime.now().strftime('%Y%m%d-%H%M%S-%f')
            return calibrate.compute(job['input'],dest,english=job.get('english') is True)
        import complete, rawpy
        assert complete.TOTAL==64
        assert rawpy.libraw_version >= (0,22,0)
    if op == "offline":
        import resolve_crm
        if len(resolve_crm.DIGEST) != 4:
            raise ValueError("CRM SDK 校验清单不完整。")
        import bootdisk, boot_flow, boot_native, wpd_factory  # noqa: F401 - offline packaging check
        if not __debug__ or ctypes.sizeof(ctypes.c_void_p) != 8:
            raise ValueError("需要 x64 运行环境。")
        result = verify_contents()
        # Exercise the packaged error renderer without opening any actual drive.
        from card_diagnostics import explain
        from windows_volume import VolumeError
        result["card_failure"] = explain(
            {"op": "mark", "card": {"drive": "X", "label": "PRIVATE_LABEL"}},
            VolumeError("lock", "DeviceIoControl / FSCTL_LOCK_VOLUME", 5),
            MANIFEST.stem,
        )
        # A private, newly created test directory in the extracted runtime.
        # This path accepts no drive, destination or payload from the caller.
        with tempfile.TemporaryDirectory(dir=ROOT) as tmp:
            root = Path(tmp)
            sample = root / "DCIM/照片.txt"
            sample.parent.mkdir()
            sample.write_bytes(b"fixture")
            for action, key in (("install", "written"), ("remove", "removed")):
                preview = card_files.plan(root, PKG, MANIFEST, action, purge=action == "remove")
                outcome = card_files.apply(root, PKG, MANIFEST, json.loads(json.dumps(preview)))
                if len(outcome[key]) != result['files'] or sample.read_bytes() != b"fixture":
                    raise ValueError("模拟卡包测试未通过。")
                result[key] = len(outcome[key])
        return result
    if op == "version":
        return read_version()
    if op == "camera":
        return camera(job)
    if op in ("mark", "clear", "apply", "force_mark") and job.get("confirmed") is not True:
        raise ValueError("需要在窗口中确认操作。")
    if op == "cards":
        return {"items": card.list_cards()}
    info = job["card"]
    if op == "inspect":
        return card.inspect(info, BACKUPS)
    if op == "mark":
        return card.mark(info, BACKUPS)
    if op == "force_mark":
        from card_diagnostics import _admin, force_context
        if job.get("risk_accepted") is not True or not force_context(job, _admin()):
            raise ValueError("需要在窗口中确认操作。")
        return card.mark(info, BACKUPS, allow_unlocked=True)
    if op == "clear":
        backup = Path(job['backup']) if job.get('backup') else None
        return card.clear(info, BACKUPS, backup=backup, allow_unbacked=job.get("unbacked") is True)
    if op in ("plan", "apply"):
        if info['state'] not in ('clear', 'marked'):
            raise ValueError("请先恢复启动区，再管理卡包文件。")
        with card.file_root(info) as root:
            if op == "plan":
                return card_files.plan(root, PKG, MANIFEST, job["action"], job.get("purge") is True)
            return card_files.apply(root, PKG, MANIFEST, job["plan"])
    raise ValueError("未知操作。")


def reply(request):
    try:
        result = {"ok": True, "data": execute(request)}
    except Exception as exc:
        if isinstance(request, dict) and request.get("op") in ("cards", "inspect", "mark", "clear", "plan", "apply", "force_mark"):
            from card_diagnostics import explain
            report = explain(request, exc, MANIFEST.stem)
            if report is not None:
                return report
        result = {"ok": False, "error": str(exc) or type(exc).__name__}
    return result


def main():
    try:
        request = json.loads(sys.stdin.buffer.read())
        result = reply(request)
    except Exception as exc:
        result = {"ok": False, "error": str(exc) or type(exc).__name__}
    sys.stdout.buffer.write(json.dumps(result, ensure_ascii=False).encode("utf-8"))


if __name__ == "__main__":
    main()
