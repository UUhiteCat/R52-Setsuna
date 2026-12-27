/* EOS R5 Mark II 1.3.2. Update the live-view battery indicator from
 * the original CtrlSrv client's queued GUI event, after Canon's updates. */
#include <stdint.h>
#include <stddef.h>

#define FN(a,t) ((t)(uintptr_t)(a))
#define READ(a,t) (*(const volatile t *)(uintptr_t)(a))
typedef uint64_t (*Client)(void *, uint32_t, uint32_t, void *, void *);

/* Same GUI notification layout as v66_release/main/runtime/waku_message.c.
 * Scalar GUI values have bytes=0 and a pointer to scalar. Never treat an
 * ordinary battery *icon* notification as a percentage. */
typedef struct {
    uint32_t id, reserved;
    const uint8_t *data;
    uint32_t scalar, bytes;
} Property;
_Static_assert(sizeof(Property) == 24 && offsetof(Property, bytes) == 20, "FW132 GUI property");

enum {
    PROPERTY_EVENT = 0x10400001, BATTERY_REPORT = 0x8003001dU, UNKNOWN = 0xff,
};

static struct {
    Client previous;
    uint64_t last_report;
    uint32_t level;
} hud = {.level = UNKNOWN};

/* DIGIC X battery report header: pack count, then the first pack's charge
 * byte. Never guess a combined level for multiple packs. Do not retain a
 * pointer into the GUI-owned notification after the callback. */
static uint32_t percentage(const Property *property)
{
    const uint8_t *data = property->data;
    if (property->bytes < 27 || property->bytes > 256 ||
        (uintptr_t)data < 0x10000 || (uintptr_t)data > 0x5ffffffb ||
        data == (const uint8_t *)&property->scalar)
        return UNKNOWN;
    if (data[0] != 1 || data[1] || data[2] || data[3] || data[4] > 100)
        return UNKNOWN;
    return data[4];
}

#include "refresh.h"

static int valid(uintptr_t handle)
{
    return handle > 0x19 && !(handle & 1);
}

static uintptr_t live_region(uintptr_t window)
{
    if (!valid(window) || READ(window, uintptr_t) != 0xe2cc5b50)
        return 0;
    uintptr_t region = READ(window + 8, uintptr_t);
    if (!valid(region) || READ(region, uintptr_t) != 0xe2cf69e8)
        return 0;
    return region;
}

static int shooting(uintptr_t region)
{
    if (!region || !READ(region + 8, uint32_t) ||
        valid(READ(0x26a530, uintptr_t)) || valid(READ(0x26a600, uintptr_t)) ||
        valid(READ(0x26b7c0, uintptr_t)))
        return 0;
    if (!FN(0xe06f5c60, uint32_t (*)(uint32_t))(1)) {
        const volatile uint32_t *temporary =
            FN(0xe07b7cd0, const volatile uint32_t *(*)(uint32_t))(9);
        if (!temporary || !*temporary)
            return 0;
    }
    return 1;
}

#include "icon.h"

static void update(const Property *property)
{
    uint32_t before = hud.level;
    uint32_t sample = __atomic_load_n(&report_sample, __ATOMIC_ACQUIRE);
    static uint32_t consumed;
    if (property && property->id == BATTERY_REPORT) {
        hud.level = percentage(property);
        hud.last_report = FN(0xe139d440, uint64_t (*)(void))();
    } else if (sample != consumed) {
        hud.level = sample & 255;
        hud.last_report = FN(0xe139d440, uint64_t (*)(void))();
    } else if (before <= 100) {
        /* Expire a lost report stream. The same microsecond counter is
         * already used in the original CtrlSrv client and in DGO. */
        uint64_t now = FN(0xe139d440, uint64_t (*)(void))();
        if (now - hud.last_report >= 120000000)
            hud.level = UNKNOWN;
    }
    consumed = sample;
    uintptr_t window = READ(0x1054d8, uintptr_t);
    uintptr_t region = live_region(window);
    unsigned live = shooting(region);
    __atomic_store_n(&report_wanted, live, __ATOMIC_RELEASE);
    if (region || window != face.owner)
        sync_icon(region ? window : 0, live);
    else
        hide();
}

static uint64_t event(void *ctx, uint32_t kind, uint32_t arg, void *data, void *aux)
{
    uint64_t result = hud.previous(ctx, kind, arg, data, aux);
    if (kind == PROPERTY_EVENT)
        update(data);
    return result;
}

/* Reuse the burst panel's paired display layers, with our own regions.
 * They start inactive and stay hidden until the stock icon is matched. */
uint64_t battery_install(Client previous, void *ctx)
{
    hud.previous = previous;
    for (int i = 0; i < 2; ++i)
        layers[i] = battery_region_create(LCD_X, LCD_Y, WIDTH, HEIGHT, draw, NULL, i);
    return FN(0xe0b81050, uint64_t (*)(Client, void *))(event, ctx);
}
