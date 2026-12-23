/* FW111 MENU UI only. Cropped from physically exercised Stage2 selector.
 * No LUT/backend, image wait, Canon property write, Q or mode-change hooks. */
#include "hq60_menu.h"
/* Strong native provider may bind own GUI exclusion. Still no IO/reset here. */
__attribute__((weak)) void hq60_menu_confirmed_gui(uint32_t value,uint32_t revision){(void)value;(void)revision;}
__attribute__((weak)) void hq60_native111_gui_pump(void){}
__attribute__((weak)) void hq60_native111_fio_init_done(void){}
typedef struct {uint32_t value,resource;const char *text;uint32_t icon,pad;} Option;
_Static_assert(sizeof(Option)==24,"native option ABI");
_Static_assert(sizeof(HQ60Row)==8,"native row ABI");
static const char caption[]="HQ 4K50/60";
static const Option options[2]={{0,0,"Off",0,0},{1,0,"On",0,0}};
static uint32_t ready,seq,requested,revision,apply_seq,applied,applied_revision,applied_valid,sealed;
#define LOAD(p) __atomic_load_n(&(p),__ATOMIC_SEQ_CST)
#define STORE(p,v) __atomic_store_n(&(p),(v),__ATOMIC_SEQ_CST)
void hq60_menu_init(uint32_t value){
 STORE(ready,0);STORE(seq,0);STORE(requested,value==1);STORE(revision,0);
 STORE(apply_seq,0);STORE(applied,0);STORE(applied_revision,0);STORE(applied_valid,0);STORE(sealed,0);STORE(ready,1);
}
int hq60_selection(HQ60Selection *out){
 if(!out||!LOAD(ready))return 0;
 uint32_t a=LOAD(seq),b=LOAD(apply_seq);if((a|b)&1u)return 0;
 uint32_t v=LOAD(requested),r=LOAD(revision),p=LOAD(applied),pr=LOAD(applied_revision),valid=LOAD(applied_valid),lock=LOAD(sealed);
 if(a!=LOAD(seq)||b!=LOAD(apply_seq))return 0;
 out->requested=v;out->revision=r;out->applied=p;out->applied_revision=pr;out->applied_valid=valid;out->sealed=lock;return 1;
}
int hq60_request(uint32_t value){
 if(value>1||!LOAD(ready)||!__atomic_load_n(&hq60_store.ready,__ATOMIC_ACQUIRE)||LOAD(sealed))return 0;
 if(value==LOAD(requested))return 1;
 uint32_t a=LOAD(seq),r=LOAD(revision)+1;if((a&1u)||!__atomic_compare_exchange_n(&seq,&a,a+1,0,__ATOMIC_SEQ_CST,__ATOMIC_SEQ_CST))return 0;
 STORE(requested,value);STORE(revision,r);STORE(seq,a+2);
 hq60_confirmed(value,r);hq60_menu_confirmed_gui(value,r);return 1;
}
int hq60_mark_applied(uint32_t value,uint32_t r){
 if(value>1||!LOAD(ready))return 0;
 uint32_t a=LOAD(apply_seq);STORE(apply_seq,a+1);
 STORE(applied,value);STORE(applied_revision,r);STORE(applied_valid,1);STORE(apply_seq,a+2);return 1;
}
int hq60_pending(void){HQ60Selection s;return hq60_selection(&s)?(!s.applied_valid||s.requested!=s.applied):-1;}
int hq60_cancel_pending(void){HQ60Selection s;return hq60_selection(&s)&&s.applied_valid?hq60_request(s.applied):0;}
int hq60_request_seal(uint32_t value,uint32_t r){
 if(!LOAD(ready)||LOAD(sealed))return 0;uint32_t a=LOAD(seq);
 if((a&1u)||LOAD(requested)!=value||LOAD(revision)!=r)return 0;
 if(!__atomic_compare_exchange_n(&seq,&a,a+1,0,__ATOMIC_SEQ_CST,__ATOMIC_SEQ_CST))return 0;
 STORE(sealed,1);STORE(seq,a+2);return 1;
}
void hq60_request_unseal(void){STORE(sealed,0);}
int hq60_menu_after_rows(uint32_t page,volatile HQ60Row rows[7]){
 if(page||!rows||!LOAD(ready))return 0;
 /* Exact FW111 video page0 signatures; append into empty RAM slot only. */
 if(rows[0].func!=44||rows[1].func!=325||rows[2].func!=327)return 0;
 uint32_t slot;
 if(rows[3].func==232&&rows[4].func==378)slot=5; /* mode mask0x100 */
 else if(rows[3].func==45&&rows[4].func==383&&rows[5].func==400)slot=6; /*0x200*/
 else return 0;
 if(rows[slot].func==HQ60_MENU_FUNC)return 1;
 for(uint32_t i=slot;i<7;i++)if(rows[i].func!=1)return 0;
 rows[slot].widget=(uint16_t)(9+slot);rows[slot].func=HQ60_MENU_FUNC;return 1;
}
static void info(uintptr_t out){
 volatile uint32_t *d=(volatile uint32_t *)out;
 d[0]=HQ60_MENU_FUNC;d[1]=7;d[2]=1;for(uint32_t i=3;i<8;i++)d[i]=0;
}
uint32_t hq60_menu_dispatch(uint64_t site,uint32_t phase,HQ60Frame *f,const HQ60Frame *entry){
 if(site==0xe115df00&&phase==HQ60_AFTER_RETURN){hq60_native111_fio_init_done();return HQ60_CONTINUE;}
 if(site==0xe06adc08&&phase==HQ60_ENTRY){hq60_native111_gui_pump();return HQ60_CONTINUE;}
 if(!f||!LOAD(ready))return HQ60_CONTINUE;
 if(site==0xe083a630){
  if(phase==HQ60_AFTER_RETURN&&entry)hq60_menu_after_rows((uint32_t)entry->x[0],(volatile HQ60Row *)(uintptr_t)0x265140);
  return HQ60_CONTINUE;
 }
 if(phase!=HQ60_ENTRY)return HQ60_CONTINUE;
 uint32_t id=(uint32_t)f->x[0];
 switch(site){
  case 0xe08396b0:
   if(id!=HQ60_MENU_FUNC)return 0;
   if(f->x[2]<32||!f->x[1]){f->result=1;return 1;}info((uintptr_t)f->x[1]);f->result=0;return 1;
  case 0xe0839750:if(id!=HQ60_MENU_FUNC)return 0;f->result=HQ60_GUI_INDEX;return 1;
  case 0xe0839620:
   if(id!=HQ60_GUI_INDEX)return 0;
   if(f->x[2]<32||!f->x[1]){f->result=1;return 1;}info((uintptr_t)f->x[1]);f->result=0;return 1;
  case 0xe08397b0:if(id!=HQ60_MENU_FUNC)return 0;f->result=1;return 1;
  case 0xe0837720:
   if((uint32_t)f->x[1]!=HQ60_MENU_FUNC)return 0;f->result=(id==0||id==53)?6:3;return 1;
  case 0xe0837680:case 0xe08376e0:case 0xe0839d50:
   if(id!=HQ60_MENU_FUNC)return 0;f->result=0;return 1;
  case 0xe0838620:
   if((uint32_t)f->x[2]!=HQ60_MENU_FUNC)return 0;
   ((uint64_t(*)(uint64_t,uint16_t,const char*))(uintptr_t)0xe064d8d0)(f->x[0],(uint16_t)f->x[1],caption);f->result=0;return 1;
  case 0xe083e240:
   if((uint32_t)f->x[2]!=HQ60_MENU_FUNC)return 0;
   ((uint64_t(*)(uint64_t,uint32_t,uint16_t))(uintptr_t)0xe064dd50)(f->x[0],(uint16_t)f->x[1],(uint16_t)LOAD(requested));f->result=0;return 1;
  case 0xe088b9b0:
   if(id!=HQ60_MENU_FUNC)return 0;
   if(!f->x[2]||!f->x[3]){f->result=0;return 1;}
   *(const Option **)(uintptr_t)f->x[2]=options;*(uint32_t *)(uintptr_t)f->x[3]=2;f->result=(uintptr_t)options;return 1;
  case 0xe083ab40:
   if(id!=HQ60_MENU_FUNC)return 0;
   f->result=f->x[1]>1||!hq60_request((uint32_t)f->x[1]);return 1;
  default:return HQ60_CONTINUE;
 }
}
