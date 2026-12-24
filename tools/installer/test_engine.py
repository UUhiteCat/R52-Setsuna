"""Exercise the real installer and BootDisk state machines with virtual devices only."""
from contextlib import contextmanager, nullcontext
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
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.enterContext(patch.object(engine, 'DATA', Path(work.name)))
        self.device = "mock-R52-a"
        self.end_ok = True
        self.wrong_version = False
        self.mutations = []
        self.values = dict(main=0, s1=0)
        self.uploads = 0
        self.opens = 0
        cam = self

        class MockModule:
            def __init__(self, dev, journal, payload):
                self.payload = payload
                self.upload_body = b'mock'

            def data_out(self, code, data, params=()):
                cam.assertTrue(self.allowed_packet(code, data, params))
                if data == self.upload_body:
                    cam.uploads += 1

            def event(self, name, args=(), **kwargs):
                if name == "SetBootDisk":
                    cam.mutations.append(args[0])
                    cam.values = dict.fromkeys(('main','s1'), 0xffffffff if args[0] else 0)
                if name == 'Peek32' or name=='ExecuteEventProcFactoryIPC' and args[0]=='Peek32':
                    secondary = name != 'Peek32'
                    table = dict(bootdisk.S1_CANARIES if secondary else bootdisk.CANARIES)
                    if cam.wrong_version:
                        return 1
                    table[bootdisk.S1_FLAG if secondary else bootdisk.MAIN_FLAG] = cam.values['s1' if secondary else 'main']
                    return table.get(args[-1],0)
                return 0

            def no_data(self, code):
                if not cam.end_ok:
                    raise OSError('fixture termination failure')

        @contextmanager
        def opened(expected_id=None):
            self.assertEqual(expected_id,self.device)
            self.opens += 1
            yield SimpleNamespace(call=lambda *a:None)

        ole = SimpleNamespace(CoInitializeEx=lambda *a:None, CoUninitialize=lambda:None)
        module = SimpleNamespace(ole=ole, ModuleCheck=MockModule, open_camera=opened,
                                 encode=lambda name,params:(name,params))
        self.enterContext(patch.dict(sys.modules, {
            'wpd_factory':SimpleNamespace(device_ids=lambda:[self.device]),
            'r5m2_module_check':module, 'r5m2_service_check':SimpleNamespace(Journal=lambda p:None)
        }))
        self.identity = dict(device=self.device, model="Canon EOS R5 Mark II", version="1.3.2", compatible=True)
        self.current = dict(self.identity)
        self.reader = self.enterContext(patch.object(engine,'read_version',return_value=self.current))

    def request(self,action='status',**kw):
        return engine.execute(dict(op='camera', action=action, identity=self.identity, idle=True, **kw))

    def test_cycle_and_idempotence(self):
        status=self.request()
        self.assertFalse(status["enabled"])
        self.assertEqual(self.uploads,0)
        for action,expected,changed in (("enable",True,True),("enable",True,False),("disable",False,True)):
            status=self.request(action,confirmed=True,device=status['device'])
            self.assertEqual(status["enabled"],expected)
            self.assertEqual(status["changed"],changed)
            self.assertTrue(json.loads(Path(status['receipt']).read_bytes())['service_ended'])
        self.assertEqual(self.mutations,[1,0])
        self.assertEqual(self.uploads,2)

    def test_swap_missing_confirmation_and_wrong_firmware(self):
        old=self.request()['device']
        with self.assertRaises(ValueError):
            self.request("enable", device=old)
        self.device = 'mock-R52-b'
        with self.assertRaises(RuntimeError):
            self.request("enable", device=old, confirmed=True)
        self.assertEqual(self.opens,1)
        self.device = old
        self.wrong_version=True
        with self.assertRaises(RuntimeError):
            self.request("enable",device=self.device,confirmed=True)
        self.assertFalse(self.uploads)

    def test_usb_rechecked_before_boot_session(self):
        status=self.request()
        self.reader.assert_called_once_with(expected=self.device)
        self.current.update(compatible=False, version="1.4.0")
        with self.assertRaises(ValueError):
            self.request("enable", device=status["device"], confirmed=True)
        self.assertEqual(self.opens,1)
        self.assertEqual(self.reader.call_count,2)
        self.assertFalse(self.uploads)
        self.assertFalse(self.mutations)

    def test_inconsistent_or_missing_termination(self):
        self.values["main"]=0xffffffff
        with self.assertRaises(RuntimeError):
            self.request("disable",device=self.device,confirmed=True)
        self.assertFalse(self.mutations)
        self.values["main"]=0
        self.end_ok=False
        with self.assertRaises(RuntimeError):
            self.request("enable",device=self.device,confirmed=True)
        self.assertEqual(self.mutations,[1])  # Never retry an uncertain result.


class CardIsolation(unittest.TestCase):
    def setUp(self):
        self.root = Path(self.enterContext(tempfile.TemporaryDirectory()))
        self.reader = self.enterContext(patch.object(engine, "card", autospec=True))
        self.reader.list_cards.return_value = [{"drive": "X"}]
        self.reader.inspect.return_value = {"drive": "X", "state": "clear"}
        self.reader.mark.return_value = {"drive": "X", "state": "marked"}
        self.reader.clear.return_value = self.reader.inspect.return_value
        self.reader.file_root.side_effect = lambda _: nullcontext(self.root)
        self.enterContext(patch.object(engine, "PKG", engine.ROOT / "dist/FINE-Icons-C3-Slim/R52_V7_3_1_FW132.zip"))
        self.enterContext(patch.object(engine, "CAMERA", self.root / "missing-camera-tools"))
        self.enterContext(patch.dict(sys.modules, {
            name: None for name in ("bootdisk", "device_version", "wpd_factory", "wpd_probe",
                                    "r5m2_module_check", "r5m2_service_check")
        }))
        for name in ("require_compatible", "read_version", "camera"):
            self.enterContext(patch.object(engine, name, side_effect=AssertionError(name)))

    def test_full_card_cycle_without_camera(self):
        for context in ({}, {"identity": dict(device="other", compatible=False, version="1.1.1")}):
            with self.subTest(context=context):
                def run(op, **kwargs):
                    return engine.execute(dict(op=op, **context, **kwargs))

                item, = run("cards")["items"]
                card = run("inspect", card=item)
                install = run("plan", card=card, action="install")
                self.assertEqual(len(run("apply", card=card, plan=install, confirmed=True)["written"]), 32)
                marked = run("mark", card=card, confirmed=True)
                self.assertEqual(marked["state"], "marked")
                restored = run("clear", card=marked, confirmed=True)
                self.assertEqual(restored["state"], "clear")
                remove = run("plan", card=restored, action="remove", purge=True)
                self.assertEqual(len(run("apply", card=restored, plan=remove, confirmed=True)["removed"]), 32)
                self.assertEqual(list(self.root.iterdir()), [])

    def test_card_mutations_require_confirmation(self):
        for op in ("mark", "clear", "apply"):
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
