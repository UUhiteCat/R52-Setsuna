#include <stdint.h>
#include "profiles.h"
#include "vertical_profiles.h"
extern void playback_trace_header(void);
extern void playback_trace_profile(void);
extern void playback_trace2_header(void);

static uint32_t be32(const volatile uint8_t *p) {
    return (uint32_t)p[0]<<24 | (uint32_t)p[1]<<16 |
           (uint32_t)p[2]<<8 | p[3];
}
static void reject(void) {
    uint64_t task=((uint64_t (*)(void))0xe0518b30)();
    ((void (*)(uint64_t,uint64_t,const char *,uint32_t))0xe145048c)
        (task,0,"OG Playback profile",0x5202);
    for (;;) __asm__ volatile("wfe");
}
/* ReadOneClosed frees the 28-byte decoder context BEFORE RAWPB initialization.
 * Snapshot dimensions immediately after Canon copies each new CMP1 header.
 * Every native RAW DecSetParam replaces this record, including ordinary clips.
 * No header pointer or heap pointer is retained across decoder termination. */
struct geometry { uint32_t magic, width, height, bits; };
#define GEOMETRY ((volatile struct geometry *)0x7a5f00)
void playback_capture_geometry(void) {
    GEOMETRY->magic=0;
    GEOMETRY->width=0; GEOMETRY->height=0; GEOMETRY->bits=0;
    uintptr_t decoder=*(volatile const uint64_t *)0x2b28b8;
    if (decoder<0x100000 || decoder>0xd0000000-28 || (decoder&3)) return;
    const volatile uint32_t *d=(const volatile uint32_t *)decoder;
    uintptr_t header=d[3];
    uint32_t size=d[4];
    if (size<28 || size>194 ||
        header<0x100000 || header>0xd0000000-size) return;
    const volatile uint8_t *p=(const volatile uint8_t *)header;
    uint32_t width=be32(p+8), height=be32(p+12);
    if (d[0]!=width) return;
    GEOMETRY->width=width; GEOMETRY->height=height; GEOMETRY->bits=p[24];
    __asm__ volatile("dmb sy" ::: "memory");
    GEOMETRY->magic=0x50424733;
    __asm__ volatile("dmb sy" ::: "memory");
    playback_trace_header();
    playback_trace2_header();
}
void playback_select_profile(void) {
    if (GEOMETRY->magic!=0x50424733) return;
    uint32_t kind=0;
    if(GEOMETRY->width==8224 && GEOMETRY->height==5464)kind=1;
    if(GEOMETRY->width==4112 && GEOMETRY->height==2732)kind=2;
    if(GEOMETRY->width==8224 && GEOMETRY->height==2744)kind=3;
    if(!kind)return;
    volatile uintptr_t *input=(volatile uintptr_t *)0x2ee2c0;
    volatile uintptr_t *writer=(volatile uintptr_t *)0x2ee2c8;
    volatile uintptr_t *aux=(volatile uintptr_t *)0x2ee2d0;
    volatile uintptr_t *extra=(volatile uintptr_t *)0x2ee2d8;
    uint32_t group=*(volatile uint32_t *)0x1e90f8;
    /* Canon RAWPB selects mode3 / descriptor group1 for SRAW. */
    if(kind==2 && group!=1)reject();
    if (*input==0xe2a94590 && *writer==0xe2a943a8 &&
        *aux==0xe2a94470 && *(volatile uint32_t *)0x1e90f8==0) {
        *input=(uintptr_t)(kind==3?vertical_group0_input:group0_input);
        *writer=(uintptr_t)(kind==3?vertical_group0_writer:group0_writer);
        *aux=(uintptr_t)(kind==3?vertical_group0_aux:group0_aux);
    } else if (*input==0xe2a944e0 && *writer==0xe2a94368 &&
               *aux==0xe2a94400 && *extra==0xe2a943e8 &&
               *(volatile uint32_t *)0x1e90f8==1) {
        *input=(uintptr_t)(kind==3?vertical_group1_input:group1_input);
        *writer=(uintptr_t)(kind==3?vertical_group1_writer:group1_writer);
        *aux=(uintptr_t)(kind==3?vertical_group1_aux:group1_aux);
        *extra=(uintptr_t)(kind==3?vertical_group1_extra:group1_extra);
    } else {
        reject();
    }
    uint32_t hi=1396050,mid=349866,low=1452;
    if(kind==2){hi=349866;mid=87894;low=374;}
    if(kind==3){hi=group?175446:699050;mid=group?44204:175446;low=group?204:726;}
    *(volatile uint32_t *)0x22e7bc=hi;
    *(volatile uint32_t *)0x22e7c0=mid;
    *(volatile uint32_t *)0x22e7c4=low;
    __asm__ volatile("dmb sy" ::: "memory");
    playback_trace_profile();
}
