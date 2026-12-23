/* Target-only native parameter construction plus RAM notification registration.
 * No save/commit/writeback APIs. Diagnostic values are volatile RAM only. */
#include <stdint.h>
#include <stddef.h>
typedef uint32_t (*Enabled)(void);
typedef struct {
 uint32_t magic,recipe,calls,completed,stage,cap,sensor,iface;
 uint32_t source_before[3],configured_after[4];
 uint32_t start_calls,notify_calls,notification_seen,hook_installs,hook_conflicts,last_reason,source_match;
 uint32_t first_source[3],first_configured[4],flags;
 uint64_t slot_observed;
} State;
_Static_assert(sizeof(State)==128,"reserved diagnostic size");
#define S (*(volatile State *)(uintptr_t)0x7ef300u)
#define SLOT ((volatile uint64_t *)(uintptr_t)0x28ba90u)
#define MAGIC 0x53314348u
extern void s16_chase_notify_entry(void);
static __attribute__((always_inline)) inline uint32_t rd(uintptr_t a){return *(volatile const uint32_t *)a;}
static __attribute__((section(".chase.text"))) uint32_t admitted(void){
 if(rd(0x7ef000)!=0x4556414fu||rd(0x7ef004)!=1u||rd(0x7f1f08)!=4u)return 0;
 if(rd(0x22d3d4u)!=54u||rd(0x289550u)!=16u)return 0;
 Enabled enabled=*(Enabled volatile *)(uintptr_t)0x7ef020u;
 return enabled&&enabled();
}
static __attribute__((section(".chase.text"))) void apply(uint32_t reason){
 S.magic=MAGIC;S.recipe=0x53314302u;S.calls++;S.stage=1;
 S.cap=54;S.sensor=16;S.iface=4;S.last_reason=reason;
 if(reason==1)S.start_calls++;else S.notify_calls++;
 S.source_before[0]=rd(0xd246b238u);
 S.source_before[1]=rd(0xd246b240u);
 S.source_before[2]=rd(0xd246b248u);
 uint16_t params[5]={0,0,0,0,0};
 ((void(*)(const void *))(uintptr_t)0xe14d0820u)((const void *)(uintptr_t)0xe191f110u);
 S.stage=2;
 ((void(*)(uint32_t,const void *))(uintptr_t)0xe14d0780u)(0x41u,params);
 S.configured_after[0]=rd(0xd24a1424u);
 S.configured_after[1]=rd(0xd24a1444u);
 S.configured_after[2]=rd(0xd24a144cu);
 S.configured_after[3]=rd(0xd24a1450u);
 S.source_match=(S.configured_after[2]==S.source_before[0]&&
                S.configured_after[3]==(S.source_before[1]|(S.source_before[2]<<16)));
 if(!(S.flags&1u)){
  for(unsigned i=0;i<3;i++)S.first_source[i]=S.source_before[i];
  for(unsigned i=0;i<4;i++)S.first_configured[i]=S.configured_after[i];
  S.flags|=1u;
 }
 S.completed++;S.stage=3;
}
__attribute__((section(".chase.text")))
uint32_t s16_native_chase_try(uint32_t iface){
 if(iface!=4u||!admitted())return 0;
 S.magic=MAGIC;S.recipe=0x53314302u;
 uint64_t ours=(uintptr_t)&s16_chase_notify_entry;
 uint64_t expected=0xe0dbe044u;
 uint64_t actual=__atomic_load_n(SLOT,__ATOMIC_ACQUIRE);S.slot_observed=actual;
 if(actual!=ours){
  if(!__atomic_compare_exchange_n(SLOT,&expected,ours,0,__ATOMIC_RELEASE,__ATOMIC_RELAXED)){
   S.hook_conflicts++;S.stage=0x80000001u;S.slot_observed=expected;return 0;
  }
  S.hook_installs++;S.slot_observed=ours;
 }
 S.flags|=2u;
 apply(1);return 1;
}
__attribute__((section(".chase.text")))
uint32_t s16_native_chase_stop(uint32_t iface){
 if(iface==4u&&S.magic==MAGIC){
  ((void(*)(void))(uintptr_t)0x7eacf0u)();
  S.flags&=~2u;
  uint64_t expected=(uintptr_t)&s16_chase_notify_entry;
  (void)__atomic_compare_exchange_n(SLOT,&expected,0xe0dbe044u,0,__ATOMIC_RELEASE,__ATOMIC_RELAXED);
 }
 return 0; /* Always continue the original stop function. */
}
__attribute__((section(".chase.text")))
void s16_chase_notify_after(void){
 if(S.magic==MAGIC)S.notification_seen++;
 if(!(S.flags&2u)||!admitted())return;
 apply(2);
}
