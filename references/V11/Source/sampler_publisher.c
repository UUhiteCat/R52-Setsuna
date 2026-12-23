#include <stdint.h>
#include <stddef.h>
#include "sampler/sampler.h"
#include "sampler/publisher_inputs.h"
#include "timing/publisher.h"
#define S ((volatile SamplerState *)(uintptr_t)SAMPLER_STATE_ADDRESS)
#define T ((volatile const Og60TimingState *)(uintptr_t)OG60_TIMING_STATE_ADDRESS)
static uint32_t r32(uintptr_t a){return *(volatile const uint32_t *)a;}
static uint64_t r64(uintptr_t a){return *(volatile const uint64_t *)a;}
static void clean(uintptr_t a,unsigned n){
    for(uintptr_t p=a&~63ull;p<a+n;p+=64)__asm__ volatile("dc civac,%0"::"r"(p):"memory");
    __asm__ volatile("dsb sy":::"memory");
}
static uint32_t hash(uintptr_t a){uint32_t h=2166136261u;for(unsigned n=0;n<4096;n+=4)h=(h^r32(a+n))*16777619u;return h;}
static void publish(uint64_t value){
    uint64_t daif;__asm__ volatile("mrs %0,daif\n\tmsr daifset,#0xf":"=r"(daif)::"memory");
    *(volatile uint64_t *)(uintptr_t)SAMPLER_L3_LEAF=0;clean(SAMPLER_L3_LEAF,8);
    __asm__ volatile("dsb ishst\n\ttlbi vmalle1is\n\tdsb ish\n\tisb":::"memory");
    *(volatile uint64_t *)(uintptr_t)SAMPLER_L3_LEAF=value;clean(SAMPLER_L3_LEAF,8);
    __asm__ volatile("dsb ishst\n\ttlbi vmalle1is\n\tdsb ish\n\tisb\n\tmsr daif,%0"::"r"(daif):"memory");
}
static uint32_t fail(uint32_t reason){
    S->reason=reason;__atomic_store_n(&S->contract_valid,0,__ATOMIC_RELEASE);
    S->stage=0x80000000u|reason;clean(SAMPLER_STATE_ADDRESS,256);return reason;
}
__attribute__((section(".sampler.publisher.entry"),used))
uint32_t og60_sampler_publish(void){
    if(S->magic)return 20;
    for(unsigned n=0;n<256;n+=8)*(volatile uint64_t *)(uintptr_t)(SAMPLER_STATE_ADDRESS+n)=0;
    S->magic=SAMPLER_MAGIC;S->recipe=SAMPLER_RECIPE;S->stage=1;
    if(T->magic!=OG60_TIMING_MAGIC||T->main_status!=2||r32(0xe193bd10)!=16)return fail(1);
    if(r64(0xdffc7830)!=0x7c5003ull||r64(SAMPLER_L3_LEAF)!=(SAMPLER_NATIVE_PAGE|0x703ull))return fail(2);
    if(hash(SAMPLER_NATIVE_PAGE)!=SAMPLER_NATIVE_PAGE_HASH)return fail(3);
    for(unsigned n=0;n<4096;n+=8)*(volatile uint64_t *)(uintptr_t)(SAMPLER_SHADOW_PAGE+n)=r64(SAMPLER_NATIVE_PAGE+n);
    for(unsigned n=0;n<6;++n)*(volatile uint32_t *)(uintptr_t)(SAMPLER_SHADOW_PAGE+SAMPLER_HOOK_OFFSET+4*n)=sampler_patch24[n];
    for(unsigned n=0;n<2;++n)*(volatile uint32_t *)(uintptr_t)(SAMPLER_SHADOW_PAGE+SAMPLER_BRIDGE_OFFSET+4*n)=sampler_bridge_patch8[n];
    uint32_t expected=hash(SAMPLER_SHADOW_PAGE);clean(SAMPLER_SHADOW_PAGE,4096);clean(SAMPLER_CODE_PAGE,4096);
    __asm__ volatile("ic ialluis\n\tdsb ish\n\tisb":::"memory");
    S->stage=4;__atomic_store_n(&S->contract_valid,1,__ATOMIC_RELEASE);clean(SAMPLER_STATE_ADDRESS,256);
    publish(SAMPLER_SHADOW_PAGE|0x703ull);
    if(r64(SAMPLER_L3_LEAF)!=(SAMPLER_SHADOW_PAGE|0x703ull)||hash(SAMPLER_NATIVE_PAGE)!=expected){
        publish(SAMPLER_NATIVE_PAGE|0x703ull);
        __asm__ volatile("ic ialluis\n\tdsb ish\n\tisb":::"memory");return fail(4);
    }
    __asm__ volatile("ic ialluis\n\tdsb ish\n\tisb":::"memory");return 0;
}
