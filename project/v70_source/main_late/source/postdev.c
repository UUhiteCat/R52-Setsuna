#include <stdint.h>
#include <stddef.h>
#include "postdev_data.h"

typedef struct {
    uint32_t magic, calls, applied, reject;
    uint64_t original, selected;
    uint32_t width, height;
    uint64_t init_argument,frame_info,context,caller_lr;
    uint32_t capture,raw,aspect,mode,pprch,route;
} PostdevState;
volatile PostdevState postdev_state __attribute__((section(".postdev.state")));
static uint32_t rd(uintptr_t p){return *(volatile const uint32_t *)p;}
static uintptr_t rq(uintptr_t p){return *(volatile const uintptr_t *)p;}

void postdev_reset(void)
{
    volatile uint32_t *p=(volatile uint32_t *)&postdev_state;
    for(unsigned i=0;i<sizeof(postdev_state)/4;i++)p[i]=0;
    postdev_state.magic=0x4c525044u;
}

uintptr_t postdev_choose_profile(uintptr_t original,uintptr_t init_argument,
                                 uintptr_t caller_lr)
{
    volatile PostdevState *s=&postdev_state;
    s->calls++; s->original=original; s->selected=original; s->reject=1;
    s->width=0;s->height=0;s->init_argument=init_argument;s->caller_lr=caller_lr;
    uint32_t mask=rd(0x793008u);
    if(original!=0xe2a95098u || rd(0x793000u)!=0x4f474253u ||
       rd(0x793004u)!=4u || mask<2u || mask>5u) return original;
    s->reject=2;
    /* The sole native direct caller E0622B88 passes Job+7E8. Validate its
     * saved return before deriving Job. Read this initialization's FrameInfo,
     * not the asynchronously published global producer/context pointers. */
    if(caller_lr!=0xe0622b8cu || init_argument<0x7e8u ||
       (init_argument&3u) || rd(init_argument)!=4u) return original;
    uintptr_t info=rq(init_argument-0x7e8u);s->frame_info=info;s->reject=3;
    if(!info || (info&3u))return original;
    s->pprch=rd(info+0x4a0u);s->route=rd(info+0x2d8u);
    if(s->pprch!=4u || s->route!=3u)return original;
    uintptr_t ctx=rq(info+0x448u);s->context=ctx;
    if(!ctx || (ctx&3u))return original;
    s->capture=rd(ctx+0x64u);s->raw=rd(ctx+0x6cu);
    s->aspect=rd(ctx+0x1cu);s->mode=rd(ctx);s->reject=4;
    if((s->capture!=64u && s->capture!=54u) || s->raw!=1u ||
       s->aspect!=12u || s->mode!=1u)return original;
    const volatile uint32_t *p=(const volatile uint32_t *)original;
    s->reject=5;
    if(p[2]!=2048u || p[3]!=1080u || p[12]!=1080u ||
       p[18]!=2048u || p[19]!=1080u || p[20]!=2047u || p[21]!=1079u)
        return original;
    __asm__ volatile("dmb sy" ::: "memory");
    if(rq(info+0x448u)!=ctx || rd(ctx+0x64u)!=s->capture || rd(ctx+0x6cu)!=1u)
        return original;
    /* Native E151C874 publishes this initializer's chosen profile to 2EE320.
     * Each non-target initialization republishes its original pointer. The
     * shared native pointer table and source profile are never overwritten. */
    s->selected=(uintptr_t)lowres_postdev_profile;
    s->width=2048; s->height=1360; s->applied++; s->reject=0;
    return (uintptr_t)lowres_postdev_profile;
}
