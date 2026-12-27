"""Exercise the real installer and BootDisk state machines with virtual devices only."""
from contextlib import nullcontext
import json
from pathlib import Path
from types import SimpleNamespace
import sys
import tempfile
import unittest
from unittest.mock import patch

import engine
import bootdisk


class SimulatedCamera(unittest.TestCase):
    """Use the real engine, CLI, receipt writer and flow with an inert bridge."""
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.root = Path(work.name)
        self.enterContext(patch.object(engine, 'DATA', self.root))
        self.device = "mock-R52-a"
        self.end_ok = True
        self.wrong_version = False
        self.idle = True
        self.failure = None
        self.corrupt_neighbor = False
        self.mutations = []
        self.values = dict(main=0, s1=0)
        self.uploads = 0
        self.opens = 0
        self.closes = 0
        self.instances = []
        self.calls = []
        self.last_dir = None
        cam = self

        class NativeMock:
            # A constructor accepting a payload would fail this integration test.
            __slots__ = ("action", "receipt_dir", "read_count")
            def __init__(self, action, receipt_dir):
                cam.assertIn(action, ("status", "enable", "disable"))
                self.action, self.receipt_dir = action, Path(receipt_dir)
                self.read_count = 0
                cam.instances.append(self)
                cam.last_dir = self.receipt_dir

            def verify_identity(self, expected_device):
                cam.calls.append("identity")
                if expected_device != cam.device:
                    raise RuntimeError("Camera changed since selection")
                cam.opens += 1
                return dict(device_id=cam.device, model="Canon EOS R5 Mark II",
                            main_firmware="1.4.0" if cam.wrong_version else "1.3.2",
                            s1_firmware="1.3.2", idle=cam.idle)

            def read_states(self):
                self.read_count += 1
                cam.calls.append("read")
                result = dict(main=[11, cam.values["main"], 12, 13, 14, 15, 16, 17],
                              s1=[21, cam.values["s1"], 22, 23, 24, 25, 26, 27])
                if self.read_count == 2 and cam.corrupt_neighbor:
                    result["s1"][2] ^= 1
                return result

            def prerequisite(self):
                cam.calls.append("prerequisite")
                return True

            def stop_view(self):
                cam.calls.append("stop_view")
                return True

            def change(self, cpu, enabled):
                # The actual atomic receipt already exists before each call.
                r = json.loads((self.receipt_dir / "receipt.json").read_bytes())
                cam.assertEqual(r["stage"], "request_" + cpu)
                cam.assertTrue(r["mutation_requested"])
                cam.assertFalse(r["completed"])
                cam.assertFalse(r["original_module_used"])
                cam.calls.append("change_" + cpu)
                cam.mutations.append((cpu, enabled))
                cam.values[cpu] = 0xffffffff if enabled else 0
                if cam.failure == "change_" + cpu:
                    raise OSError("simulated uncertain " + cpu + " reply")
                return True

            def change_main(self, enabled):
                return self.change("main", enabled)

            def change_s1(self, enabled):
                return self.change("s1", enabled)

            def close(self):
                cam.calls.append("close")
                cam.closes += 1
                if not cam.end_ok:
                    raise OSError("fixture termination failure")
                return True

        self.identity = dict(device=self.device, model="Canon EOS R5 Mark II", version="1.3.2", compatible=True)
        self.current = dict(self.identity)
        self.reader = self.enterContext(patch.object(engine, "read_version", return_value=self.current))
        self.enterContext(patch.dict(sys.modules, {
            "boot_native": SimpleNamespace(NativeBoot=NativeMock),
            "device_version": SimpleNamespace(read_version=lambda: self.current),
            # An accidental import of the old loader or a real USB provider fails.
            "wpd_factory": None, "wpd_probe": None, "r5m2_module_check": None,
            "r5m2_service_check": None,
        }))
        read_bytes = Path.read_bytes
        def guarded_read(path):
            if path.name.lower() == "k494.original.bin":
                raise AssertionError("Unexpected original-module dependency")
            return read_bytes(path)
        self.enterContext(patch.object(Path, "read_bytes", guarded_read))

    def request(self, action="status", **kw):
        job = dict(op="camera", action=action, identity=self.identity, idle=True)
        job.update(kw)
        return engine.execute(job)

    def receipt(self):
        return json.loads((self.last_dir / "receipt.json").read_bytes())

    def test_cycle_and_idempotence(self):
        status = self.request()
        self.assertFalse(status["enabled"])
        self.assertFalse(status["changed"])
        self.assertEqual(self.uploads, 0)
        for action, expected, changed in (("enable", True, True), ("enable", True, False), ("disable", False, True)):
            status = self.request(action, confirmed=True, device=status["device"])
            self.assertEqual(status["enabled"], expected)
            self.assertEqual(status["changed"], changed)
            receipt = self.receipt()
            self.assertTrue(receipt["completed"] and receipt["service_ended"])
            self.assertFalse(receipt["original_module_used"])
            self.assertEqual(receipt["backend"], "native_boot_c1")
            self.assertEqual(receipt["wpd_device_id"], self.device)
            self.assertEqual(receipt["action"], action)
        self.assertEqual(self.mutations, [("main", True), ("s1", True), ("main", False), ("s1", False)])
        self.assertEqual(self.uploads, 0)
        self.assertEqual((self.opens, self.closes), (4, 4))
        self.assertTrue(all(not hasattr(i, "payload") and not hasattr(i, "upload_body") for i in self.instances))
        self.assertIsNone(sys.modules["r5m2_module_check"])
        self.assertIsNone(sys.modules["wpd_factory"])

    def test_swap_missing_confirmation_and_wrong_firmware(self):
        old = self.request()["device"]
        with self.assertRaises(ValueError):
            self.request("enable", device=old)
        self.assertEqual(len(self.instances), 1)
        self.device = "mock-R52-b"
        with self.assertRaises(RuntimeError):
            self.request("enable", device=old, confirmed=True)
        self.assertEqual(self.opens, 1)
        self.device = old
        self.wrong_version = True
        with self.assertRaises(RuntimeError):
            self.request("enable", device=self.device, confirmed=True)
        self.assertFalse(self.mutations)
        self.assertFalse(self.uploads)
        self.assertEqual(self.receipt()["errors"][0]["stage"], "verify_identity")

    def test_usb_rechecked_before_boot_session(self):
        status = self.request()
        self.reader.assert_called_once_with(expected=self.device)
        self.current.update(compatible=False, version="1.4.0")
        with self.assertRaises(ValueError):
            self.request("enable", device=status["device"], confirmed=True)
        self.assertEqual(self.opens, 1)
        self.assertEqual(self.reader.call_count, 2)
        self.assertEqual(len(self.instances), 1)
        self.assertFalse(self.uploads)
        self.assertFalse(self.mutations)

    def test_inconsistent_or_missing_termination(self):
        self.values["main"] = 0xffffffff
        with self.assertRaises(RuntimeError):
            self.request("disable", device=self.device, confirmed=True)
        self.assertFalse(self.mutations)
        self.values["main"] = 0
        self.end_ok = False
        with self.assertRaises(RuntimeError):
            self.request("enable", device=self.device, confirmed=True)
        self.assertEqual(self.mutations, [("main", True), ("s1", True)])
        receipt = self.receipt()
        self.assertFalse(receipt["completed"] or receipt["service_ended"])
        self.assertEqual(receipt["errors"][-1]["stage"], "close")
        self.assertEqual(self.closes, 2)
        self.assertEqual(self.uploads, 0)

    def test_one_side_failure_stops_without_retry_or_rollback(self):
        self.failure = "change_main"
        with self.assertRaises(RuntimeError):
            self.request("enable", device=self.device, confirmed=True)
        receipt = self.receipt()
        self.assertEqual(self.mutations, [("main", True)])
        self.assertEqual(self.values, dict(main=0xffffffff, s1=0))
        self.assertEqual(receipt["attempted_changes"], ["main"])
        self.assertEqual(receipt["acknowledged_changes"], [])
        self.assertIsNone(receipt["after"])
        self.assertTrue(receipt["state_uncertain"] and receipt["partial_change_possible"])
        self.assertFalse(receipt["completed"])
        self.assertTrue(receipt["service_ended"])
        self.assertEqual(self.calls[-2:], ["change_main", "close"])

    def test_s1_failure_remains_uncertain_even_if_flags_have_changed(self):
        self.failure = "change_s1"
        with self.assertRaises(RuntimeError):
            self.request("enable", device=self.device, confirmed=True)
        r = self.receipt()
        self.assertEqual(self.mutations, [("main", True), ("s1", True)])
        self.assertEqual(self.values, dict(main=0xffffffff, s1=0xffffffff))
        self.assertEqual(r["acknowledged_changes"], ["main"])
        self.assertTrue(r["state_uncertain"] and r["partial_change_possible"])
        self.assertFalse(r["completed"])
        self.assertIsNone(r["after"])
        self.assertEqual(self.calls[-2:], ["change_s1", "close"])

    def test_neighbor_change_is_not_success(self):
        self.corrupt_neighbor = True
        with self.assertRaises(RuntimeError):
            self.request("enable", device=self.device, confirmed=True)
        r = self.receipt()
        self.assertFalse(r["completed"])
        self.assertTrue(r["service_ended"] and r["state_uncertain"])
        self.assertEqual(r["errors"][0]["stage"], "read_after")

    def test_idle_recheck_applies_to_status_and_idempotent_change(self):
        self.idle = False
        for action in ("status", "disable"):
            with self.subTest(action=action), self.assertRaises(RuntimeError):
                self.request(action, device=self.device, confirmed=True)
        self.assertEqual(self.opens, 2)
        self.assertFalse(self.mutations)
        self.assertNotIn("prerequisite", self.calls)
        self.assertNotIn("stop_view", self.calls)
        self.assertNotIn("read", self.calls)


class CardIsolation(unittest.TestCase):
    def setUp(self):
        self.root = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.reader = self.enterContext(patch.object(engine, "card", autospec=True))
        self.reader.list_cards.return_value = [{"drive": "X"}]
        self.reader.inspect.return_value = {"drive": "X", "state": "clear"}
        self.reader.mark.return_value = {"drive": "X", "state": "marked"}
        self.reader.clear.return_value = self.reader.inspect.return_value
        self.reader.file_root.side_effect = lambda _: nullcontext(self.root)
        self.enterContext(patch.object(engine, "PKG", engine.ROOT / "dist/V7.4.3/R52_V7_4_3_FW132.zip"))
        self.enterContext(patch.object(engine, "CAMERA", self.root / "missing-camera-tools"))
        self.enterContext(patch.dict(sys.modules, {
            name: None for name in ("bootdisk", "device_version", "wpd_factory", "wpd_probe",
                                    "r5m2_module_check", "r5m2_service_check", "boot_native", "boot_flow")
        }))
        for name in ("require_compatible", "read_version", "camera"):
            self.enterContext(patch.object(engine, name, side_effect=AssertionError(name)))

    def test_full_card_cycle_without_camera(self):
        for context in ({}, {"identity": dict(device="other", compatible=False, version="1.1.1")}):
            with self.subTest(context=context):
                def run(op, context=context, **kwargs):
                    return engine.execute(dict(op=op, **context, **kwargs))

                item, = run("cards")["items"]
                card = run("inspect", card=item)
                install = run("plan", card=card, action="install")
                self.assertEqual(len(run("apply", card=card, plan=install, confirmed=True)["written"]), 39)
                marked = run("mark", card=card, confirmed=True)
                self.assertEqual(marked["state"], "marked")
                restored = run("clear", card=marked, confirmed=True)
                self.assertEqual(restored["state"], "clear")
                remove = run("plan", card=restored, action="remove", purge=True)
                self.assertEqual(len(run("apply", card=restored, plan=remove, confirmed=True)["removed"]), 39)
                self.assertEqual(list(self.root.iterdir()), [])

    def test_force_requires_explicit_risk_and_inspected_clear_card(self):
        info = dict(drive="X", state="clear", guid="mock", volume_id="id", boot_id="b", boot_hash="hash")
        request = dict(op="force_mark", confirmed=True, risk_accepted=True, running_from_card=False, card=info)
        with patch("card_diagnostics._admin", return_value=True) as admin:
            for changes in ({"risk_accepted": False}, {"risk_accepted": "true"}, {"risk_accepted": 1},
                            {"running_from_card": True}, {"card": {**info, "state": "damaged"}},
                            {"card": {**info, "boot_hash": ""}}, {"confirmed": False}):
                self.assertFalse(engine.reply({**request, **changes})["ok"])
            for field in ("confirmed", "risk_accepted", "running_from_card"):
                self.assertFalse(engine.reply({k: v for k, v in request.items() if k != field})["ok"])
            for admin.return_value in (None, False):
                self.assertFalse(engine.reply(request)["ok"])
            self.reader.mark.assert_not_called()
            admin.return_value = True
            self.assertTrue(engine.reply(request)["ok"])
            self.reader.mark.assert_called_once_with(info, engine.BACKUPS, allow_unlocked=True)
            self.reader.mark.reset_mock()
            self.assertTrue(engine.reply({**request, "op": "mark"})["ok"])
            self.reader.mark.assert_called_once_with(info, engine.BACKUPS)
        self.reader.clear.assert_not_called()
        self.reader.file_root.assert_not_called()

    def test_card_mutations_require_confirmation(self):
        for op in ("mark", "clear", "apply", "force_mark"):
            for options in ({}, {"confirmed": False}, {"confirmed": "true"}):
                with self.subTest(op=op, options=options), self.assertRaises(ValueError):
                    engine.execute(dict(op=op, card={"state": "clear"}, **options))
        self.reader.mark.assert_not_called()
        self.reader.clear.assert_not_called()
        self.reader.file_root.assert_not_called()


class InputTests(unittest.TestCase):
    def test_camera_still_requires_compatible_identity(self):
        with patch.object(engine, "read_version", side_effect=AssertionError("called WPD")), \
                patch.object(bootdisk, "main", side_effect=AssertionError("called BOOT tool")):
            for action in ("status", "enable", "disable"):
                for identity in (None, {}, dict(version="1.1.1", compatible=True, device="mock")):
                    with self.subTest(action=action, identity=identity), self.assertRaises(ValueError):
                        engine.execute(dict(op="camera", action=action, idle=True, device="mock",
                                            identity=identity, confirmed=True))

    def test_version_query_does_not_open_bootdisk_session(self):
        sample = dict(version="1.1.1", compatible=False, device="mock")
        with patch.object(engine,"verify_contents",side_effect=AssertionError("checked card package")), \
                patch.object(engine,"read_version",return_value=sample), \
                patch.object(bootdisk,"main",side_effect=AssertionError("called BOOT tool")):
            self.assertEqual(engine.execute(dict(op="version")),sample)


if __name__ == "__main__":
    unittest.main()
