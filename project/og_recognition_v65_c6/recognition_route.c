#include <stdint.h>
#include "hq_recognition.h"

/* RawPro copies the chosen source record into its live context before
 * requesting RawPost initialization. These two fields belong to that job. */
unsigned recognition_route_for_init(uintptr_t caller)
{
    if (caller != 0xe150f5f0)
        return 13;

    const uint32_t *const volatile *primary = (void *)(uintptr_t)0x2ed268;
    const uint32_t *volatile *geometry = (void *)(uintptr_t)0x2ed270;
    if ((uintptr_t)*primary != 0x438000)
        return 13;

    const struct RawProSourceRecord *hq = (void *)(uintptr_t)0x443c10;
    if (*primary != hq->primary)
        return 13;
    /* The current input may already be ours on a repeated initialization. */
    struct RecognitionInput chosen = hq_recognition_input(hq, hq, 12, 13);
    const uint32_t *current = *geometry;
    if (chosen.source != 12 || (current != hq->recognition && current != chosen.geometry))
        return 13;
    *geometry = chosen.geometry;
    return chosen.source;
}
