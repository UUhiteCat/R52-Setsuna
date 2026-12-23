#include "monitor.h"
#include <stdint.h>

enum { UHD, DCI, OG, ASPECTS };
static const struct {
    uint16_t cw,ch,w,area_h,x,height[ASPECTS],y[ASPECTS];
} panels[]={
    {1024,682,1024,682,0,{576,540,680},{53,71,1}},
    {1600,1200,1600,1066,0,{900,844,1066},{83,111,0}},
    {1600,1200,1408,940,96,{792,742,940},{204,229,130}}
};
extern MonitorDisplayRecord ogboot_display_rows[3][ASPECTS];
static const MonitorDisplayRecord og_lcd={1024,682,1024,682,1024,680,1024,680,0,0,0,1};

void ogboot_sm14_prepare(unsigned mode)
{
    for(unsigned dev=0;dev<3;dev++){
        for(unsigned aspect=0;aspect<ASPECTS;aspect++){
            MonitorRect image={panels[dev].x,panels[dev].y[aspect],panels[dev].w,panels[dev].height[aspect]};
            MonitorView view;
            if(!monitor_view(mode,image,&view))continue;
            MonitorDisplayRecord *r=&ogboot_display_rows[dev][aspect];
            r->canvas_w=panels[dev].cw; r->canvas_h=panels[dev].ch;
            r->area_w=r->scaled_w=r->visible_w=panels[dev].w;
            r->area_h=panels[dev].area_h;
            r->scaled_h=r->visible_h=(unsigned)view.shown.h;
            r->screen_x=panels[dev].x; r->screen_y=(unsigned)view.shown.y;
            r->crop_x=r->crop_y=0;
        }
    }
}

/* Both native consumers use these same movie rows. Words 4/5 drive the
 * post-development resize; 6/7 and 10/11 describe the presented window.
 * The full input rectangle is supplied separately by the original producer. */
const MonitorDisplayRecord *ogboot_sm14_display(uintptr_t addr,unsigned mode,unsigned og_raw,unsigned low)
{
    unsigned dev,aspect;
    switch(addr){
    case 0x1181b0: dev=0; aspect=UHD; break;
    case 0x1181e0: dev=0; aspect=DCI; break;
    case 0x1183c0: dev=1; aspect=UHD; break;
    case 0x1183f0: dev=1; aspect=DCI; break;
    case 0x1185d0: dev=2; aspect=UHD; break;
    case 0x118600: dev=2; aspect=DCI; break;
    default: return 0;
    }
    const MonitorDisplayRecord *input=(const MonitorDisplayRecord *)addr;
    if(input->canvas_w!=panels[dev].cw || input->canvas_h!=panels[dev].ch ||
       input->area_w!=panels[dev].w || input->area_h!=panels[dev].area_h ||
       input->scaled_w!=panels[dev].w || input->visible_w!=panels[dev].w ||
       input->scaled_h!=input->visible_h || input->crop_x || input->crop_y ||
       input->screen_x!=panels[dev].x)return 0;
    unsigned use_og=og_raw && aspect==DCI;
    if((input->visible_h!=panels[dev].height[aspect] || input->screen_y!=panels[dev].y[aspect]) &&
       !(use_og && input->visible_h==panels[dev].height[OG] && input->screen_y==panels[dev].y[OG]))return 0;
    if(low && mode && mode<MONITOR_MODE_COUNT)return &ogboot_display_rows[dev][use_og?OG:aspect];
    return use_og && !dev?&og_lcd:0;
}
