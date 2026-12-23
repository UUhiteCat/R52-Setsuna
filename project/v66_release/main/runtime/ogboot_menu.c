#include "gui_projection.h"
/* FW132 OG menu port from the target-bound HQ runtime. Cropped from physically exercised Stage2 selector.
 * Native rate selection covers full-OG enable and RAW-entry fallback. */
#include "ogboot_menu.h"
#include "ogboot_rates.h"
/* Strong native provider may bind own GUI exclusion. Still no IO/reset here. */
__attribute__((weak)) void ogboot_menu_confirmed_gui(uint32_t value,uint32_t revision){(void)value;(void)revision;}
__attribute__((weak)) void ogboot_native111_gui_pump(void){}
__attribute__((weak)) void ogboot_normal_shutdown_gui(uintptr_t packet){(void)packet;}
__attribute__((weak)) void ogboot_native111_fio_init_done(void){}
typedef struct {uint32_t value,resource;const char *text;uint32_t icon,pad;} Option;
_Static_assert(sizeof(Option)==24,"native option ABI");
_Static_assert(sizeof(OGBOOTRow)==8,"native row ABI");
static const char caption_hq[]="HQ 4K50/60";
static const char caption_og[]="RAW比例设置";
static const uint32_t monitor_id = 0x48510003u;
enum { MONITOR_FEATURE=8, MONITOR_INDEX=240 };
static uint32_t feature(uint32_t id){
 if(id==OGBOOT_MENU_FUNC)return OGBOOT_HQ_BIT;
 if(id==OGBOOT_OG_MENU_FUNC)return OGBOOT_RAW_FEATURE;
 return id==monitor_id?MONITOR_FEATURE:0;
}
static const Option hq_options[2]={{0,0,"Off",0,0},{1,0,"On",0,0}};
static const Option raw_options[3]={{0,0,"17:9",0,0},{1,0,"3:2全采样",0,0},{2,0,"3:2纵向合并",0,0}};
static const Option monitor_options[]={
 {0,0,"Off",0,0},{1,0,"1.25x",0,0},{2,0,"1.33x",0,0},{3,0,"1.50x",0,0},
 {4,0,"1.60x",0,0},{5,0,"1.80x",0,0},{6,0,"2.00x",0,0}
};
static const char *caption(uint32_t id){
 if(id==monitor_id)return "Anamorphic de-squeeze";
 return id==OGBOOT_MENU_FUNC?caption_hq:caption_og;
}
static uint32_t menu_index(uint32_t id){
 if(id==monitor_id)return MONITOR_INDEX;
 return id==OGBOOT_MENU_FUNC?OGBOOT_GUI_INDEX:OGBOOT_OG_GUI_INDEX;
}
static unsigned selected_option(unsigned state,unsigned bit){
 if(bit==MONITOR_FEATURE)return state>>3;
 return bit==OGBOOT_RAW_FEATURE?ogboot_raw_mode(state):state&OGBOOT_HQ_BIT;
}
static uint32_t ready,seq,requested,revision,apply_seq,applied,applied_revision,applied_valid,sealed;
#define LOAD(p) __atomic_load_n(&(p),__ATOMIC_SEQ_CST)
#define STORE(p,v) __atomic_store_n(&(p),(v),__ATOMIC_SEQ_CST)
void ogboot_menu_init(uint32_t value){
 STORE(ready,0);STORE(seq,0);STORE(requested,ogboot_state_valid(value)?value:0);STORE(revision,0);
 STORE(apply_seq,0);STORE(applied,0);STORE(applied_revision,0);STORE(applied_valid,0);STORE(sealed,0);STORE(ready,1);
}
int ogboot_selection(OGBOOTSelection *out){
 if(!out||!LOAD(ready))return 0;
 uint32_t a=LOAD(seq),b=LOAD(apply_seq);if((a|b)&1u)return 0;
 uint32_t v=LOAD(requested),r=LOAD(revision),p=LOAD(applied),pr=LOAD(applied_revision),valid=LOAD(applied_valid),lock=LOAD(sealed);
 if(a!=LOAD(seq)||b!=LOAD(apply_seq))return 0;
 out->requested=v;out->revision=r;out->applied=p;out->applied_revision=pr;out->applied_valid=valid;out->sealed=lock;return 1;
}
static int request_mask(uint32_t value,uint32_t expected_revision,int check_revision){
 if(!ogboot_state_valid(value)||!LOAD(ready)||!__atomic_load_n(&ogboot_store.ready,__ATOMIC_ACQUIRE)||LOAD(sealed))return 0;
 uint32_t a=LOAD(seq),old=LOAD(requested),old_revision=LOAD(revision);
 if((a&1u)||(check_revision&&old_revision!=expected_revision))return 0;
 if(value==old)return 1;
 uint32_t mode=ogboot_raw_mode(value);
 if(mode!=ogboot_raw_mode(old)&&!ogboot_enable_admit(mode))return 0;
 if(!__atomic_compare_exchange_n(&seq,&a,a+1,0,__ATOMIC_SEQ_CST,__ATOMIC_SEQ_CST))return 0;
 uint32_t r=old_revision+1;
 STORE(requested,value);STORE(revision,r);STORE(seq,a+2);
 ogboot_confirmed(value,r);ogboot_menu_confirmed_gui(value,r);return 1;
}
int ogboot_request(uint32_t value){return request_mask(value,0,0);}
int ogboot_request_feature(uint32_t bit,uint32_t value){
 if(bit!=OGBOOT_HQ_BIT&&bit!=OGBOOT_RAW_FEATURE&&bit!=MONITOR_FEATURE)return 0;
 unsigned max=bit==MONITOR_FEATURE?6u:(bit==OGBOOT_RAW_FEATURE?2u:1u);
 if(value>max)return 0;
 OGBOOTSelection s;
 if(!ogboot_selection(&s))return 0;
 unsigned shift=bit==MONITOR_FEATURE?3u:(bit==OGBOOT_RAW_FEATURE?1u:0u);
 unsigned bits=bit==MONITOR_FEATURE?0x38u:(bit==OGBOOT_RAW_FEATURE?6u:1u);
 unsigned next=(s.requested&~bits)|(value<<shift);
 return request_mask(next,s.revision,1);
}
int ogboot_mark_applied(uint32_t value,uint32_t r){
 if(!ogboot_state_valid(value)||!LOAD(ready))return 0;
 uint32_t a=LOAD(apply_seq);STORE(apply_seq,a+1);
 STORE(applied,value);STORE(applied_revision,r);STORE(applied_valid,1);STORE(apply_seq,a+2);return 1;
}
int ogboot_pending(void){OGBOOTSelection s;return ogboot_selection(&s)?(!s.applied_valid||s.requested!=s.applied):-1;}
int ogboot_cancel_pending(void){OGBOOTSelection s;return ogboot_selection(&s)&&s.applied_valid?ogboot_request(s.applied):0;}
int ogboot_request_seal(uint32_t value,uint32_t r){
 if(!LOAD(ready)||LOAD(sealed))return 0;uint32_t a=LOAD(seq);
 if((a&1u)||LOAD(requested)!=value||LOAD(revision)!=r)return 0;
 if(!__atomic_compare_exchange_n(&seq,&a,a+1,0,__ATOMIC_SEQ_CST,__ATOMIC_SEQ_CST))return 0;
 STORE(sealed,1);STORE(seq,a+2);return 1;
}
void ogboot_request_unseal(void){STORE(sealed,0);}
int ogboot_menu_after_rows(uint32_t page,volatile OGBOOTRow rows[7]){
 if(!rows||!LOAD(ready))return 0;
 /* Page 5 has a spare row in both movie menus. The page signatures were
  * taken from the FW1.3.2 native row builder for each movie layout. */
 if(page==5){
  unsigned slot;
  if(rows[0].func==344&&rows[1].func==54)slot=2;
  else if(rows[0].func==54&&rows[1].func==300)slot=4;
  else return 0;
  if(rows[slot].func!=1&&rows[slot].func!=monitor_id)return 0;
  if(slot==4){
   if((rows[2].func!=1&&rows[2].func!=OGBOOT_MENU_FUNC)||
      (rows[3].func!=1&&rows[3].func!=OGBOOT_OG_MENU_FUNC))return 0;
   rows[2]=(OGBOOTRow){OGBOOT_MENU_FUNC,11,0};
   rows[3]=(OGBOOTRow){OGBOOT_OG_MENU_FUNC,12,0};
  }
  rows[slot]=(OGBOOTRow){monitor_id,(uint16_t)(9+slot),0};
 }else if(page==0){
  if(rows[0].func!=44||rows[1].func!=325||rows[2].func!=327||
     rows[3].func!=232||rows[4].func!=378||
     (rows[5].func!=1&&rows[5].func!=OGBOOT_MENU_FUNC)||
     (rows[6].func!=1&&rows[6].func!=OGBOOT_OG_MENU_FUNC))return 0;
  rows[5]=(OGBOOTRow){OGBOOT_MENU_FUNC,14,0};
  rows[6]=(OGBOOTRow){OGBOOT_OG_MENU_FUNC,15,0};
 }else return 0;
 return 1;
}
static void info(uintptr_t out,uint32_t id){
 volatile uint32_t *d=(volatile uint32_t *)out;
 d[0]=id;d[1]=7;d[2]=1;for(uint32_t i=3;i<8;i++)d[i]=0;
}
uint32_t ogboot_menu_dispatch(uint64_t site,uint32_t phase,OGBOOTFrame *f,const OGBOOTFrame *entry){
 if(site==0xe115df00&&phase==OGBOOT_AFTER_RETURN){ogboot_native111_fio_init_done();return OGBOOT_CONTINUE;}
 if(site==0xe06adc08&&phase==OGBOOT_ENTRY){if(f){
   unsigned mode=*(volatile const unsigned *)(uintptr_t)0x793018;
   if(mode)gui_monitor_waku_message(mode,(const void *)(uintptr_t)f->x[28],
       *(volatile const uintptr_t *)0x2559f0,0);
   ogboot_normal_shutdown_gui((uintptr_t)f->x[28]);
  }ogboot_native111_gui_pump();return OGBOOT_CONTINUE;}
 if(!f||!LOAD(ready))return OGBOOT_CONTINUE;
 if(site==0xe083a630){
  if(phase==OGBOOT_AFTER_RETURN&&entry)ogboot_menu_after_rows((uint32_t)entry->x[0],(volatile OGBOOTRow *)(uintptr_t)0x265140);
  return OGBOOT_CONTINUE;
 }
 if(phase!=OGBOOT_ENTRY)return OGBOOT_CONTINUE;
 uint32_t id=(uint32_t)f->x[0];
 switch(site){
  case 0xe08396b0:
   if(!feature(id))return 0;
   if(f->x[2]<32||!f->x[1]){f->result=1;return 1;}info((uintptr_t)f->x[1],id);f->result=0;return 1;
  case 0xe0839750:
   if(!feature(id))return 0;f->result=menu_index(id);return 1;
  case 0xe0839620:
   if(id!=OGBOOT_GUI_INDEX&&id!=OGBOOT_OG_GUI_INDEX&&id!=MONITOR_INDEX)return 0;
   if(f->x[2]<32||!f->x[1]){f->result=1;return 1;}
   info((uintptr_t)f->x[1],id==MONITOR_INDEX?monitor_id:(id==OGBOOT_GUI_INDEX?OGBOOT_MENU_FUNC:OGBOOT_OG_MENU_FUNC));f->result=0;return 1;
  case 0xe08397b0:if(!feature(id))return 0;f->result=1;return 1;
  case 0xe0837720:
   if(!feature((uint32_t)f->x[1]))return 0;f->result=(id==0||id==53)?6:3;return 1;
  case 0xe0837680:case 0xe08376e0:case 0xe0839d50:
   if(!feature(id))return 0;f->result=0;return 1;
  case 0xe0838620:
   if(!feature((uint32_t)f->x[2]))return 0;
   ((uint64_t(*)(uint64_t,uint16_t,const char*))0xe064d8d0)(f->x[0],(uint16_t)f->x[1],caption((uint32_t)f->x[2]));f->result=0;return 1;
  case 0xe083e240:{
   uint32_t bit=feature((uint32_t)f->x[2]);if(!bit)return 0;
   uint32_t value=LOAD(requested);
   uint32_t selected=selected_option(value,bit);
   ((uint64_t(*)(uint64_t,uint32_t,uint16_t))0xe064dd50)(f->x[0],(uint16_t)f->x[1],selected);f->result=0;return 1;
  }
  case 0xe088b9b0:
   if(!feature(id))return 0;
   if(!f->x[2]||!f->x[3]){f->result=0;return 1;}
   {const Option *options=id==monitor_id?monitor_options:(id==OGBOOT_OG_MENU_FUNC?raw_options:hq_options);
    *(const Option **)(uintptr_t)f->x[2]=options;
    *(uint32_t *)(uintptr_t)f->x[3]=id==monitor_id?7u:(id==OGBOOT_OG_MENU_FUNC?3u:2u);
    f->result=(uintptr_t)options;return 1;}
  case 0xe083ab40:
   if(!feature(id))return 0;
   f->result=!ogboot_request_feature(feature(id),(uint32_t)f->x[1]);return 1;
  default:return OGBOOT_CONTINUE;
 }
}
