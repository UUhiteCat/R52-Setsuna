"""CRM tests use only non-executable fixtures in a temporary folder."""
import json
import os
from pathlib import Path
import struct
import tempfile
import unittest
from unittest.mock import patch

import engine
import resolve_crm as crm


class CrmTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.frames = {}
        # Synthetic data, not a PE file. Deliberately independent of the GUI.
        for key, count in (("original", 0), ("cpu", 14), ("cuda", 20), ("opencl", 26)):
            x = bytearray(0x100000)
            for i, (a, pre, capacity) in enumerate([(a, "b9", 72000000) for a in crm.HOST] +
                                                     crm.CUDA + crm.OPENCL):
                part = bytes.fromhex(pre) + struct.pack("<I", capacity * 4 // 3 if i < count else capacity)
                x[a:a+len(part)] = part
            cls.frames[key] = bytes(x)

    def setUp(self):
        directory = self.enterContext(tempfile.TemporaryDirectory())
        self.folder = Path(directory)/"测试 Resolve"
        self.folder.mkdir()
        self.exe = self.folder/"Resolve.exe"
        self.dll = self.folder/"CrmSdk.dll"
        self.bak = self.folder/crm.BACKUP
        self.exe.write_bytes(b"mock only")
        self.dll.write_bytes(self.frames["original"])
        self.enterContext(patch.object(crm, "SIZE", len(self.frames["original"])))
        self.enterContext(patch.object(crm, "DIGEST", {k:crm.sha(x) for k,x in self.frames.items()}))
        self.busy = self.enterContext(patch.object(crm, "running", return_value=False))

    def change(self, target, **args):
        job = dict(op="resolve_crm",folder=str(self.folder),action="change",
                   expected=crm.sha(self.dll.read_bytes()),target=target,confirmed=True)
        job.update(args)
        return engine.execute(job)

    def test_offline_inspection_and_idempotent(self):
        before = self.dll.stat().st_mtime_ns
        with patch.object(engine.card, "list_cards", side_effect=AssertionError), \
             patch.object(engine, "read_version", side_effect=AssertionError):
            state = engine.execute(dict(op="resolve_crm",folder=str(self.exe),action="inspect"))
        self.assertEqual(state["mode"], "original")
        self.assertFalse(self.change("original")["changed"])
        self.assertEqual(before,self.dll.stat().st_mtime_ns)
        self.assertFalse(self.bak.exists())
        self.busy.assert_not_called()

    def test_both_paths_and_restore(self):
        for mode in ("cuda","opencl","cuda","original"):
            result = self.change(mode)
            self.assertEqual(result["mode"],mode)
            self.assertEqual(self.dll.read_bytes(),self.frames[mode])
            self.assertEqual(self.bak.read_bytes(),self.frames["original"])
            self.assertTrue(result["saved"])
        self.assertEqual(self.exe.read_bytes(),b"mock only")

    def test_legacy_patch_without_backup(self):
        for mode in ("cpu","cuda","opencl"):
            self.dll.write_bytes(self.frames[mode])
            self.assertEqual(self.change("original")["mode"],"original")
            self.assertEqual(self.bak.read_bytes(),self.frames["original"])
            self.bak.unlink()

    def test_bad_input_and_unknown_modes(self):
        self.exe.unlink()
        self.assertEqual(crm.inspect(self.folder)["mode"],"missing")
        self.exe.write_bytes(b"mock")
        for blob in (b"unknown",self.frames["original"][:-1]+b"x"):
            self.dll.write_bytes(blob)
            self.assertEqual(crm.inspect(self.folder)["mode"],"unknown")
            with self.assertRaises(ValueError):self.change("cuda")
            self.assertEqual(self.dll.read_bytes(),blob)
        self.assertFalse(self.bak.exists())

    def test_confirmation_and_freshness(self):
        for args in (dict(confirmed=False),dict(confirmed=1),dict(expected="stale"),dict(action="bad")):
            with self.assertRaises(ValueError):self.change("cuda",**args)
        with self.assertRaises(ValueError):self.change("custom")
        self.assertFalse(self.bak.exists())
        self.assertEqual(self.dll.read_bytes(),self.frames["original"])

    def test_conflicting_backup(self):
        self.bak.write_bytes(b"preserve this")
        with self.assertRaises(ValueError):self.change("cuda")
        self.assertEqual(self.bak.read_bytes(),b"preserve this")
        self.assertEqual(self.dll.read_bytes(),self.frames["original"])

    def test_resolve_starts_during_operation(self):
        self.busy.side_effect = [True, False, True]
        with self.assertRaises(ValueError):self.change("cuda")
        self.assertFalse(self.bak.exists())
        with self.assertRaises(ValueError):self.change("cuda")
        self.assertEqual(self.bak.read_bytes(),self.frames["original"])
        self.assertEqual(self.dll.read_bytes(),self.frames["original"])
        self.assertFalse(list(self.folder.glob("*.tmp")))

    def test_no_substitution_or_partial_overwrite(self):
        with patch.object(os, "replace", side_effect=PermissionError):
            with self.assertRaises(PermissionError):self.change("cuda")
        self.assertEqual(self.dll.read_bytes(),self.frames["original"])
        self.assertEqual(self.bak.read_bytes(),self.frames["original"])
        self.assertFalse(list(self.folder.glob("*.tmp")))
        self.dll.unlink()
        os.link(self.bak,self.dll)
        with self.assertRaises(ValueError):crm.inspect(self.folder)

    def test_localized_errors(self):
        import ast
        messages=json.loads((Path(__file__).parent/"English.json").read_bytes())
        for node in ast.walk(ast.parse(Path(crm.__file__).read_text(encoding="utf8"))):
            if isinstance(node,ast.Raise) and isinstance(node.exc,ast.Call) and node.exc.args:
                arg=node.exc.args[0]
                if isinstance(arg,ast.Constant) and not arg.value.isascii():
                    self.assertIn(arg.value,messages)


if __name__=="__main__":
    unittest.main()
