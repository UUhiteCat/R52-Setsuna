/* VM-only synchronous Stage color-mode probe. No persistent snapshot or hook. */
typedef unsigned char u8;
/* Shared scalar policy for the two C components. OEM Look assets stay native. */
static int look_flags_valid(u8 registration, u8 enable) {
    return registration <= 1 && enable <= registration;
}

typedef unsigned int u32;
typedef unsigned long long u64;
typedef __UINTPTR_TYPE__ uptr;

static u32 rd32(const u8 *p) { return *(const u32 *)p; }
static u64 rd64(const u8 *p) { return *(const u64 *)p; }
static int same(const u8 *a, const u8 *b, u32 n) {
    u32 diff = 0;
    for (u32 i = 0; i < n; ++i) diff |= (u32)(a[i] ^ b[i]);
    return diff == 0;
}
static int overlaps(const u8 *a, u32 an, const u8 *b, u32 bn) {
    uptr x = (uptr)a, y = (uptr)b;
    return x < y + bn && x + an > y;
}

int cached_stage_scalar_probe(const u8 *stock, u8 *stage) {
    /* Applied HQ state is the route authority for the current event. Read it
       before either borrowed Stock or Stage pointer can be dereferenced. */
    if (*(volatile const u32 *)(uptr)0x443400 != 1 ||
        *(volatile const u32 *)(uptr)0x443404 != 0x37) return 0;
    if (!stock || !stage || ((uptr)stock & 3) || ((uptr)stage & 3)) return 0;
    if (overlaps(stock, 0x1a00, stage, 0x398)) return 0;
    if (rd64(stock) != 0xe2dcc9f0ull) return 0;

    u8 *view = stage + 0x34;
    const u8 *cp = stage + 0x2bc;
    if (rd32(stage + 0x338) != 1 || rd32(stock + 0x19d8) != 1) return 0;
    if (!same(view, stock + 0x908, 68) || !same(cp, stock + 0x6f8, 68)) return 0;

    /* Full-Stock primary rate/flags still exclude native mode37 Movie rows.
       DCI size3 is a separate source-qualified route, never a widened UHD. */
    if (!hq_rate_values(rd32(stock+0x8a0),rd32(stock+0x8a4),rd32(view+8)) ||
        (rd32(stock + 0x8b4) & 0xffffdffeu)) return 0;
    u8 primary_size = stock[0x8b3];
    if (primary_size != 5 && primary_size != 3) return 0;
    if (rd32(view) != 1 || rd32(view + 0x1c) != 5 ||
        rd32(view + 0x24) != 0 || rd32(view + 0x2c) != 0x37) return 0;
    u32 selector = rd32(view + 0x20);
    if (primary_size == 3) {
        if (selector < 12 || selector > 14) return 0;
    } else {
        if (selector < 15 || selector > 17) return 0;
    }
    if (!look_flags_valid(cp[3], cp[4])) return 0;

    u32 target = 0;
    if (cp[0] <= 1) target = 0x72; /* Log2/Log3 color view family. */
    else if (cp[0] == 3 || cp[0] == 4 || cp[0] == 8 || cp[0] == 9)
        target = 0x54; /* Non-Log color view hypothesis. */
    if (!target) return 0;
    *(u32 *)(view + 0x2c) = target;
    return 1;
}
