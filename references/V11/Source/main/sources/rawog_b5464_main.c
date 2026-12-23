/* S16 CONDITIONAL COMPONENT: no frame-rate publication hook integrated yet. */
/* RAW-movie OpenGate step K2: 8K RAW 29.97p (lvcap 54) on the MvRawDS path with OpenGate geometry.
 *   T  E0C00000  entry of E0C41590 -> resident hook: lvcap 54 reports DS-path class 2 (needed because sensor mode 1 is not a DS mode)
 *   B  E2A00000  MvRawDS profile words (window 8480x5656, job 8224x5496, 4368x2908, Hlayer-output size pairs); pages E2A8F000 + E2A90000
 *   A  E1800000  lvcap 54 sensor mode 13 -> 1 (8512x5664 readout)
 * All three are published in this order and verified; any failure restores every published block (all-or-nothing).
 * Per-block status index: 0=T 1=B 2=A.
 * Stage codes: 1 entered  2 guards rejected  3 prepared  4 all published and verified  5 verification failed, ALL rolled back  6 rollback failed
 */
#include <stdint.h>

typedef struct { uint64_t va; uint32_t oldv, newv; } RawogEdit;
#include "rawog_b5464_edits.h"

typedef struct {
    uint64_t block, l2_entry, l2_expect, l3_addr;
    uint32_t npages, nedits;
    uint64_t page[2], copy[2];
    const RawogEdit *edits;
} Remap;

#define L1_ENTRY3     0xdffc8218ull
#define L2_ROOT_DESC  0xdffc7003ull
#define STATUS_ADDR   0x7c4000ull
#define PAGE_DESC     0x703ull

#define NR 4
static const Remap R[NR] = {
    {0xe0c00000ull, 0xdffc7830ull, 0xe0c00701ull, 0x7c5000ull, 1, EDITS_T_N, {0xe0c41000ull, 0}, {0x7c6000ull, 0}, EDITS_T},
    {0xe2a00000ull, 0xdffc78a8ull, 0xe2a00701ull, 0x7c7000ull, 2, EDITS_B_N, {0xe2a8f000ull, 0xe2a90000ull}, {0x7c8000ull, 0x7c9000ull}, EDITS_B},
    {0xe1800000ull, 0xdffc7860ull, 0xe1800701ull, 0x7c2000ull, 1, EDITS_A_N, {0xe193b000ull, 0}, {0x7c3000ull, 0}, EDITS_A},
    {0xe1600000ull, 0xdffc7858ull, 0xe1600701ull, 0x7ca000ull, 1, EDITS_C_N, {0xe16f9000ull, 0}, {0x7cb000ull, 0}, EDITS_C},
};

#define R_EL      0x001u
#define R_TTBR0   0x002u
#define R_TTBR1   0x004u
#define R_TCR     0x008u
#define R_SCTLR   0x010u
#define R_MAIR    0x020u
#define R_L1      0x040u

typedef struct {
    uint32_t magic, version, stage, reject;
    uint64_t el, ttbr0, ttbr1, tcr, sctlr, mair, daif, l1_3;
    uint64_t l2_before[NR], l2_after[NR];
    uint32_t edits_n[NR], edits_ok[NR], sample_before[NR], sample_after[NR], rolled_back[NR];
    uint32_t fail_block, reserved;
} RawogStatus;

#define ST ((volatile RawogStatus *)STATUS_ADDR)

static inline uint64_t rd64(uint64_t a) { return *(volatile uint64_t *)(uintptr_t)a; }
static inline uint32_t rd32(uint64_t a) { return *(volatile uint32_t *)(uintptr_t)a; }
static inline void dc_civac(uint64_t a) { __asm__ volatile("dc civac, %0" :: "r"(a) : "memory"); }
static inline void dsb_sy(void) { __asm__ volatile("dsb sy" ::: "memory"); }
static inline void tlb_flush(void) {
    __asm__ volatile("dsb ishst" ::: "memory");
    __asm__ volatile("tlbi vmalle1is" ::: "memory");
    __asm__ volatile("dsb ish" ::: "memory");
    __asm__ volatile("isb" ::: "memory");
}
static inline uint64_t sysreg_el(void) { uint64_t v; __asm__ volatile("mrs %0, currentel" : "=r"(v)); return v; }
static inline uint64_t sysreg_ttbr0(void) { uint64_t v; __asm__ volatile("mrs %0, ttbr0_el1" : "=r"(v)); return v; }
static inline uint64_t sysreg_ttbr1(void) { uint64_t v; __asm__ volatile("mrs %0, ttbr1_el1" : "=r"(v)); return v; }
static inline uint64_t sysreg_tcr(void) { uint64_t v; __asm__ volatile("mrs %0, tcr_el1" : "=r"(v)); return v; }
static inline uint64_t sysreg_sctlr(void) { uint64_t v; __asm__ volatile("mrs %0, sctlr_el1" : "=r"(v)); return v; }
static inline uint64_t sysreg_mair(void) { uint64_t v; __asm__ volatile("mrs %0, mair_el1" : "=r"(v)); return v; }

static void clean_range(uint64_t a, uint64_t n) {
    for (uint64_t p = a & ~63ull; p < a + n; p += 64) dc_civac(p);
    dsb_sy();
}

/* 16 words spread over the block plus the pages just below the lowest and above the highest patched page. */
static uint32_t sample(const Remap *r) {
    uint32_t h = 0;
    for (uint32_t i = 0; i < 16; i++) h = h * 31u + rd32(r->block + (uint64_t)i * 0x20000ull + 0x1c);
    uint64_t lo = r->page[0] - 0x1000ull, hi = r->page[r->npages - 1] + 0x1000ull;
    for (uint64_t a = lo; a < lo + 0x1000ull; a += 8) h = h * 31u + (uint32_t)rd64(a) + (uint32_t)(rd64(a) >> 32);
    for (uint64_t a = hi; a < hi + 0x1000ull; a += 8) h = h * 31u + (uint32_t)rd64(a) + (uint32_t)(rd64(a) >> 32);
    return h;
}

/* Break-before-make of one level-2 entry. No ROM access in between. */
static void publish(uint64_t entry, uint64_t desc) {
    uint64_t daif;
    __asm__ volatile("mrs %0, daif" : "=r"(daif));
    __asm__ volatile("msr daifset, #0xf" ::: "memory");
    *(volatile uint64_t *)(uintptr_t)entry = 0;
    dc_civac(entry);
    dsb_sy();
    tlb_flush();
    *(volatile uint64_t *)(uintptr_t)entry = desc;
    dc_civac(entry);
    dsb_sy();
    tlb_flush();
    __asm__ volatile("msr daif, %0" :: "r"(daif) : "memory");
}

static uint32_t edits_match(const Remap *r, int want_new) {
    uint32_t ok = 0;
    for (uint32_t i = 0; i < r->nedits; i++)
        if (rd32(r->edits[i].va) == (want_new ? r->edits[i].newv : r->edits[i].oldv)) ok++;
    return ok;
}

static void prepare(const Remap *r) {
    volatile uint64_t *l3 = (volatile uint64_t *)(uintptr_t)r->l3_addr;
    for (uint64_t i = 0; i < 512; i++) l3[i] = (r->block + i * 0x1000ull) | PAGE_DESC;
    for (uint32_t p = 0; p < r->npages; p++) {
        volatile uint64_t *copy = (volatile uint64_t *)(uintptr_t)r->copy[p];
        for (uint64_t i = 0; i < 512; i++) copy[i] = rd64(r->page[p] + i * 8);
        l3[(r->page[p] - r->block) >> 12] = r->copy[p] | PAGE_DESC;
    }
    for (uint32_t i = 0; i < r->nedits; i++) {
        uint64_t va = r->edits[i].va;
        for (uint32_t p = 0; p < r->npages; p++)
            if ((va & ~0xfffull) == r->page[p])
                *(volatile uint32_t *)(uintptr_t)(r->copy[p] + (va & 0xfffull)) = r->edits[i].newv;
    }
    clean_range(r->l3_addr, 0x1000);
    for (uint32_t p = 0; p < r->npages; p++) clean_range(r->copy[p], 0x1000);
}

/* ---- Radon sensor-map sync (runs from the lvcap-54 hook, never at boot) -------------------------------------------------
 * The other core keeps its own copy of the lvcap -> sensor-mode table in shared DRAM (CAP54 entry D408BA88 = 13; the table starts at D408B9B0
 * and has the same 147 x u32 layout as the ROM table E193BC38). Main's CAP54 entry was changed 13 -> 1 by block A; this makes the other copy agree.
 * Every step is guarded: translation check without a fault (AT S1E1W), whole-table comparison against the ROM table (only entry 54 may differ),
 * entry 54 must read 13 now, read-back and neighbour check afterwards. Any guard failure writes nothing. */
#define RADON_TABLE   0xd408b9b0ull
#define ROM_TABLE     0xe193bc38ull
#define RADON_ENTRY54 (RADON_TABLE + 4ull * 54ull)
#define K1_ADDR       0x7c4100ull
typedef struct { uint32_t magic, result, par_lo, par_hi, before, after, mismatches, reserved; } RadonStatus;
#define K1 ((volatile RadonStatus *)K1_ADDR)
enum { K1_NONE = 0, K1_DONE = 1, K1_ALREADY = 2, K1_NO_XLATE = 3, K1_TABLE = 4, K1_ENTRY = 5, K1_READBACK = 6, K1_SKIPPED = 7 };

void rawog_radon_sync_once(void) {
    if (K1->magic) return;            /* one shot: only the first lvcap-54 query after boot attempts the sync */
    K1->magic = 0x4b315244u;          /* "DR1K" */
    uint64_t par_r, par_w, a = RADON_TABLE;
    __asm__ volatile("at s1e1r, %1\n\tisb\n\tmrs %0, par_el1" : "=r"(par_r) : "r"(a) : "memory");
    a = RADON_ENTRY54;
    __asm__ volatile("at s1e1w, %1\n\tisb\n\tmrs %0, par_el1" : "=r"(par_w) : "r"(a) : "memory");
    K1->par_lo = (uint32_t)par_w; K1->par_hi = (uint32_t)(par_w >> 32);
    if ((par_r & 1u) || (par_w & 1u)) { K1->result = K1_NO_XLATE; return; }
    uint32_t mism = 0;
    for (uint32_t n = 0; n < 147u; n++) {
        if (n == 54u) continue;
        if (rd32(RADON_TABLE + 4ull * n) != rd32(ROM_TABLE + 4ull * n)) mism++;
    }
    K1->mismatches = mism;
    uint32_t cur = rd32(RADON_ENTRY54);
    K1->before = cur;
    if (mism) { K1->result = K1_TABLE; return; }
    if (rd32(ROM_TABLE + 4ull * 54ull) != 16u) { K1->result = K1_ENTRY; return; }        /* Main's entry must already be the patched value */
    if (cur == 16u) { K1->after = cur; K1->result = K1_ALREADY; return; }
    if (cur != 13u) { K1->result = K1_ENTRY; return; }
    *(volatile uint32_t *)(uintptr_t)RADON_ENTRY54 = 16u;
    dc_civac(RADON_ENTRY54);
    dsb_sy();
    K1->after = rd32(RADON_ENTRY54);
    uint32_t bad = 0;
    for (uint32_t n = 0; n < 147u; n++) {
        if (n == 54u) continue;
        if (rd32(RADON_TABLE + 4ull * n) != rd32(ROM_TABLE + 4ull * n)) bad++;
    }
    K1->result = (K1->after == 16u && !bad) ? K1_DONE : K1_READBACK;
}

void rawog_start(void) {
    ST->magic = 0x474f4152u;      /* "RAOG" */
    ST->version = 158;
    ST->stage = 1;
    uint32_t reject = 0;
    uint64_t el = sysreg_el(), t0 = sysreg_ttbr0(), t1 = sysreg_ttbr1(), tcr = sysreg_tcr(),
             sc = sysreg_sctlr(), mair = sysreg_mair();
    ST->el = el; ST->ttbr0 = t0; ST->ttbr1 = t1; ST->tcr = tcr; ST->sctlr = sc; ST->mair = mair;
    if (el != 4) reject |= R_EL;
    if (t0 != 0xdffc8200ull) reject |= R_TTBR0;
    if (t1 != 0xdffc8000ull) reject |= R_TTBR1;
    if (tcr != 0x1b527351eull) reject |= R_TCR;
    if (!(sc & 1u) || (sc & (1ull << 19))) reject |= R_SCTLR;   /* MMU on, WXN off */
    if (mair != 0x4080c44ffull) reject |= R_MAIR;
    if (reject) { ST->reject = reject; ST->stage = 2; return; }
    uint64_t l1 = rd64(L1_ENTRY3);
    ST->l1_3 = l1;
    if (l1 != L2_ROOT_DESC) reject |= R_L1;
    for (int i = 0; i < NR; i++) {
        uint64_t l2 = rd64(R[i].l2_entry);
        ST->l2_before[i] = l2;
        ST->edits_n[i] = R[i].nedits;
        if (l2 != R[i].l2_expect) reject |= (0x80u << i);
        uint32_t ok = edits_match(&R[i], 0);
        ST->edits_ok[i] = ok;
        if (ok != R[i].nedits) reject |= (0x1000u << i);
    }
    if (reject) { ST->reject = reject; ST->stage = 2; return; }

    for (int i = 0; i < NR; i++) { prepare(&R[i]); ST->sample_before[i] = sample(&R[i]); }
    ST->stage = 3;
    clean_range(STATUS_ADDR, sizeof(RawogStatus));

    int published = 0, failed = -1;
    for (int i = 0; i < NR; i++) {
        publish(R[i].l2_entry, R[i].l3_addr | 3ull);
        published = i + 1;
        uint32_t ok = edits_match(&R[i], 1), s = sample(&R[i]);
        ST->l2_after[i] = rd64(R[i].l2_entry);
        ST->edits_ok[i] = ok; ST->sample_after[i] = s;
        if (ok != R[i].nedits || s != ST->sample_before[i]) { failed = i; break; }
    }
    if (failed < 0) {
        ST->stage = 4;
    } else {
        ST->fail_block = (uint32_t)failed + 1u;
        uint32_t good = 1;
        for (int i = published - 1; i >= 0; i--) {
            publish(R[i].l2_entry, R[i].l2_expect);
            ST->rolled_back[i] = 1;
            ST->l2_after[i] = rd64(R[i].l2_entry);
            if (ST->l2_after[i] != R[i].l2_expect || edits_match(&R[i], 0) != R[i].nedits) good = 0;
        }
        ST->stage = good ? 5 : 6;
    }
    __asm__ volatile("ic ialluis" ::: "memory");
    __asm__ volatile("dsb ish" ::: "memory");
    __asm__ volatile("isb" ::: "memory");
    clean_range(STATUS_ADDR, sizeof(RawogStatus));
}
