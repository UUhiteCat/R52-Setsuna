/* The FW132 live-view window owns both its bitmap and the numeric face.
 * Work in native 720x480 window coordinates. Raw render regions have a
 * different origin. The LCD reference places the battery between the time
 * counter and the stabilizer, centred at (380,32). */
#define ITEM FN(0xe0b85cf0, uintptr_t (*)(uintptr_t, unsigned))
#define VISIBLE FN(0xe064de10, void (*)(uintptr_t, unsigned, unsigned))
#define PAINT FN(0xe0b85e60, void (*)(uintptr_t))
enum {
    ICON = 0x080c0e00, EMPTY = 0x50000000, WHITE = 0x40000001,
    FIRST = 0xf430, FRAMES = 3, PARTS = 8, TEXT = FIRST + FRAMES,
    CENTER = 380, ROW = 32, INNER = 42, LOW = 10
};

static struct {
    uintptr_t owner, bitmap, parts[PARTS];
    uint32_t id, original, saved, drawn, evf, blocked, visible, failed;
    char digits[4];
} face;

/* WinSys returns an address and a 16-bit length. Copy the value while
 * still in the GUI callback. Never cache firmware property pointers. */
static uint32_t word(unsigned id, unsigned key)
{
    uintptr_t p = 0;
    uint16_t size = 0;
    unsigned rc = FN(0xe0b85b30, unsigned (*)(uintptr_t, unsigned, uintptr_t *,
                                              uint16_t *, unsigned))
        (face.owner, key, &p, &size, id);
    return !rc && size == 4 && p >= 0x10000 && !(p & 3) ? READ(p, uint32_t) : 0;
}

static unsigned set(unsigned id, unsigned key, const void *data, unsigned size)
{
    return FN(0xe0b85a80, unsigned (*)(uintptr_t, unsigned, const void *, unsigned, unsigned))
        (face.owner, key, data, size, id);
}

/* Share the FW132 scalar setter across all frame and text properties. */
static __attribute__((noinline)) unsigned put(unsigned id, unsigned key, uint32_t value)
{
    return set(id, key, &value, 4);
}

/* The class is the first word of the wrapped item (menu_settings.inc). */
static unsigned kind(uintptr_t wrapper)
{
    if (!valid(wrapper) || READ(wrapper, uintptr_t) != 0xe2cf5fb8)
        return 0;
    uintptr_t item = READ(wrapper + 8, uintptr_t);
    return valid(item) ? READ(item, uint32_t) : 0;
}

static int position(unsigned id)
{
    int x = -1, y = -1;
    FN(0xe0b857d0, void (*)(uintptr_t, int *, int *, unsigned))(face.owner, &x, &y, id);
    return x >= 352 && x <= 364 && y >= 10 && y <= 25;
}

/* Identify the live battery slot rather than assuming a neighbouring ID
 * is the battery. Require a unique horizontal bitmap with a matching
 * position AND native aspect ratio. Never substitute a guessed token. */
static void locate(void)
{
    face.id = 0;
    for (unsigned i = 1; i < 256; ++i) {
        uintptr_t wrapper = ITEM(face.owner, i);
        if (kind(wrapper) != 1 || !position(i))
            continue;
        unsigned token = word(i, ICON);
        if ((token >> 28) != 4)
            continue;
        uintptr_t image = FN(0xe0b90650, uintptr_t (*)(unsigned))(token);
        if (!valid(image))
            continue;
        unsigned w = 0, h = 18;
        FN(0xe0bd1600, void (*)(unsigned *, unsigned *, uintptr_t, int, int, int))
            (&w, &h, image, 0, 18, 1);
        if (h != 18 || w < 32 || w > 46)
            continue;
        if (face.id) {
            face.id = 0;
            return;
        }
        face.id = i;
        face.original = token;
        face.bitmap = wrapper;
    }
}

static unsigned black_ink(void)
{
    if (FN(0xe0b8d3d0, unsigned (*)(void))() <= 25)
        for (unsigned i = 2; i < 32; ++i)
            if (FN(0xe0b8d3f0, unsigned (*)(unsigned))(i) == 0xff000000u)
                return 0x40000000u | i;
    return 0;
}

/* Transparent native frame masks and class-14 captions. The outer rim
 * and four one-pixel offsets outline the white strokes without a plate. */
static int prepare(unsigned level)
{
    static const int8_t geometry[PARTS][4] = {
        {-23,-18,46,36}, {-22,-17,44,34}, {-25,-5,3,10},
        {-1,0}, {1,0}, {0,-1}, {0,1}, {0,0}
    };
    unsigned black = black_ink();
    if (!black)
        return 0;
    char *p = face.digits;
    if (level == 100)
        *p++ = '1';
    if (level >= 10)
        *p++ = '0' + level / 10 % 10;
    *p++ = '0' + level % 10;
    *p++ = 0;
    unsigned width = INNER;
    for (unsigned i = 0; i < PARTS; ++i) {
        unsigned id = FIRST + i, type = i < FRAMES ? 10 : 14;
        const int8_t *g = geometry[i];
        uintptr_t widget = ITEM(face.owner, id);
        if (valid(widget)) {
            if (widget != face.parts[i])
                return 0;
        } else {
            uintptr_t created = FN(0xe0b896e0, uintptr_t (*)(uintptr_t, unsigned, int, int,
                                                             int, int, unsigned))
                (face.owner, type, CENTER + g[0], ROW + g[1],
                 i < FRAMES ? g[2] : INNER, i < FRAMES ? g[3] : 32, id);
            if (!valid(created))
                return 0;
            widget = ITEM(face.owner, id);
            if (kind(widget) != type)
                return 0;
            face.parts[i] = widget;
            VISIBLE(face.owner, id, 0);
        }
        unsigned ink = (i == 1 || i == 2 || i == PARTS - 1) ? WHITE : black;
        if (i < FRAMES) {
            /* Native frame style in movie_size_window.c, no fill. */
            if (put(id, 0x030c0900, 0) || put(id, 0xd00, 1) ||
                put(id, 0xb00, i ? 2 : 4) || put(id, 0xf00, ink) ||
                put(id, 0x1000, ink) || put(id, 0x1100, ink) || put(id, 0x1200, ink))
                return 0;
            continue;
        }
        const uint8_t font = 0xfe;
        if (put(id, 0x300, 0) || put(id, 0x400, 0) || put(id, 0xe00, 1) ||
            set(id, 0x1500, &font, 1) || put(id, 0x800, ink) || put(id, 0xf00, ink) ||
            set(id, 11, face.digits, p - face.digits))
            return 0;
        if (id == TEXT) {
            width = FN(0xe07706b0, unsigned (*)(uintptr_t, unsigned))(face.owner, id);
            if (!width || width > INNER)
                return 0;
        }
        FN(0xe0b858d0, void (*)(uintptr_t, int, int, unsigned))(face.owner, width, 32, id);
        FN(0xe0b856a0, void (*)(uintptr_t, int, int, unsigned))
            (face.owner, CENTER - width / 2 + g[0], ROW - 18 + g[1], id);
    }
    return 1;
}

static void parts(unsigned on)
{
    for (unsigned i = 0; i < PARTS; ++i)
        if (face.parts[i] && ITEM(face.owner, FIRST + i) == face.parts[i])
            VISIBLE(face.owner, FIRST + i, on);
}

/* Retain the camera's visibility bit. Only exchange the matched image
 * resource while its original value is current. A new native resource
 * (warning, external power, etc.) always wins over the numeric face. */
static void restore(void)
{
    if (!face.saved && !face.visible)
        return;
    if (face.visible)
        parts(0);
    face.visible = 0;
    if (face.saved && ITEM(face.owner, face.id) == face.bitmap) {
        unsigned current = word(face.id, ICON);
        if (!current || (current == EMPTY && put(face.id, ICON, face.saved)))
            return;
    }
    face.saved = 0;
    PAINT(face.owner);
}

static void sync_icon(uintptr_t window, int live)
{
    if (face.owner != window) {
        face.owner = window;
        face.id = face.saved = face.visible = face.blocked = face.failed = 0;
        for (unsigned i = 0; i < PARTS; ++i)
            face.parts[i] = 0;
    }
    if (!window)
        return;
    if (!live || hud.level <= LOW || hud.level > 100) {
        restore();
        face.failed = 0;
        if (!face.id)
            face.blocked = 0;
        return;
    }
    unsigned evf = FN(0xe064e020, unsigned (*)(void))() == 1;
    if (face.evf != evf) {
        restore();
        if (face.saved)
            return;
        face.evf = evf;
        face.id = face.blocked = face.failed = 0;
    }
    if (face.blocked) {
        restore();
        return;
    }
    if (!face.id) {
        locate();
        if (!face.id) {
            face.blocked = 1;
            return;
        }
    }
    if (ITEM(window, face.id) != face.bitmap || !position(face.id)) {
        restore();
        if (!face.saved)
            face.id = 0;
        return;
    }
    unsigned icon = word(face.id, ICON);
    /* Also check after a menu, low charge or INFO interval, when the
     * previous resource was already restored. */
    if (icon != face.original && !(face.saved && icon == EMPTY)) {
        restore();
        face.blocked = 1;
        return;
    }
    if (!word(face.id, 1)) {
        restore();
        return;
    }
    /* Don't retry an unsupported size or style on every queued GUI
     * event. Retry on a new reading or after a display transition. */
    if (face.failed == hud.level) {
        restore();
        return;
    }
    if (face.visible && face.drawn == hud.level && icon == EMPTY &&
        ITEM(window, FIRST + PARTS - 1) == face.parts[PARTS - 1] &&
        word(FIRST + PARTS - 1, 1))
        return;
    if (!prepare(hud.level)) {
        face.failed = hud.level;
        restore();
        return;
    }
    face.failed = 0;
    if (icon != EMPTY) {
        face.saved = icon;
        unsigned rc = put(face.id, ICON, EMPTY);
        unsigned after = word(face.id, ICON);
        if (rc || after != EMPTY) {
            /* If readback failed immediately after our write, undo that
             * write in the same GUI callback. A changed token wins. */
            if (!rc && !after)
                put(face.id, ICON, icon);
            face.blocked = 1;
            restore();
            return;
        }
    }
    parts(1);
    face.drawn = hud.level;
    face.visible = 1;
    PAINT(window);
}
