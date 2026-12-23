#include "hq_recognition.h"
#include <stddef.h>

_Static_assert(offsetof(struct RawProSourceRecord, recognition) == 2 * sizeof(void *),
               "RawPro recognition profile field");

/* FW1.3.2 RawPro recognition parameters. These are the two filter words
 * of the factory 4112-to-2056 RAW14 pass. Apply it once before that pass
 * to obtain the required half-sized canvas from the pre-scaler input. */
#define HALF_XY 0x020f0202u
#define HALF_FILTER 0x0a010201u

static const uint32_t from_full_readout[24] = {
    8224, 4344,
    0, 0, 8223, 4343, 0, 0, 8224, 4344, HALF_XY, HALF_FILTER,
    0, 0, 4111, 2171, 0, 2, 4112, 2168, HALF_XY, HALF_FILTER,
    0, 5
};

const uint32_t *hq_recognition_geometry(void)
{
    return from_full_readout;
}

struct RecognitionInput hq_recognition_input(
    const struct RawProSourceRecord *active, const struct RawProSourceRecord *hq,
    uint32_t primary_input_source, uint32_t native_source)
{
    struct RecognitionInput native = {native_source, active ? active->recognition : NULL};
    if (!hq || !active || !active->primary || !active->recognition
        || active->primary != hq->primary || active->recognition != hq->recognition)
        return native;

    /* Dimensions come from the same immutable job recipe as the producer.
     * Words 28/29 describe the canvas, 54/55 the scaled output and 58/59
     * the output crop. A standby or returning stock job chooses its own row. */
    const uint32_t *p = active->primary;
    if (p[28] == 8224 && p[29] == 4344 && p[54] == 6112 && p[55] == 3224
        && p[56] == 0 && p[57] == 0 && p[58] == p[54] && p[59] == p[55]
        && primary_input_source == 12 && native_source == 13
        && active->recognition[0] == 4112 && active->recognition[1] == 2172) {
        return (struct RecognitionInput){primary_input_source, from_full_readout};
    }
    return native;
}
