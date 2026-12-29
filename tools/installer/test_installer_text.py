"""Keep the WPF labels, English resource and feature descriptions in sync."""
from io import BytesIO
import json
from pathlib import Path
import re
import unittest
import wave
import xml.etree.ElementTree as ET

if __package__:
    from .make_chime import selection_chime
else:
    from make_chime import selection_chime


HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]


def catalog(pairs):
    result = dict(pairs)
    if len(result) != len(pairs):
        raise ValueError("Duplicate translation key")
    return result


class AssistantTextTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.en = json.loads((HERE / "English.json").read_text("utf-8"), object_pairs_hook=catalog)
        cls.layout = ET.parse(HERE / "Main.xaml")

    def test_english_labels(self):
        captions = {value for elem in self.layout.iter() for key, value in elem.attrib.items()
                    if key in {"Text", "Content", "Title", "ToolTip"} and re.search("[一-鿿]", value)}
        self.assertFalse(captions - {"简体中文"} - self.en.keys())
        for name in ["App.cs", "Language.cs", "About.cs", "Calibration.cs", "Resolve.cs"]:
            code = (HERE / name).read_text("utf-8")
            for literal in re.findall(r'\b[LF]\(("(?:[^"\\]|\\.)*")', code):
                self.assertIn(json.loads(literal), self.en, name)
        for source, translated in self.en.items():
            self.assertTrue(translated.strip(), source)
            self.assertEqual(sorted(re.findall(r"\{\d+\}", source)),
                             sorted(re.findall(r"\{\d+\}", translated)), source)
            # Keep line boundaries next to paths and error details. Prose wraps independently.
            self.assertEqual(source.startswith("\n"), translated.startswith("\n"), source)
            self.assertEqual(source.endswith("\n"), translated.endswith("\n"), source)

    def test_camera_menu_languages_and_video_changes(self):
        features = self.layout.find(".//*[@Name='Features']")
        labels = [node.get("Text") for node in features.iter() if node.get("Text")]
        menu = labels[labels.index("三语菜单") + 1]
        for name in ("简体中文", "繁体中文", "英文", "Q 速控"):
            self.assertIn(name, menu)
        for name in ("Simplified Chinese", "Traditional Chinese", "English"):
            self.assertIn(name, self.en[menu])
        fixes = labels[labels.index("短片显示修复") + 1]
        self.assertIn("OG Binned", fixes)
        self.assertIn("取景器", fixes)
        self.assertIn("viewfinder", self.en[fixes])
        choices = self.layout.find(".//*[@Name='LanguageChoice']")
        self.assertEqual([x.get("Content") for x in choices], ["简体中文", "English"])

    def test_raw_rate_and_split_shutter_in_both_languages(self):
        features = self.layout.find(".//*[@Name='Features']")
        labels = [node.get("Text") for node in features.iter() if node.get("Text")]
        rate = labels[labels.index("RAW 短片码率") + 1]
        for text in (rate, self.en[rate]):
            for phrase in ("RAW", "SRAW", "S1", "S2", "S3", "Light", "2/3", "1/2", "1/3"):
                self.assertIn(phrase, text)
        self.assertIn("回放", rate)
        self.assertIn("playback", self.en[rate])
        sound = labels[labels.index("自定义电子快门音") + 1]
        self.assertIn("慢速快门", sound)
        self.assertIn("slow shutter", self.en[sound])
        for name in ("README.md", "使用说明.txt"):
            self.assertIn("CFG/RAWRATE.CFG", (HERE / name).read_text("utf8"))

    def test_dgo_raw_processing(self):
        features = self.layout.find(".//*[@Name='Features']")
        labels = [node.get("Text") for node in features.iter() if node.get("Text")]
        description = labels[labels.index("DGO RAW 显影") + 1]
        self.assertIn("普通无损 RAW", description)
        self.assertIn("standard lossless RAW", self.en[description])
        self.assertIn("自动白平衡", description)
        self.assertIn("auto white balance", self.en[description])
        for text in (description, self.en[description]):
            for phrase in ("SDR", "C-RAW", "C-RAW + JPEG", "CR3", "Adobe", "Camera Standard", "DPP", "0"):
                self.assertIn(phrase, text)
        for name in ("使用说明.txt", "README.md"):
            self.assertIn(description, (HERE / name).read_text("utf8"))

    def test_release_identity(self):
        manifest = json.loads((ROOT / "release/V7.4.4.json").read_bytes())
        version = manifest["version"]
        self.assertEqual(manifest["runtime"], version + "-Slim")
        self.assertEqual(version, "V7.4.4")
        identity = ET.parse(HERE / "app.manifest").find(".//{*}assemblyIdentity")
        self.assertEqual(identity.get("version"), version[1:] + ".0")
        for key in ("AssemblyVersion", "AssemblyFileVersion"):
            self.assertIn(key + '("' + version[1:] + '.0")', (HERE / "Host.cs").read_text("utf8"))
        for name in ("App.cs", "Main.xaml", "English.json", "使用说明.txt"):
            text = (HERE / name).read_text("utf8")
            self.assertIn(version, text)
            self.assertNotRegex(text, r"V7[.]3[.]\d|V7[.]4[.][0123]\b")

    def test_camera_software_reminder(self):
        page = self.layout.find(".//*[@Name='Cam']")
        reminder = page.find(".//*[@Name='CameraSoftwareReminder']")
        self.assertIsNotNone(reminder)
        text = reminder.get("Text")
        for phrase in ("完全退出", "EOS Utility", "佳能相机软件", "连接失败"):
            self.assertIn(phrase, text)
        for phrase in ("quit", "Canon camera apps", "EOS Utility", "connection may fail"):
            self.assertIn(phrase, self.en[text])

    def test_crm_default_and_backup_location(self):
        import ast
        page = self.layout.find(".//*[@Name='Crm']")
        selector = page.find(".//*[@Name='CrmMode']")
        self.assertEqual(selector.get("SelectedIndex"), "0")
        self.assertEqual(list(selector)[0].get("Content"), "CPU + CUDA")
        script = ast.parse((ROOT / 'tools/resolve_crm.py').read_text('utf8'))
        backup = next(ast.literal_eval(s.value) for s in script.body if isinstance(s, ast.Assign)
                      and any(getattr(t, "id", None) == "BACKUP" for t in s.targets))
        lines = [node.get("Text") for node in page.find(".//*[@Name='CrmReminder']").iter() if node.get("Text")]
        self.assertEqual(len(lines), 2)
        self.assertIn("退出达芬奇", lines[0])
        self.assertIn("备份", lines[0])
        for label in (lines[1], self.en[lines[1]]):
            self.assertIn("Resolve.exe", label)
            self.assertIn(".\\" + backup, label)

    def test_about_entries(self):
        about = self.layout.find(".//*[@Name='About']")
        for name in ["Profiles", "License", "LanguageChoice", "FamilyName", "NameEntry", "PlayPause", "ResetTheme"]:
            self.assertIsNotNone(about.find(".//*[@Name='%s']" % name))
        self.assertEqual(len(self.layout.findall(".//*[@Name='License']")), 1)
        self.assertEqual(about.find(".//*[@Name='FamilyName']").get("Text"), "Ogiso")
        self.assertFalse(about.find(".//*[@Name='NameEntry']").get("Text"))
        self.assertEqual(about.find(".//*[@Name='Composer']").text, "衣笠道雄")

    def test_4k60_frame_rates(self):
        features = self.layout.find(".//*[@Name='Features']")
        labels = [node.get("Text") for node in features.iter() if node.get("Text")]
        title = "4K60 FINE 超采样"
        description = labels[labels.index(title) + 1]
        self.assertIn("4K60 FINE", self.en[title])
        for rate in ("59.94P", "50P"):
            self.assertIn(rate, description)
            self.assertIn(rate, self.en[description])
        for file in ("README.md", "docs/0-功能介绍.md"):
            md = (ROOT / file).read_text("utf-8")
            self.assertIn(title, md)
            self.assertIn(description, md)

    def test_calibration_guide(self):
        page=self.layout.find(".//*[@Name='Calibration']")
        self.assertIsNotNone(page)
        self.assertIsNone(page.find(".//*[@Name='DarkMode']"))
        plan=page.find(".//*[@Name='CompletePlan']")
        self.assertIsNotNone(plan)
        labels=[node.get("Text","") for node in page.iter()]
        self.assertIn("开启 DGO RAW 后拍摄", "".join(labels))
        self.assertIn("确认所有样片均在 DGO 模式下正确拍摄",labels)
        self.assertIn("DGOBLK.CFG   DGOLOW.CFG   DGOAPS.CFG",labels)
        self.assertIn("DGO28.TBL   DGORAW.CFG",labels)
        self.assertIn("无需改名或分组", "".join(labels))
        self.assertEqual(plan.find(".//*[@Name='DarkIsos']").get("Text").split(),
                         ["100","125","160","200","250","320"])
        ranges=[e.get("Text") for e in plan.iter() if e.get("Style")=="{StaticResource FrameRange}"]
        self.assertEqual(ranges,["01–24","25–48","49–51","52–57","58–62","63","64"])
        self.assertIn("跳过 250", "".join(labels))
        self.assertNotRegex("".join(labels),"RF45|EF 24|F1[.]2|F1[.]8|F2[.]8")
        code=(HERE/"Calibration.cs").read_text("utf8")
        self.assertIn('{"mode","complete"}',code)
        self.assertIn('{"english",english}',code)
        self.assertIn('S(result,"summary")',code)
        self.assertNotIn("darkModes",code)

    def test_selection_cue(self):
        with wave.open(BytesIO(selection_chime()), "rb") as wav:
            self.assertEqual((wav.getnchannels(), wav.getsampwidth(), wav.getframerate()), (1, 2, 44100))
            self.assertAlmostEqual(wav.getnframes() / wav.getframerate(), 0.64)
            samples = memoryview(wav.readframes(wav.getnframes())).cast("h")
            self.assertEqual((samples[0], samples[-1]), (0, 0))
            self.assertTrue(1000 < max(map(abs, samples)) < 6000)

    def test_burst_description(self):
        features = self.layout.find(".//*[@Name='Features']")
        labels = [e.get("Text") for e in features.iter() if e.get("Text")]
        name = "智能连拍缓存管理"
        description = labels[labels.index(name) + 1]
        for file in ["README.md", "docs/0-功能介绍.md"]:
            md = (ROOT / file).read_text("utf-8")
            self.assertIn(name, md)
            self.assertIn(description, md)
