/* R5 Mark II FW 1.3.2, FW132.  The existing summary has already
 * checked the draft against the native RAW catalogue and filtered OG Full.
 * Input is the highlighted tuple, including Apply / Discard previews. */
#include <stdint.h>

extern uint32_t rate_preview_level(void);
extern uint32_t raw_rate_mbps(uint32_t stock_mbps, uint32_t is_8k_binned,
                              uint32_t is_light, uint32_t level);

/* show_summary already validated the tuple selected by w21/w23/w22. Use the
 * same draft as raw_meter_pick, including Apply/Discard. Canon's 22 RAW and
 * SRAW IDs all use codec 7 and share captions 0x1f92/0x1f93 on status item 9.
 * Leave the native call intact for Standard, ordinary Light and proxy edits. */
void raw_meter_caption(uintptr_t view, uint32_t id, uint32_t quality)
{
    typedef uint32_t (*Title)(uintptr_t, uint32_t, const char *);
    typedef void (*Native)(uintptr_t, uint32_t, uint32_t);
    static const char names[][8] = {"S1(RAW)", "S2(RAW)", "S3(RAW)"};
    if (quality == 1 && (id - 8u < 10u || id - 71u < 12u) &&
        !*(const volatile uint32_t *)(uintptr_t)0x2706f8) {
        uint32_t level = rate_preview_level();
        if (level - 1u < 3u &&
            ((Title)(uintptr_t)0x7a29cc)(view, 9, names[level - 1]) == 0)
            return;
    }
    ((Native)(uintptr_t)0xe095c510)(view, id, 9);
}

uint32_t raw_meter_pick(uint32_t key, uint32_t cadence, uint32_t quality)
{
    /* 8K Standard, Light, 4K Standard, Light.  Use the recording targets
     * from the 22 native records, not measured scene-dependent averages. */
    static const uint16_t stock[6][4] = {
        {   0, 2600, 1860, 840}, /* 59.94 */
        {   0, 2600, 1550, 700}, /* 50 */
        {2600, 1670,  930, 420}, /* 29.97 */
        {2600, 1400,  780, 350}, /* 25 */
        {2600, 1340,  750, 330}, /* 24 */
        {2600, 1340,  740, 330}, /* 23.98 */
    };
    const uint32_t i = cadence - 4;
    const uint32_t base = stock[i][2 * (key & 1) + quality];
    const uint32_t target = raw_rate_mbps(base, key == 2, quality, rate_preview_level());

    /* Existing movie_meter.c: rates[NTSC index][quality][key], 3 bytes/row.
     * Reuse only the measured overhead. PAL borrows the nearest measured
     * cadence. 4K OG Full retains the existing 4K OG Binned approximation. */
    static const uint8_t samples[6] = {0, 0, 1, 2, 2, 3};
    const uint8_t *rates = (const uint8_t *)(uintptr_t)0x777e98;
    const uint32_t row = 10 * samples[i] + 5 * quality + (key == 5 ? 3 : key);
    const uint32_t overhead = rates[row * 3 + 2];

    /* Low 12 bits = display, next 12 = original total for the fallback
     * clock, top byte = overhead used by the existing Card 1 calculator. */
    return target | ((base + overhead) << 12) | (overhead << 24);
}
