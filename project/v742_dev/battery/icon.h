/* FW132. Match the stock live-view image between the time and IS
 * indicators. The camera still controls its visibility and warnings. */
#define ITEM FN(0xe0b85cf0, uintptr_t (*)(uintptr_t, unsigned))
#define PAINT FN(0xe0b85e60, void (*)(uintptr_t))
enum { ICON = 0x080c0e00, EMPTY = 0x50000000, LOW = 10, RETRY = 2000000 };

static struct {
    uintptr_t owner, bitmap;
    uint64_t retry;
    uint32_t id, original, saved, evf, visible;
} face;

#include "render.h"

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

static unsigned replace_image(uint32_t value)
{
    return FN(0xe0b85a80, unsigned (*)(uintptr_t, unsigned, const void *, unsigned, unsigned))
        (face.owner, ICON, &value, 4, face.id);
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

/* Retain the camera's visibility bit. Only exchange the matched image
 * resource while its original value is current. A new native resource
 * (warning, external power, etc.) always wins over the numeric face. */
static void restore(void)
{
    if (!face.saved && !face.visible)
        return;
    hide();
    if (face.saved && ITEM(face.owner, face.id) == face.bitmap) {
        unsigned current = word(face.id, ICON);
        if (!current || (current == EMPTY && replace_image(face.saved)))
            return;
    }
    face.saved = 0;
    PAINT(face.owner);
}

/* A missed lookup or a slow display at startup is not a permanent
 * failure. Avoid scanning all widgets on every property notification. */
static enum BatteryStatus sync_icon(uintptr_t window, int live, uint64_t now)
{
    if (face.owner != window) {
        hide();
        face.owner = window;
        face.id = face.saved = face.retry = 0;
    }
    if (!window || !valid((uintptr_t)layers[0]) || !valid((uintptr_t)layers[1]))
        return NO_LAYER;
    if (!live || hud.level <= LOW || hud.level > 100) {
        restore();
        face.retry = 0;
        return hud.level <= LOW ? LOW_CHARGE : NO_REPORT;
    }
    unsigned evf = FN(0xe064e020, unsigned (*)(void))() == 1;
    if (face.evf != evf) {
        restore();
        if (face.saved)
            return WRITE_FAILED;
        face.evf = evf;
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
    if (ITEM(window, face.id) != face.bitmap || !position(face.id)) {
        restore();
        if (!face.saved)
            face.id = 0;
        return NO_MATCH;
    }
    unsigned icon = word(face.id, ICON);
    /* Keep the original token across warnings. Never adopt a replacement
     * as the normal battery just because the dimensions happen to match. */
    if (icon != face.original && !(face.saved && icon == EMPTY)) {
        restore();
        return SYSTEM_ICON;
    }
    if (!word(face.id, 1)) {
        restore();
        return HIDDEN;
    }
    unsigned colors = shades();
    if (!colors) {
        restore();
        return NO_INK;
    }
    unsigned state = colors | hud.level;
    if (face.visible && __atomic_load_n(&painted, __ATOMIC_ACQUIRE) !=
                        __atomic_load_n(&activation, __ATOMIC_RELAXED)) {
        if (now < face.retry)
            return AWAIT_PAINT;
        hide();
    }
    if (!face.visible) {
        if (now < face.retry)
            return WRITE_FAILED;
        if (!place(evf))
            return MOVE_FAILED;
        face.retry = now + RETRY;
        display(state);
        return AWAIT_PAINT;
    }

    /* Only now do we know a native paint handler actually ran. Keep
     * Canon's bitmap intact through registration and delayed activation. */
    face.retry = 0;
    if (icon != EMPTY) {
        face.saved = icon;
        unsigned rc = replace_image(EMPTY);
        unsigned after = word(face.id, ICON);
        if (rc || after != EMPTY) {
            if (!rc && !after)
                replace_image(icon);
            restore();
            face.retry = now + RETRY;
            return WRITE_FAILED;
        }
        PAINT(window);
    }
    if (icon != EMPTY || __atomic_load_n(&snapshot, __ATOMIC_RELAXED) != state)
        display(state);
    return (uint8_t)(colors >> 16) == 1 ? MONOCHROME : GRAYSCALE;
}
