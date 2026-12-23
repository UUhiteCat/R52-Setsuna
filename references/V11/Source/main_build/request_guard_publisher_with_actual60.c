#include <stdint.h>
extern uint32_t og60_timing_publish(void);
#include <stdint.h>
extern uint32_t s16_half_install(void);
/* Fixed-scope S16 experiment: guarded early-boot request-hook publication.
 * This is NOT a complete cross-mode fallback, and does not prove that every
 * earlier mode-descriptor lookup is after the request entry. No AF changes.
 */
#include <stdint.h>
#include <stddef.h>
#include "s16_guard_patches.h"
extern void proxy3_boot_start(void);
extern uint32_t fullheight_enabled(void);

typedef struct {
    uint32_t magic, recipe, stage, reason;
    uint64_t old_leaf[2], after_leaf[2];
    uint32_t prepared[2], published[2], rollback[2], padding[2];
} ImageGuardBootStatus;
#define BS ((volatile ImageGuardBootStatus *)(uintptr_t)0x7e3100u)
static const uint64_t native_page[2]={0xe0dbb000ull,0xe0dbc000ull};
static const uint64_t shadow_page[2]={0x7e1000ull,0x7e2000ull};
static const uint64_t leaf_address[2]={0x7c5dd8ull,0x7c5de0ull};
static const uint64_t entry_address[2]={0xe0dbb7acull,0xe0dbc1e8ull};

static uint64_t read64(uint64_t p){return *(volatile const uint64_t *)(uintptr_t)p;}
static uint32_t read32(uint64_t p){return *(volatile const uint32_t *)(uintptr_t)p;}
static void clean(uint64_t p,size_t n){
    for(uint64_t a=p&~63ull;a<p+n;a+=64)
        __asm__ volatile("dc civac,%0"::"r"(a):"memory");
    __asm__ volatile("dsb sy":::"memory");
}
static void flush_tlb(void){
    __asm__ volatile("dsb ishst\n\ttlbi vmalle1is\n\tdsb ish\n\tisb":::"memory");
}
static void publish(uint64_t entry,uint64_t value){
    uint64_t daif;
    __asm__ volatile("mrs %0,daif":"=r"(daif));
    __asm__ volatile("msr daifset,#0xf":::"memory");
    *(volatile uint64_t *)(uintptr_t)entry=0;clean(entry,8);flush_tlb();
    *(volatile uint64_t *)(uintptr_t)entry=value;clean(entry,8);flush_tlb();
    __asm__ volatile("msr daif,%0"::"r"(daif):"memory");
}
static int match(uint64_t address,const uint32_t *expected){
    for(unsigned i=0;i<6;i++)if(read32(address+4u*i)!=expected[i])return 0;
    return 1;
}
__attribute__((noreturn)) static void stop(uint32_t reason){
    BS->reason=reason;BS->stage=0x80000000u|reason;
    clean((uintptr_t)BS,sizeof(*BS));
    __asm__ volatile("msr daifset,#0xf\n\tdsb sy\n\tisb":::"memory");
    for(;;)__asm__ volatile("wfe":::"memory");
}
void s16_image_boot(void){
    /* Original initializer has already run once inside the inherited boot
     * wrapper; proxy3_boot_start invokes the inherited rawog_start exactly once. */
    for(unsigned n=0;n<512;n+=8)*(volatile uint64_t *)(uintptr_t)(0x7d5900u+n)=0;
    clean(0x7d5900u,512);clean(0x7d7000u,4096);clean(0x7c0d00u,0xb00);
    __asm__ volatile("ic ialluis\n\tdsb ish\n\tisb":::"memory");
    proxy3_boot_start();
    BS->magic=0x53314742u;BS->recipe=0x53313601u;BS->stage=1;BS->reason=0;
    if(!fullheight_enabled())stop(1);
    if(read64(0xdffc7830ull)!=0x7c5003ull)stop(2);
    /* The whole component state is zero before either entry can become live. */
    for(unsigned i=0;i<0x100/8;i++)*(volatile uint64_t *)(uintptr_t)(0x7e3000ull+8u*i)=0;
    clean(0x7e3000ull,0x100);
    const uint32_t *original[2]={s16_guard_native_prepare,s16_guard_native_reset};
    const uint32_t *patch[2]={s16_guard_patch_prepare,s16_guard_patch_reset};
    for(unsigned k=0;k<2;k++){
        BS->old_leaf[k]=read64(leaf_address[k]);
        if(BS->old_leaf[k]!=(native_page[k]|0x703ull))stop(3u+k);
        if(!match(entry_address[k],original[k]))stop(5u+k);
    }
    for(unsigned k=0;k<2;k++){
        for(unsigned i=0;i<512;i++)
            *(volatile uint64_t *)(uintptr_t)(shadow_page[k]+8u*i)=read64(native_page[k]+8u*i);
        uint64_t destination=shadow_page[k]+(entry_address[k]&0xfffull);
        for(unsigned i=0;i<6;i++)*(volatile uint32_t *)(uintptr_t)(destination+4u*i)=patch[k][i];
        for(unsigned i=0;i<1024;i++){
            uint64_t a=native_page[k]+4u*i;
            uint32_t expected=(a>=entry_address[k]&&a<entry_address[k]+24)?patch[k][(a-entry_address[k])/4]:read32(a);
            if(read32(shadow_page[k]+4u*i)!=expected)stop(7u+k);
        }
        clean(shadow_page[k],0x1000);BS->prepared[k]=1;
    }
    /* The component code occupies the inherited Main reservation. */
    clean(0x7e0000ull,0x1000);
    unsigned published=0;
    for(unsigned k=0;k<2;k++){
        publish(leaf_address[k],shadow_page[k]|0x703ull);
        BS->published[k]=1;published=k+1;
        BS->after_leaf[k]=read64(leaf_address[k]);
        if(BS->after_leaf[k]!=(shadow_page[k]|0x703ull)||!match(entry_address[k],patch[k])){
            uint32_t good=1;
            while(published){unsigned j=--published;publish(leaf_address[j],BS->old_leaf[j]);
                BS->rollback[j]=1;
                if(read64(leaf_address[j])!=BS->old_leaf[j]||!match(entry_address[j],original[j]))good=0;
            }
            stop(good?9u:10u);
        }
    }
    __asm__ volatile("ic ialluis\n\tdsb ish\n\tisb":::"memory");
    /* Publish forced lowres OFF only after the base and request guard. */
    {
        uint32_t (*install)(uint32_t (*)(void))=(void *)(uintptr_t)0x7e460cull;
        uint32_t result=install(fullheight_enabled);
        if(result)stop(0x100u|result);
    }
    /* S16 private Eva geometry plus bounded native-trace observation. */
    clean(0x7e8000ull,0x2000);clean(0x7eb000ull,0x2000);
    clean(0x7ea000ull,0x1000);
    __asm__ volatile("ic ialluis\n\tdsb ish\n\tisb":::"memory");
    {
        uint32_t (*install)(uint32_t (*)(void))=(void *)(uintptr_t)0x7eb460ull;
        uint32_t result=install(fullheight_enabled);
        if(result)stop(0x200u|result);
    }
    /* Complete iface4 S16 L4prime after inherited d1e layers. */
    clean(0x7f0000ull,0x2000);
    __asm__ volatile("ic ialluis\n\tdsb ish\n\tisb"::: "memory");
    {
        uint32_t (*install)(uint32_t (*)(void))=(void *)(uintptr_t)0x7f0800ull;
        uint32_t result=install(fullheight_enabled);
        if(result)stop(0x400u|result);
    }
    BS->stage=4;clean((uintptr_t)BS,sizeof(*BS));
    {uint32_t result=s16_half_install();if(result)stop(0x500u|result);}
    if(!og60_timing_publish())stop(0x600u);
    {uint32_t result=((uint32_t (*)(void))(uintptr_t)0x7d74c0u)();if(result)stop(0x700u|result);}
}
