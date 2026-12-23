#include <stdint.h>
#include <stddef.h>

typedef struct {
    uint32_t magic,calls,applied,reject;
    uint64_t frame_info,context,rectangle;
    uint32_t capture,raw,aspect,mode,pprch,route;
    uint32_t width,before_height,after_height;
} FrameCropState;
volatile FrameCropState frame_crop_state __attribute__((section(".frame_crop.state")));
extern uint32_t lowres_frame_source_ready(void);

static uint32_t rd(uintptr_t a){return *(volatile const uint32_t *)a;}
static uintptr_t rq(uintptr_t a){return *(volatile const uintptr_t *)a;}
void frame_crop_reset(void){
    volatile uint32_t *p=(volatile uint32_t *)&frame_crop_state;
    for(unsigned i=0;i<sizeof(frame_crop_state)/4;i++)p[i]=0;
    frame_crop_state.magic=0x4c524352u;
}

uint32_t frame_crop_height(uint32_t height,uint32_t width,
                           uintptr_t info,uintptr_t rectangle)
{
    volatile FrameCropState *s=&frame_crop_state;
    s->calls++;s->reject=1;s->frame_info=info;s->rectangle=rectangle;
    s->width=width;s->before_height=height;s->after_height=height;
    if(width!=2048u || height!=1080u || !info || !rectangle ||
       (info&3u) || (rectangle&3u) || !lowres_frame_source_ready())return height;
    s->pprch=rd(info+0x4a0);s->route=rd(info+0x2d8);s->reject=2;
    if(s->pprch!=4u || s->route!=3u)return height;
    uintptr_t ctx=rq(info+0x448);s->context=ctx;
    if(!ctx || (ctx&3u))return height;
    s->capture=rd(ctx+0x64);s->raw=rd(ctx+0x6c);
    s->aspect=rd(ctx+0x1c);s->mode=rd(ctx);s->reject=3;
    if((s->capture!=64u && s->capture!=54u) || s->raw!=1u ||
       s->aspect!=12u || s->mode!=1u || rd(rectangle)!=0u || rd(rectangle+4)!=0u)
        return height;
    /* This exact E062EC44 epilogue publishes the native Pprch4 source
     * rectangle for this invocation. No shared crop table or camera setting
     * is changed. Lowres admission also requires the applied64/RAW1 producer. */
    __asm__ volatile("dmb sy" ::: "memory");
    if(rq(info+0x448)!=ctx || rd(ctx+0x64)!=s->capture || rd(ctx+0x6c)!=1u){s->reject=4;return height;}
    s->applied++;s->reject=0;s->after_height=1360;
    return 1360;
}
