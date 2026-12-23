#include <stdint.h>

#define W(a) (*(volatile uint32_t *)(uintptr_t)(a))
#define FRAME_W(n) (*(const uint32_t *)(frame+(n)))
enum { F_PAGE = 0x2130000, L2 = 0x2131000, P9 = 0x2133000, PE = 0x2134000, PA = 0x2135000 };
enum { ROOT = 0xdffc3804, SECTION = 0xe011d406, TABLE = L2+1 };
typedef struct {
 uint32_t installed, eligible, no_engine, no_pool, acquired, empty_slot;
 uint32_t ready, semaphore, result, fills, failures;
 uint32_t request[11];
 uint32_t allocator_before,allocator_after,allocator_calls;
 uint32_t image_reduction,image_pitch_height,image_bytes;
} ProxyState;
#define state (*(volatile ProxyState *)0x2136000u)
#define INSTALL __attribute__((section(".install")))
extern void route_slot(void), route_direct(void), route_second(void);
extern void previous_display_install(void);
extern void route_init(void),route_geometry(void),route_allocator(void),route_reduction(void);
extern void original_geometry(uint32_t,const uint8_t *,uint32_t *);
extern uint32_t original_reduction(uint32_t *,const uint8_t *,uint32_t *);

/* S1 frame had its complete Movie68 copied at E013EEE6. Test the per-frame
 * output validity and actual active image before taking a native pool slot.
 * No preference, playback table, application mode or global Movie is edited. */
static int og(uint32_t ctrl,const uint8_t *movie);
void proxy_select_slot(uint8_t *frame)
{
    if (!state.ready || FRAME_W(0x108)!=1 || (FRAME_W(0x3e4)&0x800u))return;
    uint32_t ctrl=W(0x9bc0);
    if(!ctrl||!og(ctrl,frame+0x3b0))return;
    uint32_t engine=W(0x9bb0);
    if (W(0x4db8)>1 || !engine || W(engine+0x58)!=1) { return; }
    if (!W(0x148fc)) { return; }
    /* E017A21C..224 passes this FrameInfo and stores r0:r1 into frame+B8. */
    uint64_t (*get_slot)(void *)=(void *)0xe017a09bu;
    uint64_t slot=get_slot(frame);
    if (!slot) { return; }
    *(uint64_t *)(frame+0xb8)=slot;
    state.acquired++;
}

/* Fill once during controller initialization, before Orca is configured.
 * ColorApp owns its normal resource reservation/release. Its request and result
 * remain resident through completion; no per-frame fill or CPU pixel mapping. */
static int og(uint32_t ctrl,const uint8_t *movie)
{
 uint32_t w=W(ctrl+0xe4),h=W(ctrl+0xe8);
 return (movie[0x13]==10||movie[0x13]==11) && movie[0x3e]==1 && !movie[0x3f] &&
  (movie[0x23]==7||movie[0x23]==0) && !(*(const uint32_t *)(movie+0x34)&0x800u) && !W(ctrl+0x10) &&
  ((w==2048&&h==1360)||(w==4096&&h==2720));
}
static INSTALL void fill_done(uint32_t *result,uint32_t code)
{
 *result=code;
 __asm__ volatile("dmb sy":::"memory");
 ((void(*)(uint32_t))0xdffce8cdu)(state.semaphore);
}
void proxy_prepare(uint32_t unused,const uint8_t *movie)
{
 (void)unused;state.ready=0;
 uint32_t ctrl=W(0x9bc0);
 if(!ctrl||!og(ctrl,movie))return;
 ((void(*)(void))0xe017a31bu)();
 state.semaphore=((uint32_t(*)(const char*,uint32_t))0xdffcea28u)("OGPFill",0);
 for(uint32_t i=0;i<3;i++) {
  volatile uint32_t *r=state.request;
  for(uint32_t j=0;j<11;j++)r[j]=0;
  r[0]=W(0x55dd0+8*i);r[1]=W(0x55dd4+8*i);
  r[2]=2048;r[5]=2048;r[6]=1080;r[7]=3;
  state.result=~0u;
  ((void(*)(const void*,void*,void*))0xe04ae2a5u)((const void*)r,(void*)fill_done,(void*)&state.result);
  uint32_t error=((uint32_t(*)(uint32_t,uint32_t))0xdffcea38u)(state.semaphore,2000);
  if(error||state.result) {
   state.failures++;
   /* The OEM assert path terminates a failed hardware operation. Never start
    * the recording engine while a timed-out fill may still own it. */
   uint32_t a=((uint32_t(*)(void))0xe03e0035u)();
   ((void(*)(uint32_t,uint32_t,const char*,uint32_t))0xdffcea48u)(a,0,"OGPFill",1);
   return;
  }
  state.fills++;
 }
 ((void(*)(uint32_t))0xdffcea00u)(state.semaphore);
 state.semaphore=0;state.ready=1;
}
void proxy_geometry(uint32_t ctrl,const uint8_t *movie,uint32_t *out)
{
 original_geometry(ctrl,movie,out);
 if(!state.ready||!og(ctrl,movie))return;
 /* Native encoder canvas/pitch stays 2048. 1624 is the nearest multiple of
  * eight below 1080*2048/1360; the 0.145% rounding is recorded in the report. */
 uint32_t canvas=movie[0x23]==7?2048:1920;
 out[1]=1624;out[2]=1080;out[3]=(canvas-1624)/2;out[4]=0;
}

static void clean(uint32_t begin,uint32_t size)
{
    uint32_t end=begin+size;
    for (uint32_t a=begin&~31u;a<end;a+=32)
        __asm__ volatile("mcr p15,0,%0,c7,c10,1"::"r"(a):"memory");
    __asm__ volatile("dsb sy":::"memory");
}

/* This is the final RAM image-buffer allocation policy callback, not a
 * camera settings or nonvolatile save callback. Preserve native calculation
 * first, then scope the final result to the new RAW proxy producer. */
uint32_t proxy_reduction(uint32_t *info,const uint8_t *movie,uint32_t *out)
{
 uint32_t result=original_reduction(info,movie,out), mode=W(0x213abc8);
 if(mode<2||mode>5||(movie[0x13]!=10&&movie[0x13]!=11)||
    movie[0x3e]!=1||movie[0x3f]||(*(const uint32_t *)(movie+0x34)&0x800u)||
    info[1]!=1||(info[0]!=1&&info[0]!=2))return result;
 state.allocator_before=*out;*out=0;state.allocator_after=0;state.allocator_calls++;
 return result;
}

static void invalidate(void)
{
    uint32_t z=0;
    __asm__ volatile("mcr p15,0,%0,c8,c3,0\n dsb sy\n mcr p15,0,%0,c7,c1,6\n mcr p15,0,%0,c7,c1,0\n dsb sy\n isb sy"::"r"(z):"memory");
}

static void copy_page(uint32_t dst,uint32_t src)
{
    for (uint32_t i=0;i<4096;i+=4) W(dst+i)=W(src+i);
}

/* All entry comparisons and branch destinations are independently bound to
 * FW1.3.2 by build.py. Validate the exact twelve bytes before publishing. */
static __attribute__((noinline)) int original(uint32_t va,uint16_t first,uint16_t second)
{
    return W(va)==0x03c3f894u && W(va+4)==((uint32_t)first<<16|0x280au) &&
           W(va+8)==((uint32_t)second<<16|0x280bu);
}
static INSTALL __attribute__((noinline)) void jump(uint32_t va,void (*dest)(void))
{
    volatile uint16_t *p=(volatile uint16_t *)(uintptr_t)va;
    p[0]=0xf8df; p[1]=(va&2)?0xf004:0xf000;
    if (va&2) { p[2]=0xbf00; va+=2; }
    W(va+4)=(uint32_t)(uintptr_t)dest;
}

static void page_hook(uint32_t dst,uint32_t src,uint32_t offset,void (*target)(void))
{
 copy_page(dst,src);jump(dst+offset,target);clean(dst,4096);
}
INSTALL void proxy_install(void)
{
    previous_display_install();
    uint32_t old=W(ROOT);
    for(uint32_t i=0;i<sizeof(ProxyState)/4;i++)((volatile uint32_t *)&state)[i]=0;
    if (old!=SECTION && old!=TABLE) return;
    if (old==TABLE && (W(L2+0x3f*4)!=(F_PAGE|0x716) ||
        W(L2+0x79*4)!=0xe0179756)) return;
    if (W(0xe0179e3c)!=0x4604b570 || W(0xe0179e40)!=0x69024616 ||
        W(0xe0179fd0)!=0x46689007 || W(0xe0179fd4)!=0xfb68f267 ||
        W(0xe013e280)!=0x47f0e92d || W(0xe013e284)!=0xb092460c ||
        W(0xe017a7f4)!=0x7ccbb570 || W(0xe017a7f8)!=0x2b01b113 ||
        W(0xe013f114)!=0x0000f8da || W(0xe013f118)!=0xf01e6ac0 ||
        *(volatile uint16_t *)0xe013f11c!=0xf8a1 || !original(0xe017996a,0xd01d,0xd01b) ||
        !original(0xe013f6d4,0xd0e4,0xd0e2)) return;
    page_hook(PE,0xe013e000,0x280,route_init);
    page_hook(PA,0xe017a000,0x7f4,(void(*)(void))proxy_geometry);
    page_hook(P9,0xe0179000,0x96a,route_direct);
    jump(P9+0xfd0,route_allocator); jump(P9+0xe3c,route_reduction); clean(P9,4096);
    if (old==SECTION) {
        copy_page(F_PAGE,0xe013f000);
        for (uint32_t i=0;i<256;i++) W(L2+4*i)=0xe0100756u+(i<<12);
    }
    uint32_t flags;
    __asm__ volatile("mrs %0,cpsr\n cpsid if":"=r"(flags)::"memory");
    W(ROOT)=0; clean(ROOT,4); invalidate();
    jump(F_PAGE+0x114,route_slot); jump(F_PAGE+0x6d4,route_second);
    W(L2+0x3e*4)=PE|0x716; W(L2+0x7a*4)=PA|0x716;
    W(L2+0x3f*4)=F_PAGE|0x716; W(L2+0x79*4)=P9|0x716;
    clean(F_PAGE,4096); clean(L2,1024);
    W(ROOT)=TABLE; clean(ROOT,4); invalidate();
    __asm__ volatile("msr cpsr_c,%0"::"r"(flags):"memory");
    state.installed=1;
}
