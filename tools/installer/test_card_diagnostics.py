"""No real volume handles, elevation, card files, or camera access."""

import ctypes
import errno
import json
import sys
import unittest
from pathlib import Path
from unittest.mock import patch

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent)]
import card_diagnostics as diag
import engine
import windows_volume as win


class DiagnosticReply(unittest.TestCase):
    def setUp(self):
        self.request = dict(
            op="mark",
            confirmed=True,
            english=False,
            card=dict(
                drive="X",
                disk=7,
                label="PERSONAL_LABEL",
                capacity=1024200000000,
                serial="SERIAL_PRIVATE",
                guid="GUID_PRIVATE",
                volume_id="VOL_PRIVATE",
            ),
            backup="PC_PRIVATE/CardBackups/backup.json",
        )
        self.admin = self.enterContext(patch.object(diag, "_admin", return_value=True))

    def failure(self, exc, **extras):
        job = {**self.request, **extras}
        with patch.object(engine, "execute", side_effect=exc) as handler:
            result = engine.reply(job)
        handler.assert_called_once_with(job)
        self.assertFalse(result["ok"])
        self.assertIn("diagnostic", result)
        self.assertTrue(result["diagnostic"].startswith("CrazyLantern " + engine.MANIFEST.stem))
        text = json.dumps(result, ensure_ascii=False)
        for token in (
            "PERSONAL_LABEL",
            "SERIAL_PRIVATE",
            "GUID_PRIVATE",
            "VOL_PRIVATE",
            "PC_PRIVATE",
            "backup.json",
            "操作成功完成",
            "[WinError 0]",
        ):
            self.assertNotIn(token, text)
        return result

    def test_access_denied_while_elevated(self):
        exc = win.VolumeError("lock", "DeviceIoControl / FSCTL_LOCK_VOLUME", 5)
        exc.details.update(logical=512, physical=4096, readonly=False, disk_id="SERIAL_PRIVATE")
        res = self.failure(exc)
        self.assertIn("独占", res["error"])
        self.assertNotIn("以管理员身份", res["error"])
        self.assertIn("未写入", res["error"])
        for value in (
            "WinError 5",
            "0x00000005",
            "FSCTL_LOCK_VOLUME",
            "管理员",
            "X:",
            "磁盘 7",
            "1024.2 GB",
            "512 B",
            "4096 B",
        ):
            self.assertIn(value, res["diagnostic"])

    def test_lost_error_is_not_success(self):
        exc = win.VolumeError("open_write", "CreateFileW", 0)
        with patch.object(ctypes, "FormatError", create=True, side_effect=AssertionError):
            self.assertIn("未提供有效错误码", self.failure(exc)["diagnostic"])
            self.assertIn("no error code", self.failure(exc, english=True)["diagnostic"])

    def test_advice_depends_on_stage_and_code(self):
        for stage, code, advice in (
            ("lock", 32, "同步程序"),
            ("open_write", 19, "写保护"),
            ("extents", 87, "扇区"),
            ("read", 1117, "读卡器"),
            ("open_read", 21, "读卡器"),
            ("backup_save", 5, "备份目录"),
            ("backup_read", 5, "原始备份"),
        ):
            with self.subTest(stage=stage, code=code):
                result = self.failure(win.VolumeError(stage, "Windows", code))
                self.assertIn(advice, result["error"])
                self.assertIn("WinError " + str(code), result["diagnostic"])

    def test_differentiate_on_card_and_elevation(self):
        exc = win.VolumeError("lock", "DeviceIoControl / FSCTL_LOCK_VOLUME", 5)
        self.assertIn("目标卡运行", self.failure(exc, running_from_card=True)["error"])
        self.admin.return_value = False
        self.assertIn("管理员身份", self.failure(exc)["error"])
        self.admin.return_value = None
        self.assertIn("unknown", self.failure(exc, english=True)["diagnostic"].lower())

    def test_lock_attempts_and_unlocked_message(self):
        exc = win.VolumeError("lock", "DeviceIoControl / FSCTL_LOCK_VOLUME", 5)
        exc.details.update(lock_attempts=3, lock_errors=[5, 32, 5])
        for en in (False, True):
            res = self.failure(exc, op="force_mark", english=en)
            self.assertIn("5 → 32 → 5", res["diagnostic"])
            self.assertIn("Lock attempts  3" if en else "锁卷尝试  3 次", res["diagnostic"])
            self.assertIn("did not write" if en else "尚未写入", res["error"])
            self.assertNotIn("can_force", res)
            self.assertNotIn("部分写入", res["diagnostic"])
        res = self.failure(win.VolumeError("lock", "FSCTL_LOCK_VOLUME", 1))
        self.assertIn("驱动", res["error"])
        self.assertNotIn("扇区规格", res["error"])

    def test_force_only_for_rejected_pre_write_lock_of_checked_card(self):
        info = {**self.request["card"], "state": "clear", "boot_id": "b", "boot_hash": "h"}
        opts = dict(card=info, running_from_card=False)
        def result(stage="lock", code=5, api=win.LOCK_API, readonly=False, cleanup=None,
                   attempted=False, **kwargs):
            err = win.VolumeError(stage, api, code, attempted=attempted)
            err.details["readonly"] = readonly
            if cleanup:
                err.details["cleanup"] = cleanup
            return self.failure(err, **{**opts, **kwargs}).get("can_force", False)
        for code in (1, 5, 32, 33, 50, 170):
            self.assertIs(result(code=code), True)
        for code in (0, 19, 21, 87, 1117, 1167, 1314):
            self.assertFalse(result(code=code))
        for op in ("force_mark", "clear", "inspect", "apply", "plan", "cards"):
            self.assertFalse(result(op=op))
        for opts2 in (dict(api="CreateFileW"), dict(stage="open_write"), dict(readonly=True),
                      dict(readonly=None), dict(cleanup="CloseHandle"), dict(confirmed=False),
                      dict(attempted=True), dict(running_from_card=True), dict(card={"state": "clear"})):
            self.assertFalse(result(**opts2))
        self.admin.return_value = False
        self.assertFalse(result())

    def test_unlocked_conflict_has_correct_progress_and_no_reentry(self):
        for started in (True, False):
            error = win.VolumeError("changed", "exFAT", attempted=started)
            error.details.update(lock_mode="unlocked", backup="saved", lock_attempts=6, lock_errors=[5]*6)
            report = self.failure(error, op="force_mark")
            self.assertNotIn("can_force", report)
            self.assertIn("无锁", report["diagnostic"])
            self.assertIn("CardBackups", report["diagnostic"])
            self.assertIn("部分写入" if started else "尚未写入", report["error"])

    def test_write_and_readback_risk(self):
        for stage, name, sector in (
            ("write", "WriteFile", 12),
            ("flush", "FlushFileBuffers", 23),
            ("verify_read", "ReadFile", 0),
            ("verify", "exFAT", 0),
        ):
            exc = win.VolumeError(stage, name, 1117, offset=sector * 512, attempted=True)
            exc.details["backup"] = "saved"
            res = self.failure(exc)
            self.assertIn("部分写入", res["error"])
            self.assertNotIn("尚未写入", res["diagnostic"])
            self.assertIn("CardBackups", res["diagnostic"])
            self.assertIn(f"{sector * 512} B", res["diagnostic"])
            en = self.failure(exc, english=True)
            self.assertIn("partially written", en["error"])
            self.assertIn("WinError 1117", en["diagnostic"])

    def test_no_sensitive_paths_or_false_winerror(self):
        err = PermissionError("PC_PRIVATE/backup.json")
        err.winerror = 5
        res = self.failure(err, op="inspect")
        self.assertIn("WinError 5", res["diagnostic"])
        exc = win.VolumeError("write", "WriteFile", offset=0, size=512, done=256, attempted=True)
        res = self.failure(exc, op="clear")
        self.assertIn("256 B", res["diagnostic"])
        self.assertIn("恢复启动区标记", res["diagnostic"])
        self.assertNotIn("WinError", res["diagnostic"])

    def test_file_flush_separate_from_boot_write(self):
        err = win.VolumeError("files_flush", "FlushFileBuffers", 1117)
        err.card_counts = (3, 0)
        res = self.failure(err, op="apply", plan={"action": "install"})
        self.assertIn("卡包", res["diagnostic"])
        self.assertIn("3 / 0", res["diagnostic"])
        self.assertNotIn("部分写入", res["error"])

    def test_file_full_without_winerror(self):
        err = OSError(errno.ENOSPC, "PC_PRIVATE/backup.json")
        err.card_counts = (0, 0)
        res = self.failure(err, op="apply", plan={"action": "install"})
        self.assertIn("空间不足", res["diagnostic"])
        self.assertIn("0 / 0", res["diagnostic"])
        self.assertIn("可用空间", res["error"])
        self.assertNotIn("WinError", res["diagnostic"])

    def test_refused_or_unrelated_operations_do_not_run(self):
        with patch.object(engine.card, "mark") as mark:
            self.assertFalse(engine.reply({**self.request, "confirmed": False})["ok"])
            mark.assert_not_called()
        with patch.object(engine, "execute", side_effect=OSError("unrelated")):
            self.assertEqual(engine.reply({"op": "camera"}), {"ok": False, "error": "unrelated"})
        self.assertNotIn("diagnostic", engine.reply({"op": "card_nonexistent", "card": {}}))

    @unittest.skipUnless(sys.platform == "win32", "Windows-only ctypes semantics")
    def test_actual_ctypes_private_slot(self):
        # Look up a nonexistent module in this process. No driver or device calls.
        api = ctypes.WinDLL("kernel32", use_last_error=True)
        fn = api.GetModuleHandleW
        fn.argtypes = [ctypes.c_wchar_p]
        fn.restype = ctypes.c_void_p
        with self.assertRaises(win.VolumeError) as caught:
            win.checked("identify", "GetModuleHandleW", fn, "R52-test-unloaded-module-b4cc2479.dll")
        self.assertEqual(caught.exception.code, 126)
        self.assertEqual(caught.exception.winerror, 126)


if __name__ == "__main__":
    unittest.main()
