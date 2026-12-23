/* FIX10 preserves FIX7 behavior and samples native stage state on each display
 * tick. 32 KiB guarantees two aligned code pages, a snapshot and four trace pages.
 * Image capacities and all native completion/IRQ/ownership paths are retained.
 */
#define PREFILL_OWNER ((volatile u32 *)0x2125ee8u)
#define PREFILL_L2 ((volatile u32 *)0x212c06cu)
#define STOP_L2 ((volatile u32 *)0x212c074u)
#define PREFILL_NATIVE 0xe031b756u
#define STOP_NATIVE 0xe031d756u
#define PREFILL_OFFSET 0xcc6u
#define STOP_OFFSET 0x4c4u
extern void pb_display_stop_hook(void);
extern void pb_display_empty_hook(void);
extern void pb_display_tick_hook(void);
struct display_patch {u32 off,first,second,hook;};
static const struct display_patch display_patches[3]={
    {0x4b8,0x21269500,0xa2cc7920,(u32)pb_display_empty_hook},
    {0x4c4,0x23009600,0x22056920,(u32)pb_display_stop_hook},
    {0x1f8,0x5ffce92d,0x20004604,(u32)pb_display_tick_hook}
};

static void invalidate_tlb(void)
{
    u32 zero=0;
    __asm__ volatile("dsb sy\n mcr p15,0,%0,c8,c3,0\n dsb sy\n isb sy"
                     :: "r"(zero) : "memory");
}

__attribute__((noinline)) static void prefill_scope(u32 active)
{
    u32 owner=*PREFILL_OWNER;
    u32 page=(owner+4095u)&~4095u;
    if (!owner) {
        if (*PREFILL_L2!=PREFILL_NATIVE || *STOP_L2!=STOP_NATIVE) reject(0x52b0);
        if (!active) return;
        if (*(const u16 *)0xe031bcc6u!=0x1c89u) reject(0x52b1);
        for (u32 i=0;i<3;++i) {
            const struct display_patch *p=&display_patches[i];
            const volatile u32 *src=(const volatile u32 *)(0xe031d000u+p->off);
            if(src[0]!=p->first || src[1]!=p->second) reject(0x52b1);
        }
        owner=((u32 (*)(u32))0xe0380340u)(32768);
        if (owner<0x184f70u || owner>0x3fff8000u || (owner&3u)) reject(0x52b2);
        page=(owner+4095u)&~4095u;
        for (u32 at=page;at<page+28672;at+=4096) {
            for (u32 core=0;core<2;++core) {
                u32 root=at<0x2000000u ? 0xdffc4800u+128u*core : 0xdffc0000u;
                u32 l1=*((volatile u32 *)root+(at>>20));
                u32 mask=(l1&0x40000u)?0xff040003u:0xfff40003u;
                u32 expected=(l1&0x40000u)?((at&0xff000000u)|0x40002u):((at&0xfff00000u)|2u);
                if ((l1&mask)!=expected) reject(0x52b3);
            }
        }
        for (u32 p=0;p<2;++p)
            for (u32 i=0;i<1024;++i)
                ((u32 *)(page+4096*p))[i]=((const u32 *)(0xe031b000u+8192*p))[i];
        for (u32 i=0;i<10;++i) ((u32 *)(page+8192))[i]=0;
        for (u32 i=0;i<8;++i) ((u32 *)(page+12288))[i]=0;
        for (u32 at=page;at<page+28672;at+=32) clean_line(at);
        *PREFILL_OWNER=owner;clean_line((u32)PREFILL_OWNER);barriers();
        for (u32 p=0;p<2;++p) {
            volatile u32 *slot=PREFILL_L2+2*p;
            *slot=0;clean_line((u32)slot);invalidate_tlb();
            *slot=(page+4096*p)|0x716u;clean_line((u32)slot);invalidate_tlb();
        }
    }
    if (*PREFILL_L2!=(page|0x716u) || *STOP_L2!=((page+4096)|0x716u)) reject(0x52b4);
    u16 current=*(volatile u16 *)(page+PREFILL_OFFSET);
    if (current!=0x1c89u && current!=0x1c49u) reject(0x52b5);
    for (u32 i=0;i<3;++i) {
        const struct display_patch *p=&display_patches[i];
        const volatile u32 *dst=(const volatile u32 *)(page+4096+p->off);
        if (!((dst[0]==p->first && dst[1]==p->second) ||
              (dst[0]==0xf000f8dfu && dst[1]==p->hook))) reject(0x52b5);
    }
    *(volatile u16 *)(page+PREFILL_OFFSET)=active?0x1c49u:0x1c89u;
    for (u32 i=0;i<3;++i) {
        const struct display_patch *p=&display_patches[i];
        volatile u32 *dst=(volatile u32 *)(page+4096+p->off);
        dst[0]=active?0xf000f8dfu:p->first;
        dst[1]=active?p->hook:p->second;
        clean_line((u32)dst);barriers();invalidate_data(0xe031d000u+p->off);
    }
    clean_line(page+PREFILL_OFFSET);barriers();
    invalidate_data(0xe031bcc6u);sync_instructions();
}

void pb_display_stop_snapshot(const volatile u32 *ctx,u32 expected)
{
    u32 owner=*PREFILL_OWNER;
    if (*SCOPE_FLAG!=1 || !owner) return;
    volatile u32 *dst=(volatile u32 *)(((owner+4095u)&~4095u)+8192);
    dst[0]=0;clean_line((u32)dst);barriers();
    dst[1]=1;dst[2]+=1;dst[3]=(u32)ctx;dst[4]=expected;
    dst[5]=4056;dst[6]=0xe031d4c4u;dst[7]=1;
    dst[9]=*(volatile u32 *)0x4751cu;
    dst[8]=*(volatile u32 *)0x7418u; /* native RAWPB path selected by 040083A4 */
    dst[1024+3]=dst[2];clean_line((u32)(dst+1024));
    for (u32 i=0;i<1014;++i) dst[10+i]=ctx[i];
    for (u32 a=(u32)dst;a<(u32)dst+4096;a+=32) clean_line(a);
    barriers();dst[0]=0x50445333u;clean_line((u32)dst);barriers();
}

/* FIX12 records actual requests to Canon's existing RAW skip/release branch.
 * Original display timing, audio timeline and readiness checks remain intact.
 */
static const u16 tick_offsets[10] __attribute__((section(".trace_offsets")))={1568/4,1556/4,1560/4,1564/4,676,677,680,681,684,685};
void pb_display_tick_sample(const volatile u32 *ctx)
{
    if (*SCOPE_FLAG!=1) return;
    volatile u32 *h=(volatile u32 *)(((*PREFILL_OWNER+4095u)&~4095u)+12288);
    if (!ctx[1568/4]) {h[1]=0;h[3]=0;h[4]=0;h[5]=0xffffffffu;h[6]=0;h[7]=0;}
    if (h[3]) return;
    volatile u32 *d=h+8+(h[1]&255u)*15;
    for(u32 i=0;i<10;++i) d[i]=ctx[tick_offsets[i]];
    d[10]=h[4];d[11]=h[5];d[12]=h[6];d[13]=h[7];
    d[14]=*(volatile u32 *)0x47524u;
    for(u32 a=(u32)d&~31u;a<(u32)(d+15);a+=32) clean_line(a);
    barriers();h[1]+=1;h[2]=(u32)ctx;
    h[0]=0x32444250u;clean_line((u32)h);barriers();
}
