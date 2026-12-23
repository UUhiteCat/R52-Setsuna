/* Offline DCI CPoff/EIS0 bridge. Native Movie remains unchanged. */
typedef unsigned char u8;
typedef unsigned int u32;
typedef unsigned long long u64;
typedef __UINTPTR_TYPE__ uptr;
static u32 rd32(const u8 *p) { return *(const u32 *)p; }
static u64 rd64(const u8 *p) { return *(const u64 *)p; }

u32 dci_cp0_bridge(u8 *gmt, u8 *key, const u8 *native_sp, const u8 *native_key) {
    if (*(volatile const u32 *)(uptr)0x443400 != 1 ||
        *(volatile const u32 *)(uptr)0x443404 != 0x37) return 0;
    if (!gmt || !key || !native_sp || key != native_key || key != gmt + 0x2a4) return 0;
    if (rd64(native_sp + 8) != 0xe0c462b8ull) return 0;
    const u8 *movie = gmt + 0x258;
    if (!hq_key_movie_rate(key,movie)) return 0;
    if (rd32(key + 0x28) != 0x1c || rd32(key + 0x2c) != movie[0x3c] || rd32(key + 0x30) != 3) return 0;
    const u32 expected[10] = {0, 0, 3, 0, 0, 0, 0, 0, 0, 5};
    for (u32 i = 2; i != 10; ++i) if (rd32(key + 4*i) != expected[i]) return 0;
    u64 caller = rd64(native_sp + 0x48);

    if (caller == 0xe0c48edcull) {
        if (rd64(native_sp + 0x50) != (uptr)movie) return 0;
        const u8 *arg = (const u8 *)(uptr)rd64(native_sp + 0x70);
        if (!arg || rd64(arg) != (uptr)movie || rd32(arg + 0xc)) return 0;
    } else if (caller == 0xe0c46440ull || caller == 0xe0c58dbcull || caller == 0xe0c58f98ull) {
        if (rd64(native_sp + 0x50) != (uptr)gmt || rd32(gmt + 0x3a0)) return 0;
    } else return 0;
    if (movie[0x13] != 3 || !hq_movie_rate(movie) ||
        rd32(movie + 0x38) != 5) return 0;
    u32 (*hdr)(const u8 *,const u8 *)=(void *)(uptr)0x408000;
    void (*clear)(void)=(void *)(uptr)0x408030;
    if ((rd32(movie+0x34)&0xffffdffeu) && !hdr(gmt,key)) return 0;
    /* Only the format matcher sees size5. Preserve the real size3 Movie for
       the native DCI encoder and native output allocation consumers. */
    u8 normalized[68];
    for (u32 i = 0; i != 68; ++i) normalized[i] = movie[i];
    normalized[0x13] = 5;
    u32 (*format)(const u8 *, u32) = (void *)(uptr)0x444c00;
    if (!format(normalized,0x7f)) { if (!hdr(gmt,key)) return 0; }
    else clear();
    u32 (*no_eis)(const u8 *) = (void *)(uptr)0x444000;
    if (!no_eis(gmt)) return 0;
    *(u32 *)(key + 0x28) = 0x37;
    return 1;
}
