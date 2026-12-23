#include <stdint.h>
#include <stddef.h>
#include "sm14_fullheight_data.h"
#include "processed_hlayer_profiles.h"
#include "lowres_native.h"
#include "lowres_stream_profiles.h"
#define FN __attribute__((section(".lowres.text")))
#define DATA __attribute__((section(".lowres.rodata"),aligned(16)))
#define STATE __attribute__((section(".lowres.state")))
typedef struct { uint32_t magic,stage,error,select_calls,selected,rect_calls,rect_applied,last_cap;
 uint32_t stream_calls,stream_selected,stream_pprch,stream_selector,stream_type,effective_cap,effective_raw,rect_reject;
} State;
volatile State lowres_state STATE;
uint64_t lowres_old_view_entries[2] STATE;
uint64_t lowres_old_length_entries[7] STATE;
extern void lowres_getter_entry(void),lowres_entry_regular(void),lowres_entry_cached(void);
extern void lowres_entry_alternate(void);
extern void lowres_frame_record_entry(void);
extern void lowres_frame_reset(void);
extern void standby_reset(void),standby_shape_entry(void),standby_windows_entry(void);
extern void postdev_reset(void),postdev_profile_entry(void);
extern void frame_crop_reset(void),frame_crop_entry(void);
extern void lowres_stream_getter_entry(void);
static const uintptr_t private_record[7] DATA = {
 (uintptr_t)sm14_primary,(uintptr_t)sm14_output,(uintptr_t)sm14_hlayer,
 (uintptr_t)sm14_tonemap,0,0xe2a8dd78u,0
};
static FN uint32_t rd(uintptr_t p){return *(volatile const uint32_t *)p;}
static FN uint64_t rq(uintptr_t p){return *(volatile const uint64_t *)p;}
static FN uint32_t enabled(void){
 uint32_t mask=rd(0x793008);
 return rd(0x793000)==0x4f474253u&&rd(0x793004)==4u&&mask>=2u&&mask<=5u;
}
static FN void clean(uintptr_t p,uint32_t n){
 for(uintptr_t a=p&~63ull;a<p+n;a+=64)__asm__ volatile("dc civac,%0"::"r"(a):"memory");
 __asm__ volatile("dsb sy":::"memory");
}
static FN void fence(void){__asm__ volatile("dmb sy":::"memory");}
static FN uintptr_t effective_context(void){
 if(rd(0x2db458)!=2u)return 0;
 uintptr_t base=rq(0x2db450);
 if(!base)return 0;
 uintptr_t ctx=base+2u*0xccu;
 lowres_state.effective_cap=rd(ctx+0x64);lowres_state.effective_raw=rd(ctx+0x6c);
 if(lowres_state.effective_cap!=64u||lowres_state.effective_raw!=1u)return 0;
 fence();
 return rq(0x2db450)==base&&rd(0x2db458)==2u?ctx:0;
}
FN uint32_t lowres_frame_source_ready(void){
 return enabled()&&effective_context()&&rd(0x2ee880u)==4u&&
        rq(0x2ed268u)==(uintptr_t)sm14_primary;
}
FN uintptr_t lowres_choose_stream(uintptr_t original,uint32_t selector,uint32_t pprch,uint32_t type){
 lowres_state.stream_calls++;lowres_state.stream_pprch=pprch;
 lowres_state.stream_selector=selector;lowres_state.stream_type=type;
 if(!enabled()||type!=0u||pprch!=4u||selector>1u)return original;
 uintptr_t ctx=effective_context();
 if(!ctx||original!=(selector?0xe2a968a8u:0xe2a968e0u))return original;
 fence();
 if(rd(ctx+0x64)!=64u||rd(ctx+0x6c)!=1u)return original;
 lowres_state.stream_selected++;
 return (uintptr_t)(selector?lowres_sub_stream_profile:lowres_main_stream_profile);
}
/* An inherited HQ getter validates the ORIGINAL caller LR and x19/x20.
 * Non-target calls must tail-enter it with that context, never call it from C.
 * For genuine SM14 RAW we may call the pure stock arithmetic by selector. */
extern uint64_t lowres_length0(void),lowres_length1(void),lowres_length2(void);
extern uint64_t lowres_length3(void),lowres_length4(void),lowres_length5(void),lowres_length6(void);
__attribute__((section(".length_dispatch")))
uint64_t lowres_try_length(unsigned index,uintptr_t frame_slots,uintptr_t scheduler,uintptr_t caller){
 static const uint32_t native[7] DATA={0xe062fa80u,0xe062fb40u,0xe062fc00u,0xe062fcc0u,0xe062fd70u,0xe062fe20u,0xe062fed0u};
 static const uint32_t before[7] DATA={69904u,17802u,90u,3914624u,552960u,138240u,3914624u};
 static const uint32_t after[7] DATA={87894u,22188u,108u,4922064u,696320u,174080u,3914624u};
 if(index>=7u||rd(0x102460u)!=4u||!enabled()||!effective_context())return 0;
 /* A new HQ Job can arrive before the old lowres globals are withdrawn.
  * Defer to the inherited per-Job predicate in exactly its original caller
  * scope; do not let stale SM14 globals take priority over a valid HQ Job. */
 if(index<3u&&caller==0xe060e874u+8u*index&&frame_slots&&scheduler){
  uint32_t alternate=rd(scheduler+0x20u)&&!rd(scheduler+0x6cu);
  uint32_t slot=*(volatile const uint8_t *)(frame_slots+(alternate?0x4bu:0x48u));
  uintptr_t job=rq(frame_slots+((uintptr_t)slot+6u)*8u);
  if(((uint32_t(*)(uintptr_t))0x443500u)(job))return 0;
 }
 uint64_t result=((uint64_t(*)(uint32_t))(uintptr_t)native[index])(4u);
 return result==before[index]?after[index]:0;
}
FN uintptr_t lowres_choose_record(uintptr_t result){
 lowres_state.select_calls++;
 if(!enabled()||!result||rq(result)!=0xe2a8d968u||rd(0x2db458)!=2u)return result;
 uintptr_t base=rq(0x2db450),context=base+2u*0xccu;
 if(!base||rd(context+0x64)!=64u||rd(context+0x6c)!=1u)return result;
 fence();
 if(rq(0x2db450)!=base||rd(0x2db458)!=2u||rd(context+0x64)!=64u||rd(context+0x6c)!=1u)return result;
 /* Native getter owns this volatile pipeline pointer. Each subsequent native
  * getter call republishes its native record before this scoped selection. */
 *(volatile uintptr_t *)result=(uintptr_t)private_record;
 lowres_state.selected++;fence();return result;
}
FN void lowres_rect_prepare(uint32_t *rect,uint32_t aspect,uintptr_t sp,uint32_t offset){
 lowres_state.rect_calls++;
 lowres_state.rect_reject=1;
 if(!enabled()||(uintptr_t)rect!=sp+offset||(offset!=0x38u&&offset!=0x48u&&offset!=0x58u))return;
 uintptr_t effective=effective_context();
 lowres_state.rect_reject=3;
 if(!effective)return;
 uint32_t read=rd(0x2db43c),write=rd(0x2db440);
 uintptr_t base=rq(0x2db448);
 lowres_state.rect_reject=4;
 if(!base||read>=10u||write>=10u||read==write)return;
 const volatile uint32_t *ctx=(const volatile uint32_t *)(base+read*0xccu);
 uint32_t cap=ctx[0x64/4],raw=ctx[0x6c/4];lowres_state.last_cap=cap;
 /* CC retains the recording request during a native lowres transition;
  * the indexed context is the applied capture64 video pipeline. */
 lowres_state.rect_reject=5;
 if(raw!=1u)return;
 uint32_t c1=((uint32_t(*)(void))0xe0c8b280u)();
 uint32_t c2=((uint32_t(*)(void))0xe0c8b3f0u)();
 uint32_t device=((uint32_t(*)(uint32_t))0xe0c8b680u)(aspect);
 fence();
 lowres_state.rect_reject=6;
 if(rd(0x2db43c)!=read||rq(0x2db448)!=base||ctx[0x64/4]!=cap||ctx[0x6c/4]!=raw||
    effective_context()!=effective||c1!=4u||c2!=1u)return;
 static const uint32_t before[3][6] DATA={{1024,682,0,71,1024,540},{1600,1200,0,111,1600,844},{1600,1200,96,229,1408,742}};
 unsigned k=device==0u?0u:device==4u?1u:device==7u?2u:3u;
 lowres_state.rect_reject=7;
 if(k==3u)return;
 lowres_state.rect_reject=8;
 /* The first rectangle is the image viewport. The original clipping
  * rectangles following it delimit the central recognition area. */
 for(unsigned i=0;i<6u;i++)if(rect[i]!=before[k][i])return;
 rect[3]=k==0u?1u:k==1u?0u:130u;
 rect[5]=k==0u?680u:k==1u?1066u:940u;
 lowres_state.rect_applied++;
 lowres_state.rect_reject=0;
}
static FN uintptr_t pte(uintptr_t va){
 uint64_t root=rq(0xdffc7800u+((va-0xe0000000u)>>21)*8u);
 if((root&3u)!=3u)return 0;
 uintptr_t table=root&0x0000fffffffff000ull;
 if(table<0x740000u||table>=0x74d000u)return 0;
 return table+((va&0x1fffffu)>>12)*8u;
}
static FN void publish(uintptr_t slot,uint64_t value){
 *(volatile uint64_t *)slot=0;clean(slot,8);
 __asm__ volatile("dsb ishst\ntlbi vmalle1is\ndsb ish\nisb":::"memory");
 *(volatile uint64_t *)slot=value;clean(slot,8);
 __asm__ volatile("dsb ishst\ntlbi vmalle1is\ndsb ish\nisb":::"memory");
}
static FN void view_patch(uintptr_t at,uintptr_t target){
 volatile uint32_t *p=(volatile uint32_t *)at;
 p[0]=0xa9bf47f0u;p[1]=0xd2800010u|((target&65535u)<<5);
 p[2]=0xf2a00010u|(((target>>16)&65535u)<<5);p[3]=0xd61f0200u;
}
uint32_t lowres_install(void){
 lowres_state=(State){.magic=0x4c523332u,.stage=1};
 lowres_frame_reset();
 standby_reset();
 postdev_reset();
 frame_crop_reset();
 if(!enabled()){lowres_state.stage=4;return 1;}
 unsigned page_count=(rd(0x793008u)>>1)==2u?10u:9u;
 uintptr_t slots[10]={pte(0xe150f000u),pte(0xe0c8c000u),pte(0xe1522000u),pte(0xe0625000u),pte(0xe1700000u),pte(0xe062b000u),pte(0xe1519000u),pte(0xe151c000u),pte(0xe062e000u),pte(0xe14b3000u)};
 for(unsigned i=0;i<page_count;i++)if(!slots[i]){lowres_state.error=1;return 0;}
 for(unsigned i=0;i<6;i++)if(rd(0xe150f3dcu+4*i)!=native_getter_call[i]){lowres_state.error=2;return 0;}
 for(unsigned i=0;i<6;i++)if(rd(0xe1522a30u+4*i)!=native_stream_getter[i]){lowres_state.error=5;return 0;}
 uintptr_t sites[2]={0xe0c8c07cu,0xe0c8c178u};
 for(unsigned i=0;i<2;i++){
  uint32_t a=rd(sites[i]+4),b=rd(sites[i]+8);
  if(rd(sites[i])!=0xa9bf47f0u||(a&0xffe0001fu)!=0xd2800010u||
     (b&0xffe0001fu)!=0xf2a00010u||rd(sites[i]+12)!=0xd61f0200u){lowres_state.error=3;return 0;}
  lowres_old_view_entries[i]=((a>>5)&65535u)|((uint64_t)((b>>5)&65535u)<<16);
 }
 static const uintptr_t lengths[7] DATA={(uintptr_t)lowres_length0,(uintptr_t)lowres_length1,
  (uintptr_t)lowres_length2,(uintptr_t)lowres_length3,(uintptr_t)lowres_length4,
  (uintptr_t)lowres_length5,(uintptr_t)lowres_length6};
 static const uint32_t branches[7] DATA={0x140029dau,0x14002a06u,0x14002a32u,
  0x14002a5eu,0x14002a86u,0x14002aaeu,0x14002ad6u};
 static const uint32_t pool_offsets[7] DATA={0xb8u,0xc4u,0xdcu,0x244u,0x220u,0x22cu,0x268u};
 static const uint32_t pool_before[7] DATA={69952u,17600u,3914624u,3914624u,5570560u,5570560u,5529600u};
 static const uint32_t pool_after[7] DATA={87936u,22208u,4922112u,4922112u,7045120u,7045120u,6963200u};
 for(unsigned i=0;i<7;i++){
  uintptr_t a=0xe0625310u+i*16u;
  if(rd(a)==0xb08fd6e0u&&rd(a+4)==0xb9446000u&&rd(a+8)==branches[i]&&rd(a+12)==0xd503201fu)
   lowres_old_length_entries[i]=a+8u+((branches[i]&0x3ffffffu)<<2);
  else if(i<3u&&rd(a)==(0xd2800010u|((0x3800u+16u*i)<<5))&&rd(a+4)==0xf2a00890u&&rd(a+8)==0xd61f0200u&&rd(a+12)==0xd503201fu)
   lowres_old_length_entries[i]=0x443800u+16u*i;
  else {lowres_state.error=6;return 0;}
 }
 for(unsigned i=0;i<7;i++)if(rd(0xe1700000u+pool_offsets[i])!=pool_before[i]){lowres_state.error=7;return 0;}
 static const uint32_t alternate_before[4] DATA={0x910163e1u,0xd2800302u,0xd2823880u,0x8b0002a0u};
 for(unsigned i=0;i<4;i++)if(rd(0xe0c8c410u+4*i)!=alternate_before[i]){lowres_state.error=8;return 0;}
 static const uint32_t frame_before[4] DATA={0xaa1303e1u,0xaa1503e0u,0xa94153f3u,0xd2800602u};
 for(unsigned i=0;i<4;i++)if(rd(0xe062b088u+4*i)!=frame_before[i]){lowres_state.error=9;return 0;}
 static const uint32_t standby_before[8] DATA={0xd2c00020u,0xf9002be0u,0xd2800987u,0xd28009e6u,0x9103a002u,0x910103e1u,0x9101e005u,0x91048011u};
 for(unsigned i=0;i<4;i++)if(rd(0xe1519598u+4*i)!=standby_before[i]||rd(0xe15193acu+4*i)!=standby_before[i+4]){lowres_state.error=10;return 0;}
 static const uint32_t postdev_before[4] DATA={0xf9001260u,0xf9402800u,0x52a00021u,0xf9001e60u};
 for(unsigned i=0;i<4;i++)if(rd(0xe151c874u+4*i)!=postdev_before[i]){lowres_state.error=11;return 0;}
 static const uint32_t crop_before[4] DATA={0x29010261u,0xa94153f3u,0xa8c47bfdu,0xd65f03c0u};
 for(unsigned i=0;i<4;i++)if(rd(0xe062ec44u+4*i)!=crop_before[i]){lowres_state.error=12;return 0;}
 static const uint32_t draw_before[4] DATA = {0xa9bb7bfdu,0x910003fdu,0x29401023u,0x34000043u};
 if(page_count==10u)for(unsigned i=0;i<4;i++)if(rd(0xe14b3950u+4*i)!=draw_before[i]){lowres_state.error=13;return 0;}
 uint64_t old[10];for(unsigned i=0;i<page_count;i++)old[i]=rq(slots[i]);
 uintptr_t va[10]={0xe150f000u,0xe0c8c000u,0xe1522000u,0xe0625000u,0xe1700000u,0xe062b000u,0xe1519000u,0xe151c000u,0xe062e000u,0xe14b3000u},pa[10]={0x79b000u,0x79c000u,0x79d000u,0x79e000u,0x79f000u,0x74d000u,0x74e000u,0x74f000u,0x76c000u,0x73f000u};
 for(unsigned p=0;p<page_count;p++)for(unsigned i=0;i<512;i++)((volatile uint64_t *)pa[p])[i]=rq(va[p]+8*i);
 /* Keep the actual BL at E150F3DC intact. HQ sees its original LR
  * E150F3E0, then this post-return hook scopes only the SM14 RAW result. */
 volatile uint32_t *call=(volatile uint32_t *)0x79b3e0u;
 view_patch(0x79b3e0u,(uintptr_t)lowres_getter_entry);
 view_patch(0x79c07c,(uintptr_t)lowres_entry_regular);
 view_patch(0x79c178,(uintptr_t)lowres_entry_cached);
 view_patch(0x79c410,(uintptr_t)lowres_entry_alternate);
 view_patch(0x74d088,(uintptr_t)lowres_frame_record_entry);
 view_patch(0x74e598,(uintptr_t)standby_shape_entry);
 view_patch(0x74e3ac,(uintptr_t)standby_windows_entry);
 view_patch(0x74f874,(uintptr_t)postdev_profile_entry);
 view_patch(0x76cc44,(uintptr_t)frame_crop_entry);
 if(page_count==10u)view_patch(0x73f950u,0x73e000u);
 volatile uint32_t *stream=(volatile uint32_t *)0x79da30u;
 stream[0]=0xa9bf47f0u;stream[1]=0x58000070u;stream[2]=0xd61f0200u;stream[3]=0xd503201fu;
 *(volatile uint64_t *)(stream+4)=(uintptr_t)lowres_stream_getter_entry;
 for(unsigned i=0;i<7;i++){
  volatile uint32_t *p=(volatile uint32_t *)((uintptr_t)0x79e310u+16u*i);
  p[0]=0x58000050u;p[1]=0xd61f0200u;*(volatile uint64_t *)(p+2)=lengths[i];
 }
 /* Increase only native local resource-mode6 slot capacities. It is shared
  * with native processed preview; count/geometry/routing stay native there.
  * Reserve adequate space before allocation even if RAW is selected later. */
 for(unsigned i=0;i<7;i++)*(volatile uint32_t *)((uintptr_t)0x79f000u+pool_offsets[i])=pool_after[i];
 for(unsigned p=0;p<page_count;p++)clean(pa[p],4096);
 clean((uintptr_t)lowres_old_view_entries,16);
 clean((uintptr_t)lowres_old_length_entries,sizeof(lowres_old_length_entries));
 uint64_t daif;__asm__ volatile("mrs %0,daif\nmsr daifset,#15":"=r"(daif)::"memory");
 for(unsigned p=0;p<page_count;p++)publish(slots[p],(old[p]&~0x0000fffffffff000ull)|pa[p]);
 uint32_t good=rd(0xe150f3dc)==native_getter_call[0]&&rd(0xe150f3e0)==call[0]&&rd(0xe0c8c080)==rd(0x79c080)&&rd(0xe0c8c17c)==rd(0x79c17c)&&rd(0xe1522a30)==stream[0];
 good=good&&rd(0xe0625310u)==0x58000050u&&rd(0xe17000dcu)==4922112u;
 good=good&&rd(0xe062b088u)==rd(0x74d088u)&&rd(0xe062b08cu)==rd(0x74d08cu);
 good=good&&rd(0xe151959cu)==rd(0x74e59cu)&&rd(0xe15193b0u)==rd(0x74e3b0u);
 good=good&&rd(0xe151c874u)==rd(0x74f874u)&&rd(0xe151c878u)==rd(0x74f878u);
 good=good&&rd(0xe062ec44u)==rd(0x76cc44u)&&rd(0xe062ec48u)==rd(0x76cc48u);
 if(page_count==10u)for(unsigned i=0;i<4;i++)good=good&&rd(0xe14b3950u+4*i)==rd(0x73f950u+4*i);
 if(!good){for(unsigned p=0;p<page_count;p++)publish(slots[p],old[p]);lowres_state.error=4;}
 __asm__ volatile("ic ialluis\ndsb ish\nisb\nmsr daif,%0"::"r"(daif):"memory");
 lowres_state.stage=good?4u:2u;return good;
}
