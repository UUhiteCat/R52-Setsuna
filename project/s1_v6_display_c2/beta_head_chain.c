#include "layout.h"

static void beta_head_failure(uint32_t code)
{
    PLAYBACK_STATE->error = code;
    playback_clean_range(PLAYBACK_STATE_ADDRESS, sizeof(PlaybackState));
    __asm__ volatile("cpsid if" ::: "memory");
    for (;;) __asm__ volatile("wfe");
}

void beta_hq_install(void)
{
    volatile uint32_t *head_cell = (volatile uint32_t *)0x04018ac8;
    volatile uint32_t *vertical_return = (volatile uint32_t *)0x1801a8;
    volatile uint32_t *hq_status = (volatile uint32_t *)0x213bf80;
    uint32_t vertical = PLAYBACK_STATE->mask == 5u;
    if (vertical) {
        if (*head_cell != 0x17fd1du || *vertical_return != 0xe0566b01u) {
            beta_head_failure(0xb1);
        }
        /* Serialized boot, before camera consumers. Preserve the existing
         * HQ installer's exact native precondition, then compose the entries.
         */
        *head_cell = 0xe0566b01u;
        playback_clean_range(0x04018ac8, 4);
    }

    ((void (*)(void))(uintptr_t)0x213ba01)();
    if (vertical) {
        if (hq_status[2] != 1u || hq_status[3] != 0x31495348u ||
            *head_cell != hq_status[0] + 0x81u) {
            beta_head_failure(0xb2);
        }
        /* V11 selects its live/playback Head3 first. The HQ conditional getter
         * can then select the6112 profile for a qualifying HQ job.
         */
        *vertical_return = *head_cell;
        *head_cell = 0x17fd1du;
        playback_clean_range(0x1801a8, 4);
        playback_clean_range(0x04018ac8, 4);
        uint32_t zero = 0;
        __asm__ volatile("dsb sy\nmcr p15,0,%0,c7,c1,0\ndsb sy\nisb sy"
                         :: "r"(zero) : "memory");
    }
}
