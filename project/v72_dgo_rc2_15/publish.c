/* Extend the already prepared V7.0 page tables inside its existing boot
 * publication call. The original IRQ exclusion and TLB/I-cache maintenance
 * publish these leaves too; this module adds no barrier or wait. */
#include <stdint.h>
#include <stddef.h>
#include "publish_inputs.h"
typedef struct {uint64_t block,slot,old_desc,new_table;uint32_t old_hash,hashes[3];} Root;
static uint32_t fnv(const volatile uint32_t *p,uint32_t n){
    uint32_t h=2166136261u;for(uint32_t i=0;i<n/4;i++)h=(h^p[i])*16777619u;return h;
}
static void clean_lines(uintptr_t p,uint32_t n){
    uintptr_t end=p+n;p&=~(uintptr_t)63;
    while(p<end){__asm__ volatile("dc civac,%0"::"r"(p):"memory");p+=64;}
}
void photo_publish(uint32_t on){
    if(!on)return;
    Root *roots=(Root *)0x772ad0;
    uint32_t mask=*(volatile uint32_t *)0x793008,raw=(mask>>1)&3,hq=mask&1;
    for(uint32_t i=0;i<PHOTO_PAGE_COUNT;i++){
        const PhotoPage *page=&photo_pages[i];
        Root *root=&roots[page->root];
        volatile uint64_t *leaf=(volatile uint64_t *)(root->new_table+((page->va&0x1fffff)>>12)*8);
        uintptr_t input=(uintptr_t)(*leaf&~4095ull);
        volatile uint64_t *dest=(volatile uint64_t *)page->pa;
        for(uint32_t j=0;j<512;j++)dest[j]=((volatile uint64_t *)input)[j];
        for(uint32_t j=0;j<PHOTO_PATCH_COUNT;j++)if((photo_patches[j].va&~4095u)==page->va){
            uint32_t *p=(uint32_t *)(page->pa+(photo_patches[j].va&4095));
            p[0]=0x58000050;p[1]=0xd61f0200;*(uint64_t *)(p+2)=photo_patches[j].target;
        }
        *leaf=page->pa|0x703;
        clean_lines(page->pa,4096);clean_lines((uintptr_t)leaf,8);
        if(page->va==0xe0625000){
            /* Keep the existing HQ physical-page check valid as well as the
             * active virtual view. Both views retain every inherited edit. */
            uintptr_t hq_pa=*(uint64_t *)(PHOTO_HQ_META+8);
            for(uint32_t j=0;j<PHOTO_PATCH_COUNT;j++)if((photo_patches[j].va&~4095u)==page->va){
                uint32_t *p=(uint32_t *)(hq_pa+(photo_patches[j].va&4095));
                p[0]=0x58000050;p[1]=0xd61f0200;*(uint64_t *)(p+2)=photo_patches[j].target;
            }
            clean_lines(hq_pa,4096);
            *(uint32_t *)(uintptr_t)(PHOTO_HQ_META+16+4*hq)=fnv((const volatile uint32_t *)hq_pa,4096);
            if(raw==2){
                *(uint64_t *)(PHOTO_VERTICAL_META+8)=page->pa;
                *(uint32_t *)(uintptr_t)(PHOTO_VERTICAL_META+16+4*hq)=fnv((const volatile uint32_t *)page->pa,4096);
            }
        }
    }
    for(uint32_t i=0;i<12;i++){
        /* The native menu action introduces an E080 root leaf as well.
         * Update exactly the roots touched by this package, not a stale
         * hard-coded two-root list inherited from the flat menu version. */
        for(uint32_t j=0;j<PHOTO_PAGE_COUNT;j++)if(photo_pages[j].root==i){
            roots[i].hashes[raw]=fnv((const volatile uint32_t *)(uintptr_t)roots[i].new_table,4096);break;
        }
    }
    /* Existing replace_roots() executes its first DSB after this returns. */
}
