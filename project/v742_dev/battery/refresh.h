/* OGSettings is the sole property reader. Pass only the sample and its
 * sequence number to CtrlSrv. Never keep a firmware-owned data pointer. */
enum BatteryStatus {
    OFF, NO_REPORT, LOW_CHARGE, NO_MATCH, SYSTEM_ICON, HIDDEN,
    CONTROL_FAILED, NO_SPACE, WRITE_FAILED, NATIVE_TEXT, ROW_STYLE
};
static uint32_t report_status, report_sample, worker_ready;
extern const volatile uint32_t volume_receipt[];

/* One optional troubleshooting sample after a full idle refresh interval.
 * Only the worker touches the card, and only a four-byte request on the
 * selected drive can be replaced. The response is not another request. */
static __attribute__((noinline)) void diagnose(unsigned status)
{
    extern int photo_card_load(const char *, void *, uint32_t);
    extern int photo_card_save(const char *, const void *, uint32_t);
    static const char codes[][4] = {
        "OFF ", "DATA", "LOW!", "FIND", "ICON", "HIDE",
        "CTRL", "SIZE", "SWAP", "TEXT", "ROW1"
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
    /* The GUI can register before OGSettings binds the card. Publish the
     * gate independently of report_status, which stays OFF until the GUI
     * settles. OGSettings counts milliseconds, including across wrap. */
    static uint32_t first, bound, generation, last, started;
    unsigned drive = volume_receipt[5];
    if (volume_receipt[1] != 1 || (drive != 'A' && drive != 'B'))
        drive = 0;
    if (bound != drive) {
        bound = drive;
        first = now;
        __atomic_store_n(&worker_ready, 0, __ATOMIC_RELEASE);
        return;
    }
    if (!__atomic_load_n(&worker_ready, __ATOMIC_RELAXED)) {
        if (!drive || now - first < 5000)
            return;
        /* Do not consume the previous binding's GUI state or charge. */
        __atomic_store_n(&report_status, OFF, __ATOMIC_RELAXED);
        __atomic_store_n(&report_sample, 0, __ATOMIC_RELAXED);
        __atomic_store_n(&worker_ready, ++generation, __ATOMIC_RELEASE);
        return;
    }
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
