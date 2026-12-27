/* OGSettings is the sole property reader. Pass only the sample and its
 * sequence number to CtrlSrv. Never keep a firmware-owned data pointer. */
enum BatteryStatus {
    OFF, NO_REPORT, LOW_CHARGE, NO_LAYER, NO_MATCH, SYSTEM_ICON, HIDDEN,
    NO_INK, MOVE_FAILED, AWAIT_PAINT, WRITE_FAILED, GRAYSCALE, MONOCHROME
};
static uint32_t report_status, report_sample;

/* One optional troubleshooting sample after a full idle refresh interval.
 * Only the worker touches the card, and only a four-byte request on the
 * selected drive can be replaced. The response is not another request. */
static __attribute__((noinline)) void diagnose(unsigned status)
{
    extern const volatile uint32_t volume_receipt[];
    extern int photo_card_load(const char *, void *, uint32_t);
    extern int photo_card_save(const char *, const void *, uint32_t);
    static const char codes[][4] = {
        "OFF ", "DATA", "LOW!", "REGN", "FIND", "ICON", "HIDE",
        "INK!", "MOVE", "WAIT", "SWAP", "GRAY", "MONO"
    };
    static unsigned checked;
    if (checked)
        return;
    unsigned drive = volume_receipt[5];
    if (drive != 'A' && drive != 'B')
        return;
    checked = 1;
    static char path[] = "?:/CFG/BATT.DBG";
    path[0] = drive;
    uint32_t marker;
    if (photo_card_load(path, &marker, 4) && marker == 0x3f323552) /* R52? */
        photo_card_save(path, codes[status], 4);
}

/* A cached report can predate CtrlSrv registration. Read it using the
 * prop_get_value ABI at E124E730. Check the pointer and the entire expected
 * record length before touching any reported bytes. */
static void cached_report(int requested)
{
    const uint8_t *data = NULL;
    uint64_t bytes = 0;  /* FW132 uses a 32-bit length. Reserve a full aligned slot. */
    int rc = FN(0xe05bb730, int (*)(uint32_t, const uint8_t **, void *))
        (BATTERY_REPORT, &data, &bytes);
    uint32_t value = UNKNOWN;
    if (!rc && bytes == 96 && (uintptr_t)data >= 0x10000 &&
        (uintptr_t)data <= 0x5fffffa0 && !((uintptr_t)data & 3)) {
        Property p = {.data = data, .bytes = (uint32_t)bytes};
        value = percentage(&p);
    }
    uint32_t last = __atomic_load_n(&report_sample, __ATOMIC_RELAXED);
    /* A passive read of the same cached byte is not a fresh battery
     * notification. Let the GUI expire it and return the slot to Canon. */
    if (!requested && last && (last & 255) == value)
        return;
    __atomic_store_n(&report_sample, ((last + 256) & ~255u) | value, __ATOMIC_RELEASE);
}

/* Some bodies only refresh the report on demand. Enable this on FW132
 * solely when its own UI makes the exact same request. Match a straight
 * line setup of (0x8003001d, &stack_byte_31, 1) at a call to E05BAC50.
 * Reject unrelated calls, register changes and branches. No code is
 * modified and there is no call through a discovered address. */
static int report_call(const uint32_t *call)
{
    unsigned lo = 0, hi = 0, size = 0, arg = 0, store = 0, reg = 0;
    for (unsigned i = 1; i <= 10; i++) {
        uint32_t op = call[-(int)i];
        if (op == 0x72b00060 && !hi) hi = 1;                      /* movk w0, #0x8003, lsl #16 */
        else if (op == 0x528003a0 && hi && !lo) lo = 1;          /* mov w0, #0x1d */
        else if (op == 0x52800022 && !size) size = 1;            /* mov w2, #1 */
        else if ((op & 0xffc003ff) == 0x910003e1 && !arg)       /* add x1, sp, #offset */
            arg = (op >> 10) & 4095;
        else if ((op & 0xffc003e0) == 0x390003e0 && !store) {   /* strb wN, [sp, #offset] */
            store = (op >> 10) & 4095;
            reg = op & 31;
            if (reg < 3 || reg > 28 || reg == 18) return 0;
        } else if (reg && op == (0x528003e0 | reg)) reg = 0;     /* mov wN, #31 */
        else if (op != 0x910003fd && op != 0xd503201f) return 0;
        if (lo && hi && size && arg && store && !reg) return arg == store;
    }
    return 0;
}

/* Check only original identity-mapped UI text pages in the four tables
 * created by main_late/source/publisher.c (see INPUT_MAP.json). Limit
 * startup work to 32 pages per idle 100 ms service period, once per boot. */
static int supports_refresh(void)
{
    static const uint32_t tables[] = {0x740000, 0x741000, 0x74c000, 0x742000};
    static unsigned page, confirmed;
    for (unsigned n = 0; !confirmed && n < 32 && page < 2048; n++, page++) {
        uintptr_t start = 0xe0600000u + page * 4096u;
        uint64_t descriptor = READ(tables[page / 512] + 8 * (page % 512), uint64_t);
        if ((descriptor & 0xfffffffff003ULL) != (start | 3)) continue;
        const uint32_t *code = (const uint32_t *)start;
        for (unsigned i = 10; i < 1024; i++) {
            uint32_t op = code[i];
            if ((op & 0xfc000000) == 0x94000000 &&
                (uint32_t)(start + i * 4 + ((int32_t)(op << 6) >> 4)) == 0xe05bac50u &&
                report_call(code + i)) {
                confirmed = 1;
                break;
            }
        }
    }
    return confirmed;
}

void battery_tick(uint32_t now)
{
    static uint32_t last, started, pending;
    unsigned status = __atomic_load_n(&report_status, __ATOMIC_ACQUIRE);
    if (!status) {
        pending = started = 0;
        return;
    }
    if (READ(0x22a74c, uint32_t))
        return;
    int active = supports_refresh();
    if (pending) {
        if (now - last < 300) return;
        pending = 0;
        cached_report(1);
    }
    if (started) {
        if (now - last < 10000) return;
        diagnose(status);
    }
    last = now;
    started = 1;
    if (active) {
        static const uint32_t query = 31;
        FN(0xe05bac50, void (*)(uint32_t, const void *, uint32_t))(BATTERY_REPORT, &query, 1);
        pending = 1;
    } else {
        cached_report(0);
    }
}
