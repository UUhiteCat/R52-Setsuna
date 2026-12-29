"""Host-only installer file tests. No devices, real volumes, USB or FIR required."""
from pathlib import Path
import json
import os
import struct
import tempfile
import unittest
from unittest.mock import patch
import zipfile

if __package__:
    from . import card_files as cf
else:
    import card_files as cf

ROOT = Path(__file__).resolve().parents[2]
MANIFEST = ROOT / "release/V7.4.4.json"
ARCHIVE = ROOT / "dist/V7.4.4/R52_V7_4_4_FW132.zip"


class CardFiles(unittest.TestCase):
    def setUp(self):
        host = tempfile.TemporaryDirectory()
        self.addCleanup(host.cleanup)
        self.tmp = Path(host.name)
        self.card = self.tmp / "模拟卡 A"
        self.card.mkdir()
        # Existing, staged and final card BINs must never be opened for reading.
        original = Path.open

        def guarded(path, mode='r', *args, **kwargs):
            if path.is_relative_to(self.card) and path.suffix.lower() == ".bin":
                if "r" in mode or "+" in mode:
                    self.fail(f"attempted card BIN read: {path}")
            return original(path, mode, *args, **kwargs)
        guard = patch.object(Path, 'open', guarded)
        guard.start()
        self.addCleanup(guard.stop)

    def preview(self, action="install", purge=False):
        return cf.plan(self.card, ARCHIVE, MANIFEST, action, purge)

    def commit(self, plan):
        return cf.apply(self.card, ARCHIVE, MANIFEST, json.loads(json.dumps(plan)))

    def install(self):
        return self.commit(self.preview())

    def test_fresh_reinstall_and_selective_remove(self):
        self.assertEqual(cf.verify_package(ARCHIVE, MANIFEST)["files"], 40)
        with patch.object(cf, "_flush") as flushed:
            result = self.install()
            flushed.assert_called_once_with(self.card)
        self.assertEqual(len(result["written"]), 40)
        self.assertEqual(result["written"][-2:], list(cf.BOOT))
        self.assertTrue((self.card / "CFG/SOUND").is_dir())
        user_files = {"DCIM/100EOS/shot.CR3": b"photos", "CFG/SOUND/SHUTTER.WAV": b"wav",
                      "CFG/PHOTO_LUT/Library/Warm.cube": b"modified",
                      "CFG/PHOTO_LUT/Library/My.cube": b"user cube",
                      "CFG/PHOTO_LUT/Cache/unrelated.bin": b"unknown bin",
                      "CFG/DGO_CFG/DGO28.TBL": b"personal", "CFG/DGO_CFG/DGOBLK.CFG": b"personal",
                      "CFG/DGO_CFG/DGOLOW.CFG": b"personal", "CFG/PHOTO_LUT/keep.txt": b"notes"}
        for name, data in user_files.items():
            p = self.card / name
            p.parent.mkdir(exist_ok=True, parents=True)
            p.write_bytes(data)
        cfg = self.card / "CFG/PHOTO_LUT/PLPF0.CFG"
        cfg.write_bytes(b"custom values")
        (self.card / cf.DGO_SWITCH).write_bytes(b"my dgo")
        cache_bin = self.card / "CFG/PHOTO_LUT/Cache/My.BIN"
        size = 17**3 * 12
        cache_bin.write_bytes(bytes(32 + size))
        cat = self.card / cf.CATALOG
        cat.write_bytes(struct.pack("<8s6I64s4I", b"PLUTCAT2", 2, 1, 80, 80, 0, 0,
                                    b"My.BIN", 17, size, 32 + size, 0))
        missing = self.card / "CFG/PHOTO_LUT/Library/Cyan.cube"
        missing.unlink()
        pending = self.preview()
        self.assertEqual(pending["create"], ["CFG/PHOTO_LUT/Library/Cyan.cube"])
        self.assertEqual(set(pending["replace"]), set(cf.BOOT))
        self.commit(pending)
        self.assertEqual(cfg.read_bytes(), b"custom values")
        self.assertTrue(missing.exists())
        self.commit(self.preview("remove"))
        self.assertTrue(all(not (self.card / n).exists() for n in cf.BOOT))
        self.assertTrue(cfg.exists() and cache_bin.exists() and cat.exists())
        self.assertFalse(missing.exists())
        self.commit(self.preview("remove", True))
        self.assertFalse(cfg.exists() or cache_bin.exists() or cat.exists())
        self.assertFalse((self.card / cf.DGO_SWITCH).exists())
        self.assertEqual(self.preview("remove", True)["remove"], [])
        for name, data in user_files.items():
            p = self.card / name
            if p.suffix.lower() == ".bin":
                self.assertEqual(p.stat().st_size, len(data))
            else:
                self.assertEqual(p.read_bytes(), data)

    def test_upgrade_preserves_raw_rate_until_explicit_purge(self):
        self.install()
        rate = self.card / "CFG/RAWRATE.CFG"
        self.assertEqual(rate.read_bytes(), bytes(4))
        # A previous release already has the other 39 files.
        rate.unlink()
        upgrade = self.preview()
        self.assertEqual(upgrade["create"], ["CFG/RAWRATE.CFG"])
        self.assertEqual(set(upgrade["replace"]), set(cf.BOOT))
        self.commit(upgrade)
        self.assertEqual(rate.read_bytes(), bytes(4))
        for choice in (1, 2, 3):
            selected = struct.pack("<I", choice)
            rate.write_bytes(selected)
            plan = self.preview()
            self.assertIn("CFG/RAWRATE.CFG", plan["preserve"])
            self.commit(plan)
            self.assertEqual(rate.read_bytes(), selected)
            self.commit(self.preview("remove"))
            self.assertEqual(rate.read_bytes(), selected)
            self.install()
            self.assertEqual(rate.read_bytes(), selected)
        self.commit(self.preview("remove", True))
        self.assertFalse(rate.exists())

    def test_purge_keeps_unrecognized_rate_file(self):
        self.install()
        rate = self.card / "CFG/RAWRATE.CFG"
        for other in (b"unrelated", struct.pack("<I", 4)):
            rate.write_bytes(other)
            self.commit(self.preview("remove", True))
            self.assertEqual(rate.read_bytes(), other)

    def test_upgrade_keeps_custom_wavs_reachable_and_preserves_preferences(self):
        import zlib
        directory = self.card / "CFG/SOUND"
        directory.mkdir(parents=True)
        for name in ("my.wav", "your.wav", "01-SIU.WAV"):
            (directory / name).write_bytes(b"personal")
        body = struct.pack("<II104s", 0x31444e53, 3, b"my.wav")
        config = body + struct.pack("<I", zlib.crc32(body))
        (directory / "R52SND0.CFG").write_bytes(config)
        (directory / "R52SND1.CFG").write_bytes(bytes(116))
        self.install()
        self.assertEqual(len([p for p in directory.iterdir() if p.suffix.lower()==".wav"]),8)
        self.assertEqual((directory / "01-SIU.WAV").read_bytes(), b"personal")
        self.assertEqual(self.preview()["create"], [])
        self.commit(self.preview("remove"))
        self.assertEqual((directory / "R52SND0.CFG").read_bytes(), config)
        self.commit(self.preview("remove", True))
        self.assertFalse((directory / "R52SND0.CFG").exists())
        self.assertEqual((directory / "R52SND1.CFG").read_bytes(), bytes(116))
        for name in ("my.wav","your.wav","01-SIU.WAV"):
            self.assertEqual((directory / name).read_bytes(), b"personal")

    def test_legacy_layout_keeps_custom_calibration_and_lut_files(self):
        self.install()
        cfg=self.card/'CFG'
        (cfg/'PHOTO_LUT/Cache/Preset.BIN').write_bytes(b'cache')
        (cfg/'PHOTO_LUT/Library/Personal.cube').write_bytes(b'user')
        (cfg/'SOUND/Custom.wav').write_bytes(b'my sound')
        (cfg/'DGO_CFG/DGOBLK.CFG').write_bytes(b'my profile')
        for item in (cfg/'DGO_CFG').iterdir():
            item.rename(cfg/'PHOTO_LUT'/item.name)
        (cfg/'DGO_CFG').rmdir()
        for item in list(cfg.iterdir()):
            item.rename(self.card/item.name)
        cfg.rmdir()
        # Pre-CFG cards never stored a rate choice at the root.
        (self.card/'RAWRATE.CFG').write_bytes(b'unrelated')
        planned=self.preview()
        self.assertIn("CFG/RAWRATE.CFG",planned["create"])
        self.assertGreater(len(planned['migrate']),25)
        self.assertNotIn("CFG/DGO_CFG/DGOBLK.CFG",planned["create"])
        (self.card/'PHOTO_LUT/DGOBLK.CFG').write_bytes(b'new calibration')
        with self.assertRaises(ValueError):
            self.commit(planned)
        self.install()
        self.assertEqual((cfg/'DGO_CFG/DGOBLK.CFG').read_bytes(),b'new calibration')
        self.assertEqual((cfg/'SOUND/Custom.wav').read_bytes(),b'my sound')
        self.assertEqual((cfg/'PHOTO_LUT/Cache/Preset.BIN').stat().st_size,5)
        self.assertEqual((cfg/'PHOTO_LUT/Library/Personal.cube').read_bytes(),b'user')
        self.assertEqual((cfg/'RAWRATE.CFG').read_bytes(), bytes(4))
        self.assertEqual((self.card/'RAWRATE.CFG').read_bytes(), b'unrelated')
        self.assertEqual({p.name for p in self.card.iterdir()},{*cf.BOOT,"CFG","RAWRATE.CFG"})
        self.assertEqual(self.preview()['migrate'],[])

    def test_missing_parent_folders_and_unidentified_boot(self):
        p = self.card / "AUTOEXEC.BIN"
        p.write_bytes(b"other")
        plan = self.preview("remove")
        self.assertTrue(plan["conflicts"])
        with self.assertRaises(ValueError):
            self.commit(plan)
        self.assertTrue(p.exists())
        with zipfile.ZipFile(ARCHIVE) as z:
            for name in cf.BOOT:
                (self.card / name).write_bytes(z.read(name))
        self.commit(self.preview("remove"))
        self.assertEqual(list(self.card.iterdir()), [])

    @unittest.skipUnless(os.name=="nt","Windows case-insensitive volume")
    def test_migrate_preserves_mixed_case_and_matching_default_names(self):
        legacy=self.card/"PHOTO_LUT/Library"
        legacy.mkdir(parents=True)
        with zipfile.ZipFile(ARCHIVE) as z:
            (self.card/"R52SW0.CFG").write_bytes(z.read("CFG/R52SW0.CFG"))
        for name in ("WARM.cube","cool.CUBE"):
            (legacy/name).write_bytes(name.encode())
        plan=self.preview()
        self.assertNotIn("CFG/PHOTO_LUT/Library/Warm.cube",plan["create"])
        self.assertNotIn("CFG/PHOTO_LUT/Library/Cool.cube",plan["create"])
        self.commit(plan)
        directory=self.card/"CFG/PHOTO_LUT/Library"
        self.assertEqual(len(list(directory.iterdir())),16)
        for name in ("WARM.cube","cool.CUBE"):
            self.assertIn(name,os.listdir(directory))
            self.assertEqual((directory/name).read_bytes(),name.encode())

    def test_untrusted_zip_and_manifests(self):
        extra = self.tmp / "extra.zip"
        extra.write_bytes(ARCHIVE.read_bytes())
        with zipfile.ZipFile(extra, "a") as z:
            z.writestr("../outside.bin", b"extra")
        with self.assertRaises(ValueError):
            cf.plan(self.card, extra, MANIFEST, "install")
        bad = self.tmp / "bad.json"
        meta = json.loads(MANIFEST.read_bytes())
        meta["files"]["AUTOEXEC.BIN"] = "f" * 64
        bad.write_text(json.dumps(meta))
        with self.assertRaises(ValueError):
            cf.plan(self.card, ARCHIVE, bad, "install")
        self.assertEqual(list(self.card.iterdir()), [])

    def test_stale_runtime_is_rejected(self):
        stale = self.tmp / 'old.json'
        manifest = json.loads(MANIFEST.read_bytes())
        for runtime in ('V7.3.1-CFG1', 'V7.3.1-CFG2', 'V7.3.1-FINE-Icons-C3-Slim',
                        'V7.4.0-Dev', 'V7.4.0-Slim', 'V7.4.1-Dev', 'V7.4.1-Slim',
                        'V7.4.2-Dev', 'V7.4.2-Slim', 'V7.4.3-Dev', 'V7.4.3-Slim', 'V7.4.4-Dev'):
            manifest['runtime'] = runtime
            stale.write_text(json.dumps(manifest))
            with self.subTest(runtime=runtime), self.assertRaises(ValueError):
                cf.plan(self.card, ARCHIVE, stale, "install")
        self.assertFalse(any(self.card.iterdir()))

    def test_unexpected_package_name_is_rejected(self):
        bad = self.tmp / "manifest.json"
        manifest = json.loads(MANIFEST.read_bytes())
        for key, value in (("version", "V7.4.3"), ("package", "R52_V7_4_3_FW132.zip"),
                           ("package", "other.zip"), ("firmware", "1.3.1")):
            bad.write_text(json.dumps({**manifest, key: value}), encoding="utf8")
            with self.subTest(field=key, value=value), self.assertRaises(ValueError):
                cf.verify_package(ARCHIVE, bad)

    def test_repacked_zip_cannot_set_its_own_digest(self):
        import hashlib
        payload = bytearray(ARCHIVE.read_bytes())
        payload[len(payload) // 2] ^= 1
        changed = self.tmp / ARCHIVE.name
        changed.write_bytes(payload)
        info = json.loads(MANIFEST.read_bytes())
        info["package_sha256"] = hashlib.sha256(payload).hexdigest()
        forged = self.tmp / MANIFEST.name
        forged.write_text(json.dumps(info), encoding="utf8")
        with self.assertRaisesRegex(ValueError, "完整卡包校验失败"):
            cf.verify_package(changed, forged)

    def test_modified_or_stale_preview(self):
        self.install()
        preview = self.preview("remove")
        preview["remove"].append("DCIM")
        with self.assertRaises(ValueError):
            self.commit(preview)
        preview = self.preview("remove")
        (self.card / "CFG/PHOTO_LUT/PLQ0.CFG").write_bytes(b"changed")
        with self.assertRaises(ValueError):
            self.commit(preview)
        self.assertTrue((self.card / cf.BOOT[0]).is_file())

    def test_full_disk_before_rename_leaves_old_boot_untouched(self):
        for name in cf.BOOT:
            (self.card / name).write_bytes(b"old")
        with patch.object(os, "fsync", side_effect=OSError("no space")), self.assertRaises(OSError):
            self.install()
        for name in cf.BOOT:
            self.assertEqual((self.card / name).stat().st_size, 3)
        self.assertFalse(any(self.card.rglob(".r52-*.tmp")))

    def test_conflicting_file_and_link(self):
        (self.card / "CFG").mkdir()
        p = self.card / "CFG/PHOTO_LUT"
        p.write_bytes(b"user file")
        self.assertTrue(self.preview()["conflicts"])
        p.unlink()
        other = self.tmp / "outside.txt"
        other.write_bytes(b"user")
        os.link(other, self.card / "CFG/R52SW0.CFG")
        pending = self.preview()
        self.assertTrue(pending["conflicts"])
        with self.assertRaises(ValueError):
            self.commit(pending)
        self.assertEqual(other.read_bytes(), b"user")

    def test_does_not_follow_reparse_points(self):
        external = self.tmp / "outside"
        external.mkdir()
        (self.card / "CFG").mkdir()
        link = self.card / "CFG/PHOTO_LUT"
        try:
            link.symlink_to(external, target_is_directory=True)
        except OSError:
            if os.name != "nt":
                raise
            # A junction needs no Windows developer mode or symbolic-link privilege.
            import _winapi
            _winapi.CreateJunction(str(external), str(link))
        for action in ("install", "remove"):
            planned = self.preview(action)
            self.assertTrue(planned["conflicts"])
            with self.assertRaises(ValueError):
                self.commit(planned)
        self.assertFalse(any(external.iterdir()))


if __name__ == "__main__":
    unittest.main()
