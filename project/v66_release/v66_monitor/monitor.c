#include "monitor.h"

typedef struct {
    uint8_t numerator, denominator;
    const char *label;
} MonitorRatio;

static const MonitorRatio ratios[MONITOR_MODE_COUNT] = {
    {1, 1, "Off"}, {5, 4, "1.25x"}, {133, 100, "1.33x"}, {3, 2, "1.50x"},
    {8, 5, "1.60x"}, {9, 5, "1.80x"}, {2, 1, "2.00x"}
};

const char *monitor_mode_label(unsigned mode)
{
    return mode < MONITOR_MODE_COUNT ? ratios[mode].label : 0;
}

/* Panel and video sample dimensions on this camera fit in 15 bits. Bounding
 * the domain also keeps the shared Main/S1 path in 32-bit integer arithmetic. */
static bool valid_rect(MonitorRect r)
{
    return r.x >= 0 && r.y >= 0 && r.w > 0 && r.h > 0 &&
           r.w <= 32767 && r.h <= 32767 && r.x <= 32767-r.w && r.y <= 32767-r.h;
}

static int32_t fitted_height(unsigned mode, int32_t height)
{
    if (mode == MONITOR_OFF || height < 2)
        return height;
    int32_t n = ratios[mode].numerator, d = ratios[mode].denominator;
    int32_t pairs = (height*d + n)/(2*n);
    return pairs ? 2*pairs : 2;
}

bool monitor_view(unsigned mode, MonitorRect original, MonitorView *view)
{
    if (mode >= MONITOR_MODE_COUNT || !view || !valid_rect(original))
        return false;
    MonitorRect shown = original;
    shown.h = fitted_height(mode, original.h);
    shown.y += (original.h-shown.h)/2;
    *view = (MonitorView){original, shown};
    return true;
}

static int32_t map_edge(int32_t edge, const MonitorView *view)
{
    int32_t offset = edge-view->original.y;
    int32_t value=offset*view->shown.h;
    int32_t rounded=(value+(value<0 ? -view->original.h/2 : view->original.h/2))/view->original.h;
    return view->shown.y+rounded;
}

bool monitor_native_coverage(const MonitorView *view, MonitorRect image, MonitorRect box, MonitorRect *out)
{
    if (!view || !out || !valid_rect(image) || box.w <= 0 || box.h <= 0)
        return false;
    /* Endpoints may be off-screen when a tracked subject enters or leaves. */
    int64_t right = (int64_t)box.x+box.w, bottom = (int64_t)box.y+box.h;
    int32_t x0 = box.x > image.x ? box.x : image.x;
    int32_t y0 = box.y > image.y ? box.y : image.y;
    int32_t x1 = right < image.x+image.w ? (int32_t)right : image.x+image.w;
    int32_t y1 = bottom < image.y+image.h ? (int32_t)bottom : image.y+image.h;
    if (x0 >= x1 || y0 >= y1)
        return false;
    int32_t top = map_edge(y0,view), end = map_edge(y1,view);
    if (end == top) {
        if (top == map_edge(image.y+image.h,view))
            --top;
        else
            ++end;
    }
    *out = (MonitorRect){x0,top,x1-x0,end-top};
    return true;
}

bool monitor_coverage(const MonitorView *view, MonitorRect box, MonitorRect *out)
{
    return view && monitor_native_coverage(view,view->original,box,out);
}

static bool map_point(MonitorRect from, MonitorRect to, MonitorPoint p, MonitorPoint *out)
{
    if (!out || p.x < from.x || p.x >= from.x+from.w ||
        p.y < from.y || p.y >= from.y+from.h)
        return false;
    int32_t i = p.y-from.y;
    /* A panel pixel represents a sample centre. End pixels reach the actual
     * limits of the original selection range, including the lower edge. */
    int32_t y = from.h==1 ? (to.h-1)/2 :
                (i*(to.h-1)+(from.h-1)/2)/(from.h-1);
    *out = (MonitorPoint){p.x,to.y+y};
    return true;
}

bool monitor_anchor(const MonitorView *view, MonitorPoint point, MonitorPoint *out)
{
    return view && map_point(view->original,view->shown,point,out);
}

bool monitor_touch(const MonitorView *view, MonitorPoint point, MonitorPoint *out)
{
    return view && map_point(view->shown,view->original,point,out);
}

_Static_assert(sizeof(MonitorDisplayRecord)==48, "FW1.3.2 display record");

bool monitor_display_record(unsigned mode, const MonitorDisplayRecord *upstream,
                            MonitorDisplayRecord *out, MonitorView *view)
{
    if (!upstream || !out || !view)
        return false;
    MonitorDisplayRecord r = *upstream;
    if (r.canvas_w > 32767 || r.canvas_h > 32767 || r.scaled_h > 32767 ||
        !r.visible_h || r.visible_h > r.scaled_h || r.crop_y > r.scaled_h-r.visible_h ||
        r.visible_w > r.scaled_w || r.crop_x > r.scaled_w-r.visible_w ||
        r.visible_w > r.canvas_w || r.screen_x > r.canvas_w-r.visible_w ||
        r.visible_h > r.canvas_h || r.screen_y > r.canvas_h-r.visible_h)
        return false;
    MonitorRect image = {(int32_t)r.screen_x,(int32_t)r.screen_y,
                         (int32_t)r.visible_w,(int32_t)r.visible_h};
    if (!monitor_view(mode,image,view))
        return false;
    uint32_t scaled_h = (uint32_t)fitted_height(mode,(int32_t)r.scaled_h);
    uint32_t crop_y = (r.crop_y*scaled_h + r.scaled_h/2)/r.scaled_h;
    r.visible_h = (uint32_t)view->shown.h;
    r.crop_y = crop_y <= scaled_h-r.visible_h ? crop_y : scaled_h-r.visible_h;
    r.scaled_h = scaled_h;
    r.screen_y = (uint32_t)view->shown.y;
    *out = r;
    return true;
}
