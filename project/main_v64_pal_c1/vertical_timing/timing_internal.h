#ifndef OG_EXTENDED_TIMING_INTERNAL_H
#define OG_EXTENDED_TIMING_INTERNAL_H

#include "publisher.h"

typedef struct {
    uint16_t main_offset;
    uint16_t radon_offset;
    uint16_t reference;
} TimingRow;

static const TimingRow timing_rows[8] = {
    {0x08d0, 0x0690, 3628},
    {0x0b80, 0x0940, 380},
    {0x0e30, 0x0bf0, 1436},
    {0x10e0, 0x0ea0, 108},
    {0x1390, 0x1150, 380},
    {0x1640, 0x1400, 662},
    {0x18f0, 0x16b0, 108},
    {0x1ba0, 0x1960, 9602}
};
static const uint8_t patch_rates[5] = {0, 1, 3, 4, 9};
static const uint16_t vd_values[5] = {1814, 2175, 4349, 4535, 4530};

enum { TIMING_VERSION = 4, TIMING_PATCH_COUNT = 40, TIMING_A_PATCH_COUNT = 15 };

#define OG60_ST ((volatile Og60TimingState *)(uintptr_t)OG60_TIMING_STATE_ADDRESS)
/* V4-BETA union publisher owns E1800000 via its live 748000 L3. */
#define OG60_A_LEAF 0x7489d0ull
#define OG60_B_LEAF 0x7489d8ull
#define OG60_A_NATIVE 0xe193a703ull
#define OG60_A_NEW 0x7d6703ull
#define OG60_B_EXISTING 0x7c3703ull

static inline uint64_t read64(uint64_t address) { return *(volatile uint64_t *)(uintptr_t)address; }
static inline uint32_t read32(uint64_t address) { return *(volatile uint32_t *)(uintptr_t)address; }
static inline uint16_t read16(uint64_t address) { return *(volatile uint16_t *)(uintptr_t)address; }
static inline void write16(uint64_t address, uint16_t value) { *(volatile uint16_t *)(uintptr_t)address = value; }
static inline void clean_line(uint64_t address) { __asm__ volatile("dc civac,%0" :: "r"(address) : "memory"); }
static inline void barrier(void) { __asm__ volatile("dsb sy" ::: "memory"); }

static inline unsigned row_index(unsigned patch) { return patch / 5u; }
static inline unsigned rate_offset(unsigned patch) { return 2u * patch_rates[patch % 5u]; }
static inline uint16_t patch_value(unsigned patch) {
    unsigned row = row_index(patch);
    return row ? timing_rows[row].reference : vd_values[patch % 5u];
}
static inline uint64_t main_address(unsigned patch) {
    return 0xe193a000ull + timing_rows[row_index(patch)].main_offset + rate_offset(patch);
}
static inline uint64_t radon_address(unsigned patch) {
    return 0xd408a000ull + timing_rows[row_index(patch)].radon_offset + rate_offset(patch);
}
static inline uint64_t destination(unsigned patch) {
    unsigned offset = timing_rows[row_index(patch)].main_offset + rate_offset(patch);
    return (offset < 0x1000 ? OG60_TIMING_A_SHADOW : 0x7c3000ull) + (offset & 0xfffu);
}
static inline uint32_t core_ready(void) {
    return read32(0x7c4000) == 0x474f4152u && read32(0x7c4008) == 4u &&
           read64(0xdffc8218) == 0xdffc7003ull && read64(0xdffc7860) == 0x748003ull &&
           read64(OG60_B_LEAF) == OG60_B_EXISTING && read32(0xe193bd10) == 16u &&
           read32(0x7c3d10) == 16u;
}
static inline uint32_t main_ready(void) {
    if (OG60_ST->magic != OG60_TIMING_MAGIC || OG60_ST->version != TIMING_VERSION ||
        OG60_ST->main_status != 2u || !core_ready() || read64(OG60_A_LEAF) != OG60_A_NEW) {
        return 0;
    }
    for (unsigned patch = 0; patch < TIMING_PATCH_COUNT; ++patch) {
        if (read16(main_address(patch)) != patch_value(patch)) {
            return 0;
        }
    }
    for (unsigned row = 0; row < 8; ++row) {
        if (read16(0xe193a004ull + timing_rows[row].main_offset) != timing_rows[row].reference) {
            return 0;
        }
    }
    return 1;
}
#endif
