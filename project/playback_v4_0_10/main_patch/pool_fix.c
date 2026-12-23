#include <stdint.h>
/* Repartition only already-owned Main resource102/channel2 during OG RAW
 * playback. Preserve both Ohy slots and all native completion/transfer paths.
 * Native MNR group1 writes 4128x2736 and 4160x684 byte rectangles; group0
 * does not use either MNR surface. All five types fit in the original grant.
 * Native MEMNAVI_SetMultiMemoryAddressLv reconstructs every slot on reopen. */
#define U(a) (*(volatile uint32_t *)(uintptr_t)(a))
#define Q(a) (*(volatile uint64_t *)(uintptr_t)(a))
struct slot { uint64_t base; uint32_t count,stride,index,pad; };
_Static_assert(sizeof(struct slot)==24,"native slot ABI");
#define S ((volatile struct slot *)0x22f588)
static const uint32_t ids[5]={3,13,5,6,7};
static const uint32_t counts[5]={1,1,2,2,2};
static const uint32_t sizes[5]={11294208,2845440,1396096,349888,1472};
static const uint32_t old_sizes[5]={35725056,8966016,1109056,278080,1152};
static const uint32_t offsets[5]={0,11294208,14139648,16931840,17631616};
#define TOTAL 17634560u
__attribute__((noreturn)) static void fail(uint32_t line) {
    uint64_t task=((uint64_t (*)(void))0xe0518b30u)();
    ((void (*)(uint64_t,uint64_t,const char *,uint32_t))0xe145048cu)
        (task,0,"OGPlaybackMainPool",line);
    for(;;)__asm__ volatile("wfe");
}
void playback_fix_main_pool(void) {
    if(U(0x7a5f00)!=0x50424733 || U(0x7a5f04)!=8224 || U(0x7a5f08)!=5464 ||
       U(0x245ecc)!=5 || U(0x245ed4)!=8192 || U(0x245ed8)!=5440)return;
    if(U(0x22f560)!=13 || U(0x1e90f8)>1)fail(0x5300);
    uint64_t owner=Q(0x22f570);
    if(!owner)fail(0x5301);
    uint32_t (*capacity)(uint64_t,uint32_t)=(void *)0xe0ef25a0u;
    uint64_t (*address)(uint64_t,uint32_t,uint32_t)=(void *)0xe0ef24d0u;
    uint32_t cap=capacity(owner,2),auxcap=capacity(owner,1);
    if(cap!=44691456 || auxcap!=2777088 || TOTAL>cap)fail(0x5302);
    uint64_t base=address(owner,2,cap),aux=address(owner,1,auxcap);
    if((base>>56)!=0x12 || (aux>>56)!=0x12 || (base&63) || (aux&63))fail(0x5303);
    uint32_t patched=1,native=1;
    const uint32_t old_offsets[5]={0,35725056,0,2218112,2774272};
    for(uint32_t i=0;i<5;++i) {
        volatile struct slot *s=&S[ids[i]];
        if(s->count!=counts[i] || s->index>=counts[i])fail(0x5310+i);
        if(s->base!=base+offsets[i] || s->stride!=sizes[i])patched=0;
        if(s->base!=(i<2?base:aux)+old_offsets[i] || s->stride!=old_sizes[i] || s->index)native=0;
    }
    if(patched)return; /* preserve circular indices across every request */
    if(!native)fail(0x5320);
    /* All guards complete before any descriptor changes. No allocation or
     * release, no new hardware event, no capacity or ownership substitution. */
    for(uint32_t i=0;i<5;++i) {
        volatile struct slot *s=&S[ids[i]];
        s->base=base+offsets[i];s->stride=sizes[i];
    }
    __asm__ volatile("dmb sy":::"memory");
}
