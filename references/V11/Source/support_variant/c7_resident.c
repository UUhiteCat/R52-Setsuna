/* Isolated observer-linked C7-only diagnostic helper. No image/AF edits.
 * Call only at the existing first scoped Eva-init observation boundary.
 * Caller supplies the already-resolved cap/sensor/enabled values and a private
 * 4-byte-aligned36B state. The helper never reads cfg through a uint64 lvalue.
 */
#include <stdint.h>
#include <stddef.h>
typedef struct {
    uint32_t claim,magic,stage,reason,config_lo,config_hi,old_bytes,new_bytes,api_calls;
} C7State;
_Static_assert(sizeof(C7State)==36,"fits existing48B observer reservation");
static uint32_t r32(uintptr_t a){return *(volatile const uint32_t *)a;}
static uint32_t r8(uintptr_t a){return *(volatile const uint8_t *)a;}
static uint64_t cfg_pointer(void){
    /* The global pointer slot itself is8B aligned; split reads also avoid any
     * optimizer assumption about the eventual4B-aligned config object. */
    uint32_t lo=r32(0x21c2f0u),hi=r32(0x21c2f4u);
    return (uint64_t)lo|((uint64_t)hi<<32);
}
static int access_ok(uint64_t a,int write){
    uint64_t result;
    if(write)__asm__ volatile("at s1e1w,%1\n\tisb\n\tmrs %0,par_el1":"=r"(result):"r"(a):"memory");
    else __asm__ volatile("at s1e1r,%1\n\tisb\n\tmrs %0,par_el1":"=r"(result):"r"(a):"memory");
    return !(result&1u);
}
__attribute__((section(".c7helper"))) uint32_t s16_c7_level1_resident(uint32_t cap,uint32_t sensor,uint32_t enabled,volatile C7State *s){
    if(cap!=54u||sensor!=16u||enabled!=1u||!s)return 0;
    uint32_t expected=0;
    if(!__atomic_compare_exchange_n(&s->claim,&expected,1u,0,__ATOMIC_ACQ_REL,__ATOMIC_RELAXED))return 0;
    s->magic=0x43375331u;s->stage=1;
    uint64_t daif,par,el;
    __asm__ volatile("mrs %0,currentel":"=r"(el));
    if(el!=4u){s->reason=1;s->stage=2;return 1;}
    __asm__ volatile("mrs %0,daif\n\tmsr daifset,#0xf\n\tmrs %1,par_el1":"=r"(daif),"=r"(par)::"memory");
    uint32_t reason=0;uint64_t c=cfg_pointer();
    s->config_lo=(uint32_t)c;s->config_hi=(uint32_t)(c>>32);
    if(c<0x1000u||c>0x40000000u-0x400u||(c&3u)){reason=2;goto done;}
    uint64_t field=c+3u*0xc7u+0x70u;
    if(!access_ok(c+0x18,0)||!access_ok(field,0)||!access_ok(field+2,0)||!access_ok(field,1)){reason=3;goto done;}
    if(r32(c+0x18)!=1u){reason=4;goto done;}
    s->old_bytes=r8(field)|(r8(field+1)<<8)|(r8(field+2)<<16);
    if(cfg_pointer()!=c){reason=5;goto done;}
    ((void(*)(uint32_t,uint32_t))(uintptr_t)0xe053bf30u)(0xc7u,1u);
    s->api_calls++;
    s->new_bytes=r8(field)|(r8(field+1)<<8)|(r8(field+2)<<16);
    if(cfg_pointer()!=c || (s->new_bytes&255u)!=1u ||
       (s->old_bytes&0xffff00u)!=(s->new_bytes&0xffff00u))reason=6;
done:
    s->reason=reason;
    __asm__ volatile("msr par_el1,%0\n\tisb\n\tmsr daif,%1"::"r"(par),"r"(daif):"memory");
    __asm__ volatile("dmb sy":::"memory");s->stage=reason?2u:3u;return reason;
}
