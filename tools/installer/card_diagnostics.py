"""Actionable, shareable card diagnostics. Never include device IDs, paths or raw requests."""

import ctypes
import errno
import re
import sys

from windows_volume import VolumeError, eligible_lock_failure

ACTIONS = {
    "cards": ("刷新存储卡", "Refresh cards"),
    "inspect": ("检查存储卡", "Inspect card"),
    "force_mark": ("强制设置卡标记", "Force card marker"),
    "mark": ("设置卡标记", "Set card marker"),
    "clear": ("清除卡标记", "Clear card marker"),
    "restore": ("恢复启动区标记", "Restore boot marker"),
    "plan": ("检查卡包文件", "Check card files"),
    "install": ("写入卡包", "Install card files"),
    "remove": ("移除卡包", "Remove card files"),
}
STAGES = {
    "identify": ("识别存储卡卷", "Identify card volume"),
    "metadata": ("查询磁盘和分区", "Query disk and partition"),
    "backup_volume": ("检查电脑备份位置", "Check backup location"),
    "backup_save": ("在电脑保存启动区备份", "Save boot backup on this PC"),
    "backup_read": ("读取启动区备份", "Read boot backup"),
    "backup_verify": ("核对电脑上的启动区备份", "Verify boot backup on this PC"),
    "open_read": ("以只读方式打开卷", "Open volume for reading"),
    "open_write": ("以读写方式打开卷", "Open volume for reading and writing"),
    "extents": ("核对卷对应的磁盘和分区", "Verify volume extent"),
    "lock": ("独占锁定卷", "Lock volume for exclusive access"),
    "allocate": ("分配读写缓冲区", "Allocate aligned buffer"),
    "read": ("读取启动区", "Read boot regions"),
    "write": ("写入启动区", "Write boot sector"),
    "flush": ("将启动区更改刷入存储卡", "Flush boot sector"),
    "verify_read": ("写入后回读启动区", "Read back boot regions"),
    "verify": ("核对写入结果", "Verify boot regions"),
    "changed": ("核对启动区是否发生变化", "Check for concurrent boot changes"),
    "files_open": ("为卡包刷盘打开卷", "Open volume to flush card files"),
    "files_flush": ("将卡包更改刷入存储卡", "Flush card files"),
    "files": ("处理卡包文件", "Process card files"),
    "cleanup": ("释放卷或缓冲区", "Release volume or buffer"),
    "other": ("访问存储卡", "Access card"),
}
CODES = {
    1: ("不支持此操作", "Incorrect function"),
    2: ("找不到文件", "File not found"),
    3: ("找不到路径", "Path not found"),
    5: ("拒绝访问", "Access denied"),
    19: ("介质受写保护", "Media write protected"),
    21: ("设备未就绪", "Device not ready"),
    23: ("数据循环冗余检查失败", "Data error (CRC)"),
    27: ("找不到扇区", "Sector not found"),
    31: ("设备无法正常工作", "Device not functioning"),
    32: ("共享冲突", "Sharing violation"),
    33: ("锁定冲突", "Lock violation"),
    50: ("设备不支持此请求", "Request not supported"),
    87: ("参数错误", "Invalid parameter"),
    112: ("磁盘空间不足", "Disk full"),
    121: ("设备响应超时", "Device timeout"),
    170: ("设备正忙", "Device busy"),
    995: ("操作已中止", "Operation aborted"),
    1117: ("设备读写错误", "I/O device error"),
    1167: ("设备未连接", "Device disconnected"),
    1314: ("缺少所需权限", "Required privilege missing"),
}
REGIONS = {
    0: ("主启动区标记", "Primary marker"),
    11: ("主启动区校验", "Primary checksum"),
    12: ("备启动区标记", "Backup marker"),
    23: ("备启动区校验", "Backup checksum"),
}


def _admin():
    try:
        return bool(ctypes.windll.shell32.IsUserAnAdmin())
    except (AttributeError, OSError):
        return None


def force_context(job, elevated):
    info = job.get("card") or {}
    return (elevated is True and job.get("confirmed") is True and job.get("running_from_card") is False
            and info.get("state") == "clear"
            and all(info.get(k) for k in ("drive", "guid", "volume_id", "boot_id", "boot_hash")))


def _advice(stage, code, elevated, on_card, readonly):
    if stage == "changed":
        return (
            "检测到其他变化，已停止操作。请保留备份并检查存储卡。",
            "The boot regions changed unexpectedly. Keep the backup and inspect the card.",
        )
    if stage == "cleanup":
        return (
            "请退出助手，重新打开后检查存储卡。",
            "Close the assistant, reopen it and inspect the card.",
        )
    if stage.startswith("backup_"):
        if stage == "backup_read":
            return (
                "请选择这张卡在电脑上的原始备份，确认文件可读。",
                "Select this card’s original backup on the PC and check read access.",
            )
        return (
            "请检查电脑备份目录的写入权限和可用空间。",
            "Check write access and free space in the PC backup folder.",
        )
    if code == 19 or readonly is True:
        return (
            "请检查 SD 卡或转接套的锁定开关，以及读卡器或系统的写保护。",
            "Check the card or adapter lock switch and any reader or system write protection.",
        )
    if code in (21, 23, 27, 31, 121, 1117, 1167):
        return (
            "请检查卡和读卡器连接，必要时更换 USB 接口或读卡器。",
            "Check the card and reader connection. Try another USB port or reader if needed.",
        )
    if stage == "lock" and code in (1, 50):
        return (
            "当前存储设备或驱动未接受锁卷请求。请尝试其他读卡器或电脑。",
            "The device or driver did not accept the lock request. Try another reader or PC.",
        )
    if code in (1, 50, 87):
        return (
            "请核对读卡器驱动和扇区规格，必要时换用其他读卡器。",
            "Check the reader driver and sector size. Try another reader if needed.",
        )
    if stage in ("open_write", "lock", "files_open") and on_card:
        return (
            "安装助手正在从目标卡运行。请退出助手，将 EXE 复制到电脑后从电脑启动。",
            "The assistant is running from this card. Exit, copy it to your PC and start it there.",
        )
    if code in (5, 1314) and elevated is False:
        return (
            "请以管理员身份重新启动助手，并检查系统的存储访问策略。",
            "Restart as administrator and check the storage access policy.",
        )
    if stage == "lock" and code == 5:
        return (
            "请关闭访问存储卡的文件夹、照片导入或同步程序。若仍被拒绝，可换读卡器或电脑再试。",
            "Close folders, importers and sync apps using the card. If access is still denied, try another reader or PC.",
        )
    if stage == "lock" or code in (32, 33, 170):
        return (
            "请关闭正在访问这张卡的文件夹窗口、照片导入或同步程序，再检查存储卡。",
            "Close folder windows, importers or sync apps using the card, then inspect it again.",
        )
    if code in (5, 1314):
        return (
            "请检查占用存储卡的程序、写保护和系统的可移动存储访问策略。",
            "Check for apps using the card, write protection and removable storage policies.",
        )
    if code == 112:
        return ("请检查剩余磁盘空间。", "Check available disk space.")
    if stage == "allocate":
        return ("请释放电脑内存后重新打开助手。", "Free some memory and reopen the assistant.")
    return (
        "请核对读卡器连接和存储卡状态，并保留诊断信息。",
        "Check the reader and card status and keep the diagnostic details.",
    )


def explain(job, exc, version):
    op = job.get("op")
    if op not in ("cards", "inspect", "mark", "clear", "plan", "apply", "force_mark"):
        return None
    counts = getattr(exc, "card_counts", None)
    os_errno = getattr(exc, "errno", None)
    if not isinstance(exc, VolumeError):
        if not isinstance(exc, OSError):
            return None
        # Avoid logging arbitrary paths from Python filesystem errors.
        original = exc.__cause__ if isinstance(exc.__cause__, OSError) else exc
        stage = "files" if op in ("apply", "plan") else "metadata" if op == "cards" else "other"
        exc = VolumeError(
            stage,
            "Windows",
            getattr(original, "winerror", None),
            attempted=None if op in ("mark", "clear", "force_mark") else False,
        )

    en = int(job.get("english") is True)

    def pick(zh, english):
        return (zh, english)[en]

    stage = exc.stage if exc.stage in STAGES else "other"
    action = op
    if op == "apply":
        action = "remove" if (job.get("plan") or {}).get("action") == "remove" else "install"
    if op == "clear" and (job.get("backup") or (job.get("card") or {}).get("backup")):
        action = "restore"
    info = job.get("card") or {}
    letter = info.get("drive")
    drive = letter + ":" if isinstance(letter, str) and re.fullmatch("[A-Z]", letter) else ""
    disk = info.get("disk")
    target = [drive] if drive else []
    if type(disk) is int:
        target.append(pick("磁盘 ", "Disk ") + str(disk))
    if type(info.get("capacity")) is int:
        target.append(f"{info['capacity'] / 1e9:.1f} GB")
    if target:
        target.append("exFAT / USB")
    elevated = _admin()
    rights = (
        pick("未知", "Unknown")
        if elevated is None
        else (pick("管理员", "Administrator") if elevated else pick("普通用户", "Standard user"))
    )
    code = exc.code
    readonly = exc.details.get("readonly")
    on_card = job.get("running_from_card") is True
    if exc.done is not None:
        reason = pick("传输不完整", "Incomplete transfer")
    elif code:
        status = CODES[code][en] if code in CODES else ""
        if not status:
            try:
                status = " ".join(ctypes.FormatError(code).split())[:160]
            except (AttributeError, OSError, OverflowError, ValueError):
                status = ""
        reason = f"WinError {code} (0x{code:08X})" + (" · " + status if status else "")
    elif code == 0:
        reason = pick(
            "调用失败，Windows 未提供有效错误码（0）",
            "Call failed. Windows supplied no error code (0).",
        )
    elif os_errno == errno.ENOSPC:
        reason = pick("磁盘空间不足", "Disk full") + f" (errno {os_errno})"
    else:
        reason = pick("未返回系统错误码", "No system error code was returned")
    label = STAGES[stage][en]
    if stage == "lock":
        title = pick(
            f"无法独占访问 {drive} 存储卡。", f"Could not lock the {drive} card for exclusive access."
        )
    else:
        title = pick(f"{label}失败。", f"Failed to {label[0].lower() + label[1:]}.")
    advice = _advice(stage, code, elevated, on_card, readonly)[en]
    if stage == "files" and code is None and os_errno == errno.ENOSPC:
        advice = pick("请检查存储卡的可用空间。", "Check free space on the card.")
    if op in ("mark", "clear", "force_mark"):
        if exc.details.get("verified"):
            state = pick(
                "启动区已校验通过，请勿重复写入。", "Boot verification passed. Do not repeat the write."
            )
        elif exc.attempted is False:
            state = pick("本次尚未写入启动区。", "This attempt did not write to the boot regions.")
        else:
            state = pick(
                "启动区可能已部分写入。请勿装入相机，保留备份，先点「检查存储卡」。",
                "The boot regions may be partially written. Keep the backup and inspect the card before using it in the camera.",
            )
    elif op == "apply":
        state = pick(
            "卡包文件可能已变更，请先检查存储卡。",
            "Card files may have changed. Inspect the card before use.",
        )
    else:
        state = pick("本次操作只读。", "This operation was read-only.")
    if stage == "verify":
        advice = pick(
            "回读结果未通过校验，请勿反复写入。",
            "The result could not be verified. Do not repeat the write.",
        )
    header = f"CrazyLantern {version}"
    if hasattr(sys, "getwindowsversion"):
        header += f" · Windows build {sys.getwindowsversion().build}"
    details = [header, pick("操作", "Action") + "  " + ACTIONS[action][en]]
    if target:
        details.append(pick("目标", "Target") + "  " + " · ".join(target))
    details.append(pick("权限", "Access") + "  " + rights)
    if on_card:
        details.append(pick("安装助手位于目标卡", "Assistant running from the selected card"))
    logical, physical = (exc.details.get(k) for k in ("logical", "physical"))
    if type(logical) is int and type(physical) is int:
        ro = (
            pick("未知", "unknown")
            if type(readonly) is not bool
            else pick("是", "yes")
            if readonly
            else pick("否", "no")
        )
        details.append(
            pick(
                f"扇区  逻辑 {logical} B / 物理 {physical} B · 只读标志 {ro}",
                f"Sector  logical {logical} B / physical {physical} B · read-only {ro}",
            )
        )
    details.extend(
        [
            pick("步骤", "Stage") + "  " + label,
            pick("接口", "API") + "  " + exc.api,
            pick("系统", "System") + "  " + reason,
        ]
    )
    attempts = exc.details.get("lock_attempts")
    if type(attempts) is int and attempts > 0:
        note = pick(f"锁卷尝试  {attempts} 次", f"Lock attempts  {attempts}")
        codes = exc.details.get("lock_errors")
        if codes and all(type(value) is int for value in codes):
            note += pick(" · 错误码 ", " · errors ") + " → ".join(map(str, codes))
        details.append(note)
    if exc.details.get("lock_mode") == "unlocked":
        details.append(pick("访问方式  无锁", "Access mode  Unlocked"))
    if exc.offset is not None:
        note = (
            REGIONS[exc.offset // 512][en]
            if stage in ("write", "flush") and exc.offset // 512 in REGIONS
            else ""
        )
        pos = pick(f"卷内偏移  {exc.offset} B", f"Volume offset  {exc.offset} B")
        if note:
            pos += pick(f" · 扇区 {exc.offset // 512} ", f" · sector {exc.offset // 512} ") + note
        if exc.size is not None:
            pos += pick(f" · 请求 {exc.size} B", f" · requested {exc.size} B")
        if exc.done is not None:
            pos += pick(f" · 完成 {exc.done} B", f" · transferred {exc.done} B")
        details.append(pos)
    if exc.details.get("backup") == "saved":
        details.append(
            pick(
                "原始启动区备份已保存在电脑的 CardBackups 目录。",
                "Original boot regions saved to CardBackups on this PC.",
            )
        )
    if op == "apply" and counts is not None:
        details.append(
            pick("卡包已写入 / 已移除", "Card files written / removed")
            + f"  {counts[0]} / {counts[1]}"
        )
    if exc.details.get("cleanup") in ("VirtualFree", "CloseHandle"):
        details.append(pick("资源释放异常  ", "Cleanup failed  ") + exc.details["cleanup"])
    details.append(state)
    report = {"ok": False, "error": f"{title}\n{advice}\n{state}", "diagnostic": "\n".join(details)}
    if (op == "mark" and eligible_lock_failure(exc) and readonly is False
            and force_context(job, elevated)):
        report["can_force"] = True
    return report
