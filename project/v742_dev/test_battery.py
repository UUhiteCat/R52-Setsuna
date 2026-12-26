"""Exercise the linked battery HUD in Unicorn. Run python project/v742_dev/test_battery.py dist/dev."""
import struct
import sys
import unittest
from dataclasses import dataclass, field
from pathlib import Path

from unicorn.arm64_const import UC_ARM64_REG_X0
if __package__:
    from .test_sound import Camera
else:
    from test_sound import Camera


OUT = Path("dist/dev")
WINDOW, REGION, MESSAGE, DATA = 0x640000, 0x650000, 0x660000, 0x670000
EVENT, REPORT = 0x10400001, 0x8003001D
COUNT, BATTERY, FIRST = 0x3D, 0x46, 0xF430
IMAGE, STOCK, EMPTY = 0x080C0E00, 0x40000233, 0x50000000
BITMAP, VALUE, TEMPORARY = 0x680000, 0x690000, 0x6A0000
STYLE = {0x300: struct.pack("<I", 0), 0x400: struct.pack("<I", 1),
         0xE00: struct.pack("<I", 7), 0x1500: b"\xfe",
         0x800: struct.pack("<I", 0x50000001), 0xF00: struct.pack("<I", 0x50000001)}


@dataclass
class Widget:
    ptr: int
    kind: int
    x: int
    y: int
    w: int = 44
    h: int = 32
    visible: bool = True
    owned: bool = False
    image: int = 0
    text: str = ""
    style: dict = field(default_factory=dict)


class BatteryTest(unittest.TestCase):
    def setUp(self):
        c = self.c = Camera(OUT)
        self.regions, self.clients, self.created = [], [], []
        self.info, self.evf = 1, 0
        self.now = 1
        self.requests, self.reads, self.image_writes = [], [], []
        self.cache_bytes, self.forced_width = 96, None
        self.fail_blank_readback = False
        self.measured = set()
        self.bitmaps = {STOCK: (BITMAP, 38), STOCK + 1: (BITMAP + 0x100, 18)}
        self.next_ptr = 0x700000
        self.fail_create, self.fail_caption, self.redraws = False, False, 0
        self.mount(WINDOW)
        c.stub(0xE05BB730, self.read_cache)
        c.stub(0xE05BAC50, self.request)
        c.stub(0xE139D440, lambda *_: self.now)
        c.stub(0xE05195A0, lambda *_: 0)
        c.stub(0x7B122C, self.create_region)
        c.stub(0x7B1C20, lambda *args: self.clients.append(args) or 73)
        c.stub(0xE0B81050, self.register)
        c.stub(0xE06F5C60, lambda *_: self.info)
        c.stub(0xE07B7CD0, lambda source, *_: TEMPORARY if source == 9 else 0)
        c.stub(0xE064E020, lambda *_: self.evf)
        for address, fn in {
            0xE0B85CF0: self.lookup, 0xE0B896E0: self.create_widget,
            0xE0B85B30: self.get_prop, 0xE0B85A80: self.set_prop,
            0xE0B857D0: self.position, 0xE0B90650: self.bitmap, 0xE0BD1600: self.bitmap_size,
            0xE0B8D3D0: lambda *_: 23,
            0xE0B8D3F0: lambda i, *_: 0xFF000000 if i == 2 else 0xFFFFFFFF,
            0xE07706B0: self.measure, 0xE0B858D0: self.resize,
            0xE0B856A0: self.move, 0xE064DE10: self.show, 0xE0B85E60: self.repaint,
        }.items():
            c.stub(address, fn)
        # Native windows own the display transform, compositing and glyphs.
        for address in (0xE0B830B0, 0xE0B94850, 0xE0B94810, 0xE0B94180, 0xE0B93C90,
                        0xE0B93F40, 0xE0B940B0):
            c.stub(address, lambda *_, a=address: self.fail(f"Unexpected raw graphics API {a:#x}"))
        c.call(0x7B352C, 0, 0, 0, 0)  # actual temp_gui_complete registration
        self.assertEqual(c.read(0x7B4A40, 8), struct.pack("<Q", 0x620000))
        self.assertEqual(self.regions, [(334, 46, 44, 32, i) for i in (0, 1)])

    def mount(self, window):
        self.window, self.widgets = window, {}
        self.c.write(0x1054D8, struct.pack("<Q", window))
        if window > 3 and not window & 1:
            self.c.write(window, struct.pack("<QQ", 0xE2CC5B50, REGION))
            self.c.write(REGION, struct.pack("<QI", 0xE2CF69E8, 1))
            self.widget(COUNT, 14, 96, 16, style=STYLE.copy())
            self.battery = self.widget(BATTERY, 1, 358, 16, image=STOCK)
            # A similar bitmap elsewhere and a square bitmap at the right location.
            self.widget(0x2A, 1, 68, 16, image=STOCK)
            self.widget(0x40, 1, 358, 16, image=STOCK + 1)

    def widget(self, item, kind, x, y, **options):
        # Wrapper and item layout used by burst/menu_settings.inc.
        ptr = self.next_ptr
        self.next_ptr += 0x200
        self.c.write(ptr, struct.pack("<QQ", 0xE2CF5FB8, ptr + 0x100))
        self.c.write(ptr + 0x100, struct.pack("<I", kind))
        self.widgets[item] = Widget(ptr, kind, x, y, **options)
        return self.widgets[item]

    def arg(self, index):
        return self.c.u.reg_read(UC_ARM64_REG_X0 + index)

    def create_region(self, x, y, w, h):
        self.regions.append((x, y, w, h, self.arg(6)))
        self.assertLessEqual(len(self.regions), 2, "only the two original burst regions should exist")
        return 0x600000 + 0x100 * len(self.regions)

    def register(self, client, context, *_):
        self.client = client
        self.assertEqual(context, 0)
        return 0x620000

    def check_window(self, window):
        self.assertEqual(window, self.window)
        self.assertTrue(window > 3 and not window & 1, "use of a destroyed window")

    def lookup(self, window, item, *_):
        self.check_window(window)
        return self.widgets[item].ptr if item in self.widgets else 0

    def owned(self, window, item):
        self.check_window(window)
        self.assertIn(item, self.widgets)
        self.assertTrue(self.widgets[item].owned, f"unexpected write to native widget {item:#x}")
        return self.widgets[item]

    def create_widget(self, window, kind, x, y):
        self.check_window(window)
        item = self.arg(6)
        self.assertIn(kind, (10, 14))
        self.assertGreaterEqual(item, FIRST)
        self.assertNotIn(item, self.widgets, "occupied widget ID")
        if self.fail_create:
            return 3
        widget = self.widget(item, kind, x, y, w=self.arg(4), h=self.arg(5), owned=True)
        self.created.append(widget.ptr)
        return widget.ptr

    def position(self, window, x, y, item):
        self.check_window(window)
        widget = self.widgets[item]
        self.c.write(x, struct.pack("<i", widget.x))
        self.c.write(y, struct.pack("<i", widget.y))

    def bitmap(self, token, *_):
        return self.bitmaps.get(token, (0, 0))[0]

    def bitmap_size(self, w, h, bitmap, flags):
        self.assertEqual((flags, self.arg(4), self.arg(5)), (0, 18, 1))
        widths = dict(self.bitmaps.values())
        self.assertIn(bitmap, widths)
        self.c.write(w, struct.pack("<I", widths[bitmap]))
        self.c.write(h, struct.pack("<I", 18))

    def get_prop(self, window, key, address, size):
        self.check_window(window)
        widget = self.widgets.get(self.arg(4))
        if not widget:
            return 0x19
        if key == 1:
            raw = struct.pack("<I", widget.visible)
        elif key == IMAGE and widget.kind == 1:
            if widget.image == EMPTY and self.fail_blank_readback:
                return 0x19
            raw = struct.pack("<I", widget.image)
        else:
            raw = widget.style.get(key)
        if raw is None:
            return 0x19
        self.c.write(VALUE, raw)
        self.c.write(address, struct.pack("<Q", VALUE))
        self.c.write(size, struct.pack("<H", len(raw)))
        return 0

    def set_prop(self, window, key, address, size):
        self.check_window(window)
        item = self.arg(4)
        raw = self.c.read(address, size)
        if self.widgets[item] is self.battery:
            # Only the resource may change. Canon still owns placement and visibility.
            self.assertEqual((key, size), (IMAGE, 4))
            token, = struct.unpack("<I", raw)
            self.assertIn(token, (EMPTY, STOCK))
            self.image_writes.append(token)
            self.battery.image = token
            return 0
        widget = self.owned(window, item)
        if widget.kind == 14 and key == 11:
            if self.fail_caption:
                return 0x19
            self.assertRegex(raw, rb"^(?:100|[1-9]?[0-9])\x00\Z")
            widget.text = raw[:-1].decode("ascii")
        else:
            widget.style[key] = raw
        return 0

    def measure(self, window, item, *_):
        widget = self.owned(window, item)
        self.assertEqual(widget.kind, 14)
        self.assertTrue(widget.text)
        self.measured.add(widget.text)
        # Deliberately vary the width even for values of the same length.
        if self.forced_width is not None:
            return self.forced_width
        return sum(6 if ch == "1" else 10 for ch in widget.text)

    def resize(self, window, w, h, item):
        widget = self.owned(window, item)
        widget.w, widget.h = w, h

    def move(self, window, x, y, item):
        widget = self.owned(window, item)
        widget.x, widget.y = x, y

    def show(self, window, item, visible, _):
        self.owned(window, item).visible = bool(visible)

    def repaint(self, window, *_):
        self.check_window(window)
        self.redraws += 1

    def displayed(self):
        return [w for w in self.widgets.values() if w.owned and w.visible]

    def assert_stock(self, image=STOCK):
        self.assertEqual(self.battery.image, image)
        self.assertFalse(self.displayed())

    def assert_display(self, level):
        self.assertEqual(self.battery.image, EMPTY)
        self.assertTrue(self.battery.visible)
        parts = self.displayed()
        labels = [w for w in parts if w.kind == 14]
        frames = [w for w in parts if w.kind == 10]
        self.assertGreaterEqual(len(frames), 2, "expected battery body and terminal")
        self.assertTrue(labels)
        self.assertIn(str(level), self.measured)
        self.assertEqual({w.text for w in labels}, {str(level)})
        # Rear-screen glyphs sit two pixels below their bounding-box center.
        white, black = struct.pack("<I", 0x40000001), struct.pack("<I", 0x40000002)
        front, = [w for w in labels if w.style.get(0x800) == white]
        self.assertAlmostEqual(front.x + front.w / 2, 380, delta=0.5)
        self.assertEqual(front.y + front.h / 2 + 2, 32)
        outline = {(w.x - front.x, w.y - front.y) for w in labels if w.style.get(0x800) == black}
        self.assertEqual(outline, {(-1, 0), (1, 0), (0, -1), (0, 1)})
        for w in parts:
            self.assertTrue(350 <= w.x < w.x + w.w <= 410, w)
            self.assertTrue(10 <= w.y < w.y + w.h <= 54, w)

    def read_cache(self, prop, address, size, _):
        self.reads.append(prop)
        self.c.write(address, struct.pack("<Q", DATA))
        self.c.write(size, struct.pack("<I", self.cache_bytes))
        return 0

    def request(self, prop, address, size, _):
        self.requests.append((prop, self.c.read(address, size)))

    def map_request(self, payload=31, target=0xE05BAC50):
        # Synthetic FW132 caller. A different request byte or BL destination
        # must never enable active refresh.
        base = 0xE0600000
        self.c.write(0x740000, struct.pack("<Q", base | 0x703))
        code = [0x52800003 | payload << 5, 0x528003A0, 0x91007FE1, 0x52800022,
                0x72B00060, 0x39007FE3]
        pc = base + 128 + 4 * len(code)
        code.append(0x94000000 | (((target - pc) // 4) & 0x3FFFFFF))
        self.c.write(base + 128, struct.pack("<7I", *code))

    def send(self, level=None, count=1, size=96, prop=REPORT, event=EVENT):
        packet = 0
        if level is not None:
            self.c.write(DATA, struct.pack("<IB91x", count, level))
            self.c.write(MESSAGE, struct.pack("<IIQII", prop, 0, DATA, 0, size))
            packet = MESSAGE
        before = self.redraws
        self.assertEqual(self.c.call(self.client, 0, event, 9, packet, 0), 73)
        self.assertEqual(self.clients[-1], (0, event, 9, packet))
        return self.redraws - before

    def test_visibility_and_report_validation(self):
        self.assertEqual(self.send(98, event=0x800), 0)
        self.assertEqual(self.send(2, prop=0x80030004), 0)
        self.assertEqual(self.send(0, count=0), 0)
        self.assertEqual(self.send(33, size=4), 0)
        self.assertEqual(self.send(101), 0)
        self.assert_stock()
        self.send(54)
        self.assert_display(54)
        self.send(50, count=2)
        self.assert_stock()
        self.send(100)
        self.assert_display(100)
        self.send(255)
        self.assert_stock()

    def test_cache_gates_and_invalid_size(self):
        self.c.write(DATA, struct.pack("<IB91x", 1, 83))
        self.map_request(payload=30)
        self.c.tick()
        self.assertEqual(self.reads, [])
        self.send()
        self.c.write(0x22A74C, struct.pack("<I", 1))
        self.c.tick()
        self.assertEqual(self.reads, [])
        self.c.write(0x22A74C, bytes(4))
        self.cache_bytes = 4
        self.c.tick()
        self.assertEqual(self.send(), 0)
        self.cache_bytes = 96
        self.c.call("battery_tick", 10300)
        self.assertEqual(self.send(), 1)
        self.assert_display(83)
        self.assertEqual(self.reads, [REPORT, REPORT])
        self.assertEqual(self.requests, [])
        self.info = 0
        self.assertEqual(self.send(), 1)
        self.c.call("battery_tick", 20300)
        self.assertEqual(self.reads, [REPORT, REPORT])

    def test_confirmed_query_and_deferred_read(self):
        self.c.write(DATA, struct.pack("<IB91x", 1, 83))
        self.map_request()
        self.send()
        self.c.tick()
        self.assertEqual(self.requests, [(REPORT, b"\x1f")])
        self.assertEqual(self.reads, [])
        self.c.call("battery_tick", 399)
        self.assertEqual(self.reads, [])
        self.c.call("battery_tick", 400)
        self.assertEqual(self.reads, [REPORT])
        self.assertEqual(self.send(), 1)
        self.assert_display(83)
        self.c.call("battery_tick", 10099)
        self.assertEqual(len(self.requests), 1)
        self.c.call("battery_tick", 10100)
        self.assertEqual(len(self.requests), 2)

    def test_unrelated_call_uses_only_cache(self):
        self.map_request(target=0xE05BAC54)
        self.send()
        self.c.tick()
        self.assertEqual(self.reads, [REPORT])
        self.assertEqual(self.requests, [])

    def test_unchanged_passive_cache_expires_but_changed_level_recovers(self):
        self.c.write(DATA, struct.pack("<IB91x", 1, 61))
        self.send()
        self.c.tick()
        self.send()
        self.assert_display(61)
        for elapsed in range(10, 121, 10):
            self.now = elapsed * 1000000 + 1
            self.c.call("battery_tick", elapsed * 1000 + 100)
            self.send()
            if elapsed < 120:
                self.assert_display(61)
        self.assert_stock()
        self.c.write(DATA, struct.pack("<IB91x", 1, 60))
        self.c.call("battery_tick", 130100)
        self.send()
        self.assert_display(60)
        self.assertEqual(self.requests, [])

    def test_same_value_refreshes_age_without_redrawing(self):
        self.assertEqual(self.send(90), 1)
        self.now += 110000000
        self.assertEqual(self.send(90), 0)
        self.now += 110000000
        self.assertEqual(self.send(), 0)
        self.assert_display(90)
        self.now += 10000000
        self.send()
        self.assert_stock()
        self.send(89)
        self.assert_display(89)

    def test_centered_charge_and_low_battery_warning(self):
        for level in range(11):
            with self.subTest(level=level):
                self.send(level)
                self.assert_stock()
        self.assertFalse(self.image_writes)
        for level in range(11, 101):
            with self.subTest(level=level):
                self.send(level)
                self.assert_display(level)
                writes = len(self.image_writes)
                self.assertEqual(self.send(level), 0)
                self.assertEqual(len(self.image_writes), writes)
        self.send(10)
        self.assert_stock()
        self.send(0)
        self.assert_stock()
        self.send(24)
        self.assert_display(24)

    def test_recognition_uses_bitmap_dimensions_and_position_instead_of_id(self):
        self.widgets[0xFD] = self.widgets.pop(BATTERY)
        self.send(24)
        self.assert_display(24)
        self.assertEqual(self.widgets[0x2A].image, STOCK)
        self.assertEqual(self.widgets[0x40].image, STOCK + 1)

    def test_battery_terminal_projects_from_left_edge(self):
        self.send(24)
        self.assert_display(24)
        frames = [w for w in self.displayed() if w.kind == 10]
        body = max(frames, key=lambda w: w.w)
        terminal = min(frames, key=lambda w: w.w)
        self.assertLess(terminal.x, body.x)
        self.assertGreaterEqual(terminal.x + terminal.w, body.x)
        self.assertLess(terminal.h, body.h)
        self.assertEqual(terminal.y + terminal.h / 2, body.y + body.h / 2)

    def test_missing_or_ambiguous_battery_keeps_stock_icons(self):
        self.widget(0xF0, 1, 358, 16, image=STOCK)
        self.send(74)
        self.assert_stock()
        self.mount(WINDOW + 0x1000)
        self.battery.x = 180
        self.send(73)
        self.assert_stock()
        self.mount(WINDOW + 0x2000)
        self.bitmaps.pop(STOCK)
        self.send(72)
        self.assert_stock()
        self.assertFalse(self.image_writes)

    def test_system_icon_change_is_not_undone_on_exit(self):
        self.send(53)
        self.assert_display(53)
        # A replacement warning can have the same dimensions as the charge icon.
        warning = STOCK + 2
        self.bitmaps[warning] = (BITMAP + 0x200, 38)
        self.battery.image = warning
        writes = list(self.image_writes)
        self.send(53)
        self.assert_stock(warning)
        self.send(9)
        self.info = 0
        self.send()
        self.assert_stock(warning)
        self.assertEqual(self.image_writes, writes)

    def test_system_icon_change_while_numeric_face_is_hidden(self):
        for i, reason in enumerate(("menu", "info", "low battery")):
            with self.subTest(reason=reason):
                self.mount(WINDOW + i * 0x1000)
                self.send(67)
                self.assert_display(67)
                if reason == "menu":
                    self.c.write(0x26A530, struct.pack("<Q", WINDOW + 0x4000))
                if reason == "info":
                    self.info = 0
                self.send(8 if reason == "low battery" else None)
                self.assert_stock()
                # The owner and wrapper are unchanged. Only Canon's image changed.
                writes = list(self.image_writes)
                self.battery.image = STOCK + 1
                self.send()
                self.assert_stock(STOCK + 1)
                self.c.write(0x26A530, bytes(8))
                self.info = 1
                self.send(66)
                self.send(65)
                self.assert_stock(STOCK + 1)
                self.assertEqual(self.image_writes, writes)

    def test_overwide_caption_restores_native_icon(self):
        self.forced_width = 42
        self.send(93)
        self.assert_display(93)
        self.forced_width = 43
        self.send(100)
        self.assert_stock()
        self.measured.clear()
        self.send(100)
        self.assertFalse(self.measured)

    def test_failed_bitmap_readback_rolls_back_in_same_event(self):
        self.fail_blank_readback = True
        self.send(24)
        self.assert_stock()
        self.assertEqual(self.image_writes, [EMPTY, STOCK])
        self.send(25)
        self.assert_stock()
        self.assertEqual(self.image_writes, [EMPTY, STOCK])

    def test_caption_error_does_not_leave_stale_charge(self):
        self.send(100)
        self.assert_display(100)
        self.fail_caption = True
        self.send(99)
        self.assert_stock()

    def test_info_and_temporary_overlay_follow_battery_not_shot_counter(self):
        self.widgets[COUNT].visible = False
        self.send(76)
        self.assert_display(76)
        self.info = 0
        self.send()
        self.assert_stock()
        self.c.write(TEMPORARY, struct.pack("<I", 1))
        self.send()
        self.assert_display(76)
        self.battery.visible = False
        self.send()
        self.assert_stock()
        self.assertFalse(self.battery.visible)
        self.send(75)
        self.assert_stock()
        self.battery.visible = True
        self.send()
        self.assert_display(75)
        self.c.write(TEMPORARY, bytes(4))
        self.send()
        self.assert_stock()

    def test_menu_and_inactive_region(self):
        self.send(81)
        self.assert_display(81)
        for menu in (0x26A530, 0x26A600, 0x26B7C0):
            self.c.write(menu, struct.pack("<Q", WINDOW + 0x1000))
            self.send()
            self.assert_stock()
            self.c.write(menu, bytes(8))
            self.send()
            self.assert_display(81)
        self.c.write(REGION + 8, bytes(4))
        self.send()
        self.assert_stock()
        self.c.write(REGION + 8, struct.pack("<I", 1))
        self.send()
        self.assert_display(81)

    def test_detached_region_does_not_receive_gui_calls(self):
        self.send(37)
        self.assert_display(37)
        self.c.write(WINDOW + 8, struct.pack("<Q", 17))
        self.assertEqual(self.send(36), 0)
        self.assert_display(37)
        self.c.write(WINDOW + 8, struct.pack("<Q", REGION))
        self.send()
        self.assert_display(36)

    def test_display_change_rechecks_battery_location(self):
        self.send(82)
        self.assert_display(82)
        self.evf = 1
        self.battery.x = 45
        self.send()
        self.assert_stock()
        self.evf = 0
        self.battery.x = 358
        self.send()
        self.assert_display(82)

    def test_window_destruction_and_recreation(self):
        self.send(80)
        self.assert_display(80)
        # Destruction can be followed by a different or recycled window address.
        for window in (WINDOW + 0x1000, WINDOW + 0x1000):
            self.mount(17)
            self.assertEqual(self.send(), 0)
            self.mount(window)
            self.send()
            self.assert_display(80)
            self.send(10)
            self.assert_stock()
            self.send(80)
            self.assert_display(80)

    def test_occupied_id_is_not_adopted(self):
        self.widget(FIRST, 10, 350, 16)
        self.send(53)
        self.send(51)
        self.assert_stock()
        self.assertFalse(self.image_writes)

    def test_allocation_failure_preserves_original_client(self):
        self.fail_create = True
        self.send(53)
        self.send(51)
        self.assert_stock()
        self.assertFalse(self.created)
        self.fail_create = False
        self.mount(WINDOW + 0x1000)
        self.send(49)
        self.assert_display(49)

if __name__ == "__main__":
    if len(sys.argv) > 1 and not sys.argv[1].startswith("-"):
        OUT = Path(sys.argv.pop(1))
    unittest.main()
