#ifndef R52_V66_MONITOR_H
#define R52_V66_MONITOR_H

#include <stdbool.h>
#include <stdint.h>

enum MonitorMode {
    MONITOR_OFF, MONITOR_125, MONITOR_133, MONITOR_150, MONITOR_160,
    MONITOR_180, MONITOR_200, MONITOR_MODE_COUNT
};

/* Display-space pixel edges. Image and coverage rectangles are half-open. */
typedef struct { int32_t x, y, w, h; } MonitorRect;
typedef struct { MonitorRect original, shown; } MonitorView;
typedef struct { int32_t x, y; } MonitorPoint;

const char *monitor_mode_label(unsigned mode);
bool monitor_view(unsigned mode, MonitorRect original, MonitorView *view);
bool monitor_coverage(const MonitorView *view, MonitorRect box, MonitorRect *out);
bool monitor_native_coverage(const MonitorView *view, MonitorRect panel, MonitorRect box, MonitorRect *out);
bool monitor_anchor(const MonitorView *view, MonitorPoint point, MonitorPoint *out);
bool monitor_touch(const MonitorView *view, MonitorPoint touch, MonitorPoint *out);

/* FW1.3.2's common 48-byte output description in source-table order. */
typedef struct {
    uint32_t canvas_w, canvas_h, area_w, area_h;
    uint32_t scaled_w, scaled_h, visible_w, visible_h;
    uint32_t crop_x, crop_y, screen_x, screen_y;
} MonitorDisplayRecord;

bool monitor_display_record(unsigned mode, const MonitorDisplayRecord *upstream,
                            MonitorDisplayRecord *out, MonitorView *view);

#endif
