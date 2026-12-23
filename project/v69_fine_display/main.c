#include <stdint.h>
typedef struct { uint32_t width,height; int32_t x,y,w,h; } Window;
typedef struct { uint32_t width,height,original_height; int32_t y,clip_y,shift; } Previous;
#define previous (*(volatile Previous *)0x784b38)

// View and clip can be refreshed separately by a recording-size change.
// Restore each owned canvas independently; keep coordinates already updated
// by the native GUI. No new history or synchronization is needed.
void forget_video_geometry(void)
{
    uintptr_t model=*(const volatile uintptr_t *)0x232ec0;
    if(model && previous.height) {
        for(unsigned i=0;i<2;++i) {
            volatile Window *w=(volatile Window *)(model+0xb7c+i*0x30);
            if(w->width==previous.width && w->height==previous.height) {
                int32_t original_y=i ? previous.clip_y : previous.y;
                w->height=previous.original_height;
                if(w->y==original_y+previous.shift) w->y=original_y;
            }
        }
    }
    previous.height=0;
}
