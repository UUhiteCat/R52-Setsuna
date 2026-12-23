#ifndef V66_AF_SPACE_H
#define V66_AF_SPACE_H
#include "monitor.h"
typedef struct { uint32_t width,height; MonitorRect image; } AfWindow;
typedef struct {
    AfWindow view,other,clip,other_clip;
    uint32_t frame_w,frame_h;
} AfGeometry;
extern unsigned ogboot_monitor_camera_video(void);
extern bool monitor_original_window(unsigned,AfWindow *);
#endif
