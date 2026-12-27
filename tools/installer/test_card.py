"""Offline only. All volume access is replaced by an exFAT image and fake IDs."""
from contextlib import contextmanager
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent)]
import card
import card_boot as boot
from check_offline import fixture


class SimulatedCard(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.base = Path(temporary.name)
        self.backups = self.base / "备份 案例"
        self.image = self.base / "exfat.img"
        self.original = fixture()
        self.image.write_bytes(self.original)
        self.guid = "\\\\?\\Volume{2baea920-920a-40b7-8774-b0cf6e2b8aa1}\\"
        self.disk = dict(mode="usb_exfat", partition=1, offset=2048*512,
                         partition_bytes=4096*512, disk_bytes=8192*512,
                         serial="reader A", disk_id="CARD001")
        self.win_serial = 0xff002233  # deliberately unlike the exFAT fixture serial
        self.row = dict(drive="X", guid=self.guid, label="测试", disk=8,
                        capacity=4096*512, free=1024*512,
                        volume_id=card._selection(self.disk, self.guid, self.win_serial))

        @contextmanager
        def simulated_open(letter, write, backup, *, allow_unlocked=False):
            self.assertEqual(letter, "X")
            with boot.open_image(self.image, write) as (handle, _):
                handle.lock_attempts = int(write)
                handle.lock_mode = ("unlocked" if allow_unlocked else "locked") if write else "read"
                yield handle, self.disk

        self.enterContext(patch.object(card, "_volume_name", return_value=self.guid))
        self.enterContext(patch.object(card, "_volume_serial", return_value=self.win_serial))
        self.enterContext(patch.object(card, "_bin_count", return_value=2))
        self.enterContext(patch.object(card.win, "open_volume", simulated_open))
        self.enterContext(patch.object(card.win, "bind_win32", side_effect=AssertionError("device IO")))

    def inspect(self):
        return card.inspect(self.row, self.backups)

    def test_enumeration_and_round_trip(self):
        drive = {**self.disk, **self.row}
        with patch.object(card.subprocess, "run",
                          return_value=subprocess.CompletedProcess([], 0, json.dumps([drive]))):
            self.assertEqual(card.list_cards(), [self.row])
        initial = self.inspect()
        self.assertEqual(initial["bins"], 2)
        self.assertEqual(initial["state"], "clear")
        with card.file_root(initial) as root:
            self.assertEqual(str(root), self.guid)
        marked = card.mark(initial, self.backups)
        self.assertEqual(marked["bins"], 2)
        self.assertEqual(marked["fields"], [True, True])
        self.assertTrue(Path(marked["backup"]).is_file())
        metadata = {**self.disk, "geometry": boot.regions(self.original[:boot.SIZE], self.disk)}
        self.assertEqual(boot.load_backup(Path(marked["backup"]), metadata), self.original[:boot.SIZE])
        self.assertEqual(self.inspect()["backup"], marked["backup"])
        with self.assertRaises(ValueError):
            card.mark(initial, self.backups)
        with self.assertRaises(ValueError):
            with card.file_root(initial):
                self.fail("stale card claim accepted")
        result = card.clear(self.inspect(), self.backups)
        self.assertEqual(result["bins"], 2)
        self.assertEqual(result["state"], "clear")
        self.assertEqual(self.image.read_bytes(), self.original)

    def test_swap_and_reformat_blocked(self):
        info = self.inspect()
        with patch.object(card, "_volume_serial", return_value=0x11223344):
            with self.assertRaises(ValueError):
                card.mark(info, self.backups)
        with patch.object(card, "_volume_name", return_value="different"):
            with self.assertRaises(ValueError):
                card.mark(info, self.backups)
        self.disk["serial"] = "reader B"
        with self.assertRaises(ValueError):
            card.mark(info, self.backups)
        self.assertEqual(self.image.read_bytes(), self.original)
        self.disk["serial"] = "reader A"
        image = bytearray(self.original)
        for base in (0, boot.REGION):
            image[base + 100] ^= 1
        changed = boot.fix_checksums(image)
        self.image.write_bytes(changed)
        with self.assertRaises(ValueError):
            with card.file_root(info):
                self.fail("replacement card accepted")
        self.assertEqual(self.image.read_bytes(), changed)

    def test_unlocked_mark_reuses_original_backup_format_and_locked_restore(self):
        initial = self.inspect()
        marked = card.mark(initial, self.backups, allow_unlocked=True)
        self.assertEqual(marked["lock_mode"], "unlocked")
        self.assertEqual(marked["boot_id"], initial["boot_id"])
        self.assertEqual(self.image.read_bytes(), boot.with_fields(self.original, (boot.MAGIC, boot.MAGIC)))
        metadata = {**self.disk, "geometry": boot.regions(self.original[:boot.SIZE], self.disk)}
        self.assertEqual(boot.load_backup(Path(marked["backup"]), metadata), self.original[:boot.SIZE])
        self.assertEqual(self.inspect()["backup"], marked["backup"])
        restored = card.clear(marked, self.backups)
        self.assertEqual(restored["lock_mode"], "locked")
        self.assertEqual(self.image.read_bytes(), self.original)

    def test_strict_plan_refuses_any_other_edit(self):
        data = self.original[:boot.SIZE]
        target = bytearray(boot.with_fields(data, (boot.MAGIC, boot.MAGIC)))
        target[160] ^= 1
        with boot.open_image(self.image, True) as (handle, _):
            with self.assertRaises(ValueError):
                boot.install_plan(data, boot.fix_checksums(target), handle, strict=True)
        self.assertEqual(self.image.read_bytes(), self.original)

    def test_cli_backup_after_interruption(self):
        marked = card.mark(self.inspect(), self.backups)
        full = self.image.read_bytes()
        path = Path(marked["backup"]).rename(self.base / "my-card.json")
        for count in (1, 2, 3):
            with self.subTest(count=count):
                image = bytearray(self.original)
                for sector in boot.WRITE_ORDER[:count]:
                    start = sector * boot.SECTOR
                    image[start:start+boot.SECTOR] = boot.sector(full, sector)
                image[112] = 42
                self.image.write_bytes(image)
                interrupted = self.inspect()
                self.assertEqual(interrupted["bins"], -1)
                self.assertIn(interrupted["state"], {"partial", "damaged"})
                with self.assertRaises(ValueError):
                    card.clear(interrupted, self.backups, allow_unbacked=True)
                self.assertEqual(image, self.image.read_bytes())
                restored = card.clear(interrupted, self.backups, backup=path)
                self.assertEqual(restored["state"], "clear")
                self.assertEqual(self.image.read_bytes()[112], 42)
                self.assertEqual(boot.canonical(self.image.read_bytes()), boot.canonical(self.original))

    def test_direct_clear_is_opt_in_and_limited(self):
        marked = boot.with_fields(self.original, [boot.MAGIC]*2)
        self.image.write_bytes(marked)
        info = self.inspect()
        self.assertIsNone(info["backup"])
        with self.assertRaises(ValueError):
            card.clear(info, self.backups)
        self.assertEqual(self.image.read_bytes(), marked)
        result = card.clear(info, self.backups, allow_unbacked=True)
        self.assertEqual(result["fields"], [False, False])
        self.assertEqual(self.image.read_bytes(), boot.with_fields(self.original, [bytes(19)]*2))

    def test_invalid_backup_and_unrelated_damage(self):
        marked = card.mark(self.inspect(), self.backups)
        data = self.image.read_bytes()
        bad_backup = json.loads(Path(marked["backup"]).read_bytes())
        bad_backup["target"]["disk_id"] = "wrong disk"
        other = self.base / "other.json"
        other.write_text(json.dumps(bad_backup))
        with self.assertRaises(ValueError):
            card.clear(marked, self.backups, backup=other, allow_unbacked=True)
        self.assertEqual(data, self.image.read_bytes())
        broken = bytearray(data)
        broken[144] ^= 1
        self.image.write_bytes(broken)
        info = self.inspect()
        self.assertEqual(info["state"], "damaged")
        self.assertIsNone(info["backup"])
        with self.assertRaises(ValueError):
            card.clear(info, self.backups, backup=marked["backup"])
        self.assertEqual(self.image.read_bytes(), broken)


class BinStatOnly(unittest.TestCase):
    def test_presence_and_permissions(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self.assertEqual(card._bin_count(root), 0)
            (root / "AUTOEXEC.BIN").touch()
            self.assertEqual(card._bin_count(root), 1)
            (root / "S1_AUTOEXEC.BIN").touch()
            with patch.object(Path, "open", side_effect=AssertionError("unexpected BIN read")):
                self.assertEqual(card._bin_count(root), 2)
            with patch.object(Path, "stat", side_effect=PermissionError):
                self.assertEqual(card._bin_count(root), -1)


if __name__ == "__main__":
    unittest.main()
