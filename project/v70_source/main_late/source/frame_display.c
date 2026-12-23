#include <stdint.h>
#include <stddef.h>
#define FN __attribute__((section(".frame_display.text")))
#define DATA __attribute__((section(".frame_display.rodata"),aligned(16)))
typedef struct {
 uint32_t magic,calls,applied,reject,last_cap,last_raw,last_aspect,last_mode;
 uint64_t last_context,last_original;
 uint32_t old_input_h,old_output_h,new_input_h,new_output_h;
 uint32_t applied_cap,applied_raw,applied_mode,admission;
 uint64_t caller_lr;
} FrameDisplayState;
volatile FrameDisplayState frame_display_state __attribute__((section(".frame_display.state")));
FN void lowres_frame_reset(void){
 volatile uint32_t *p=(volatile uint32_t *)&frame_display_state;
 for(unsigned i=0;i<sizeof(frame_display_state)/4;i++)p[i]=0;
 frame_display_state.magic=0x4c52464du;
}
static const uint32_t expected_record[12] DATA={1024,682,1024,682,1024,540,1024,540,0,0,0,71};
static const uint32_t fullheight_record[12] DATA={1024,682,1024,682,1024,680,1024,680,0,0,0,1};
static FN uint32_t rd(uintptr_t a){return *(volatile const uint32_t *)a;}
extern uint32_t lowres_frame_source_ready(void);
FN uintptr_t lowres_frame_choose_record(uintptr_t original,uintptr_t context,uintptr_t caller_lr){
 volatile FrameDisplayState *s=&frame_display_state;
 s->magic=0x4c52464du;s->calls++;s->reject=1;s->last_original=original;s->last_context=context;
 s->caller_lr=caller_lr;s->admission=0;
 uint32_t mask=rd(0x793008);
 if(rd(0x793000)!=0x4f474253u||rd(0x793004)!=4u||mask<2u||mask>5u)return original;
 s->reject=2;
 if(!context||(context&3u)||original!=0x1181e0u)return original;
 uint32_t cap=rd(context+0x64),raw=rd(context+0x6c),aspect=rd(context+0x1c),mode=rd(context);
 s->last_cap=cap;s->last_raw=raw;s->last_aspect=aspect;s->last_mode=mode;s->reject=3;
 /* Scope to the context used by this native FrameInfo constructor itself.
  * Do not replace it with the asynchronously changing indexed-mode cache. */
 if(raw!=1u||aspect!=12u||mode!=1u)return original;
 if(cap==64u)s->admission=1;
 else if(cap==54u&&lowres_frame_source_ready())s->admission=2;
 else return original;
 s->reject=4;
 for(unsigned i=0;i<12;i++)if(rd(original+4*i)!=expected_record[i])return original;
 s->old_input_h=rd(original+20);s->old_output_h=rd(original+28);
 __asm__ volatile("dmb sy":::"memory");
 if(rd(context+0x64)!=cap||rd(context+0x6c)!=raw||rd(context+0x1c)!=aspect||rd(context)!=mode){s->reject=5;return original;}
 s->applied++;s->reject=0;s->new_input_h=680;s->new_output_h=680;
 s->applied_cap=cap;s->applied_raw=raw;s->applied_mode=mode;
 return (uintptr_t)fullheight_record;
}
