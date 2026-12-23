/* FW 1.3.2 QuickReview. The producer at E12A1348 already supplies the
 * CPU shadow written through pack[10] (E1267AF8). It is only a hint.
 * No table contents, reference or allocation are held between calls. */
#define QR_AUX __attribute__((noinline,section(".qrsource")))
enum { QR_BYTES=PLUT_WORDS*4, QR_MAP=0x22c9d0, QR_WATCH_NODE=10*(17*17+17+1) };
static uintptr_t qr_shadow_hint;
typedef struct {
    uint32_t direct,source_c,source_b,miss,route,tag,neutral_in,neutral_out;
} GridReceipt;
volatile GridReceipt quick_grid_status;
_Static_assert(sizeof(GridReceipt)==32,"volatile review address diagnostics");
static QR_AUX void quick_note_shadow(uintptr_t pack){
    uintptr_t hint=0;
    if(qr_object(pack,160)){
        uintptr_t base=qr_ptr(pack+152);
        if(qr_object(base,0x10410+QR_BYTES) &&
           qr_ptr(pack+136)==base+0xf60 && qr_ptr(pack+80)==base+0x10410)
            hint=base+0x10410;
    }
    /* Only an aligned scalar. The consumer validates it independently
     * against its own native mapping, and never uses it for publication. */
    __atomic_store_n(&qr_shadow_hint,hint,__ATOMIC_RELAXED);
}
static inline int qr_cpu_table(uintptr_t a){
    return qr_object(a,QR_BYTES) && a<=0xc0000000u-QR_BYTES;
}
static inline uint64_t qr_bus(uintptr_t a){
    return ((uint64_t(*)(uintptr_t))(uintptr_t)0xe05effe0)(a);
}
static QR_AUX uintptr_t quick_grid_cpu(uintptr_t p,uintptr_t dst){
    uint32_t tag=(uint32_t)(p>>32);
    quick_grid_status.tag=tag;
    quick_grid_status.route=0;
    if(!tag){
        if(!qr_cpu_table(p) || p==dst)goto miss;
        quick_grid_status.direct++;
        quick_grid_status.route=1;
        return p;
    }
    /* Only the active native review grid may request translation.
     * BANK may be four-byte aligned. Do not narrow a mapped address. */
    uintptr_t bank=qr_ptr(0x22e050);
    if(tag>5 || (p&3) || (p&0xfffffff)>0x10000000u-QR_BYTES ||
       !qr_object(bank,0x13e0) || qr_u32(bank+0x13d8)!=(uint32_t)p ||
       qr_u32(bank+0x13dc)!=tag)goto miss;
    const volatile uint32_t *map=(const volatile uint32_t *)(uintptr_t)QR_MAP;
    if(!map[11])goto miss;
    /* C: use the source CPU view only on an exact forward match. */
    uintptr_t cpu=__atomic_load_n(&qr_shadow_hint,__ATOMIC_RELAXED);
    if(qr_cpu_table(cpu) && cpu!=dst && qr_bus(cpu)==p){
        quick_grid_status.source_c++;
        quick_grid_status.route=2;
        return cpu;
    }
    /* B: E05F0070 asserts on a miss. Check its installed windows first.
     * On success verify the full mapping in the opposite direction. */
    uint32_t key=((uint32_t)p&0xf0000000u)|tag;
    for(unsigned i=4;i<12;i++){
        if((map[i]&0xf0000007u)!=key)continue;
        cpu=((uint32_t(*)(uint64_t))(uintptr_t)0xe05f0070)(p);
        if(!qr_cpu_table(cpu) || cpu==dst || qr_bus(cpu)!=p)goto miss;
        quick_grid_status.source_b++;
        quick_grid_status.route=3;
        return cpu;
    }
miss:
    quick_grid_status.miss++;
    return 0;
}
#undef QR_AUX
