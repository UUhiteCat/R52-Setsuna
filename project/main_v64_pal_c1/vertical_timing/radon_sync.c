#include "timing_internal.h"

__attribute__((noreturn, noinline)) void og60_timing_failstop(void) {
    for (;;) __asm__ volatile("wfe" ::: "memory");
}

static void publish_status(void) {
    for (uint64_t line = OG60_TIMING_STATE_ADDRESS;
         line < OG60_TIMING_STATE_ADDRESS + sizeof(Og60TimingState); line += 64) {
        clean_line(line);
    }
    barrier();
}

static __attribute__((noreturn)) void reject(uint32_t reason, unsigned index,
                                           uint32_t observed, uint32_t expected) {
    OG60_ST->radon_reason = reason;
    OG60_ST->bad_index = index;
    OG60_ST->radon_status = 3;
    OG60_ST->bad_before = observed;
    OG60_ST->bad_expected = expected;
    publish_status();
    typedef void (*RamLog)(int, uint32_t, const char *, uint32_t, uint32_t, uint32_t,
                           uint32_t, uint32_t, uint32_t);
    ((RamLog)(uintptr_t)0xe053b650)(-57, 1, "R60F %x %x %x %x %x %x", reason,
        read32(0x7c4104), OG60_ST->main_status, index, observed, expected);
    og60_timing_failstop();
}

__attribute__((section(".text.og60_radon_entry")))
void og60_radon_timing_sync_once(void) {
    if (OG60_ST->radon_status == 2u) return;
    if (!main_ready()) reject(1, 0, OG60_ST->main_status, 2);
    if (read32(0x7c4100) != 0x4b315244u ||
        (read32(0x7c4104) != 1 && read32(0x7c4104) != 2)) {
        reject(2, 0, read32(0x7c4104), 1);
    }
    for (unsigned page = 0; page < 2; ++page) {
        uint64_t address = 0xd408a000ull + 4096ull * page;
        uint64_t read_mapping, write_mapping;
        __asm__ volatile("at s1e1r,%1\n\tisb\n\tmrs %0,par_el1" : "=r"(read_mapping) : "r"(address) : "memory");
        __asm__ volatile("at s1e1w,%1\n\tisb\n\tmrs %0,par_el1" : "=r"(write_mapping) : "r"(address) : "memory");
        OG60_ST->par_read = read_mapping;
        OG60_ST->par_write = write_mapping;
        if ((read_mapping | write_mapping) & 1u) reject(3, page, (uint32_t)(read_mapping | write_mapping), 0);
    }
    if (read32(0xd408ba88) != 16) reject(4, 0, read32(0xd408ba88), 16);
    for (unsigned row = 0; row < 8; ++row) {
        uint64_t address = 0xd408a000ull + timing_rows[row].radon_offset;
        OG60_ST->radon_before[row] = read16(address);
        if (read16(address + 4) != timing_rows[row].reference) reject(6, row, read16(address + 4), timing_rows[row].reference);
    }
    for (unsigned patch = 0; patch < TIMING_PATCH_COUNT; ++patch) {
        if (read16(radon_address(patch)) != 0) reject(5, patch, read16(radon_address(patch)), 0);
    }
    OG60_ST->radon_status = 1;
    for (unsigned patch = 0; patch < TIMING_PATCH_COUNT; ++patch) {
        uint64_t address = radon_address(patch);
        write16(address, patch_value(patch));
        clean_line(address);
    }
    barrier();
    OG60_ST->radon_writes = TIMING_PATCH_COUNT;
    for (unsigned patch = 0; patch < TIMING_PATCH_COUNT; ++patch) {
        uint16_t observed = read16(radon_address(patch));
        if (observed != patch_value(patch)) reject(7, patch, observed, patch_value(patch));
    }
    for (unsigned row = 0; row < 8; ++row) {
        uint64_t address = 0xd408a000ull + timing_rows[row].radon_offset;
        OG60_ST->radon_after[row] = read16(address);
        if (read16(address + 4) != timing_rows[row].reference) reject(7, row, read16(address + 4), timing_rows[row].reference);
    }
    OG60_ST->radon_reason = 0;
    OG60_ST->radon_status = 2;
    publish_status();
}
