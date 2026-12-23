#include <stdint.h>
#include <stddef.h>
#include "standby_data.h"
#define FN __attribute__((section(".lowres.text")))
typedef struct {uint32_t magic,shape_calls,shape_applied,window_calls,window_applied,reject,cap,raw;} StandbyState;
volatile StandbyState standby_state __attribute__((section(".standby.state")));
static FN uint32_t rd(uintptr_t a){return *(volatile const uint32_t *)a;}
static FN uint64_t rq(uintptr_t a){return *(volatile const uint64_t *)a;}
FN void standby_reset(void){
 volatile uint32_t *p=(volatile uint32_t *)&standby_state;
 for(unsigned i=0;i<sizeof(standby_state)/4;i++)p[i]=0;
 standby_state.magic=0x4c524456u;
}
static FN uint32_t enabled(void){
 uint32_t m=rd(0x793008u);
 return rd(0x793000u)==0x4f474253u&&rd(0x793004u)==4u&&m>=2u&&m<=5u;
}
FN uintptr_t standby_choose_shape(uintptr_t original){
 standby_state.shape_calls++;standby_state.reject=1;
 if(!enabled()||original!=0xe2a93178u||rd(0x2db458u)!=2u)return original;
 uintptr_t base=rq(0x2db450u);if(!base)return original;
 uintptr_t ctx=base+2u*0xccu;
 uint32_t cap=rd(ctx+0x64),raw=rd(ctx+0x6c);
 standby_state.cap=cap;standby_state.raw=raw;standby_state.reject=2;
 if(cap!=64u||raw!=1u)return original;
 __asm__ volatile("dmb sy":::"memory");
 if(rq(0x2db450u)!=base||rd(0x2db458u)!=2u||rd(ctx+0x64)!=cap||rd(ctx+0x6c)!=raw)return original;
 standby_state.shape_applied++;standby_state.reject=0;
 return (uintptr_t)standby_shape;
}
FN uintptr_t standby_choose_windows(uintptr_t original){
 standby_state.window_calls++;
 /* Pair windows with this native initialization's latched shape. Native
  * initialization republishes its original shape for every other mode. */
 if(!enabled()||original!=0xe2a93a00u||rq(0x2edf20u)!=(uintptr_t)standby_shape)return original;
 standby_state.window_applied++;
 return (uintptr_t)standby_windows;
}
