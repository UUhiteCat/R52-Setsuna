#ifndef V66_GUI_PROJECTION_H
#define V66_GUI_PROJECTION_H

#include "monitor.h"

typedef struct {
    uint32_t width, height;
    MonitorRect image;
} GuiPanelRect;

/* Same rectangle conversion as the native GUI projector. flags belongs to
 * that projection request; it must be identical for both rectangles. */
typedef uint32_t (*GuiPanelConvert)(const GuiPanelRect *, MonitorRect *, uint32_t flags);

typedef struct {
    MonitorView image;
    MonitorRect canvas;
} GuiMonitorView;

bool gui_monitor_view(unsigned mode,const GuiPanelRect *viewport,uint32_t flags,
                      GuiPanelConvert convert,GuiMonitorView *view);
bool gui_monitor_coverage(const GuiMonitorView *view,MonitorRect stock,MonitorRect *out);
bool gui_monitor_reticle(const GuiMonitorView *view,MonitorRect stock,MonitorRect *out);
bool gui_monitor_touch(const GuiMonitorView *view,MonitorPoint touch,MonitorPoint *out);
bool gui_monitor_waku_message(unsigned mode,const void *packet,uintptr_t pool,unsigned layout);

#endif
