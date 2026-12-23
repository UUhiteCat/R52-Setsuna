/* Native FW132 preview fork parameters, verified in host replay. */
#include <stdint.h>
extern const uint32_t sraw_hlayer_full[28];
extern const uint32_t sraw_roma_preview[34];

static void sraw_preview_finalize(uint32_t *result)
{
    uint32_t dimensions[8] __attribute__((aligned(16))) = {0};
    const uint32_t degeen[3] = {0u, 1u, 0x0ab81010u};
    const uint32_t record_crop[6] = {
        0x0ab81010u, 1u, 0x00060000u, 0x0aac1010u, 0u, 0u
    };
    typedef void (*HlayerConfig)(uint32_t *, const uint32_t *);
    typedef void (*DegeenConfig)(uint32_t *, uint32_t, const uint32_t *);
    typedef void (*RomaConfig)(uint32_t *, uint32_t *, const uint32_t *);
    typedef void (*ClearInput)(uint32_t);
    typedef void (*SelectInput)(uint32_t, uint32_t);

    ((HlayerConfig)(uintptr_t)0xe1598130u)(dimensions, sraw_hlayer_full);
    ((DegeenConfig)(uintptr_t)0xe1596fd0u)(dimensions, 0u, degeen);
    ((DegeenConfig)(uintptr_t)0xe159b1c0u)(dimensions, 0u, record_crop);
    ((RomaConfig)(uintptr_t)0xe159af30u)(dimensions + 4, dimensions + 6, sraw_roma_preview);
    /* Native selection rejects replacement of an existing nonzero source.
     * Initialization is still configuring the path before jobs are started.
     */
    ((ClearInput)(uintptr_t)0xe1599b20u)(1u);
    ((SelectInput)(uintptr_t)0xe1599b00u)(1u, 15u);
    result[0]=dimensions[0];result[1]=dimensions[1];
}
