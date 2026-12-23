#include "gui_projection.h"
#include "af_space.h"
#include <stdint.h>

/* The native GUI's movie-select notification contains a scalar, the Waku
 * notification contains a GUI-owned heap copy. Neither is a settings setter. */
typedef struct { uint32_t id,reserved; void *data; uint32_t scalar,bytes; } Property;
typedef struct { uint32_t kind,code; Property *property; } Message;
typedef struct { AfWindow view; uint32_t other[6]; AfWindow clip; } Geometry;
_Static_assert(sizeof(Property)==24 && __builtin_offsetof(Geometry,clip)==0x30,"FW132 GUI notification");

static unsigned switch_state; /* zero until the first movie-select event */
static struct {
    uint32_t w, height, original_h;
    int32_t y,clip_y,shift;
} last;

unsigned ogboot_monitor_camera_video(void)
{
    unsigned state=__atomic_load_n(&switch_state,__ATOMIC_ACQUIRE);
    if(state)return state==2;
    uintptr_t gui=*(const volatile uintptr_t *)0x232ec0;
    /* FW1.3.2's live-view UI reads the native 8004001C cache here.
     * 2 = movie, 1 = still, 0 = inactive. This is separate from fixed movie. */
    return gui && *(const volatile uint32_t *)(gui+0x960)==2;
}

static void forget_video_geometry(void)
{
    uintptr_t model=*(const volatile uintptr_t *)0x232ec0;
    if(model && last.height){
        Geometry *g=(Geometry *)(model+0xb7c);
        if(g->view.width==last.w && g->clip.width==last.w &&
           g->view.height==last.height && g->clip.height==last.height &&
           g->view.image.y==last.y+last.shift && g->clip.image.y==last.clip_y+last.shift){
            g->view.height=g->clip.height=last.original_h;
            g->view.image.y=last.y;
            g->clip.image.y=last.clip_y;
        }
    }
    last.height=0;
}

bool gui_monitor_waku_message(unsigned mode,const void *packet,uintptr_t pool,unsigned unused_layout)
{
    (void)unused_layout;
    const Message *m=packet;
    if(!mode || mode>=MONITOR_MODE_COUNT || !m || !pool || m->kind!=4 || m->code)return false;
    const Property *p=m->property;
    uintptr_t slot=(uintptr_t)p-pool;
    if(slot>=0x6018 || slot%sizeof(Property))return false;
    if(p->id==0x8004001c && p->bytes==0 && p->data==&p->scalar && p->scalar<=2){
        unsigned movie=p->scalar==2;
        __atomic_store_n(&switch_state,1+movie,__ATOMIC_RELEASE);
        if(!movie)forget_video_geometry();
        return false;
    }
    if(p->id!=0x80050007 || p->bytes!=0x7e0 || !p->data)return false;
    if(!ogboot_monitor_camera_video()){forget_video_geometry();return false;}
    Geometry *g=p->data;
    AfWindow v,clip;
    for(unsigned i=0;i<sizeof(AfWindow);i++){
        ((volatile unsigned char *)&v)[i]=((const unsigned char *)&g->view)[i];
        ((volatile unsigned char *)&clip)[i]=((const unsigned char *)&g->clip)[i];
    }
    if(!((v.width==1024 && v.height==682)||(v.width==1600 && v.height==1200)) ||
       clip.width!=v.width || clip.height!=v.height)return false;
    monitor_original_window(mode,&v);
    monitor_original_window(mode,&clip);
    MonitorView fitted;
    if(!monitor_view(mode,v.image,&fitted) || v.image.y+v.image.h>(int)v.height ||
       v.image.x+v.image.w>(int)v.width || clip.image.y<0 || clip.image.h<=0 ||
       clip.image.y>(int)v.height || clip.image.h>(int)v.height-clip.image.y)return false;
    int ph=(int)v.height;
    int canvas=(ph*v.image.h+fitted.shown.h/2)/fitted.shown.h;
    int shift=(fitted.shown.y*canvas+ph/2)/ph-v.image.y;
    last.w=v.width;last.height=(unsigned)canvas;last.original_h=v.height;
    last.y=v.image.y;last.clip_y=clip.image.y;last.shift=shift;
    g->view.height=g->clip.height=(unsigned)canvas;
    g->view.image.y=v.image.y+shift;g->clip.image.y=clip.image.y+shift;
    g->view.image.h=v.image.h;g->clip.image.h=clip.image.h;
    return true;
}
