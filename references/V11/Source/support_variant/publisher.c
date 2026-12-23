#include <stddef.h>
#include "eva_support.h"
#include "publisher_inputs.h"
__attribute__((section(".eva_support.state"),used)) volatile EvaSupportState eva_support_state;
#define S eva_support_state
#define PARENT 0xdffc7818ull
#define TABLE 0x7de000ull
static uint32_t rd(uint64_t p){return *(volatile const uint32_t *)(uintptr_t)p;}
static uint64_t rq(uint64_t p){return *(volatile const uint64_t *)(uintptr_t)p;}
static void clean(uint64_t p,size_t n){for(uint64_t a=p&~63ull;a<p+n;a+=64)__asm__ volatile("dc civac,%0"::"r"(a):"memory");__asm__ volatile("dsb sy":::"memory");}
static void sync_code(void){__asm__ volatile("ic ialluis\n\tdsb ish\n\tisb":::"memory");}
static void publish(uint64_t p,uint64_t v){
 uint64_t daif;__asm__ volatile("mrs %0,daif\n\tmsr daifset,#0xf":"=r"(daif)::"memory");
 *(volatile uint64_t *)(uintptr_t)p=0;clean(p,8);
 __asm__ volatile("dsb ishst\n\ttlbi vmalle1is\n\tdsb ish\n\tisb":::"memory");
 *(volatile uint64_t *)(uintptr_t)p=v;clean(p,8);
 __asm__ volatile("dsb ishst\n\ttlbi vmalle1is\n\tdsb ish\n\tisb":::"memory");
 __asm__ volatile("msr daif,%0"::"r"(daif):"memory");
}
static uint64_t page_leaf(unsigned p){return p==3?0x7c5cc8ull:TABLE+8ull*pages[p].index;}
static uint32_t hash(uint64_t p,uint32_t n){uint32_t h=2166136261u;for(uint32_t i=0;i<n;i+=4){h^=rd(p+i);h*=16777619u;}return h;}
static int table_matches(uint32_t mask){
 if(rq(PARENT)!=(TABLE|3))return 0;
 for(unsigned i=0;i<512;i++){
  uint64_t want=(0xe0600000ull+4096ull*i)|0x703ull;
  if(i==0x31)want=0x7df703ull; /* Existing ToneMap length page: preserve. */
  for(unsigned p=0;p<3;p++)if(i==pages[p].index && (mask&(1u<<p)))want=pages[p].shadow|0x703;
  if(rq(TABLE+8ull*i)!=want)return 0;
 }return rq(page_leaf(3))==((mask&8u)?(pages[3].shadow|0x703ull):(pages[3].native|0x703ull));
}
static int pages_match(uint32_t mask){for(unsigned p=0;p<4;p++)if(hash(pages[p].native,4096)!=((mask&(1u<<p))?pages[p].patched_hash:pages[p].native_hash))return 0;return 1;}
static uint32_t fail(uint32_t r){S.reason=r;S.stage=0x80000000u|r;clean((uintptr_t)&S,sizeof(S));return r;}
uint32_t s16_eva_observer_install(EvaFeatureEnabled enabled){
 if(S.magic)return 20; /* Single early-boot installation; no destructive reentry. */
 S.magic=0x45565350;S.recipe=0x53314501;S.stage=1;S.install_calls=1;S.feature=(uintptr_t)enabled;
 uint64_t el;__asm__ volatile("mrs %0,currentel":"=r"(el));
 if(el!=4||!enabled||!enabled())return fail(1);
 uint64_t t0,t1;__asm__ volatile("mrs %0,ttbr0_el1\n\tmrs %1,ttbr1_el1":"=r"(t0),"=r"(t1));
 if(t0!=0xdffc8200ull||t1!=0xdffc8000ull)return fail(2);
 if(rq(0xdffc8218ull)!=0xdffc7003ull || rq(0xdffc7830ull)!=0x7c5003ull || rq(PARENT)!=(TABLE|3))return fail(2);
 S.parent=rq(PARENT);
 if(!table_matches(0))return fail(3);
 if(!pages_match(0))return fail(4);
 if(hash(0x7e8000ull,OBSERVER_CODE_BYTES)!=OBSERVER_CODE_HASH)return fail(10);
 if(hash(0x7ea000ull,FIX_CODE_BYTES)!=FIX_CODE_HASH)return fail(12);
 for(unsigned h=0;h<HOOK_COUNT;h++)for(unsigned i=0;i<6;i++)if(rd(hooks[h].site+4u*i)!=hooks[h].native[i])return fail(5);
 for(unsigned i=0;i<0x1000/8;i++)*(volatile uint64_t *)(uintptr_t)(0x7ef000ull+8u*i)=0;
 clean(0x7ef000,0x1000);
 clean(0x7e8000,0x3000);clean(0x7eb000,0x2000);sync_code();
 /* Binding only publishes copied-scalar logger callbacks; it must not log. */
 uint32_t (*bind)(uintptr_t,uintptr_t,uintptr_t,EvaFeatureEnabled)=(void *)(uintptr_t)OBSERVER_BIND_ADDRESS;
 if(bind((uintptr_t)&eva_log_u32,(uintptr_t)&eva_log_begin,(uintptr_t)&eva_log_end,enabled))return fail(11);
 clean(0x7ef000,0x1000);
 for(unsigned p=0;p<4;p++){
  if(p<3)S.old_leaf[p]=rq(page_leaf(p));
  for(unsigned i=0;i<512;i++)*(volatile uint64_t *)(uintptr_t)(pages[p].shadow+8ull*i)=rq(pages[p].native+8ull*i);
 }
 for(unsigned h=0;h<HOOK_COUNT;h++)for(unsigned p=0;p<4;p++)if((hooks[h].site&~4095ull)==pages[p].native)
  for(unsigned i=0;i<6;i++)*(volatile uint32_t *)(uintptr_t)(pages[p].shadow+(hooks[h].site&4095)+4u*i)=hooks[h].patch[i];
 for(unsigned p=0;p<4;p++){if(hash(pages[p].shadow,4096)!=pages[p].patched_hash)return fail(6);clean(pages[p].shadow,4096);}
 clean(0x7e8000,0x3000);clean(0x7eb000,0x2000);
 S.stage=2;clean((uintptr_t)&S,sizeof(S));
 if(!table_matches(0)||!pages_match(0))return fail(7);
 unsigned count=0;uint32_t good=1;
 for(unsigned p=0;p<4;p++){
  publish(page_leaf(p),pages[p].shadow|0x703);S.published_mask|=1u<<p;count=p+1;
  if(p<3)S.after_leaf[p]=rq(page_leaf(p));
  if(!table_matches(S.published_mask)||!pages_match(S.published_mask)){good=0;break;}
 }
 if(good && S.published_mask==15 && table_matches(15) && pages_match(15)){
  sync_code();S.stage=4;clean((uintptr_t)&S,sizeof(S));return 0;
 }
 S.stage=3; /* Never report success while rollback is pending. */
 while(count){unsigned p=--count;publish(page_leaf(p),(p<3?S.old_leaf[p]:(pages[p].native|0x703ull)));S.rollback_mask|=1u<<p;S.published_mask&=~(1u<<p);}
 sync_code();return fail(table_matches(0)&&pages_match(0)?8:9);
}
_Static_assert(sizeof(EvaSupportState)==128,"fixed support state ABI");
