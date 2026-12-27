#include "digits.h"

/* The two native display layers share one immutable paint snapshot.
 * Updating one word keeps level, background and edge shades together. */
typedef void (*Paint)(void *, void *, int, int, int, int);
typedef struct { int left, top, right, bottom; } Clip;
extern void *battery_region_create(int, int, int, int, Paint, void *, int);
extern void battery_clip_fill(void *, int, int, int, int, uint32_t, const Clip *);
enum {
    CLEAR = 0x40000000, BODY = 44, WIDTH = 48, HEIGHT = 24,
    LCD_X = 508, LCD_Y = 50, SLOT_X = 356, SLOT_Y = 20
};
static void *layers[2];
static uint32_t snapshot, activation, painted;

/* Resolve palette indices rather than passing RGB values as tokens.
 * Use only neutral colors so changing the camera theme cannot tint the
 * remaining charge. White and transparent are native entries 1 and 0. */
static unsigned shades(void)
{
    static unsigned cached, colors;
    unsigned palette = FN(0xe0b8d3d0, unsigned (*)(void))();
    if (palette > 25)
        return 0;
    if (cached == palette + 1 && colors)
        return colors;
    unsigned black = 0, gray = 0, light = 1, best = 65, edge = 25;
    for (unsigned i = 2; i < 32; ++i) {
        unsigned c = FN(0xe0b8d3f0, unsigned (*)(unsigned))(i);
        int v = (c >> 8) & 255;
        if (c == 0xff000000u)
            black = i;
        if (c >> 24 != 255 ||
            __builtin_abs((int)(c & 255) - v) > 8 ||
            __builtin_abs((int)(c >> 16 & 255) - v) > 8)
            continue;
        unsigned d = __builtin_abs(v - 128);
        if (v <= 168 && d < best) {
            best = d;
            gray = i;
        }
        d = __builtin_abs(v - 208);
        if (d < edge) {
            edge = d;
            light = i;
        }
    }
    cached = palette + 1;
    /* A palette without a usable midtone still supports white on black.
     * Index 1 in the gray slot selects the monochrome charge gauge. */
    colors = black ? black << 8 | (gray ? gray : 1) << 16 | light << 24 : 0;
    return colors;
}

/* Compose a single scanline before submitting runs, including transparent
 * gaps. No separate text objects, outline passes or stale leading digits. */
static void draw(void *r, void *user, int x, int y, int w, int h)
{
    (void)user;
    if (w <= 0 || h <= 0 || x >= WIDTH || y >= HEIGHT || x <= -w || y <= -h)
        return;
    Clip clip = {x < 0 ? 0 : x, y < 0 ? 0 : y,
                 w > WIDTH - x ? WIDTH : x + w, h > HEIGHT - y ? HEIGHT : y + h};
    unsigned generation = __atomic_load_n(&activation, __ATOMIC_ACQUIRE);
    unsigned state = __atomic_load_n(&snapshot, __ATOMIC_ACQUIRE);
    unsigned level = state & 255;
    uint8_t gray = state >> 16, black = state >> 8;
    uint8_t ink[] = {0, gray == 1 ? black : gray, state >> 24, 1};
    unsigned split = (BODY * level + 50) / 100;
    /* Center the visible strokes of narrower 1s. For 100, use three
     * separate cell origins at x = 4, 15 and 28. */
    int ones = level % 10 == 1, tens = level / 10 == 1;
    int right = level == 100 ? 28 : 23 + 2 * (ones - tens);
    int left = level == 100 ? 15 : 9 + tens + ones;
    uint16_t runs[WIDTH];
    uint8_t line[WIDTH];
    for (int j = clip.top; j <= clip.bottom; ++j) {
        if (j < clip.bottom) {
            static const uint8_t inset[HEIGHT / 2] = {5, 3, 2, 1, 1};
            unsigned row = j < HEIGHT / 2 ? j : HEIGHT - 1 - j;
            unsigned margin = inset[row];
            /* Monochrome uses a thin white gauge below the glyphs. */
            uint8_t filled = gray == 1 && j == 21 ? 1 : black;
            for (unsigned i = 0; i < BODY; ++i)
                line[i] = i < margin || i >= BODY - margin ? 0 : i < split ? filled : ink[1];
            line[44] = 0;
            line[45] = line[46] = row >= 8 ? gray : 0;
            line[47] = row >= 9 ? gray : 0;

            if (row >= 4) {
                unsigned n = level;
                int start = right;
                do {
                    const uint8_t *mask = digits[n % 10][j - 4];
                    for (int k = 0; k < 12; ++k) {
                        unsigned a = mask[k / 4] >> (2 * (k % 4)) & 3;
                        if (a)
                            line[start + k] = ink[a];
                    }
                    start = start == right ? left : 4;
                    n /= 10;
                } while (n);
            }
        }
        /* Each pending vertical run packs its top row and palette index.
         * Flush adjacent identical runs together, including on the last row. */
        for (int i = clip.left; i < clip.right;) {
            if (j == clip.top) {
                runs[i] = (j << 8) | line[i];
                ++i;
                continue;
            }
            unsigned run = runs[i], c = run & 255;
            if (j < clip.bottom && line[i] == c) {
                ++i;
                continue;
            }
            int first = i, top = run >> 8;
            do {
                runs[i] = (j << 8) | line[i];
                ++i;
            } while (i < clip.right && runs[i] == run && (j == clip.bottom || line[i] != c));
            battery_clip_fill(r, first, top, i - first, j - top, CLEAR | c, &clip);
        }
    }
    /* Activation may be asynchronous. A paint on the current display
     * suffices, even if the other display never requests a repaint. */
    __atomic_store_n(&painted, generation, __ATOMIC_RELEASE);
}

static void hide(void)
{
    if (face.visible) {
        face.visible = 0;
        for (int i = 0; i < 2; ++i)
            FN(0xe0b940b0, void (*)(void *))(layers[i]);
    }
}

/* The HUD slot is centered at (380,32). The rear calibration shares
 * the burst meter's center line at y=62 in raw region coordinates. */
static int place(int evf)
{
    int x = LCD_X, y = LCD_Y;
    if (evf) {
        x = y = -1;
        FN(0xe0b830b0, void (*)(unsigned, int *, int *))(1, &x, &y);
        if ((unsigned)x > 304 || (unsigned)y > 60)
            return 0;
        x += SLOT_X;
        y += SLOT_Y;
    }
    /* The constructor already placed both regions on the LCD. Avoid
     * moving them during initial activation or a retry on the same display. */
    for (int i = 0; i < 2; ++i) {
        void *r = layers[i];
        if (READ((uintptr_t)r + 0x14, int) == x && READ((uintptr_t)r + 0x18, int) == y)
            continue;
        FN(0xe0b93c90, unsigned (*)(void *, int, int))(r, x, y);
        if (READ((uintptr_t)r + 0x14, int) != x || READ((uintptr_t)r + 0x18, int) != y)
            return 0;
    }
    return 1;
}

static void display(unsigned state)
{
    __atomic_store_n(&snapshot, state, __ATOMIC_RELEASE);
    if (!face.visible) {
        unsigned next = __atomic_load_n(&activation, __ATOMIC_RELAXED) + 1;
        __atomic_store_n(&activation, next, __ATOMIC_RELEASE);
    }
    for (int i = 0; i < 2; ++i) {
        if (!face.visible) {
            FN(0xe0b93f40, unsigned (*)(void *))(layers[i]);
        } else {
            FN(0xe0b94180, void (*)(void *, int, int, int, int))(layers[i], 0, 0, WIDTH, HEIGHT);
        }
    }
    face.visible = 1;
}
