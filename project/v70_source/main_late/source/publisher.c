#include <stdint.h>
#include <stddef.h>
typedef struct {uint64_t block,slot,old_desc,new_table;uint32_t old_hash,hashes[3];} Root;
typedef struct {uint64_t va,pa,source;uint32_t hash,native_hash;} Page;
typedef struct {uint64_t va,pa;uint32_t hashes[2],menu,vertical_shared;} HqPage;
typedef struct {uint64_t va,pa;uint32_t hashes[2],native_hash;} VerticalPage;
typedef struct {uint64_t address;uint32_t old_value,new_value;} VerticalRam;
typedef struct {uintptr_t address;uint32_t bytes;} ZeroRange;
typedef struct {uint64_t address,value;} Check;
typedef struct {uint32_t magic,stage,reject,installed;} Status;
__attribute__((section(".status"),used)) volatile Status union_status;
__attribute__((section(".adopt"),used)) volatile Status adoption_status;
static uint32_t active_mask;
static uint32_t raw_mode(void){return active_mask>>1;}
#define S ((volatile uint32_t *)0x793000)
#define CHECK ((volatile Check *)0x793200)
#include "inputs.h"
extern uint32_t ogboot_image_boot_value(const uint8_t *,uint32_t,uint32_t,uint32_t *);
extern uint32_t ogboot_start_service(void);
extern void ogboot_native111_fio_init_done(void);
static uint64_t rq(uint64_t a){return *(volatile const uint64_t *)(uintptr_t)a;}
static uint32_t hash(uint64_t a,uint32_t n){uint32_t h=2166136261u;for(unsigned i=0;i<n;i+=4){h^=*(volatile const uint32_t *)(uintptr_t)(a+i);h*=16777619u;}return h;}
static void clean(uint64_t a,uint32_t n){for(uint64_t p=a&~63ull;p<a+n;p+=64)__asm__ volatile("dc civac,%0"::"r"(p):"memory");__asm__ volatile("dsb sy":::"memory");}
static void flush(void){__asm__ volatile("dsb ishst\ntlbi vmalle1is\ndsb ish\nisb\nic ialluis\ndsb ish\nisb":::"memory");}
static int cpu(void){uint64_t el;__asm__ volatile("mrs %0,currentel":"=r"(el));return el==4&&rq(0xdffc8218)==0xdffc7003;}
static int base(void){
 for(unsigned i=0;i<ROOT_COUNT;i++){
  if(rq(roots[i].slot)!=roots[i].old_desc)return 0;
  if((roots[i].old_desc&3)==3&&hash(roots[i].old_desc&~4095ull,4096)!=roots[i].old_hash)return 0;
 }
 for(unsigned i=0;i<HQ_COUNT;i++)if(hash(hq[i].pa,4096)!=hq[i].hashes[active_mask&1]||hash(hq[i].va,4096)!=hq[i].hashes[active_mask&1])return 0;
 for(unsigned i=0;i<OG_COUNT;i++)if(hash(og[i].va,4096)!=og[i].native_hash)return 0;
 if(raw_mode()==2)for(unsigned i=0;i<VERTICAL_COUNT;i++){
  uint32_t expected=vertical[i].native_hash;
  for(unsigned j=0;j<HQ_COUNT;j++)if(hq[j].va==vertical[i].va)expected=hq[j].hashes[active_mask&1];
  if(hash(vertical[i].va,4096)!=expected)return 0;
 }
 return *(volatile uint32_t *)0x443400==(active_mask&1);
}
static const Page recognition_page={0xe1558000,0x73d000,0,0x00993c06u,0xc475a15fu};
static const uint32_t recognition_tables[]={0,0,0};
static __attribute__((section(".recognition_boot"),noinline)) int prepared(void){for(unsigned i=0;i<ROOT_COUNT;i++)if(hash(roots[i].new_table,4096)!=((active_mask&1u)&&roots[i].block==0xe1400000?recognition_tables[raw_mode()]:roots[i].hashes[raw_mode()]))return 0;return 1;}
static int installed(void){
 if(!prepared())return 0;
 for(unsigned i=0;i<ROOT_COUNT;i++)if(rq(roots[i].slot)!=(roots[i].new_table|3))return 0;
 for(unsigned i=0;i<HQ_COUNT;i++)if(!hq[i].menu){
  if(hash(hq[i].pa,4096)!=hq[i].hashes[active_mask&1])return 0;
  if(!(raw_mode()==2&&hq[i].vertical_shared)&&hash(hq[i].va,4096)!=hq[i].hashes[active_mask&1])return 0;
 }
 for(unsigned i=0;i<MENU_COUNT;i++)if(hash(menu[i].va,4096)!=menu[i].hash||hash(menu[i].pa,4096)!=menu[i].hash)return 0;
 if(active_mask&2)for(unsigned i=0;i<OG_COUNT;i++)if(hash(og[i].va,4096)!=og[i].hash||hash(og[i].pa,4096)!=og[i].hash)return 0;
 if(raw_mode()==2)for(unsigned i=0;i<VERTICAL_COUNT;i++)if(hash(vertical[i].va,4096)!=vertical[i].hashes[active_mask&1]||hash(vertical[i].pa,4096)!=vertical[i].hashes[active_mask&1])return 0;
 return 1;
}
static void copy_page(const Page *p){for(unsigned i=0;i<512;i++)((volatile uint64_t *)p->pa)[i]=rq(p->source+8*i);clean(p->pa,4096);}
static void map_page(const Page *p){for(unsigned i=0;i<ROOT_COUNT;i++)if((p->va&~0x1fffffull)==roots[i].block)*(volatile uint64_t *)(roots[i].new_table+((p->va-roots[i].block)>>12)*8)=p->pa|0x703;}
static int vertical_prepare(void){
 for(unsigned i=0;i<C2_GUARD_BINDING_COUNT;i++)if(*(volatile uint32_t *)c2_guard_bindings[i].address!=c2_guard_bindings[i].old_value)return 0;
 for(unsigned i=0;i<VERTICAL_RAM_COUNT;i++)if(*(volatile uint32_t *)vertical_ram[i].address!=vertical_ram[i].old_value)return 0;
 for(unsigned t=0;t<2;t++)for(unsigned i=0;i<3;i++)if(*(volatile uint32_t *)(sampler_trampoline_addresses[t]+4*i)!=sampler_before[i])return 0;
 for(unsigned i=0;i<VERTICAL_RAM_COUNT;i++){*(volatile uint32_t *)vertical_ram[i].address=vertical_ram[i].new_value;clean(vertical_ram[i].address,4);}
 for(unsigned i=0;i<C2_GUARD_BINDING_COUNT;i++){*(volatile uint32_t *)c2_guard_bindings[i].address=c2_guard_bindings[i].new_value;clean(c2_guard_bindings[i].address,4);}
 for(unsigned t=0;t<2;t++){for(unsigned i=0;i<3;i++)*(volatile uint32_t *)(sampler_trampoline_addresses[t]+4*i)=sampler_after[i];clean(sampler_trampoline_addresses[t],12);}
 return 1;
}
static void vertical_restore(void){
 for(unsigned i=0;i<C2_GUARD_BINDING_COUNT;i++){*(volatile uint32_t *)c2_guard_bindings[i].address=c2_guard_bindings[i].old_value;clean(c2_guard_bindings[i].address,4);}
 for(unsigned i=0;i<VERTICAL_RAM_COUNT;i++){*(volatile uint32_t *)vertical_ram[i].address=vertical_ram[i].old_value;clean(vertical_ram[i].address,4);}
 for(unsigned t=0;t<2;t++){for(unsigned i=0;i<3;i++)*(volatile uint32_t *)(sampler_trampoline_addresses[t]+4*i)=sampler_before[i];clean(sampler_trampoline_addresses[t],12);}
}
static void replace_roots(int on){
 for(unsigned i=0;i<ROOT_COUNT;i++){*(volatile uint64_t *)roots[i].slot=0;clean(roots[i].slot,8);}flush();
 for(unsigned i=0;i<ROOT_COUNT;i++){*(volatile uint64_t *)roots[i].slot=on?(roots[i].new_table|3):roots[i].old_desc;clean(roots[i].slot,8);}flush();
}
/* Original runtime status ABIs. Stage4 represents verified Main publication,
 * not sensor/AF success or S1 acknowledgement. No old publisher is rerun. */
typedef struct {
 uint32_t magic,version,stage,reject;
 uint64_t el,t0,t1,tcr,sc,mair,daif,l1;
 uint64_t before[4],after[4];
 uint32_t edits_n[4],edits_ok[4],sample_before[4],sample_after[4],rolled[4];
 uint32_t failed,reserved;
} CoreStatus;
typedef struct {
 uint32_t magic,recipe,stage,reject,calls,applied,reason,last_cap;
 uint32_t device,key,w,h;uint64_t cc_before,cc_after;uint32_t index_before,index_after;
} PreviewStatus;
typedef struct {
 uint32_t magic,recipe,stage,reject,checked,applied,failed,rolled;
 uint64_t before,after;uint32_t pages,words,reserved[2];
} AfStatus;
typedef struct {uint32_t magic,recipe,stage,reject,mask,deferred,calls,rollback_checks;} MemoryStatus;
_Static_assert(sizeof(CoreStatus)==232,"core status ABI");
_Static_assert(sizeof(PreviewStatus)==72,"preview status ABI");
_Static_assert(sizeof(AfStatus)==64,"AF status ABI");
_Static_assert(sizeof(MemoryStatus)==32,"memory status ABI");
#define CORE ((volatile CoreStatus *)(uintptr_t)0x7c4000)
#define PREVIEW ((volatile PreviewStatus *)(uintptr_t)0x7d5000)
#define AF ((volatile AfStatus *)(uintptr_t)0x7e3000)
#define MEMORY ((volatile MemoryStatus *)(uintptr_t)0x7f6000)
static void zero(uintptr_t a,uint32_t bytes){for(uint32_t i=0;i<bytes;i+=4)*(volatile uint32_t *)(a+i)=0;clean(a,bytes);}
static void clean_statuses(void){clean(0x7c4000,sizeof(*CORE));clean(0x7d5000,sizeof(*PREVIEW));clean(0x7e3000,sizeof(*AF));clean(0x7f6000,sizeof(*MEMORY));}
static int adopt_finish(uint32_t stage,uint32_t reject,int result){adoption_status.reject=reject;__asm__ volatile("dmb sy":::"memory");adoption_status.stage=stage;clean((uintptr_t)&adoption_status,sizeof(adoption_status));return result;}
int og_hq_union_adopt(void){
 if(adoption_status.magic)return -1;
 adoption_status.magic=0x55414431;adoption_status.stage=1;adoption_status.reject=0;adoption_status.installed=0;
 if(union_status.magic!=0x554f4731||union_status.stage!=4||union_status.reject||union_status.installed!=1||!cpu()||!installed())return adopt_finish(2,1,-1);
 /* Whole pristine runtime + installed shadow images binds all code, pair
  * metadata, statuses, trace buffers and resource BSS. An active or stale
  * resource context is rejected before any component state is touched. */
 if(hash(0x7c0000,0x40000)!=OG_PRE_ADOPTION_HASH)return adopt_finish(2,2,-1);
 uint64_t mask;__asm__ volatile("mrs %0,daif\n\tmsr daifset,#15":"=r"(mask)::"memory");
 if(!installed()||hash(0x7c0000,0x40000)!=OG_PRE_ADOPTION_HASH){__asm__ volatile("msr daif,%0"::"r"(mask):"memory");return adopt_finish(2,4,-1);}
 for(unsigned i=0;i<ZERO_COUNT;i++)zero(zero_ranges[i].address,zero_ranges[i].bytes);
 zero(0x7c4000,sizeof(*CORE));zero(0x7d5000,sizeof(*PREVIEW));zero(0x7e3000,sizeof(*AF));zero(0x7f6000,sizeof(*MEMORY));
 CORE->magic=0x474f4152;CORE->version=158;CORE->stage=3;CORE->reserved=0x554e494f;
 CORE->el=4;CORE->t0=0xdffc8200;CORE->t1=0xdffc8000;CORE->tcr=0x1b527351e;
 __asm__ volatile("mrs %0,sctlr_el1":"=r"(CORE->sc));
 CORE->mair=0x4080c44ff;CORE->daif=mask;CORE->l1=0xdffc7003;
 for(unsigned i=0;i<4;i++){
  const Root *r=&roots[core_roots[i]];
  CORE->before[i]=r->old_desc;CORE->after[i]=rq(r->slot);
  CORE->edits_n[i]=core_edit_counts[i];CORE->edits_ok[i]=core_edit_counts[i];
 }
 PREVIEW->magic=0x334d5850;PREVIEW->recipe=0x50583202;PREVIEW->stage=3;PREVIEW->w=2048;PREVIEW->h=1360;
 AF->magic=0x36464144;AF->recipe=0x50584106;AF->stage=3;AF->checked=3;AF->applied=3;
 AF->pages=1;AF->words=3;AF->before=roots[AF_ROOT_INDEX].old_desc;AF->after=rq(roots[AF_ROOT_INDEX].slot);AF->reserved[0]=0x554e494f;
 MEMORY->magic=0x50464152;MEMORY->recipe=0x50584619;MEMORY->stage=3;
 MEMORY->mask=31;MEMORY->deferred=1;MEMORY->calls=1;
 clean_statuses();
 if(!installed()){
  /* No consumer is allowed before this serialized boot transaction returns.
   * Do not withdraw live resources: none was acquired by this component. */
  zero(0x7c4000,sizeof(*CORE));zero(0x7d5000,sizeof(*PREVIEW));zero(0x7e3000,sizeof(*AF));zero(0x7f6000,sizeof(*MEMORY));
  __asm__ volatile("msr daif,%0"::"r"(mask):"memory");return adopt_finish(2,8,-1);
 }
 __asm__ volatile("dmb sy":::"memory");CORE->stage=4;PREVIEW->stage=4;AF->stage=4;MEMORY->stage=4;
 clean_statuses();adoption_status.installed=1;
 __asm__ volatile("msr daif,%0"::"r"(mask):"memory");return adopt_finish(4,0,1);
}


static int fail(uint32_t code){union_status.reject|=code;union_status.stage=2;S[1]=2;S[4]=code;clean(0x74b000,32);clean(0x793000,32);return 0;}
int combined_main_install(void){
 if(union_status.magic||S[0])return 0;
 union_status.magic=0x554f4731;union_status.stage=1;S[0]=0x4f474253;S[1]=1;
 uint32_t generation=0;active_mask=ogboot_image_boot_value((const uint8_t *)0x793100,0x52474801,0x148000,&generation);S[2]=active_mask;S[3]=generation;
 if(!cpu()||!base())return fail(1);
 if(hash(0x7c0000,0x40000)!=(raw_mode()==2?vertical_runtime_hashes[active_mask&1]:OG_RUNTIME_HASH))return fail(2);
 for(unsigned i=0;i<OG_COUNT;i++)if(hash(og[i].source,4096)!=og[i].hash)return fail(4);
 for(unsigned i=0;i<MENU_COUNT;i++)if(hash(menu[i].source,4096)!=menu[i].hash)return fail(8);
 for(unsigned i=0;i<ROOT_COUNT;i++)for(unsigned j=0;j<512;j++)((volatile uint64_t *)roots[i].new_table)[j]=(roots[i].old_desc&3)==3?rq((roots[i].old_desc&~4095ull)+8*j):(roots[i].block+4096ull*j+0x703);
 if(active_mask&2)for(unsigned i=0;i<OG_COUNT;i++){copy_page(&og[i]);map_page(&og[i]);}
 if(raw_mode()==2)for(unsigned i=0;i<VERTICAL_COUNT;i++){
  Page page={vertical[i].va,vertical[i].pa,0,0,0};map_page(&page);
 }
 for(unsigned i=0;i<MENU_COUNT;i++){copy_page(&menu[i]);map_page(&menu[i]);}
 if(active_mask&1u){
  if(hash(recognition_page.va,4096)!=recognition_page.native_hash ||
     hash(recognition_page.pa,4096)!=recognition_page.hash)return fail(8);
  map_page(&recognition_page);
 }
 for(unsigned i=0;i<ROOT_COUNT;i++)clean(roots[i].new_table,4096);
 if(!base()||!prepared())return fail(16);
 uint64_t saved;__asm__ volatile("mrs %0,daif\nmsr daifset,#15":"=r"(saved)::"memory");
 if(raw_mode()==2&&!vertical_prepare()){__asm__ volatile("msr daif,%0"::"r"(saved):"memory");return fail(64);}
 replace_roots(1);int good=installed();
 if(good){union_status.stage=4;union_status.installed=1;if(active_mask&2)good=og_hq_union_adopt()==1;}
 if(!good){replace_roots(0);if(raw_mode()==2)vertical_restore();union_status.installed=0;__asm__ volatile("msr daif,%0"::"r"(saved):"memory");return fail(32);}
 for(unsigned i=0;i<4;i++){const Root *r=&roots[menu_root_indices[i]];CHECK[i]=(Check){r->slot,r->new_table|3};}
 for(unsigned i=0;i<MENU_COUNT;i++)for(unsigned j=0;j<ROOT_COUNT;j++)if((menu[i].va&~0x1fffffull)==roots[j].block)CHECK[4+i]=(Check){roots[j].new_table+((menu[i].va-roots[j].block)>>12)*8,menu[i].pa|0x703};
 S[1]=4;clean(0x793000,0x300);__asm__ volatile("msr daif,%0"::"r"(saved):"memory");
 /* If the pre-existing early hook observed FIO init, transfer that witnessed
  * readiness; otherwise the common hook will observe the later event. */
 if(((uint32_t(*)(void))HQ_FIO_READY)())ogboot_native111_fio_init_done();
 S[5]=ogboot_start_service();clean(0x793000,32);return 1;
}
void combined_boot_assert(void){
 uint64_t task=((uint64_t(*)(void))0xe0518b30)();
 ((void(*)(uint64_t,uint64_t,const char *,uint32_t))0xe145048c)(task,0,"OG HQ Main install",0xc01);
 for(;;)__asm__ volatile("wfe");
}
