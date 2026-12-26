/* FW132 vertical RAW/SRAW only. Preserve the C3 geometry ABI and guards. */
#include "../v69_og_breathing/fix.h"
_Static_assert(offsetof(EvaFixStatus,reserved)==0x34,"ROI floor counter offset");
volatile EvaFixStatus s16_eva_fix_status __attribute__((section(".eva.fix.state"),used));
typedef uint32_t (*Enabled)(void);
_Static_assert(sizeof(EvaFixStatus)<=0x100,"fixed status reservation");
static uint32_t rd32(uintptr_t a){return *(volatile const uint32_t *)a;}
static uint64_t rd64(uintptr_t a){return *(volatile const uint64_t *)a;}
static uint64_t finish(uint32_t status,uint32_t reason){
 volatile EvaFixStatus *s=&s16_eva_fix_status;
 s->last_reason=reason;s->last_status=status;
 if(status==EVA_FIX_PRIVATE_READY)__atomic_fetch_add(&s->applied,1,__ATOMIC_RELAXED);
 else if(status==EVA_FIX_REJECT)__atomic_fetch_add(&s->rejected,1,__ATOMIC_RELAXED);
 else __atomic_fetch_add(&s->bypassed,1,__ATOMIC_RELAXED);
 return ((uint64_t)reason<<32)|status;
}
__attribute__((section(".text.entry")))
uint64_t s16_eva_geometry_prepare_ex(uint32_t kind,uintptr_t frame,
 const uint16_t *original,uint16_t *private_output){
 volatile EvaFixStatus *s=&s16_eva_fix_status;
 s->magic=EVA_FIX_MAGIC;s->recipe=EVA_FIX_RECIPE;s->last_kind=kind;
 __atomic_fetch_add(&s->calls,1,__ATOMIC_RELAXED);
 if(kind!=1u&&kind!=2u)return finish(EVA_FIX_BYPASS,0);
 if(kind==1u)__atomic_fetch_add(&s->init_calls,1,__ATOMIC_RELAXED);
 else __atomic_fetch_add(&s->reparam_calls,1,__ATOMIC_RELAXED);
 /* Observer binding is installed and cleaned before its gateways go live.
  * No second publisher/bind window is introduced by this component. */
 if(rd32(0x7ef000u)!=0x4556414fu||rd32(0x7ef004u)!=1u)return finish(EVA_FIX_REJECT,1);
 Enabled enabled=(Enabled)(uintptr_t)rd64(0x7ef020u);
 if(!enabled)return finish(EVA_FIX_REJECT,1);
 if(!enabled()||rd32(0xe193bd10u)!=16u)return finish(EVA_FIX_BYPASS,0);
 if(!frame)return finish(EVA_FIX_REJECT,2);
 uint64_t job=rd64(frame);s->last_frame=frame;s->last_job=job;
 if(!job)return finish(EVA_FIX_REJECT,2);
 uint32_t cap=rd32((uintptr_t)job+0x460u);s->last_cap=cap;
 if(cap!=54u)return finish(EVA_FIX_BYPASS,0);
 uint32_t pprch=rd32((uintptr_t)job+0x4a0u);s->last_pprch=pprch;
 if(pprch!=1u&&pprch!=3u)return finish(EVA_FIX_REJECT,4);
 uintptr_t a=(uintptr_t)original,b=(uintptr_t)private_output;
 if(!a||!b)return finish(EVA_FIX_REJECT,3);
 if((b&15u)||a+16u<a||b+16u<b||(a<b+16u&&b<a+16u))return finish(EVA_FIX_REJECT,6);
 const uint16_t expected[8]={2056,1084,2048,1080,0,0,1152,608};
 uint16_t snap[8];
 for(unsigned i=0;i<8;i++){snap[i]=((volatile const uint16_t *)original)[i];s->original[i]=snap[i];}
 for(unsigned i=0;i<8;i++){
  if(i==2u||i==3u){
   if(!snap[i]||snap[i]>expected[i])return finish(EVA_FIX_REJECT,5);
  }else if(snap[i]!=expected[i])return finish(EVA_FIX_REJECT,5);
 }
 /* Per-request full valid ROI with two guard rows above/below. Native consumers
  * recompute centered ROI, independent X/Y ratios, phases and DMA shapes. */
 /* The native breathing calculation can reduce the valid ROI before this
  * callback. Convert its height into the same vertical-binned coordinate
  * space as initialization. Never change the producer or the movie crop.
  * Native EVA consumes even input rows. */
 snap[1]=684;
 snap[3]=(uint16_t)(((uint32_t)snap[3]*680u/1080u)&~1u);
 /* In the strong-crop regime a 608-line detector would have to enlarge
  * the vertical ROI. Give it at least 90% of each valid axis (round up
  * to multiples of four). At the floor the native centered start is
  * (106,36). Keep the other axis if it is already wider. The reserved
  * RAM word counts only protected calls, never controls the decision. */
 if(snap[3]<612u){
  snap[3]=612u;
  if(snap[2]<1844u)snap[2]=1844u;
  __atomic_fetch_add(&s->reserved,1u,__ATOMIC_RELAXED);
 }
 for(unsigned i=0;i<8;i++){((volatile uint16_t *)private_output)[i]=snap[i];s->private_geometry[i]=snap[i];}
 return finish(EVA_FIX_PRIVATE_READY,0);
}
__attribute__((section(".text.compat"),used,noinline))
uint32_t s16_eva_geometry_prepare(uint32_t kind,uintptr_t frame,
 const uint16_t *original,uint16_t *private_output){
 return (uint32_t)s16_eva_geometry_prepare_ex(kind,frame,original,private_output);
}
