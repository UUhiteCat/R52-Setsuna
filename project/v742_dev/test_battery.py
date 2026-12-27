"""Exercise the linked battery HUD in Unicorn. Run python project/v742_dev/test_battery.py dist/dev."""
import struct
import sys
import unittest
from dataclasses import dataclass
from pathlib import Path

from unicorn.arm64_const import UC_ARM64_REG_X0
if __package__:
    from .test_sound import Camera
else:
    from test_sound import Camera


OUT = Path("dist/dev")
WINDOW, REGION, MESSAGE, DATA = 0x640000, 0x650000, 0x660000, 0x670000
EVENT, REPORT = 0x10400001, 0x8003001D
COUNT, BATTERY = 0x3D, 0x46
IMAGE, STOCK, EMPTY = 0x080C0E00, 0x40000233, 0x50000000
BITMAP, VALUE, TEMPORARY = 0x680000, 0x690000, 0x6A0000
REGIONS = (0x600100, 0x600200, 0x600300, 0x600400)
LAYERS = REGIONS[2:]
EVF_ORIGIN = (152, 9)  # Nonzero on both axes to catch a lost or doubled offset.
WIDTH, HEIGHT, BODY = 40, 22, 36
LCD_ORIGIN, EVF_OFFSET = (508, 51), (356, 21)
CLEAR, WHITE, BLACK, GRAY, LIGHT = range(0x40000000, 0x40000005)
PALETTE = (0, 0xFFFFFFFF, 0xFF000000, 0xFF808080, 0xFFCCCCCC)


def argb(index):
    return PALETTE[index] if index < len(PALETTE) else 0xFFFFFFFF


def digit_ink(pixels):
    """Exclude the white rim and attached terminal from the digit mask."""
    return {(x, y) for (x, y), color in pixels.items()
            if 2 <= x <= 33 and 3 <= y <= 18 and color == WHITE}


def render_battery(out, level):
    """Return the linked painter's {(x, y): ARGB} pixels for one numeric battery."""
    t = BatteryTest()
    t.setup_camera(Path(out))
    t.send(level)
    t.assertEqual(t.active, set(LAYERS))
    return {point: argb(color - CLEAR) for point, color in t.render().items()}


@dataclass
class Widget:
    ptr: int
    kind: int
    x: int
    y: int
    visible: bool = True
    image: int = 0


class BatteryTest(unittest.TestCase):
    def setUp(self):
        self.setup_camera(OUT)

    def setup_camera(self, out, fail_region=None, *, linked_regions=False):
        c = self.c = Camera(out)
        self.regions, self.clients = [], []
        self.active, self.positions, self.refreshes = set(), {}, []
        self.pending = set()
        self.fail_region = fail_region
        self.info, self.evf = 1, 0
        self.now = 1
        self.requests, self.reads, self.image_writes = [], [], []
        self.cache_bytes = 96
        self.fail_blank_readback = False
        self.bitmaps = {STOCK: (BITMAP, 38), STOCK + 1: (BITMAP + 0x100, 18)}
        self.next_ptr = 0x700000
        self.redraws = 0
        self.c.write(0x232EC0, struct.pack("<Q", 0x6B0000))
        self.c.write(0x6B0960, struct.pack("<I", 1))
        self.c.write(0x3DF7E4, struct.pack("<I", 1))
        for addr in (0xE0B2F740, 0xE0B2F800, 0xE0B2FAF0, 0xE0B30900):
            self.c.stub(addr, lambda *_: 0)
        self.mount(WINDOW)
        c.stub(0xE05BB730, self.read_cache)
        c.stub(0xE05BAC50, self.request)
        c.stub(0xE139D440, lambda *_: self.now)
        c.stub(0xE05195A0, lambda *_: 0)
        if linked_regions:
            # Execute sqr_region_create at 0x7B122C, including its field stores.
            c.stub(0xE0B80620, self.allocate_region)
            c.stub(0xE0B92EF0, self.register_region)
        else:
            c.stub(0x7B122C, self.create_region)
        c.stub(0x7B1C20, lambda *args: self.clients.append(args) or 73)
        c.stub(0xE0B81050, self.register)
        c.stub(0xE06F5C60, lambda *_: self.info)
        c.stub(0xE07B7CD0, lambda source, *_: TEMPORARY if source == 9 else 0)
        c.stub(0xE064E020, lambda *_: self.evf)
        for address, fn in {
            0xE0B85CF0: self.lookup, 0xE0B85E60: self.repaint,
            0xE0B85B30: self.get_prop, 0xE0B85A80: self.set_prop,
            0xE0B857D0: self.position, 0xE0B90650: self.bitmap, 0xE0BD1600: self.bitmap_size,
            0xE0B8D3D0: lambda *_: 23,
            0xE0B8D3F0: lambda i, *_: argb(i),
            0xE0B830B0: self.layout, 0xE0B93C90: self.move,
            0xE0B93F40: self.show, 0xE0B940B0: self.hide, 0xE0B94180: self.redraw,
            # Keep the linked clipping routine at 0x7B34A0 intact.
            0xE0B94810: self.paint, 0xE0B94850: self.clear,
        }.items():
            c.stub(address, fn)
        # No synthetic captions, frame widgets or changes to Canon's visibility bit.
        for address in (0xE0B896E0, 0xE07706B0, 0xE0B858D0, 0xE0B856A0, 0xE064DE10):
            c.stub(address, lambda *_, a=address: self.fail(f"Unexpected widget API {a:#x}"))
        c.call(0x7B352C, 0, 0, 0, 0)  # actual temp_gui_complete registration
        self.assertEqual(c.read(0x7B4A40, 8), struct.pack("<Q", 0x620000))
        self.assertEqual([r[:5] for r in self.regions[:2]], [(334, 46, 44, 32, i) for i in (0, 1)])
        if fail_region is None:
            self.assertEqual([r[:5] for r in self.regions[2:]],
                             [(*LCD_ORIGIN, WIDTH, HEIGHT, i) for i in (0, 1)])
        self.assertFalse(self.active)

    def mount(self, window):
        self.window, self.widgets = window, {}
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
        slot = len(self.regions)
        self.assertLess(slot, len(REGIONS))
        self.regions.append((x, y, w, h, self.arg(6), self.arg(4), self.arg(5)))
        if slot == self.fail_region:
            return 3
        self.c.write(REGIONS[slot], struct.pack("<Q12xiiii4xQQI", 0xE2CF69E8, x, y, w, h,
                                              self.arg(4), self.arg(5), self.arg(6)))
        self.positions[REGIONS[slot]] = x, y
        return REGIONS[slot]

    def allocate_region(self, size, *_):
        self.assertEqual(size, 0x50)
        region = REGIONS[len(self.regions)]
        self.c.write(region, b"\xA5" * size)
        return region

    def register_region(self, region, *_):
        self.assertEqual(region, REGIONS[len(self.regions)])
        vtable, active, x, y, w, h, draw, context, layer = struct.unpack(
            "<QI8xiiii4xQQI", self.c.read(region, 0x3C))
        self.assertEqual((vtable, active), (0xE2CF69E8, 0))
        self.positions[region] = x, y
        self.regions.append((x, y, w, h, layer, draw, context))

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
            return 0x19
        self.c.write(VALUE, raw)
        self.c.write(address, struct.pack("<Q", VALUE))
        self.c.write(size, struct.pack("<H", len(raw)))
        return 0

    def set_prop(self, window, key, address, size):
        self.check_window(window)
        self.assertIs(self.widgets[self.arg(4)], self.battery)
        self.assertEqual((key, size), (IMAGE, 4))
        token, = struct.unpack("<I", self.c.read(address, size))
        self.assertIn(token, (EMPTY, STOCK))
        self.image_writes.append(token)
        self.battery.image = token
        return 0

    def repaint(self, window, *_):
        self.check_window(window)
        self.redraws += 1

    def layout(self, display, x, y, _):
        self.assertEqual(display, 1)
        self.c.write(x, struct.pack("<I", EVF_ORIGIN[0]))
        self.c.write(y, struct.pack("<I", EVF_ORIGIN[1]))

    def move(self, region, x, y, _):
        self.assertIn(region, LAYERS)
        self.assertNotIn(region, self.active, "hide a region before changing its origin")
        self.positions[region] = x, y
        self.c.write(region + 0x14, struct.pack("<ii", x, y))

    def show(self, region, *_):
        self.assertIn(region, LAYERS)
        self.assertIn(region, self.positions)
        self.active.add(region)
        self.pending.add(region)
        self.refreshes.append((region, (0, 0, WIDTH, HEIGHT)))
        self.redraws += 1

    def hide(self, region, *_):
        self.assertIn(region, LAYERS)
        self.active.discard(region)
        self.pending.discard(region)
        self.redraws += 1

    def redraw(self, region, x, y, w):
        self.assertIn(region, LAYERS)
        self.refreshes.append((region, (x, y, w, self.arg(4))))
        self.redraws += 1

    def clear(self, region, x, y, w):
        self.assertEqual(self.arg(5), CLEAR, "only transparency bypasses native display gain")
        self.paint(region, x, y, w)

    def paint(self, region, x, y, w):
        self.assertEqual(region, self.target)
        h, color = self.arg(4), self.arg(5)
        left, top, right, bottom = self.clip
        self.assertTrue(left <= x < x+w <= right and top <= y < y+h <= bottom)
        self.assertTrue(CLEAR <= color < CLEAR + 32)
        for row in range(y, y+h):
            for col in range(x, x+w):
                self.assertNotIn((col, row), self.pixels, "pixel drawn twice in one pass")
                self.pixels[col, row] = color

    def render(self, rect=None, slot=2):
        """Run the linked callback and return palette tokens in local coordinates."""
        _, _, width, height, _, draw, context = self.regions[slot]
        x, y, w, h = rect or (0, 0, width, height)
        self.clip = max(0, x), max(0, y), min(width, x+w), min(height, y+h)
        self.target = REGIONS[slot]
        self.pixels = {}
        self.c.call(draw, self.target, context, x, y, w, h)
        self.pending.discard(self.target)
        return self.pixels

    def assert_stock(self, image=STOCK):
        self.assertEqual(self.battery.image, image)
        self.assertFalse(self.active)

    def assert_display(self, level):
        self.assertEqual(self.battery.image, EMPTY)
        self.assertTrue(self.battery.visible)
        self.assertEqual(self.active, set(LAYERS))
        expected = tuple(a + b for a, b in zip(EVF_ORIGIN, EVF_OFFSET)) if self.evf else LCD_ORIGIN
        self.assertEqual({self.positions[r] for r in LAYERS}, {expected})
        pixels = self.render()
        self.assertEqual(len(pixels), WIDTH * HEIGHT)
        # Sample both sides of the digits without including the rounded corners.
        split = (BODY * level + 50) // 100
        for y in (2, 19):
            for x in range(3, 33):
                self.assertEqual(pixels[x, y], BLACK if x < split else GRAY, (level, x, y))
        self.assertTrue(digit_ink(pixels))
        return pixels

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
        self.assertEqual(self.c.call(self.client, 0, event, 9, packet, 0), 73)
        self.assertEqual(self.clients[-1], (0, event, 9, packet))

    def send(self, level=None, count=1, size=96, prop=REPORT, event=EVENT, pump=True):
        packet = 0
        if level is not None:
            self.c.write(DATA, struct.pack("<IB91x", count, level))
            self.c.write(MESSAGE, struct.pack("<IIQII", prop, 0, DATA, 0, size))
            packet = MESSAGE
        before = self.redraws
        self.dispatch(event, packet)
        # Render only after returning from CtrlSrv. A later event lets the
        # client observe the actual paint without fabricating an active flag.
        pending = self.pending & self.active
        if pump and pending:
            for region in sorted(pending):
                self.render(slot=REGIONS.index(region))
            self.dispatch(EVENT, 0)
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
        self.assertEqual(self.c.files[path], b"GRAY")
        self.c.files[path] = b"R52?"
        self.c.call("battery_tick", 20200)
        self.assertEqual(self.c.files[path], b"R52?", "only one sample per boot")

    def test_diagnostic_does_not_create_or_replace_unrelated_files(self):
        for initial in (None, b"GRAY", b"R52?\n", b"test"):
            with self.subTest(initial=initial):
                self.setup_camera(OUT)
                if initial is not None:
                    self.c.files["A:/CFG/BATT.DBG"] = initial
                before = self.c.files.copy()
                self.send(32)
                self.c.call("battery_tick", 100)
                self.c.call("battery_tick", 10100)
                self.assertEqual(self.c.files, before)

    def test_diagnostic_identifies_fallback_on_selected_card(self):
        for code in (b"DATA", b"LOW!", b"FIND", b"MONO", b"WAIT", b"ICON", b"REGN"):
            with self.subTest(code=code):
                self.setup_camera(OUT, fail_region=2 if code == b"REGN" else None)
                self.c.write(0x3DF7E0 + 20, struct.pack("<I", ord("B")))
                self.c.files.update({"A:/CFG/BATT.DBG": b"R52?", "B:/CFG/BATT.DBG": b"R52?"})
                if code == b"FIND":
                    self.widgets.pop(BATTERY)
                if code == b"MONO":
                    self.c.stub(0xE0B8D3F0, lambda i, *_: argb(i) if i < 3 else 0xFF00FF00)
                self.send({b"DATA": None, b"LOW!": 8}.get(code, 24), pump=code != b"WAIT")
                if code == b"ICON":
                    self.battery.image = STOCK + 1
                    self.send()
                self.c.call("battery_tick", 100)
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
        self.assertGreater(self.send(), 0)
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
        self.assertEqual(self.c.files[path], b"GRAY")

    def test_republished_icon_does_not_start_a_redraw_loop(self):
        self.send(83)
        self.assert_display(83)
        count = self.redraws
        for _ in range(25):
            self.battery.image = STOCK
            self.send(83)
        self.assertEqual(self.redraws, count)
        self.assertEqual(self.image_writes, [EMPTY])
        self.now += 2000000
        self.send(83)
        self.assert_display(83)
        self.assertEqual(self.redraws, count + 1)

    def test_invalid_owned_layer_does_not_reach_the_gui(self):
        for bad in (0x100000000, 0x200, 0x640000):
            with self.subTest(handle=bad):
                original = self.create_region
                def wrong_handle(*args):
                    handle = original(*args)
                    return bad if handle == LAYERS[0] else handle
                self.create_region = wrong_handle
                self.setup_camera(OUT)
                self.create_region = original
                self.send(42)
                self.assert_stock()
                self.assertFalse(self.image_writes)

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
        digits = {}
        for level in range(11, 101):
            with self.subTest(level=level):
                self.send(level)
                pixels = self.assert_display(level)
                # Compare the white cores, allowing the antialiased edges to
                # vary with the fill. A blank column separates adjacent digits.
                ink = digit_ink(pixels)
                cols = {x for x, _ in ink}
                starts = sorted(x for x in cols if x-1 not in cols)
                ends = sorted(x for x in cols if x+1 not in cols)
                self.assertEqual(len(starts), len(str(level)))
                self.assertAlmostEqual((min(cols) + max(cols)) / 2, 17.5, delta=1)
                for digit, a, b in zip(str(level), starts, ends):
                    self.assertLessEqual(b-a+1, 12)
                    shape = frozenset((x-a, y) for x, y in ink if a <= x <= b)
                    self.assertEqual(shape, digits.setdefault(digit, shape))
                writes = len(self.image_writes)
                self.assertEqual(self.send(level), 0)
                self.assertEqual(len(self.image_writes), writes)
        self.assertEqual(len(set(digits.values())), 10)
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

    def assert_outline(self, pixels, terminal):
        # Both palettes use the same one-pixel white silhouette. Check the
        # exposed edges, including the steps in each rounded corner.
        self.assertEqual(len(pixels), WIDTH * HEIGHT)
        for x in (0, BODY-1):
            for y in (0, HEIGHT-1):
                self.assertEqual(pixels[x, y], CLEAR)
        solid = {point for point, color in pixels.items() if color != CLEAR}
        for x, y in solid:
            if any(adjacent not in solid for adjacent in
                   ((x-1, y), (x+1, y), (x, y-1), (x, y+1))):
                self.assertEqual(pixels[x, y], WHITE, (x, y))
        self.assertEqual({y for x, y in solid if x >= BODY}, set(range(7, 15)))
        for y in range(8, 14):
            self.assertNotEqual(pixels[35, y], CLEAR, "terminal detached from the body")
            for x in range(36, 39):
                self.assertEqual(pixels[x, y], terminal, (x, y))
            self.assertEqual(pixels[39, y], WHITE)

    def test_rounded_body_gray_terminal_and_antialiasing(self):
        for level in (11, 24, 50, 77, 88, 100):
            with self.subTest(level=level):
                self.send(level)
                pixels = self.assert_display(level)
                self.assertEqual(pixels, self.render(slot=3))
                self.assert_outline(pixels, BLACK if level == 100 else GRAY)
                self.assertIn(LIGHT, pixels.values(), "expected antialiased edges")

    def test_no_gray_keeps_white_digits_on_black_without_an_underline(self):
        self.send(32)
        self.assert_display(32)
        self.c.stub(0xE0B8D3D0, lambda *_: 17)
        self.c.stub(0xE0B8D3F0, lambda i, *_: argb(i) if i < 3 else 0xFF00FF00)
        for level in (32, 78):
            self.send(None if level == 32 else level)
            self.assertEqual(self.battery.image, EMPTY)
            self.assertEqual(self.active, set(LAYERS))
            pixels = self.render()
            self.assertEqual(set(pixels.values()), {CLEAR, BLACK, WHITE})
            self.assert_outline(pixels, BLACK)
            cols = {x for x, _ in digit_ink(pixels)}
            self.assertTrue(cols)
            self.assertAlmostEqual((min(cols) + max(cols)) / 2, 17.5, delta=1)
            self.assertEqual(sum(x-1 not in cols for x in cols), 2)
            for y in (19, 20):
                for x in range(5, BODY-5):
                    self.assertEqual(pixels[x, y], BLACK, (x, y))

    def test_monochrome_digit_spacing_for_every_charge(self):
        self.c.stub(0xE0B8D3F0, lambda i, *_: argb(i) if i < 3 else 0xFF00FF00)
        for level in range(11, 101):
            self.send(level)
            pixels = self.render()
            cols = {x for x, _ in digit_ink(pixels)}
            self.assertEqual(sum(x-1 not in cols for x in cols), len(str(level)), level)
            self.assertAlmostEqual((min(cols) + max(cols)) / 2, 17.5, delta=1, msg=level)

    def test_no_black_restores_stock_until_a_usable_palette_returns(self):
        self.send(32)
        self.assert_display(32)
        self.c.stub(0xE0B8D3D0, lambda *_: 17)
        self.c.stub(0xE0B8D3F0, lambda i, *_: 0xFF00FF00 if i == 2 else argb(i))
        self.send()
        self.assert_stock()
        self.c.stub(0xE0B8D3D0, lambda *_: 18)
        self.c.stub(0xE0B8D3F0, lambda i, *_: 0xFF7D8082 if i == 3 else argb(i))
        self.send()
        self.assert_display(32)

    def test_missing_evf_origin_or_failed_move_keeps_stock(self):
        self.evf = 1
        self.c.stub(0xE0B830B0, lambda *_: None)
        self.send(32)
        self.assert_stock()
        self.c.stub(0xE0B830B0, self.layout)
        self.c.stub(0xE0B93C90, lambda *_: 3)
        self.send()
        self.assert_stock()
        self.assertFalse(self.image_writes)
        self.c.stub(0xE0B93C90, self.move)
        self.send()
        self.assert_display(32)

    def test_linked_region_creation_and_paint_without_synchronous_active_flags(self):
        self.setup_camera(OUT, linked_regions=True)
        # Use the LCD origins already recorded by the constructor.
        self.c.stub(0xE0B93C90, lambda *_: 0)
        self.send(32, pump=False)
        self.assertEqual(self.pending, set(LAYERS))
        self.assertFalse(self.image_writes)
        pixels = self.render(slot=3)
        self.send(pump=False)
        self.assertEqual(self.image_writes, [EMPTY])
        self.assertEqual(pixels, self.assert_display(32))
        for region in LAYERS:
            self.assertEqual(self.c.read(region + 8, 4), bytes(4))

    def test_either_layer_can_confirm_the_first_paint(self):
        for region in LAYERS:
            with self.subTest(region=region):
                self.setup_camera(OUT)
                self.c.stub(0xE0B93F40, lambda r, *_: self.show(r) if r == region else 3)
                self.send(32)
                self.assertEqual(self.active, {region})
                self.assertEqual(self.battery.image, EMPTY)
                self.assertEqual(self.image_writes, [EMPTY])
                self.send(10)
                self.assert_stock()

    def test_delayed_paint_retains_stock_until_following_event(self):
        self.send(32, pump=False)
        self.assertEqual(self.active, set(LAYERS))
        self.assertEqual(self.battery.image, STOCK)
        self.now += 1500000
        self.send(pump=False)
        self.assertFalse(self.image_writes)
        pixels = self.render(slot=3)
        self.assertIn(WHITE, pixels.values())
        self.assertFalse(self.image_writes)
        self.send(pump=False)
        self.assert_display(32)
        self.assertEqual(self.image_writes, [EMPTY])

    def test_previous_paint_cannot_confirm_a_new_display(self):
        self.send(61)
        self.assert_display(61)
        self.evf = 1
        self.send(pump=False)
        self.assertEqual(self.battery.image, STOCK)
        self.send(pump=False)
        self.assertEqual(self.battery.image, STOCK)
        self.render(slot=2)
        self.send(pump=False)
        self.assert_display(61)

    def test_absent_paint_retries_without_ever_blanking_stock(self):
        self.send(52, pump=False)
        before = len(self.refreshes)
        self.assertGreater(before, 0)
        self.now += 1999999
        self.send(pump=False)
        self.assertEqual(len(self.refreshes), before)
        self.assertFalse(self.image_writes)
        self.now += 1
        self.send(pump=False)
        self.assertGreater(len(self.refreshes), before)
        self.assertEqual(self.battery.image, STOCK)
        self.assertFalse(self.image_writes)
        self.send()
        self.assert_display(52)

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

    def test_refresh_from_three_digits_to_two_erases_old_strokes(self):
        self.send(100)
        old = self.assert_display(100)
        self.refreshes.clear()
        self.assertGreater(self.send(99), 0)
        full = self.assert_display(99)
        self.assertNotEqual(old, full)
        for slot in (2, 3):
            composite = old.copy()
            for region, rect in self.refreshes:
                if region == REGIONS[slot]:
                    composite.update(self.render(rect, slot))
            self.assertEqual(composite, full, f"stale pixels on layer {slot - 2}")

    def test_partial_paint_matches_full_raster(self):
        for level in (100, 83, 24, 11):
            self.send(level)
            full = self.assert_display(level)
            for rect in [(15, 3, 14, 8), (35, 6, 5, 10), (39, 21, 1, 1), (-4, -8, 22, 27),
                         (31, 17, 42, 21), (WIDTH, 0, 8, 8), (0, 0, 0, 12)]:
                with self.subTest(level=level, rect=rect):
                    x, y, w, h = rect
                    expected = {(i, j): color for (i, j), color in full.items()
                                if x <= i < x+w and y <= j < y+h}
                    self.assertEqual(self.render(rect), expected)

    def test_both_layers_follow_display_and_return_to_rear_origin(self):
        self.send(83)
        rear = self.assert_display(83)
        for self.evf in (1, 0):
            self.send()
            self.assertEqual(self.assert_display(83), rear)
            self.assertEqual(self.render(slot=3), rear)
            self.assertEqual(self.send(83), 0)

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

    def test_warning_between_paint_and_confirmation_is_preserved(self):
        self.send(48, pump=False)
        self.render(slot=2)
        self.battery.image = STOCK + 1
        self.send()
        self.assert_stock(STOCK + 1)
        self.assertFalse(self.image_writes)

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
        self.send(36)
        self.assertFalse(self.active, "external layers outlive the HUD region")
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
            self.send()
            self.assertFalse(self.active)
            self.mount(window)
            self.send()
            self.assert_display(80)
            self.send(10)
            self.assert_stock()
            self.send(80)
            self.assert_display(80)

    def test_new_window_without_a_match_hides_old_regions(self):
        self.send(53)
        self.assert_display(53)
        self.mount(WINDOW + 0x1000)
        self.battery.x = 200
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

    def assert_movie_display(self, x, y):
        self.assertTrue(self.battery.visible)
        self.assertEqual(self.battery.image, EMPTY)
        self.assertEqual(self.active, set(LAYERS))
        dx, dy = EVF_ORIGIN if self.evf else (152, 30)
        self.assertEqual({self.positions[r] for r in LAYERS}, {(x + dx, y + dy)})
        pixels = self.render()
        self.assertTrue(digit_ink(pixels))
        self.assertEqual(pixels, self.render(slot=3))

    def test_movie_boot_and_native_visibility_without_photo_info(self):
        self.set_camera_mode(2)
        self.info = 0
        self.battery.x = 314
        self.send(62)
        self.assert_movie_display(316, 21)
        self.battery.visible = False
        self.send()
        self.assert_stock()
        self.assertFalse(self.battery.visible)
        self.battery.visible = True
        self.settle_layout()
        self.assert_movie_display(316, 21)
        self.c.write(REGION + 8, bytes(4))
        self.send()
        self.assert_stock()
        self.c.write(REGION + 8, struct.pack("<I", 1))
        self.settle_layout()
        self.assert_movie_display(316, 21)

    def test_movie_repositions_same_widget_on_mode_slot_and_evf_changes(self):
        self.send(53)
        self.assert_display(53)
        self.set_camera_mode(2)
        self.battery.x = 314
        self.settle_layout()
        self.assert_movie_display(316, 21)
        self.assertEqual(self.image_writes, [EMPTY, STOCK, EMPTY])
        # The no-card warning moves this same widget to the second row.
        self.battery.x, self.battery.y = 218, 66
        self.settle_layout()
        self.assert_movie_display(220, 71)
        self.assertEqual(self.image_writes, [EMPTY, STOCK, EMPTY, STOCK, EMPTY])
        for self.evf in (1, 0):
            self.settle_layout()
            self.assert_movie_display(220, 71)
        self.set_camera_mode(1)
        self.battery.x, self.battery.y = 358, 16
        self.settle_layout()
        self.assert_display(53)

    def test_movie_and_photo_widgets_share_one_window(self):
        photo = self.battery
        movie = self.widget(0x57, 1, 314, 16, image=STOCK, visible=False)

        def set_slot_image(*args):
            # The setter may restore the old hidden widget before blanking the new one.
            item = self.arg(4)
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
        self.assert_movie_display(316, 21)
        photo.visible, movie.visible = True, False
        self.set_camera_mode(1)
        self.settle_layout()
        self.assertEqual((photo.image, movie.image), (EMPTY, STOCK))
        self.assert_display(48)

    def test_movie_rejects_matching_bitmaps_outside_the_battery_slots(self):
        self.set_camera_mode(2)
        for x, y in ((540, 16), (314, 140), (218, 240)):
            with self.subTest(x=x, y=y):
                self.battery.x, self.battery.y = x, y
                self.now += 2100000
                self.send(49)
                self.assert_stock()
                self.assertFalse(self.image_writes)

    def test_movie_preserves_low_charge_and_replacement_warning(self):
        self.set_camera_mode(2)
        self.battery.x, self.battery.y = 218, 66
        self.send(41)
        self.assert_movie_display(220, 71)
        self.send(10)
        self.assert_stock()
        self.send(40)
        self.assert_movie_display(220, 71)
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
        self.battery.x = 314
        self.info = 0
        self.send(73)
        self.c.stub(0xE0B2F800, lambda *_: 1)
        self.c.tick()
        self.send(72)
        self.assert_movie_display(316, 21)
        self.assertEqual(self.render(), {pt: CLEAR + PALETTE.index(c)
                                        for pt, c in render_battery(OUT, 72).items()})
        self.assertFalse(self.reads)
        self.assertFalse(self.requests)

    def test_transient_invalid_event_and_info_pointers_are_ignored(self):
        self.info = 0
        self.c.stub(0xE07B7CD0, lambda *_: 17)
        self.dispatch(EVENT, 17)
        self.send(24)
        self.assert_stock()
        self.info = 1
        self.send()
        self.assert_display(24)

    def test_allocation_failure_preserves_original_client(self):
        for slot in (2, 3):
            with self.subTest(slot=slot):
                self.setup_camera(OUT, fail_region=slot)
                self.send(53)
                self.send(51)
                self.assert_stock()
                self.assertFalse(self.image_writes)


if __name__ == "__main__":
    if len(sys.argv) > 1 and not sys.argv[1].startswith("-"):
        OUT = Path(sys.argv.pop(1))
    unittest.main()
