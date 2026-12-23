#include "layout.h"

extern void playback_geometry_entry(void);
extern void playback_live_entry(void);
extern void playback_ordinary_entry(void);
extern void playback_allocation_entry(void);
extern void playback_orca_geometry_entry(void);
extern void playback_postdev16_entry(void);

void playback_clean_range(uint32_t address, uint32_t length)
{
    for (uint32_t line = address & ~31u; line < address + length; line += 32u) {
        __asm__ volatile("mcr p15,0,%0,c7,c10,1" :: "r"(line) : "memory");
    }
    __asm__ volatile("dsb sy" ::: "memory");
}

static void invalidate_translation(void)
{
    uint32_t zero = 0;
    __asm__ volatile("dsb sy\n"
                     "mcr p15,0,%0,c8,c3,0\n"
                     "dsb sy\n"
                     "mcr p15,0,%0,c7,c1,0\n"
                     "dsb sy\nisb sy" :: "r"(zero) : "memory");
}

static uint32_t fail(uint32_t reason)
{
    PLAYBACK_STATE->error = reason;
    PLAYBACK_STATE->stage = 2;
    playback_clean_range(PLAYBACK_STATE_ADDRESS, sizeof(PlaybackState));
    return 0;
}

uint32_t playback_install(void)
{
    volatile uint32_t *root = (volatile uint32_t *)PLAYBACK_L1_GROUP;
    volatile uint32_t *table = (volatile uint32_t *)PLAYBACK_L2;
    volatile uint32_t *shadow = (volatile uint32_t *)PLAYBACK_SHADOW;
    const volatile uint32_t *source = (const volatile uint32_t *)0xe0315000u;
    uint32_t previous[16];
    uint32_t replacement[16];

    if (PLAYBACK_STATE->magic != PLAYBACK_MAGIC) {
        return fail(1);
    }
    if (PLAYBACK_STATE->stage == 4) {
        return 1;
    }
    PLAYBACK_STATE->stage = 1;
    uint32_t supersection = root[3] == 0xe005d406u;
    for (uint32_t index = 0; index < 16; ++index) {
        uint32_t section = (0xe0000000u + (index << 20)) | 0x1d406u;
        uint32_t expected = section;
        if (PLAYBACK_STATE->mask & 2u) {
            if (index == 5) expected = 0x17e001u;
            if (index == 6) expected = 0x176001u;
        }
        if (supersection) expected = 0xe005d406u;
        previous[index] = root[index];
        if (previous[index] != expected) {
            return fail(2);
        }
        replacement[index] = supersection ? section : previous[index];
    }
    if (source[0x5d0 / 4] != 0x0fccf8d4u || source[0x5d4 / 4] != 0x280068b9u) {
        return fail(3);
    }
    volatile uint32_t *live = (volatile uint32_t *)0x0400007c;
    volatile uint32_t *ordinary = (volatile uint32_t *)0x04018848;
    volatile uint32_t *allocation = (volatile uint32_t *)0x040083e8;
    volatile uint16_t *orca = (volatile uint16_t *)0x04009820;
    volatile uint32_t *postdev = (volatile uint32_t *)0x04008df0;
    uint32_t expected_ordinary = PLAYBACK_STATE->mask & 2u ? 0x17f52du : 0xe0579c4du;
    if (live[0] != 0x4604b510u || live[1] != 0x28006b40u ||
        *ordinary != expected_ordinary) {
        return fail(4);
    }
    if (allocation[0] != 0xb150b510u || allocation[1] != 0xd00e2801u ||
        orca[0] != 0x6828u || orca[1] != 0xf44fu || orca[2] != 0x5180u ||
        orca[3] != 0xf44fu || orca[4] != 0x6207u || orca[5] != 0x2800u) {
        return fail(5);
    }
    if (postdev[0] != 0x25009000u || postdev[1] != 0x5401e9cdu ||
        *(volatile uint32_t *)0x2437c != 0xe08c702cu) {
        return fail(6);
    }

    for (uint32_t index = 0; index < 1024; ++index) {
        shadow[index] = source[index];
    }
    for (uint32_t index = 0; index < 256; ++index) {
        table[index] = (0xe0300000u + (index << 12)) | 0x756u;
    }
    shadow[0x5d0 / 4] = 0xf000f8dfu;
    shadow[0x5d4 / 4] = (uint32_t)(uintptr_t)playback_geometry_entry;
    table[0x15] = PLAYBACK_SHADOW | 0x716u;
    replacement[3] = PLAYBACK_L2 | 1u;
    playback_clean_range(PLAYBACK_SHADOW, 4096);
    playback_clean_range(PLAYBACK_L2, 1024);

    uint32_t saved_cpsr;
    __asm__ volatile("mrs %0,cpsr\ncpsid if" : "=r"(saved_cpsr) :: "memory");
    /* All sixteen descriptors participate when demoting the native 16 MiB
     * supersection. Existing OG coarse tables are retained in section mode. */
    for (uint32_t index = 0; index < 16; ++index) root[index] = 0;
    playback_clean_range(PLAYBACK_L1_GROUP, 64);
    invalidate_translation();
    for (uint32_t index = 0; index < 16; ++index) root[index] = replacement[index];
    playback_clean_range(PLAYBACK_L1_GROUP, 64);
    invalidate_translation();
    __asm__ volatile("msr cpsr_c,%0" :: "r"(saved_cpsr) : "memory");

    /* Native RAM has been copied and the secondary remains in startup.
     * Publish these hooks before the native kernel launches camera tasks.
     */
    live[0] = 0xf000f8dfu;
    live[1] = (uint32_t)(uintptr_t)playback_live_entry;
    *ordinary = (uint32_t)(uintptr_t)playback_ordinary_entry;
    allocation[0] = 0xf000f8dfu;
    allocation[1] = (uint32_t)(uintptr_t)playback_allocation_entry;
    *(volatile uint32_t *)orca = 0xf000f8dfu;
    *(volatile uint32_t *)(orca + 2) = (uint32_t)(uintptr_t)playback_orca_geometry_entry;
    *(volatile uint32_t *)(orca + 4) = 0x8000f3afu;
    postdev[0] = 0xf000f8dfu;
    postdev[1] = (uint32_t)(uintptr_t)playback_postdev16_entry;
    playback_clean_range(0x0400007c, 8);
    playback_clean_range(0x04018848, 4);
    playback_clean_range(0x040083e8, 8);
    playback_clean_range(0x04009820, 12);
    playback_clean_range(0x04008df0, 8);
    invalidate_translation();

    PLAYBACK_STATE->old_descriptor = previous[3];
    PLAYBACK_STATE->new_descriptor = replacement[3];
    PLAYBACK_STATE->error = 0;
    PLAYBACK_STATE->stage = 4;
    playback_clean_range(PLAYBACK_STATE_ADDRESS, sizeof(PlaybackState));
    return 1;
}
