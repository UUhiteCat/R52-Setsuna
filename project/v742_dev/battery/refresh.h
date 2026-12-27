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
    if (volume_receipt[1] != 1 || (drive != 'A' && drive != 'B'))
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
static __attribute__((noinline)) void cached_report(void)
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
    if (last && (last & 255) == value)
        return;
    __atomic_store_n(&report_sample, ((last + 256) & ~255u) | value, __ATOMIC_RELEASE);
}

/* The camera owns the report stream. Never issue a property request or
 * walk firmware pages at runtime. Preserve this interval across menus,
 * INFO cycles and display changes, even if there was no valid sample. */
void battery_tick(uint32_t now)
{
    static uint32_t last, started;
    unsigned status = __atomic_load_n(&report_status, __ATOMIC_ACQUIRE);
    if (!status || (started && now - last < 10000))
        return;
    if (READ(0x22a74c, uint32_t) || READ(0x22a938, uint64_t) ||
        READ(0x22a73c, uint32_t))
        return;
    /* V7.4.1 also gates storage on MOP preparation and stop states.
     * During recording the live GUI still receives battery messages. */
    extern int battery_not_recording(void);
    if (!battery_not_recording())
        return;
    last = now;
    if (started)
        diagnose(status);
    started = 1;
    cached_report();
}
