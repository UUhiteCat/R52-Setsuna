#ifndef HQ_RECOGNITION_FW132_H
#define HQ_RECOGNITION_FW132_H

#include <stdint.h>

struct RecognitionInput {
    uint32_t source;
    const uint32_t *geometry;
};

/* First three pointer fields of the RawPro source record, in source-table
 * order. The initializer exchanges the last two in its engine state. */
struct RawProSourceRecord {
    const uint32_t *primary;
    const uint32_t *output_profile;
    const uint32_t *recognition;
};

const uint32_t *hq_recognition_geometry(void);

/* Both records are owned by the graph builder. 'active' is the source
 * record resolved for this job. 'hq' is the registered HQ recipe. */
struct RecognitionInput hq_recognition_input(
    const struct RawProSourceRecord *active, const struct RawProSourceRecord *hq,
    uint32_t primary_input_source, uint32_t native_source);

#endif
