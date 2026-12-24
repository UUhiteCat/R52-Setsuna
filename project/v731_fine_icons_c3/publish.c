// FW132 Main. Part of existing, single-threaded pre-publication staging.
// Validate all source mappings and instructions before installing any view.
// No change to global properties, movie tables, the native ROM or files.
#include <stdint.h>
typedef uint32_t u32;
typedef uint64_t u64;
typedef struct {u64 block,slot,old_desc,table;u32 old_hash,hashes[3];} Root;
extern void photo_publish(u32);
extern void live_items(void), detail(void), qc_items(void), refresh(void);
typedef struct {u32 pc,pa,root; void (*entry)(void); u32 words[4];} Site;
static const Site sites[]={
    {0xe0816b70,0x7a8000,1,live_items,{0xd0007a22,0x913d005a,0xaa1a03e2,0x52800144}},
    {0xe0709920,0x7a9000,0,detail,{0xa9bd7bfd,0x910003fd,0xa90153f3,0x2a0003f4}},
    {0xe07316f8,0x7aa000,0,qc_items,{0x91006263,0x52800144,0xd2800001,0x14000002}},
    {0xe08170b0,0x7ab000,1,refresh,{0xa9b97bfd,0x910003fd,0xa90153f3,0xb08fd273}},
};
#define COUNT (sizeof(sites)/sizeof(sites[0]))
static inline void clean(uintptr_t p){__asm__ volatile("dc civac,%0"::"r"(p):"memory");}
static inline volatile u64 *leaf(const Site *s){
    const Root *r=(const Root *)0x772ad0+s->root;
    if (r->block!=(s->pc&~0x1fffffu)||r->table!=0x740000+4096*s->root) return 0;
    return (volatile u64 *)(r->table+((s->pc>>12)&511)*8);
}
__attribute__((noinline)) static void stage(void){
    for(unsigned i=0;i<COUNT;i++){
        const Site *s=&sites[i];
        volatile u64 *p=leaf(s);
        if(!p || (*p & ~4095ull)!=(s->pc&~4095u) || (*p&3)!=3)return;
        const volatile u32 *q=(const volatile u32 *)(uintptr_t)s->pc;
        for(unsigned j=0;j<4;j++)if(q[j]!=s->words[j])return;
    }
    for(unsigned i=0;i<COUNT;i++){
        const Site *s=&sites[i];
        volatile u64 *page=(volatile u64 *)(uintptr_t)s->pa;
        const volatile u64 *src=(const volatile u64 *)(uintptr_t)(s->pc&~4095u);
        for(unsigned j=0;j<512;j++)page[j]=src[j];
        volatile u32 *p=(volatile u32 *)((uintptr_t)page+(s->pc&4095));
        p[0]=0x58000050;p[1]=0xd61f0200;
        *(volatile u64 *)(p+2)=(u64)s->entry;
        for(unsigned j=0;j<4096;j+=64)clean(s->pa+j);
        volatile u64 *entry=leaf(s);
        *entry=s->pa|(*entry&4095ull);
        clean((uintptr_t)entry);
    }
}
void publish_icons(u32 on){
    if(on)stage();
    // Photo publisher already finalizes both roots. Keep the original
    // subsequent DGO and Main verification and publication sequence intact.
    photo_publish(on);
}
