"""Exercise the linked battery HUD in Unicorn. Run python project/v742_dev/test_battery.py dist/dev."""
import struct
import sys
import unittest
from dataclasses import dataclass, field
from pathlib import Path

from unicorn.arm64_const import UC_ARM64_REG_PC, UC_ARM64_REG_X0, UC_ARM64_REG_X1
if __package__:
    from .test_sound import Camera
else:
    from test_sound import Camera


OUT = Path("dist/dev")
CLIENT, VOLUME = 0x7B4A40, 0x3DF7E0
BOOT_MS, SETTLE_US = 5000, 1000000
WINDOW, REGION, MESSAGE, DATA = 0x640000, 0x650000, 0x660000, 0x670000
EVENT, REPORT = 0x10400001, 0x8003001D
COUNT, BATTERY, FIRST = 0x3D, 0x46, 0xF430
IMAGE, STOCK, EMPTY = 0x080C0E00, 0x40000233, 0x50000000
BITMAP, VALUE, TEMPORARY = 0x680000, 0x690000, 0x6A0000
FRAME, CAP, LABEL = FIRST, FIRST + 1, FIRST + 2
PARTS = {FRAME: 10, CAP: 10, LABEL: 14}
PHOTO, MOVIE, BANNER = (376, 32), (240, 32), (240, 76)
WHITE = struct.pack("<I", 0x40000001)
DEFAULT_STYLE = {
    0x300: struct.pack("<I", 0), 0x400: struct.pack("<I", 0), 0xE00: struct.pack("<I", 1),
    0x1500: b"\xfe", 0x800: struct.pack("<I", 0x50000001), 0xF00: struct.pack("<I", 0x50000001),
}
# Give each scalar a distinct value so a swapped key or a default is detectable.
COUNTER_STYLE = {
    0x300: struct.pack("<I", 1), 0x400: struct.pack("<I", 2), 0xE00: struct.pack("<I", 7),
    0x1500: b"\x83", 0x800: struct.pack("<I", 0x40000003), 0xF00: struct.pack("<I", 0x40000004),
}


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
        self.setup_camera(OUT)

    def setup_camera(self, out, *, warm=True, drive="A"):
        c = self.c = Camera(out, drive=drive)
        self.regions, self.clients, self.created = [], [], []
        self.info, self.evf = 1, 0
        self.now = 1
        self.clock_calls = self.window_calls = 0
        self.batch_open = self.gui_busy = 0
        self.requests, self.reads, self.image_writes = [], [], []
        self.cache_bytes, self.forced_width = 96, None
        self.fail_blank_readback = False
        self.measured = []
        self.bitmaps = {STOCK: (BITMAP, 38), STOCK + 1: (BITMAP + 0x100, 18)}
        self.next_ptr = 0x700000
        self.fail_create, self.redraws = None, 0
        self.fail_swap = False
        self.caption_calls = []
        self.c.write(0x232EC0, struct.pack("<Q", 0x6B0000))
        self.c.write(0x6B0960, struct.pack("<I", 1))
        self.c.write(VOLUME + 4, struct.pack("<I", 1))
        for addr in (0xE0B2F740, 0xE0B2F800, 0xE0B2FAF0, 0xE0B30900):
            self.c.stub(addr, lambda *_: 0)
        self.mount(WINDOW)
        c.stub(0xE05BB730, self.read_cache)
        c.stub(0xE05BAC50, self.request)
        c.stub(0xE139D440, self.clock)
        c.stub(0xE0B94310, lambda *_: self.batch_open)
        c.stub(0xE064E0A0, lambda *_: self.gui_busy)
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
            0xE064D8D0: self.set_caption,
            0xE07706B0: self.measure, 0xE0B858D0: self.resize,
            0xE0B856A0: self.move, 0xE064DE10: self.show, 0xE0B85E60: self.repaint,
        }.items():
            c.stub(address, fn)
        # Native windows own the display transform, compositing and glyphs.
        for address in (0xE0B830B0, 0xE0B94850, 0xE0B94810, 0xE0B94180, 0xE0B93C90,
                        0xE0B93F40, 0xE0B940B0):
            c.stub(address, lambda *_, a=address: self.fail(f"Unexpected raw graphics API {a:#x}"))
        c.call(0x7B352C, 0, 0, 0, 0)  # actual temp_gui_complete registration
        self.assertEqual(c.read(CLIENT, 8), struct.pack("<Q", 0x620000))
        self.assertEqual(self.regions, [(334, 46, 44, 32, i) for i in (0, 1)])

        if warm:
            # Exercise the unsigned millisecond wrap. The first normal tick is 100 ms.
            c.call("battery_tick", (1 << 32) - BOOT_MS)
            c.call("battery_tick", 0)
            self.begin_layout()

    def clock(self, *_):
        self.clock_calls += 1
        return self.now

    def begin_layout(self):
        # Only start the timer. The test's next event is the first eligible one.
        self.send()
        self.now += SETTLE_US

    def mount(self, window):
        self.window, self.region, self.widgets = window, REGION, {}
        self.c.write(0x1054D8, struct.pack("<Q", window))
        if window > 3 and not window & 1:
            self.c.write(window, struct.pack("<QQ", 0xE2CC5B50, REGION))
            self.c.write(REGION, struct.pack("<QI", 0xE2CF69E8, 1))
            self.widget(COUNT, 14, 96, 16)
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
        self.window_calls += 1
        self.assertEqual(window, self.window)
        self.assertTrue(window > 3 and not window & 1, "use of a destroyed window")
        self.assertEqual(self.c.read(window + 8, 8), struct.pack("<Q", self.region),
                         "use of a detached window")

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
        self.assertIn(item, PARTS)
        self.assertEqual(kind, PARTS[item])
        self.assertNotIn(item, self.widgets, "occupied widget ID")
        if self.fail_create == item:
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
        self.assertNotEqual(key, 11, "never read a text property, even from a native clock")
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
        # The one-byte font selector need not have word alignment.
        location = VALUE + 1 if key == 0x1500 else VALUE
        self.c.write(location, raw)
        self.c.write(address, struct.pack("<Q", location))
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
            if token == EMPTY and self.fail_swap:
                return 0x19
            self.battery.image = token
            return 0
        widget = self.owned(window, item)
        self.assertNotEqual(key, 11, "short captions must use the native UTF-8 setter")
        widget.style[key] = raw
        return 0

    def set_caption(self, window, item, address, _):
        widget = self.owned(window, item)
        self.assertEqual((item, widget.kind, widget.visible), (LABEL, 14, False))
        text = self.c.read(address, 5).split(b"\0", 1)[0].decode("ascii")
        self.assertRegex(text, r"^(?:100|[1-9][0-9])$", "no placeholder or width probe")
        self.caption_calls.append(text)
        widget.text = text
        return 0

    def measure(self, window, item, *_):
        widget = self.owned(window, item)
        self.assertEqual(widget.kind, 14)
        if not widget.text:
            return 0
        self.assertFalse(widget.visible, "measure before making the label visible")
        self.measured.append(widget.text)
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
        if visible:
            self.assertEqual(self.battery.image, EMPTY, "showing the face over the stock bitmap")
        self.owned(window, item).visible = bool(visible)

    def repaint(self, window, *_):
        self.check_window(window)
        if self.displayed():
            self.assertEqual(self.battery.image, EMPTY, "redrawing both batteries together")
        self.redraws += 1

    def displayed(self):
        return [w for w in self.widgets.values() if w.owned and w.visible]

    def assert_stock(self, image=STOCK):
        self.assertEqual(self.battery.image, image)
        self.assertFalse(self.displayed())

    def assert_display(self, level, center=PHOTO, *, style=None):
        self.assertEqual(self.battery.image, EMPTY)
        self.assertTrue(self.battery.visible)
        self.assertEqual({i: w.kind for i, w in self.widgets.items() if w.owned and w.visible}, PARTS)
        frame, cap, text = (self.widgets[i] for i in (FRAME, CAP, LABEL))
        self.assertEqual(text.text, str(level))
        self.assertIn(text.text, self.measured)
        self.assertEqual({k: text.style[k] for k in DEFAULT_STYLE},
                         DEFAULT_STYLE if style is None else style)
        self.assertTrue(0 < text.w <= 42)
        x, y = center
        self.assertEqual((frame.w, frame.h), (max(40, text.w + 4), 30))
        self.assertAlmostEqual(frame.x + frame.w / 2, x, delta=0.5)
        self.assertEqual(frame.y + frame.h / 2, y)
        self.assertGreaterEqual(text.x - frame.x, 2)
        self.assertGreaterEqual(frame.x + frame.w - (text.x + text.w), 2)
        self.assertAlmostEqual(text.x + text.w / 2, x, delta=0.5)
        # FW132 renders native glyphs two pixels below the box center.
        self.assertEqual(text.h, 32)
        self.assertEqual(text.y + text.h / 2 + 2, y)
        self.assertEqual((cap.w, cap.h), (4, 8))
        self.assertEqual(cap.x + cap.w, frame.x + 1)
        self.assertEqual(cap.y + cap.h / 2, y)
        # Stay between the time counter and the next native icon.
        left, right = (348, 401) if center == PHOTO else (211, 270)
        for part in (frame, cap, text):
            self.assertTrue(left <= part.x < part.x + part.w <= right, part)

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

    def dispatch(self, event, packet):
        before = len(self.clients)
        self.assertEqual(self.c.call(self.client, 0, event, 9, packet, 0), 73)
        self.assertEqual(len(self.clients), before + 1)
        self.assertEqual(self.clients[-1], (0, event, 9, packet))

    def send(self, level=None, count=1, size=96, prop=REPORT, event=EVENT):
        packet = 0
        if level is not None:
            self.c.write(DATA, struct.pack("<IB91x", count, level))
            self.c.write(MESSAGE, struct.pack("<IIQII", prop, 0, DATA, 0, size))
            packet = MESSAGE
        before = self.redraws
        self.dispatch(event, packet)
        return self.redraws - before

    def test_unbound_volume_and_cold_start_only_chain_events(self):
        self.setup_camera(OUT, warm=False)
        # An aligned but unmapped event would fault if the hook tried to decode it.
        self.dispatch(EVENT, 0x10000000)
        for start, state, drive in ((0, 0, "A"), (20000, 2, "B"), (40000, 1, "C")):
            self.c.write(VOLUME + 4, struct.pack("<I", state))
            self.c.write(VOLUME + 20, struct.pack("<I", ord(drive)))
            for tick in (start, start + 10000):
                self.c.call("battery_tick", tick)
                self.send(70)
        self.c.write(VOLUME + 20, struct.pack("<I", ord("B")))
        for tick in (60000, 64999):
            self.c.call("battery_tick", tick)
            self.send(69)
            self.dispatch(EVENT, 0x10000000)
        self.assertEqual((self.clock_calls, self.window_calls), (0, 0))
        self.assertFalse(self.created or self.requests or self.reads)
        self.c.call("battery_tick", 65000)
        self.begin_layout()
        self.assertEqual(self.clock_calls, 1)
        self.send()
        self.assert_stock()  # Neither 70 nor 69 may be replayed.
        self.assertFalse(self.created or self.requests or self.reads)

    def test_unpublished_client_skips_even_a_fully_warmed_event(self):
        published = self.c.read(CLIENT, 8)
        self.c.write(CLIENT, bytes(8))
        before = self.clock_calls
        self.dispatch(EVENT, 0x10000000)
        self.send(40)
        self.c.tick()
        self.assertEqual(self.clock_calls, before)
        self.assertFalse(self.window_calls or self.reads or self.created)
        self.c.write(CLIENT, published)
        self.send()
        self.assert_stock()

    def test_settling_retains_latest_notification_and_defers_worker(self):
        self.setup_camera(OUT, warm=False)
        self.c.call("battery_tick", 0)
        self.c.call("battery_tick", BOOT_MS)
        self.c.call("battery_tick", BOOT_MS + 1)
        self.send(78)
        self.now += SETTLE_US - 1
        self.send(77)
        self.c.call("battery_tick", BOOT_MS + 999)
        self.assertFalse(self.reads or self.window_calls or self.created)
        self.now += 1
        self.send()
        self.assert_display(77)
        self.c.call("battery_tick", BOOT_MS + 1000)
        self.assertEqual(self.reads, [REPORT])

    def test_rebinding_discards_old_report_and_restarts_both_timers(self):
        self.send(52)
        self.c.tick()
        self.assert_display(52)
        self.c.write(VOLUME + 20, struct.pack("<I", ord("B")))
        before = self.clock_calls
        for tick in (200, 5199):
            self.c.call("battery_tick", tick)
            self.send(51)
        self.assertEqual(self.clock_calls, before)
        self.c.call("battery_tick", 5200)
        self.now += 6000000
        self.send()
        self.now += SETTLE_US - 1
        self.send()
        self.assertEqual(self.caption_calls, ["52"])
        self.now += 1
        self.send()
        self.assert_stock()
        self.c.call("battery_tick", 10099)
        self.assertEqual(self.reads, [REPORT])
        self.c.call("battery_tick", 10100)
        self.assertEqual(self.reads, [REPORT, REPORT])

    def test_layout_changes_restart_stability_before_any_lookup(self):
        for reason in ("window", "region", "inactive", "detached", "menu", "info", "mode", "evf"):
            with self.subTest(reason=reason):
                self.setup_camera(OUT, warm=False)
                self.c.call("battery_tick", 0)
                self.c.call("battery_tick", BOOT_MS)
                self.send(38)
                self.now += SETTLE_US - 1
                if reason == "window":
                    self.mount(WINDOW + 0x1000)
                elif reason == "region":
                    self.region = REGION + 0x1000
                    self.c.write(self.region, struct.pack("<QI", 0xE2CF69E8, 1))
                    self.c.write(WINDOW + 8, struct.pack("<Q", self.region))
                elif reason == "inactive":
                    self.c.write(REGION + 8, bytes(4))
                    self.send()
                    self.c.write(REGION + 8, struct.pack("<I", 1))
                elif reason == "detached":
                    self.c.write(0x1054D8, struct.pack("<Q", 17))
                    self.send()
                    self.c.write(0x1054D8, struct.pack("<Q", WINDOW))
                elif reason == "menu":
                    self.c.write(0x26A530, struct.pack("<Q", WINDOW + 0x1000))
                    self.send()
                    self.c.write(0x26A530, bytes(8))
                elif reason == "info":
                    self.info = 0
                    self.send()
                    self.info = 1
                elif reason == "mode":
                    self.set_camera_mode(2)
                    self.battery.x = 218
                else:
                    self.evf = 1
                self.send()
                self.now += SETTLE_US - 1
                self.send()
                self.c.call("battery_tick", 7000)
                self.assertFalse(self.reads or self.window_calls or self.created)
                self.now += 1
                self.send()
                self.assert_display(38, MOVIE if reason == "mode" else PHOTO)

    def test_busy_gui_defers_lookup_until_next_idle_event(self):
        for flag in ("batch_open", "gui_busy"):
            with self.subTest(flag=flag):
                self.setup_camera(OUT)
                setattr(self, flag, 1)
                self.send(54)
                self.c.tick()
                self.assertFalse(self.window_calls or self.reads or self.created)
                setattr(self, flag, 0)
                self.send()
                self.assert_display(54)

    def test_busy_menu_defers_cleanup_until_idle(self):
        self.send(53)
        self.assert_display(53)
        before = self.window_calls
        self.c.write(0x26A530, struct.pack("<Q", WINDOW + 0x1000))
        self.gui_busy = 1
        self.send()
        self.c.tick()
        self.assertEqual(self.window_calls, before)
        self.assertFalse(self.reads)
        self.gui_busy = 0
        self.send()
        self.assert_stock()

    def test_detach_in_last_paint_does_not_arm_the_worker(self):
        def detach(window, *_):
            self.repaint(window)
            self.c.write(WINDOW + 8, struct.pack("<Q", 17))

        self.c.stub(0xE0B85E60, detach)
        self.assertEqual(self.send(44), 1)
        self.c.tick()
        self.assertFalse(self.reads)
        self.c.write(WINDOW + 8, struct.pack("<Q", REGION))
        self.c.stub(0xE0B85E60, self.repaint)
        self.assertEqual(self.send(43), 0)
        self.now += SETTLE_US
        self.send()
        self.assert_display(43)

    def test_detach_inside_native_call_stops_transaction_before_paint(self):
        for address in (0xE0B85CF0, 0xE0B857D0, 0xE0B85B30, 0xE0B896E0, 0xE064D8D0,
                        0xE0B858D0, 0xE0B85A80, 0xE064DE10, 0xE0B856A0, 0xE07706B0):
            with self.subTest(address=hex(address)):
                self.setup_camera(OUT)
                original = self.c.hooks[address]

                def detach(*args):
                    result = original(*args)
                    # On lookup, detach as the actual battery wrapper is returned.
                    if address != 0xE0B85CF0 or args[1] == BATTERY:
                        self.c.write(WINDOW + 8, struct.pack("<Q", 17))
                    return result

                self.c.stub(address, detach)
                self.assertEqual(self.send(46), 0)
                self.assertEqual(self.c.read(WINDOW + 8, 8), struct.pack("<Q", 17))
                self.c.tick()
                self.assertFalse(self.reads, "do not publish a detached layout to the worker")

    def test_nested_notification_from_original_client_only_chains(self):
        def notify(context, event, arg, packet):
            self.clients.append((context, event, arg, packet))
            if event == 0x800:
                # Tail-call the hook with a property notification and the same LR.
                self.c.u.reg_write(UC_ARM64_REG_X1, EVENT)
                self.c.u.reg_write(UC_ARM64_REG_PC, self.client)
                return context
            return 73

        self.c.stub(0x7B1C20, notify)
        before = self.clock_calls
        self.assertEqual(self.c.call(self.client, 0, 0x800, 9, 0x10000000, 0), 73)
        self.assertEqual(self.clients[-2:], [(0, 0x800, 9, 0x10000000), (0, EVENT, 9, 0x10000000)])
        self.assertEqual(self.clock_calls, before)
        self.assertFalse(self.window_calls or self.created)
        self.send(49)
        self.assert_display(49)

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

    def test_diagnostic_requires_exact_request_and_an_idle_interval(self):
        path = "A:/CFG/BATT.DBG"
        self.c.files[path] = b"R52?"
        self.send(32)
        self.c.call("battery_tick", 100)
        self.c.call("battery_tick", 10099)
        self.assertEqual(self.c.files[path], b"R52?")
        self.c.write(0x22A74C, struct.pack("<I", 1))
        self.c.call("battery_tick", 10100)
        self.assertEqual(self.c.files[path], b"R52?")
        self.c.write(0x22A74C, bytes(4))
        self.c.call("battery_tick", 10200)
        self.assertEqual(self.c.files[path], b"TEXT")
        self.c.files[path] = b"R52?"
        self.c.call("battery_tick", 20200)
        self.assertEqual(self.c.files[path], b"R52?", "only one sample per boot")

    def test_diagnostic_does_not_create_or_replace_unrelated_files(self):
        for initial in (None, b"TEXT", b"R52?\n", b"test"):
            with self.subTest(initial=initial):
                self.setup_camera(OUT)
                if initial is not None:
                    self.c.files["A:/CFG/BATT.DBG"] = initial
                before = self.c.files.copy()
                self.send(32)
                self.c.call("battery_tick", 100)
                self.c.call("battery_tick", 10100)
                self.assertEqual(self.c.files, before)

    def test_inactive_hud_leaves_diagnostic_pending(self):
        path = "A:/CFG/BATT.DBG"
        self.c.files[path] = b"R52?"
        self.info = 0
        self.send(73)
        self.c.call("battery_tick", 100)
        self.c.call("battery_tick", 10100)
        self.assertEqual(self.c.files[path], b"R52?")
        self.assertFalse(self.reads)
        self.assert_stock()

    def test_diagnostic_identifies_fallback_on_selected_card(self):
        for code in (b"DATA", b"LOW!", b"FIND", b"ICON", b"HIDE", b"CTRL", b"SIZE", b"SWAP", b"TEXT"):
            with self.subTest(code=code):
                self.setup_camera(OUT, drive="B")
                self.c.files.update({"A:/CFG/BATT.DBG": b"R52?", "B:/CFG/BATT.DBG": b"R52?"})
                if code == b"FIND":
                    self.widgets.pop(BATTERY)
                elif code == b"CTRL":
                    self.fail_create = LABEL
                elif code == b"SIZE":
                    self.forced_width = 43
                elif code == b"SWAP":
                    self.fail_swap = True
                self.send({b"DATA": None, b"LOW!": 8}.get(code, 24))
                if code == b"ICON":
                    self.battery.image = STOCK + 1
                    self.send()
                elif code == b"HIDE":
                    self.battery.visible = False
                    self.send()
                self.c.call("battery_tick", 100)
                if code in (b"CTRL", b"SIZE", b"SWAP"):
                    self.send()  # retain the failure reason during the retry delay
                self.c.call("battery_tick", 10100)
                self.assertEqual(self.c.files["B:/CFG/BATT.DBG"], code)
                self.assertEqual(self.c.files["A:/CFG/BATT.DBG"], b"R52?")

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
        self.assertGreater(self.send(), 0)
        self.assert_display(83)
        self.assertEqual(self.reads, [REPORT, REPORT])
        self.assertEqual(self.requests, [])
        self.info = 0
        self.assertEqual(self.send(), 0, "do not repaint an inactive HUD")
        self.assert_stock()
        self.c.call("battery_tick", 20300)
        self.assertEqual(self.reads, [REPORT, REPORT])

    def test_menu_info_and_startup_never_issue_battery_requests(self):
        self.c.write(DATA, struct.pack("<IB91x", 1, 83))
        self.map_request()  # a supported request used to be sent on each reopen
        self.send()
        self.c.tick()
        self.send()
        self.assert_display(83)
        for step in range(1, 100):
            self.info = step % 3 != 0
            self.c.write(0x26A530, struct.pack("<Q", WINDOW + 0x1000 if step % 2 else 0))
            self.send()
            self.c.tick()
        self.assertEqual(self.reads, [REPORT])
        self.assertEqual(self.requests, [])
        self.info = 1
        self.c.write(0x26A530, bytes(8))
        self.begin_layout()
        self.send()
        self.c.tick()
        self.assertEqual(self.reads, [REPORT, REPORT])
        self.assertEqual(self.requests, [])

    def test_cache_and_optional_diagnostic_wait_for_idle(self):
        path = "A:/CFG/BATT.DBG"
        self.c.files[path] = b"R52?"
        self.send(63)
        self.c.tick()
        for address in (0x22A73C, 0x22A74C, 0x22A938):
            self.c.write(address, struct.pack("<I", 1))
            self.c.call("battery_tick", 10100)
            self.c.write(address, bytes(4))
        for address in (0xE0B2F740, 0xE0B2F800, 0xE0B2FAF0, 0xE0B30900):
            self.c.stub(address, lambda *_: 1)
            self.c.call("battery_tick", 10100)
            self.c.stub(address, lambda *_: 0)
        self.assertEqual(self.reads, [REPORT])
        self.assertEqual(self.c.files[path], b"R52?")
        self.c.call("battery_tick", 10200)
        self.assertEqual(self.reads, [REPORT, REPORT])
        self.assertEqual(self.c.files[path], b"TEXT")

    def test_republished_icon_never_overlaps_the_face_or_starts_a_redraw_loop(self):
        for mode, x, y, center in ((1, 358, 16, PHOTO), (2, 218, 16, MOVIE), (2, 218, 66, BANNER)):
            with self.subTest(center=center):
                self.setup_camera(OUT)
                self.set_camera_mode(mode)
                self.battery.x, self.battery.y = x, y
                if mode == 2:
                    self.begin_layout()
                self.send(83)
                self.assert_display(83, center)
                before = self.redraws

                def republish(*args):
                    # Canon can restore the same bitmap inside the preceding handler.
                    self.clients.append(args)
                    self.battery.image = STOCK
                    return 73

                self.c.stub(0x7B1C20, republish)
                for _ in range(25):
                    self.send(83)
                    if self.battery.image == EMPTY:
                        self.assert_display(83, center)
                    else:
                        self.assert_stock()
                self.assertLessEqual(self.redraws - before, 1, "avoid a repaint loop")
                self.now += 2000000
                self.send(83)
                self.assert_display(83, center)
                self.assertLessEqual(self.redraws - before, 2)
                self.assertEqual(len(self.created), 3)

    def test_republished_bitmap_cannot_be_hidden_after_swap_failure(self):
        self.send(47)
        self.assert_display(47)
        self.battery.image = STOCK
        self.fail_swap = True
        self.send()
        self.assert_stock()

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
            self.now += 10000000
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
        self.assertGreater(self.send(90), 0)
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

    def test_missing_startup_widget_is_located_after_two_seconds(self):
        self.widgets.pop(BATTERY)
        self.send(35)
        self.assert_stock()
        self.widgets[BATTERY] = self.battery
        self.now += 1999999
        self.send()
        self.assert_stock()
        self.now += 1
        self.send()
        self.assert_display(35)

    def test_single_label_is_reused_and_recentered(self):
        for level in (100, 99, 11, 83, 18, 100):
            self.send(level)
            self.assert_display(level)
            self.assertEqual(len(self.created), 3)
            self.assertEqual(self.widgets[LABEL].w, sum(6 if c == "1" else 10 for c in str(level)))

    def test_native_frame_is_hollow_with_a_solid_left_terminal(self):
        self.send(24)
        self.assert_display(24)
        for item, fill in ((FRAME, 0), (CAP, 1)):
            widget = self.widgets[item]
            self.assertEqual(widget.kind, 10)
            self.assertEqual(widget.style[0x030C0900], struct.pack("<I", fill))
            self.assertEqual(widget.style[0xD00], struct.pack("<I", 1))
            self.assertEqual(widget.style[0xB00], struct.pack("<I", 1))
            self.assertEqual(widget.style[0xE00], struct.pack("<I", 0))
            self.assertEqual(widget.style[0xF00], WHITE)
            for key, token in ((0x1000, 0x40000002), (0x1100, 0x40000017), (0x1200, 0x40000017)):
                expected = WHITE if item == CAP else struct.pack("<I", token)
                self.assertEqual(widget.style[key], expected)
        # The widest allowed label keeps two pixels clear on each side.
        self.forced_width = 42
        self.send(100)
        self.assert_display(100)
        self.assertEqual((self.widgets[LABEL].w, self.widgets[FRAME].w), (42, 46))
        self.forced_width = None
        self.send(99)
        self.assert_display(99)
        self.assertEqual(self.widgets[FRAME].w, 40)

    def test_failed_native_show_restores_the_stock_image(self):
        def ignore_label(window, item, on, extra):
            if not on or item != LABEL:
                self.show(window, item, on, extra)

        self.c.stub(0xE064DE10, ignore_label)
        self.send(52)
        self.assert_stock()
        self.assertEqual(self.image_writes, [EMPTY, STOCK])

    def test_diagnostic_distinguishes_complete_row_style_from_defaults(self):
        path = "A:/CFG/BATT.DBG"
        for missing in (None, 0x1500, 0x800):
            with self.subTest(missing=missing):
                self.setup_camera(OUT)
                self.c.files[path] = b"R52?"
                self.widgets[COUNT].style = {k: v for k, v in COUNTER_STYLE.items() if k != missing}
                self.send(42)
                self.send(42)
                self.c.call("battery_tick", 100)
                self.c.call("battery_tick", 10100)
                self.assertEqual(self.c.files[path], b"ROW1" if missing is None else b"TEXT")

    def test_movie_uses_defaults_without_reading_clock_text(self):
        self.set_camera_mode(2)
        self.widgets[COUNT].visible = False
        self.battery.x = 218
        clock = self.widget(0x31, 14, 96, 16, text="06:00:00", style=COUNTER_STYLE.copy())
        self.begin_layout()
        self.send(53)
        self.assert_display(53, MOVIE)
        self.assertEqual(clock.text, "06:00:00")
        clock.text = "REC"
        self.send(52)
        self.assert_display(52, MOVIE)

    def test_do_not_copy_unrelated_or_ambiguous_time_captions(self):
        for case in ("hidden", "malformed", "off_row", "right", "ambiguous"):
            with self.subTest(case=case):
                self.setup_camera(OUT)
                self.set_camera_mode(2)
                self.widgets[COUNT].visible = False
                self.battery.x = 218
                self.widget(0x31, 14, 280 if case == "right" else 96,
                            65 if case == "off_row" else 16, visible=case != "hidden",
                            text="06:00:0A" if case == "malformed" else "06:00:00",
                            style=COUNTER_STYLE.copy())
                if case == "ambiguous":
                    self.widget(0x32, 14, 102, 16, text="00:10:20", style=COUNTER_STYLE.copy())
                self.begin_layout()
                self.send(66)
                self.assert_display(66, MOVIE)

    def test_visible_counter_supplies_native_caption_style_only(self):
        counter = self.widgets[COUNT]
        counter.style = {**COUNTER_STYLE, 0x2000: struct.pack("<Q", DATA)}
        counter.text = "[9999]"
        self.send(24)
        self.assert_display(24, style=COUNTER_STYLE)
        self.assertNotIn(0x2000, self.widgets[LABEL].style)
        self.assertEqual(counter.text, "[9999]")

    def test_counter_style_reverts_when_hidden_or_not_a_caption(self):
        self.widgets[COUNT].style = COUNTER_STYLE.copy()
        self.send(85)
        self.assert_display(85, style=COUNTER_STYLE)
        for level, kind, visible in ((84, 14, False), (83, 1, True)):
            with self.subTest(kind=kind, visible=visible):
                self.widget(COUNT, kind, 96, 16, visible=visible, style=COUNTER_STYLE.copy())
                self.send(level)
                self.assert_display(level)

    def test_wrong_length_falls_back_only_for_the_invalid_counter_property(self):
        for level, (key, raw) in enumerate(COUNTER_STYLE.items(), start=81):
            with self.subTest(key=hex(key)):
                malformed = raw.ljust(4, b"\x00") if len(raw) == 1 else raw[:1]
                self.widgets[COUNT].style = {**COUNTER_STYLE, key: malformed}
                self.send(level)
                self.assert_display(level, style={**COUNTER_STYLE, key: DEFAULT_STYLE[key]})

    def test_native_controls_follow_the_window_on_both_displays(self):
        self.send(83)
        self.assert_display(83)
        for self.evf in (1, 0):
            self.settle_layout()
            self.assert_display(83)
            self.assertEqual(self.send(83), 0)
            self.assertEqual(len(self.created), 3)

    def test_unsupported_width_restores_stock_until_a_new_measurement(self):
        for width in (0, 43):
            with self.subTest(width=width):
                self.setup_camera(OUT)
                self.forced_width = 42
                self.send(93)
                self.assert_display(93)
                self.forced_width = width
                self.send(100)
                self.assert_stock()
                self.forced_width = None
                self.now += 2100000
                self.send(99)
                self.assert_display(99)

    def test_native_caption_at_observed_level_uses_only_utf8_helper(self):
        for mode, x, center in ((1, 358, PHOTO), (2, 218, MOVIE)):
            with self.subTest(center=center):
                self.setup_camera(OUT)
                self.set_camera_mode(mode)
                self.battery.x = x
                if mode == 2:
                    self.begin_layout()
                for value in (49, 100, 49):
                    self.send(value)
                    self.assert_display(value, center)
                self.assertEqual(self.caption_calls, ["49", "100", "49"])
                self.assertEqual(self.measured, self.caption_calls)

    def test_unchanged_caption_never_probes_or_rewrites(self):
        self.forced_width = 24
        for expected in (49, 100):
            for level in (expected, expected, None):
                self.send(level)
                self.assert_display(expected)
        self.assertEqual(self.caption_calls, ["49", "100"])
        self.assertEqual(self.measured, self.caption_calls)

    def test_previous_narrow_label_does_not_clip_the_next_measurement(self):
        def capped_measure(window, item, *args):
            return min(self.measure(window, item, *args), self.widgets[item].w)

        self.c.stub(0xE07706B0, capped_measure)
        for value, width in ((11, 12), (49, 20), (100, 26)):
            self.send(value)
            self.assert_display(value)
            self.assertEqual(self.widgets[LABEL].w, width)
        self.forced_width = 48
        self.send(98)
        self.assert_stock()  # A clipped width must still exceed the permitted 42.

    def test_bad_first_measurement_never_blanks_native_icon(self):
        for width in (0, 43):
            with self.subTest(width=width):
                self.setup_camera(OUT)
                self.forced_width = width
                self.send(49)
                self.send()
                self.assert_stock()
                self.assertFalse(self.image_writes)
                self.assertEqual(self.caption_calls, ["49"])
                self.assertEqual(self.measured, self.caption_calls)
                self.forced_width = None
                self.now += 2000000
                self.send()
                self.assert_display(49)
                self.assertEqual(self.caption_calls, ["49", "49"])

    def test_missing_or_ambiguous_battery_keeps_stock_icons(self):
        self.widget(0xF0, 1, 358, 16, image=STOCK)
        self.send(74)
        self.assert_stock()
        self.mount(WINDOW + 0x1000)
        self.battery.x = 180
        self.begin_layout()
        self.send(73)
        self.assert_stock()
        self.mount(WINDOW + 0x2000)
        self.bitmaps.pop(STOCK)
        self.begin_layout()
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

    def test_warning_wins_until_the_original_resource_returns(self):
        self.send(56)
        self.assert_display(56)
        warning = STOCK + 2
        self.bitmaps[warning] = (BITMAP + 0x200, 38)
        self.battery.image = warning
        writes = list(self.image_writes)
        self.send(55)
        self.assert_stock(warning)
        self.now += 2100000
        self.send()
        self.assert_stock(warning)
        self.assertEqual(self.image_writes, writes)
        self.battery.image = STOCK
        self.send()
        self.assert_display(55)

    def test_warning_between_blank_and_readback_is_preserved(self):
        def replace_with_warning(*args):
            result = self.set_prop(*args)
            if self.battery.image == EMPTY:
                self.battery.image = STOCK + 1
            return result

        self.c.stub(0xE0B85A80, replace_with_warning)
        self.send(48)
        self.assert_stock(STOCK + 1)
        self.assertEqual(self.image_writes, [EMPTY])

    def test_system_icon_change_while_numeric_face_is_hidden(self):
        for i, reason in enumerate(("menu", "info", "low battery")):
            with self.subTest(reason=reason):
                self.mount(WINDOW + i * 0x1000)
                self.begin_layout()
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
                self.begin_layout()
                self.send(66)
                self.send(65)
                self.assert_stock(STOCK + 1)
                self.assertEqual(self.image_writes, writes)

    def test_failed_bitmap_readback_rolls_back_in_same_event(self):
        self.fail_blank_readback = True
        self.send(24)
        self.assert_stock()
        self.assertEqual(self.image_writes, [EMPTY, STOCK])
        self.send(25)
        self.assert_stock()
        self.assertEqual(self.image_writes, [EMPTY, STOCK])

    def test_info_and_temporary_overlay_follow_battery_not_shot_counter(self):
        self.widgets[COUNT].visible = False
        self.send(76)
        self.assert_display(76)
        self.info = 0
        self.send()
        self.assert_stock()
        self.c.write(TEMPORARY, struct.pack("<I", 1))
        self.begin_layout()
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
            self.begin_layout()
            self.send()
            self.assert_display(81)
        self.c.write(REGION + 8, bytes(4))
        self.send()
        self.assert_stock()
        self.c.write(REGION + 8, struct.pack("<I", 1))
        self.begin_layout()
        self.send()
        self.assert_display(81)

    def test_native_repaint_can_hide_our_controls_without_changing_level(self):
        self.send(64)
        for item in PARTS:
            with self.subTest(item=item):
                self.widgets[item].visible = False
                self.send()
                self.assert_display(64)
                self.assertEqual(len(self.created), 3)

    def test_same_window_returns_after_menu_detaches_the_hud(self):
        self.send(64)
        self.c.write(0x26A530, struct.pack("<Q", WINDOW + 0x4000))
        self.send()
        self.assert_stock()
        for detached in (17, 0):
            self.c.write(0x1054D8, struct.pack("<Q", detached))
            self.assertEqual(self.send(), 0)
        self.c.write(0x26A530, bytes(8))
        self.c.write(0x1054D8, struct.pack("<Q", WINDOW))
        self.begin_layout()
        self.send()
        self.assert_display(64)
        self.assertEqual(len(self.created), 3)

    def test_detached_region_does_not_receive_gui_calls(self):
        self.send(37)
        self.assert_display(37)
        self.c.write(WINDOW + 8, struct.pack("<Q", 17))
        self.assertEqual(self.send(36), 0)
        self.assert_display(37)
        self.c.write(WINDOW + 8, struct.pack("<Q", REGION))
        self.begin_layout()
        self.send()
        self.assert_display(36)

    def test_display_change_rechecks_battery_location(self):
        self.send(82)
        self.assert_display(82)
        self.evf = 1
        self.battery.x = 45
        self.begin_layout()
        self.send()
        self.assert_stock()
        self.evf = 0
        self.battery.x = 358
        self.begin_layout()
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
            self.begin_layout()
            self.send()
            self.assert_display(80)
            self.send(10)
            self.assert_stock()
            self.send(80)
            self.assert_display(80)

    def test_new_window_without_a_match_preserves_stock(self):
        self.send(53)
        self.assert_display(53)
        self.mount(WINDOW + 0x1000)
        self.battery.x = 200
        self.begin_layout()
        self.send(51)
        self.assert_stock()

    def set_camera_mode(self, mode):
        gui, = struct.unpack("<Q", self.c.read(0x232EC0, 8))
        self.assertTrue(gui)
        self.c.write(gui + 0x960, struct.pack("<I", mode))

    def settle_layout(self):
        # A changed slot may require a later lookup after the old image is restored.
        self.send()
        self.now += 2100000
        self.send()

    def test_movie_boot_and_native_visibility_without_photo_info(self):
        self.set_camera_mode(2)
        self.info = 0
        self.battery.x = 218
        self.begin_layout()
        self.send(62)
        self.assert_display(62, MOVIE)
        self.battery.visible = False
        self.send()
        self.assert_stock()
        self.assertFalse(self.battery.visible)
        self.battery.visible = True
        self.settle_layout()
        self.assert_display(62, MOVIE)
        self.c.write(REGION + 8, bytes(4))
        self.send()
        self.assert_stock()
        self.c.write(REGION + 8, struct.pack("<I", 1))
        self.settle_layout()
        self.assert_display(62, MOVIE)

    def test_movie_repositions_same_widget_on_mode_slot_and_evf_changes(self):
        self.send(53)
        self.assert_display(53)
        self.set_camera_mode(2)
        self.battery.x = 218
        self.settle_layout()
        self.assert_display(53, MOVIE)
        self.assertEqual(self.image_writes, [EMPTY, STOCK, EMPTY])
        # The no-card warning moves this same widget to the second row.
        self.battery.x, self.battery.y = 218, 66
        self.settle_layout()
        self.assert_display(53, BANNER)
        self.assertEqual(self.image_writes, [EMPTY, STOCK, EMPTY, STOCK, EMPTY])
        for self.evf in (1, 0):
            self.settle_layout()
            self.assert_display(53, BANNER)
        self.set_camera_mode(1)
        self.battery.x, self.battery.y = 358, 16
        self.settle_layout()
        self.assert_display(53)

    def test_movie_and_photo_widgets_share_one_window(self):
        photo = self.battery
        movie = self.widget(0x57, 1, 218, 16, image=STOCK, visible=False)

        def set_slot_image(*args):
            # The setter may restore the old hidden widget before blanking the new one.
            item = self.arg(4)
            if item not in PARTS:
                self.assertIn(item, (BATTERY, 0x57))
                self.battery = self.widgets[item]
            return self.set_prop(*args)

        self.c.stub(0xE0B85A80, set_slot_image)
        self.send(48)
        self.assert_display(48)
        photo.visible, movie.visible = False, True
        self.set_camera_mode(2)
        self.settle_layout()
        self.assertEqual((photo.image, movie.image), (STOCK, EMPTY))
        self.assert_display(48, MOVIE)
        photo.visible, movie.visible = True, False
        self.set_camera_mode(1)
        self.settle_layout()
        self.assertEqual((photo.image, movie.image), (EMPTY, STOCK))
        self.assert_display(48)

    def test_movie_rejects_matching_bitmaps_outside_the_battery_slots(self):
        self.set_camera_mode(2)
        self.begin_layout()
        # x=314 is the old movie guess, inside the IS indicators on the camera.
        for x, y in ((540, 16), (314, 16), (358, 16), (218, 42), (314, 140), (218, 240)):
            with self.subTest(x=x, y=y):
                self.battery.x, self.battery.y = x, y
                self.now += 2100000
                self.send(49)
                self.assert_stock()
                self.assertFalse(self.image_writes)

    def test_slot_boundaries_exclude_neighbouring_icons(self):
        for mode, x1, x2, y1, y2, center in ((1, 352, 364, 10, 25, PHOTO),
                                             (2, 206, 226, 10, 25, MOVIE),
                                             (2, 206, 226, 58, 76, BANNER)):
            self.set_camera_mode(mode)
            for x, y in ((x1, y1), (x2, y2), (x1-1, y1), (x2+1, y2), (x1, y1-1), (x2, y2+1)):
                with self.subTest(mode=mode, x=x, y=y):
                    self.mount(WINDOW if self.window != WINDOW else WINDOW + 0x1000)
                    self.battery.x, self.battery.y = x, y
                    self.begin_layout()
                    self.send(72)
                    if x1 <= x <= x2 and y1 <= y <= y2:
                        self.assert_display(72, center)
                    else:
                        self.assert_stock()

    def test_movie_preserves_low_charge_and_replacement_warning(self):
        self.set_camera_mode(2)
        self.battery.x, self.battery.y = 218, 66
        self.begin_layout()
        self.send(41)
        self.assert_display(41, BANNER)
        self.send(10)
        self.assert_stock()
        self.send(40)
        self.assert_display(40, BANNER)
        warning = STOCK + 2
        self.bitmaps[warning] = (BITMAP + 0x200, 38)
        self.battery.image = warning
        writes = list(self.image_writes)
        self.settle_layout()
        self.assert_stock(warning)
        self.assertEqual(self.image_writes, writes)

    def test_inactive_or_uninitialized_camera_mode_keeps_stock(self):
        self.set_camera_mode(0)
        self.send(48)
        self.assert_stock()
        self.c.write(0x232EC0, bytes(8))
        self.send(47)
        self.assert_stock()
        self.assertFalse(self.image_writes)

    def test_menu_open_does_not_force_native_window_repaint(self):
        native = []
        self.c.stub(0xE0B85E60, lambda window, *_: native.append(window))
        self.send(52)
        self.assertEqual(native, [WINDOW])
        self.c.write(0x26A530, struct.pack("<Q", WINDOW + 0x1000))
        self.send()
        self.assert_stock()
        self.assertEqual(native, [WINDOW])

    def test_movie_recording_uses_notifications_while_background_work_is_paused(self):
        self.set_camera_mode(2)
        self.battery.x = 218
        self.info = 0
        self.begin_layout()
        self.send(73)
        self.c.stub(0xE0B2F800, lambda *_: 1)
        self.c.tick()
        self.send(72)
        self.assert_display(72, MOVIE)
        self.assertFalse(self.reads)
        self.assertFalse(self.requests)

    def test_transient_invalid_event_and_info_pointers_are_ignored(self):
        self.info = 0
        self.c.stub(0xE07B7CD0, lambda *_: 17)
        self.dispatch(EVENT, 17)
        self.send(24)
        self.assert_stock()
        self.info = 1
        self.begin_layout()
        self.send()
        self.assert_display(24)

    def test_occupied_id_is_not_adopted(self):
        for item, kind in PARTS.items():
            with self.subTest(item=item):
                self.setup_camera(OUT)
                foreign = self.widget(item, kind, 123, 45)
                self.send(53)
                self.send(51)
                self.assert_stock()
                self.assertFalse(self.image_writes)
                self.assertTrue(foreign.visible)
                self.assertEqual((foreign.x, foreign.y), (123, 45))

    def test_partial_creation_failure_preserves_original_client_and_icon(self):
        for item in PARTS:
            with self.subTest(item=item):
                self.setup_camera(OUT)
                self.fail_create = item
                self.send(53)
                self.send(51)
                self.assert_stock()
                self.assertFalse(self.image_writes)


if __name__ == "__main__":
    if len(sys.argv) > 1 and not sys.argv[1].startswith("-"):
        OUT = Path(sys.argv.pop(1))
    unittest.main()
