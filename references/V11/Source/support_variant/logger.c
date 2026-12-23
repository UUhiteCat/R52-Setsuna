#include "eva_support.h"
typedef void (*NativeLog)(uint32_t,uint32_t,const char *,...);
static uint32_t rd(uint64_t p){return *(volatile const uint32_t *)(uintptr_t)p;}
static uint64_t rq(uint64_t p){return *(volatile const uint64_t *)(uintptr_t)p;}
/* The native config is only 4-byte aligned. Never form a uint64_t cfg lvalue. */
static uint64_t rq4(uint64_t p){uint32_t lo=rd(p);uint32_t hi=rd(p+4);return (uint64_t)lo|((uint64_t)hi<<32);}
static int normal(uint64_t p,uint64_t n){return p>=0x1000 && n && p<=0x40000000ull-n;}
static int probe(uint64_t p){uint64_t par;__asm__ volatile("at s1e1r,%1\n\tisb\n\tmrs %0,par_el1":"=r"(par):"r"(p):"memory");return !(par&1);}
static uint32_t ready(void){
 volatile EvaSupportState *s=&eva_support_state;
 s->log_attempts++;uint32_t why=1;
 if(s->magic!=0x45565350 || s->recipe!=0x53314501 || s->stage!=4 || s->published_mask!=7 || !s->feature)goto reject;
 if(!((EvaFeatureEnabled)(uintptr_t)s->feature)())goto reject;
 uint64_t el;__asm__ volatile("mrs %0,currentel":"=r"(el));if(el!=4){why=2;goto reject;}
 uint64_t c=rq(0x21c2f0);s->log_config=c;
 if(!normal(c,0x380)||(c&3)){why=3;goto reject;}
 uint64_t saved;__asm__ volatile("mrs %0,par_el1":"=r"(saved));
 uint32_t ok=0;
 if(!probe(c+0x18)||!probe(c+0x20)||!probe(c+0x3f)||!probe(c+0x70+3*0xc7)){why=4;goto restore;}
 if(!rd(c+0x18)||*(volatile const uint8_t *)(uintptr_t)(c+0x70+3*0xc7)>5){why=5;goto restore;}
 uint32_t core=((uint32_t (*)(void))(uintptr_t)0xe147d6f0ull)();
 if(core>3){why=6;goto restore;}
 uint64_t ring=rq4(c+0x20+8ull*core);s->log_ring=ring;
 if(!normal(ring,0x14)||(ring&3)||!probe(ring)||!probe(ring+0x13)){why=7;goto restore;}
 if(rd(ring)!=0x4157554b || !rd(ring+0x10) || rq(0x21c2f0)!=c){why=8;goto restore;}
 ok=1;
restore:
 __asm__ volatile("msr par_el1,%0\n\tisb"::"r"(saved):"memory");
 if(ok){s->log_last_reason=0;return 1;}
reject:
 s->log_last_reason=why;s->log_rejects++;return 0;
}
uint32_t eva_log_u32(uint32_t event,uint32_t group,uint32_t a,uint32_t b,uint32_t c,uint32_t d){
 if(!ready())return 0;
 ((NativeLog)(uintptr_t)0xe053b650ull)(0xc7u,5u,"ED %x %x %x %x %x %x",event,group,a,b,c,d);
 eva_support_state.log_calls++;return 1;
}
uint32_t eva_log_begin(uint32_t seq,uint32_t kind,uint32_t words){
 if(!ready())return 0;
 ((NativeLog)(uintptr_t)0xe053b650ull)(0xc7u,5u,"EB %x %x %x",seq,kind,words);
 eva_support_state.log_calls++;return 1;
}
uint32_t eva_log_end(uint32_t seq,uint32_t words,uint32_t fnv32){
 if(!ready())return 0;
 ((NativeLog)(uintptr_t)0xe053b650ull)(0xc7u,5u,"EE %x %x %x",seq,words,fnv32);
 eva_support_state.log_calls++;return 1;
}
uint32_t eva_log_u64(uint32_t event,uint32_t group,uint64_t a,uint64_t b,uint64_t c,uint64_t d){
 if(!ready())return 0;
 ((NativeLog)(uintptr_t)0xe053b650ull)(0xc7u,5u,"Q%x/%x %llx %llx %llx %llx",event,group,a,b,c,d);
 eva_support_state.log_calls++;return 1;
}
