#include "layout.h"
#include "geometry_tables.h"
#include "profile.h"

uint32_t playback_is_fullheight_sraw(void)
{
    return PLAYBACK_STATE->file_width == 4096 && PLAYBACK_STATE->file_height == 2720;
}

static void source3_geometry(uint32_t playback)
{
    const uint32_t live[] = {5120, 1376, 2048, 1360, 0, 0x179000};
    const uint32_t native[] = {10240, 2176, 4096, 2160, 4, 0xe08c66cc};
    const uint32_t fullheight[] = {10240, 2752, 4096, 2720, 4, 0xe08c66cc};
    const uint32_t *values = playback || !(PLAYBACK_STATE->mask & 2u) ? native : live;
    uint32_t fullheight_playback = playback && playback_is_fullheight_sraw();
    if (fullheight_playback) values = fullheight;
    volatile uint32_t *allocation = (volatile uint32_t *)0x04038964;
    volatile uint32_t *output = (volatile uint32_t *)0x040389b8;
    allocation[0] = values[0];
    allocation[1] = values[1];
    output[0] = values[2];
    output[1] = values[3];
    output[2] = values[4];
    *(volatile uint32_t *)0x24348 = values[5];
    /* FIX13 owns this pointer until the native file cleanup has completed.
     * Repeated geometry queries for the same8K clip must not withdraw it. */
    uint32_t raw8k_scope = playback && PLAYBACK_STATE->file_width == 8192 &&
        (PLAYBACK_STATE->file_height == 5440 || PLAYBACK_STATE->file_height == 2720);
    if (!(raw8k_scope && *(volatile uint32_t *)0x2125ee4)) {
        *(volatile uint32_t *)0x2437c = fullheight_playback ?
            (uint32_t)(uintptr_t)playback_postdev16_fullheight : 0xe08c702cu;
    }
    playback_clean_range(0x04038960, 0x80);
    playback_clean_range(0x24348, 4);
    playback_clean_range(0x2437c, 4);
    PLAYBACK_STATE->playback_active = playback;
    if (playback) {
        PLAYBACK_STATE->last_playback_pitch = values[0];
        PLAYBACK_STATE->last_playback_allocated_height = values[1];
        PLAYBACK_STATE->last_playback_width = values[2];
        PLAYBACK_STATE->last_playback_height = values[3];
    }
    __asm__ volatile("dmb sy" ::: "memory");
}

void playback_enter_live(void)
{
    source3_geometry(0);
    PLAYBACK_STATE->live_calls++;
}

void playback_enter_file(uint32_t width, uint32_t height)
{
    /* This runs in the native playback buffer constructor, before allocation. */
    PLAYBACK_STATE->file_width = width;
    PLAYBACK_STATE->file_height = height;
    source3_geometry(1);
    PLAYBACK_STATE->geometry_calls++;
}

uintptr_t playback_geometry_for_file(uint32_t width, uint32_t height,
                                     uintptr_t original_table)
{
    playback_enter_file(width, height);
    if ((width == 8192 && height == 5440) || (width == 4096 && height == 2720)) {
        return (uintptr_t)opengate_geometry;
    }
    if ((width == 8192 && height == 4320) || (width == 4096 && height == 2160)) {
        return (uintptr_t)native_geometry;
    }
    return original_table;
}

uintptr_t playback_ordinary_profile(uintptr_t original, uint32_t source)
{
    source3_geometry(1);
    PLAYBACK_STATE->ordinary_calls++;
    if (source == 3 && playback_is_fullheight_sraw()) {
        return (uintptr_t)playback_fullheight_sraw;
    }
    return original;
}
