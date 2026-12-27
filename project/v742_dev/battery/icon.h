/* FW132 WinSys. The battery is an image (class 1), not a string field.
 * Keep Canon in charge of the entire window, including font rasterization,
 * layout transforms, compositing and the original warning resources. */
#define ITEM FN(0xe0b85cf0, uintptr_t (*)(uintptr_t, unsigned))
#define VISIBLE FN(0xe064de10, void (*)(uintptr_t, unsigned, unsigned))
#define PAINT FN(0xe0b85e60, void (*)(uintptr_t))
#define CAPTION FN(0xe064d8d0, void (*)(uintptr_t, uint16_t, const char *))
#define MEASURE FN(0xe07706b0, unsigned (*)(uintptr_t, unsigned))
enum {
    ICON = 0x080c0e00, EMPTY = 0x50000000, WHITE = 0x40000001,
    FRAME = 0xf430, CAP, LABEL, COUNTER = 0x3d, INNER = 42,
    LOW = 10, RETRY = 2000000, PHOTO = 376, MOVIE = 240, ROW = 32, BANNER = 76
};

static struct {
    uintptr_t owner, bitmap, parts[3];
    uint64_t retry, repaint;
    uint32_t id, original, saved, evf, drawn, mode, row_style, clock_id, failure;
    int row;
    _Alignas(4) char digits[4];
} face;

/* Copy scalars only. WinSys owns both the value and the returned pointer.
 * A byte-sized font selector need not be aligned like a resource token. */
static __attribute__((noinline)) uint32_t scalar(unsigned id, unsigned key,
                                                 unsigned bytes, unsigned fallback)
{
    uintptr_t p = 0;
    uint16_t size = 0;
    unsigned rc = FN(0xe0b85b30, unsigned (*)(uintptr_t, unsigned, uintptr_t *,
                                              uint16_t *, unsigned))
        (face.owner, key, &p, &size, id);
    if (rc || size != bytes || p < 0x10000 || p > 0x5ffffffc || (p & (bytes - 1)))
        return fallback;
    return bytes == 1 ? READ(p, uint8_t) : READ(p, uint32_t);
}

static uint32_t word(unsigned id, unsigned key)
{
    return scalar(id, key, 4, 0);
}

static unsigned set(unsigned id, unsigned key, const void *data, unsigned size)
{
    return FN(0xe0b85a80, unsigned (*)(uintptr_t, unsigned, const void *, unsigned, unsigned))
        (face.owner, key, data, size, id);
}

static __attribute__((noinline)) unsigned put(unsigned id, unsigned key, uint32_t value)
{
    return set(id, key, &value, 4);
}

/* The class is the first word of the wrapped item (menu_settings.inc). */
static unsigned kind(uintptr_t wrapper)
{
    if (!object(wrapper) || READ(wrapper, uintptr_t) != 0xe2cf5fb8)
        return 0;
    uintptr_t item = READ(wrapper + 8, uintptr_t);
    return object(item) ? READ(item, uint32_t) : 0;
}

/* Coordinates in the 720x480 window, before the LCD/EVF transform.
 * In both movie photos the battery is at x ~240. A no-card banner
 * moves it down one row. The former x ~336 guess is near the IS icon. */
static int position(unsigned id)
{
    int x = -1, y = -1;
    FN(0xe0b857d0, void (*)(uintptr_t, int *, int *, unsigned))(face.owner, &x, &y, id);
    if (face.mode == 2) {
        if (x < 206 || x > 226)
            return 0;
        if (y >= 58 && y <= 76)
            return BANNER;
    } else if (x < 352 || x > 364) {
        return 0;
    }
    return y >= 10 && y <= 25 ? ROW : 0;
}

/* Query the literal only while the window owns the widget. Some WinSys
 * controls do not implement a text getter. Don't treat their resource
 * codes or returned property addresses as NUL-terminated strings. */
static __attribute__((noinline)) uintptr_t literal(unsigned id, uint16_t *size)
{
    uintptr_t p = 0;
    unsigned rc = FN(0xe0b85b30, unsigned (*)(uintptr_t, unsigned, uintptr_t *,
                                              uint16_t *, unsigned))
        (face.owner, 11, &p, size, id);
    if (rc || !*size || p < 0x10000 || p > 0x60000000u - *size)
        return 0;
    return p;
}

/* A movie layout can hide item 0x3d. Accept a time caption only if
 * WinSys actually exposes a first-row HH:MM:SS literal to the left of
 * the battery. Composite timers and opaque resource IDs are ineligible. */
static __attribute__((noinline)) int clock_caption(unsigned id)
{
    int x = -1, y = -1;
    FN(0xe0b857d0, void (*)(uintptr_t, int *, int *, unsigned))(face.owner, &x, &y, id);
    if (x < 64 || x > (face.mode == 2 ? 205 : 300) || y < 0 || y > 25 || !word(id, 1))
        return 0;
    uint16_t size = 0;
    uintptr_t p = literal(id, &size);
    if (!p || size != 9 || READ(p + 8, uint8_t))
        return 0;
    for (unsigned i = 0; i < 8; ++i) {
        unsigned c = READ(p + i, uint8_t);
        if ((i == 2 || i == 5) ? c != ':' : c - '0' > 9)
            return 0;
    }
    return 1;
}

static __attribute__((noinline)) unsigned caption_source(void)
{
    if (kind(ITEM(face.owner, COUNTER)) == 14 && word(COUNTER, 1))
        return COUNTER;
    unsigned id = face.clock_id;
    if (id && id < 256 && kind(ITEM(face.owner, id)) == 14 && clock_caption(id))
        return id;
    return 0;
}

/* Identify the live battery slot rather than assuming a neighbouring ID
 * is the battery. Require a unique horizontal bitmap with a matching
 * position AND native aspect ratio. Never substitute a guessed token. */
static void locate(void)
{
    face.id = face.clock_id = 0;
    for (unsigned i = 1; i < 256; ++i) {
        uintptr_t wrapper = ITEM(face.owner, i);
        unsigned type = kind(wrapper);
        if (type == 14 && i != COUNTER && clock_caption(i))
            face.clock_id = face.clock_id ? 256 : i;
        if (type != 1)
            continue;
        int row = position(i);
        if (!row || !word(i, 1))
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
        face.row = row;
        face.original = token;
        face.bitmap = wrapper;
    }
}

static int owned(unsigned id)
{
    uintptr_t p = face.parts[id - FRAME];
    return p && ITEM(face.owner, id) == p && kind(p) == (id == LABEL ? 14u : 10u);
}

static void parts(unsigned visible)
{
    for (unsigned id = FRAME; id <= LABEL; ++id)
        if (owned(id))
            VISIBLE(face.owner, id, visible);
}

/* -1 means no getter. Only compare bytes inside the reported extent. */
static __attribute__((noinline)) int caption_matches(void)
{
    uint16_t bytes = 0;
    uintptr_t text = literal(LABEL, &bytes);
    if (!text)
        return -1;
    unsigned length = hud.level == 100 ? 3 : 2;
    if (bytes < length || (bytes > length && READ(text + length, uint8_t)))
        return 0;
    for (unsigned i = 0; i < length; ++i)
        if (READ(text + i, uint8_t) != face.digits[i])
            return 0;
    return 1;
}

/* The native short-text helper is shared with qstrip.c and the shutter
 * menu. A successful generic property write plus a nonzero width used
 * to accept the width of the widget's original placeholder. */
static __attribute__((noinline)) enum BatteryStatus label(void)
{
    char *p = face.digits;
    if (hud.level == 100)
        *p++ = '1';
    *p++ = '0' + hud.level / 10 % 10;
    *p++ = '0' + hud.level % 10;
    *p = 0;
    face.digits[3] = 0;
    /* Measure while hidden in the original percentage caption's wide box.
     * A prior narrow value must not clip a new value or the width probe. */
    FN(0xe0b858d0, void (*)(uintptr_t, int, int, unsigned))(face.owner, 96, 32, LABEL);
    CAPTION(face.owner, LABEL, face.digits);
    unsigned width = MEASURE(face.owner, LABEL);
    if (!width || width > INNER)
        return NO_SPACE;

    int match = caption_matches();
    if (!match)
        return BAD_TEXT;
    if (match < 0) {
        /* Without readback, require the hidden control to respond to a
         * different string before allowing it to replace the bitmap. */
        CAPTION(face.owner, LABEL, "8888");
        unsigned probe = MEASURE(face.owner, LABEL);
        CAPTION(face.owner, LABEL, face.digits);
        if (probe <= width || MEASURE(face.owner, LABEL) != width)
            return BAD_TEXT;
    }

    /* Fit the housing to the shaped digits. Keep its right edge left of
     * IS even at the maximum width. Position the terminal from the rim. */
    int x = face.mode == 2 ? MOVIE : PHOTO;
    int body = width > 36 ? (int)width + 4 : 40;
    int left = x - body / 2;
    FN(0xe0b858d0, void (*)(uintptr_t, int, int, unsigned))(face.owner, body, 30, FRAME);
    FN(0xe0b856a0, void (*)(uintptr_t, int, int, unsigned))(face.owner, left, face.row - 15, FRAME);
    FN(0xe0b856a0, void (*)(uintptr_t, int, int, unsigned))(face.owner, left - 3, face.row - 4, CAP);
    FN(0xe0b858d0, void (*)(uintptr_t, int, int, unsigned))(face.owner, width, 32, LABEL);
    FN(0xe0b856a0, void (*)(uintptr_t, int, int, unsigned))
        (face.owner, x - (int)width / 2, face.row - 18, LABEL);

    return NATIVE_TEXT;
}

/* A single native caption and two native frame controls. Configure them
 * hidden, just as the stock movie chooser does. Never stack copies of text
 * to fake an outline. Keep a separate, measured box for each new value. */
static __attribute__((noinline)) enum BatteryStatus prepare(void)
{
    static const int8_t boxes[][4] = {
        {-20, -15, 40, 30}, {-23, -4, 4, 8}, {-21, -18, INNER, 32}
    };
    int x = face.mode == 2 ? MOVIE : PHOTO;
    for (unsigned id = FRAME; id <= LABEL; ++id) {
        const int8_t *b = boxes[id - FRAME];
        unsigned type = id == LABEL ? 14 : 10;
        if (!owned(id)) {
            if (valid(ITEM(face.owner, id)))
                return CONTROL_FAILED;
            uintptr_t created = FN(0xe0b896e0, uintptr_t (*)(uintptr_t, unsigned, int, int,
                                                              int, int, unsigned))
                (face.owner, type, x + b[0], face.row + b[1], b[2], b[3], id);
            if (!valid(created))
                return CONTROL_FAILED;
            uintptr_t widget = ITEM(face.owner, id);
            if (kind(widget) != type)
                return CONTROL_FAILED;
            face.parts[id - FRAME] = widget;
            VISIBLE(face.owner, id, 0);
        }
        if (id != LABEL) {
            /* Frame mask and ink keys from movie_size_window.c. Only the
             * terminal is solid (class-10 fill key from native_ui.c). */
            unsigned edge = id == CAP ? WHITE : 0x40000017;
            if (put(id, 0x030c0900, id == CAP) || put(id, 0xd00, 1) ||
                put(id, 0xb00, 1) || put(id, 0xe00, 0) || put(id, 0xf00, WHITE) ||
                put(id, 0x1000, id == CAP ? WHITE : 0x40000002) ||
                put(id, 0x1100, edge) || put(id, 0x1200, edge))
                return CONTROL_FAILED;
        }
    }

    /* Reuse the shooting row's literal caption style only when the class
     * matches. Otherwise use the 0x251:8 recording caption's metrics and
     * text colors, as in the original percentage caption. */
    static const struct { uint16_t key, bytes; uint32_t value; } style[] = {
        {0x300,4,0}, {0x400,4,0}, {0xe00,4,1}, {0x1500,1,0xfe},
        {0x800,4,0x50000001}, {0xf00,4,0x50000001}
    };
    unsigned source = caption_source();
    face.row_style = source;
    for (unsigned i = 0; i < sizeof style / sizeof *style; ++i) {
        unsigned key = style[i].key, n = style[i].bytes;
        uint32_t value = source ? scalar(source, key, n, UINT32_MAX) : UINT32_MAX;
        if (value == UINT32_MAX) {
            face.row_style = 0;
            value = style[i].value;
        }
        if (set(LABEL, key, &value, n))
            return CONTROL_FAILED;
    }

    return label();
}

/* Never write into a replaced native widget or over a newer image.
 * Keep a failed restore pending until a later GUI event can retry it. */
static void restore(int repaint)
{
    unsigned changed = face.drawn;
    if (face.drawn) {
        parts(0);
        face.drawn = 0;
    }
    if (face.saved && ITEM(face.owner, face.id) == face.bitmap && kind(face.bitmap) == 1) {
        unsigned current = word(face.id, ICON);
        if (!current || (current == EMPTY && put(face.id, ICON, face.saved)))
            return;
        changed |= current == EMPTY;
    }
    face.saved = 0;
    if (changed && repaint)
        PAINT(face.owner);
}

static enum BatteryStatus sync_icon(uintptr_t window, int live, unsigned mode, uint64_t now)
{
    /* A menu may temporarily detach and then reattach the same window.
     * Do not dereference it while detached or lose ownership of its IDs. */
    if (!window) {
        face.retry = 0;
        return OFF;
    }
    if (face.owner != window) {
        /* The old window owns its children and may already be gone. */
        face.owner = window;
        face.id = face.saved = face.drawn = face.retry = 0;
        for (unsigned i = 0; i < 3; ++i)
            face.parts[i] = 0;
    }
    if (!live || hud.level <= LOW || hud.level > 100) {
        restore(live);
        face.retry = 0;
        return hud.level <= LOW ? LOW_CHARGE : NO_REPORT;
    }
    unsigned evf = FN(0xe064e020, unsigned (*)(void))() == 1;
    if (face.evf != evf || face.mode != mode) {
        restore(1);
        if (face.saved)
            return WRITE_FAILED;
        face.evf = evf;
        face.mode = mode;
        face.id = face.retry = 0;
    }
    if (face.id && ITEM(window, face.id) != face.bitmap) {
        restore(1);
        face.id = face.retry = 0;
    }
    if (!face.id) {
        if (now < face.retry)
            return NO_MATCH;
        locate();
        if (!face.id) {
            face.retry = now + RETRY;
            return NO_MATCH;
        }
        face.retry = 0;
    }
    if (kind(face.bitmap) != 1 || position(face.id) != face.row) {
        restore(1);
        if (!face.saved)
            face.id = face.retry = 0;
        return NO_MATCH;
    }
    unsigned icon = word(face.id, ICON);
    if (icon != face.original && !(face.saved && icon == EMPTY)) {
        restore(1);
        return SYSTEM_ICON;
    }
    if (!word(face.id, 1)) {
        restore(1);
        if (!face.saved && mode == 2)
            face.id = 0;
        return HIDDEN;
    }
    if (now < face.retry)
        return face.failure;

    int changed = face.drawn != hud.level || !owned(FRAME) || !owned(CAP) || !owned(LABEL) ||
                  !word(FRAME, 1) || !word(CAP, 1) || !word(LABEL, 1) || !caption_matches();
    if (changed) {
        if (face.drawn)
            parts(0);
        face.drawn = 0;
        enum BatteryStatus rc = prepare();
        if (rc != NATIVE_TEXT) {
            restore(1);
            face.retry = now + RETRY;
            face.failure = rc;
            return rc;
        }
        /* Recheck after creating controls: a warning may have arrived. */
        if (ITEM(window, face.id) != face.bitmap || word(face.id, ICON) != icon ||
            !word(face.id, 1)) {
            restore(1);
            return SYSTEM_ICON;
        }
    }

    /* Canon can republish the icon on consecutive events. Throttle only
     * explicit repaint requests, never the exclusion of the two faces. */
    if (icon != EMPTY) {
        face.saved = icon;
        unsigned rc = put(face.id, ICON, EMPTY);
        unsigned after = word(face.id, ICON);
        if (rc || after != EMPTY) {
            if (!rc && !after && ITEM(window, face.id) == face.bitmap)
                put(face.id, ICON, icon);
            restore(1);
            face.retry = now + RETRY;
            face.failure = WRITE_FAILED;
            return WRITE_FAILED;
        }
    }
    if (changed) {
        if (!owned(FRAME) || !owned(CAP) || !owned(LABEL) ||
            ITEM(window, face.id) != face.bitmap || !word(face.id, 1)) {
            restore(1);
            face.retry = now + RETRY;
            face.failure = CONTROL_FAILED;
            return CONTROL_FAILED;
        }
        parts(1);
        face.drawn = hud.level;
        if (!word(FRAME, 1) || !word(CAP, 1) || !word(LABEL, 1)) {
            restore(1);
            face.retry = now + RETRY;
            face.failure = CONTROL_FAILED;
            return CONTROL_FAILED;
        }
    }
    if (changed && !caption_matches()) {
        restore(1);
        face.retry = now + RETRY;
        face.failure = BAD_TEXT;
        return BAD_TEXT;
    }
    if (changed || (icon != EMPTY && now >= face.repaint)) {
        face.repaint = now + RETRY;
        PAINT(window);
    }
    return face.row_style ? ROW_STYLE : NATIVE_TEXT;
}
