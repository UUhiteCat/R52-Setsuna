#include <stdint.h>
#include <stddef.h>
#include "scoped_rect.h"

enum { RECIPE=0x53313601u, MAGIC=0x334d5850u };
typedef struct {uint32_t magic,recipe,expected_w,expected_h;uint8_t s1_sha256[32];} Proxy3Pair;
extern const Proxy3Pair proxy3_pair;
extern const uint32_t proxy3_patch_regular[6],proxy3_patch_cached[6];
#include "native_sites.h"
extern const uint32_t tm_patch_callsite[6],tm_patch_length0[6],tm_patch_length1[6],tm_patch_length2[6];
typedef struct {uint64_t va;uint32_t oldv,newv,kind,count;} CapacityEdit;
#include "capacity_edits.h"
typedef struct {
 uint32_t magic,recipe,stage,reject,calls,applied,reason,last_cap;
 uint32_t last_device,last_key,expected_w,expected_h;
 uint64_t cc_before,cc_after;uint32_t index_before,index_after;
} Proxy3Status;
__attribute__((section(".proxy3.state"),used)) volatile Proxy3Status proxy3_status;
#define S proxy3_status
#define L3_ENTRY (0x7c5000ull+0x8cull*8ull)
#define NATIVE_PAGE 0xe0c8c000ull
#define SHADOW_PAGE 0x7d8000ull
typedef struct {uint64_t native,shadow,entry,old_desc,new_desc;} ShadowLeaf;
static const ShadowLeaf leaf[6]={
 {0xe16fc000,0x7d9000,0x7ca7e0,0xe16fc703,0x7d9703},
 {0xe16fd000,0x7da000,0x7ca7e8,0xe16fd703,0x7da703},
 {0xe16fe000,0x7db000,0x7ca7f0,0xe16fe703,0x7db703},
 {0xe1513000,0x7dd000,0xdffc7850,0xe1400701,0x7dc003},
 {0xe0631000,0x7df000,0xdffc7818,0xe0600701,0x7de003},
 {0xe0c8c000,0x7d8000,0x7c5460,0xe0c8c703,0x7d8703}
};
static uint32_t rd32(uintptr_t p){return *(volatile const uint32_t *)p;}
static uint64_t rd64(uintptr_t p){return *(volatile const uint64_t *)p;}
static void barrier(void){__asm__ volatile("dmb sy" ::: "memory");}
static void clean(uintptr_t p,size_t n){
 for(uintptr_t q=p&~63ull;q<p+n;q+=64)__asm__ volatile("dc civac,%0"::"r"(q):"memory");
 __asm__ volatile("dsb sy":::"memory");
}
static void publish(uint64_t entry,uint64_t descriptor){
 uint64_t daif;__asm__ volatile("mrs %0,daif":"=r"(daif));
 __asm__ volatile("msr daifset,#0xf":::"memory");
 *(volatile uint64_t *)(uintptr_t)entry=0;clean(entry,8);
 __asm__ volatile("dsb ishst\n\ttlbi vmalle1is\n\tdsb ish\n\tisb":::"memory");
 *(volatile uint64_t *)(uintptr_t)entry=descriptor;clean(entry,8);
 __asm__ volatile("dsb ishst\n\ttlbi vmalle1is\n\tdsb ish\n\tisb":::"memory");
 __asm__ volatile("msr daif,%0"::"r"(daif):"memory");
}
static int site_matches(uintptr_t p,const uint32_t *v){
 for(unsigned i=0;i<6;i++)if(rd32(p+i*4)!=v[i])return 0;
 return 1;
}
static int capacities_match(int want_new,uint64_t page){
 for(unsigned i=0;i<13;i++){
  const CapacityEdit *e=&capacity_edits[i];
  if(page && (e->va&~0xfffull)!=page)continue;
  if(rd32(e->va)!=(want_new?e->newv:e->oldv) ||
     rd32(e->va-8)!=e->kind || rd32(e->va-4)!=e->count)return 0;
 }
 return 1;
}

static int prefix_matches(uintptr_t p,const uint32_t *words,unsigned n){
 for(unsigned i=0;i<n;i++)if(rd32(p+4*i)!=words[i])return 0;return 1;
}
static int new_pages_match(int changed){
 if(!site_matches(0xe1513af8,changed?tm_patch_callsite:native_tm_call))return 0;
 const uint32_t *patch[3]={tm_patch_length0,tm_patch_length1,tm_patch_length2};
 for(unsigned i=0;i<3;i++)if(!prefix_matches(0xe0631380+0xc0*i,changed?patch[i]:native_tm_len[i],6))return 0;
 return 1;
}
uint32_t fullheight_enabled(void){return S.magic==MAGIC&&S.recipe==RECIPE&&S.stage==4u;}
void proxy3_boot_start(void){
 ((void (*)(void))(uintptr_t)0x7c01a4u)();
 S.magic=MAGIC;S.recipe=RECIPE;S.stage=1;
 S.expected_w=proxy3_pair.expected_w;S.expected_h=proxy3_pair.expected_h;
 uint32_t reject=0;volatile uint32_t sha_present=0;
 for(unsigned i=0;i<32;i++)sha_present|=proxy3_pair.s1_sha256[i];
 volatile uint32_t pair_reject=0;
 if(rd32((uintptr_t)&proxy3_pair)!=MAGIC)pair_reject=1;
 if(rd32((uintptr_t)&proxy3_pair+4)!=RECIPE)pair_reject=1;
 if(rd32((uintptr_t)&proxy3_pair+8)!=2048u)pair_reject=1;
 if(rd32((uintptr_t)&proxy3_pair+12)!=1360u)pair_reject=1;
 if(pair_reject||!sha_present)reject|=1;
 if(rd32(0x7c4000)!=0x474f4152||rd32(0x7c4008)!=4)reject|=2;
 if(rd64(0xdffc8218)!=0xdffc7003||rd64(0xdffc7830)!=0x7c5003||rd64(0xdffc7858)!=0x7ca003)reject|=4;
 for(unsigned i=0;i<6;i++)if(rd64(leaf[i].entry)!=leaf[i].old_desc)reject|=8;
 if(reject){S.reject=reject;S.stage=2;clean((uintptr_t)&S,sizeof(S));return;}
 if(!site_matches(0xe0c8c07c,native_regular)||!site_matches(0xe0c8c178,native_cached)||!new_pages_match(0))reject|=16;
 if(!capacities_match(0,0))reject|=32;
 if(reject){S.reject=reject;S.stage=2;clean((uintptr_t)&S,sizeof(S));return;}
 for(unsigned p=0;p<6;p++)for(unsigned i=0;i<512;i++)((volatile uint64_t *)(uintptr_t)leaf[p].shadow)[i]=rd64(leaf[p].native+8*i);
 for(unsigned p=0;p<2;p++){
  uintptr_t l3=p?0x7de000:0x7dc000;uint64_t block=p?0xe0600000:0xe1400000;
  for(unsigned i=0;i<512;i++)((volatile uint64_t *)l3)[i]=(block+0x1000ull*i)|0x703ull;
 }
 *(volatile uint64_t *)0x7dc898=0x7dd703;*(volatile uint64_t *)0x7de188=0x7df703;
 for(unsigned i=0;i<13;i++)for(unsigned p=0;p<3;p++)if((capacity_edits[i].va&~0xfffull)==leaf[p].native)
  *(volatile uint32_t *)(uintptr_t)(leaf[p].shadow+(capacity_edits[i].va&0xfff))=capacity_edits[i].newv;
 for(unsigned i=0;i<6;i++){
  ((volatile uint32_t *)0x7d807c)[i]=proxy3_patch_regular[i];
  ((volatile uint32_t *)0x7d8178)[i]=proxy3_patch_cached[i];
  ((volatile uint32_t *)0x7ddaf8)[i]=tm_patch_callsite[i];
 }
 const uint32_t *lp[3]={tm_patch_length0,tm_patch_length1,tm_patch_length2};
 for(unsigned i=0;i<3;i++)for(unsigned j=0;j<6;j++)((volatile uint32_t *)(uintptr_t)(0x7df380+0xc0*i))[j]=lp[i][j];
 for(unsigned p=0;p<6;p++)clean(leaf[p].shadow,0x1000);
 clean(0x7dc000,0x1000);clean(0x7de000,0x1000);S.stage=3;
 unsigned published=0;int failed=0;
 for(unsigned p=0;p<6;p++){
  publish(leaf[p].entry,leaf[p].new_desc);published=p+1;
  int ok=rd64(leaf[p].entry)==leaf[p].new_desc;
  if(p<3)ok=ok&&capacities_match(1,leaf[p].native);
  else if(p==3)ok=ok&&site_matches(0xe1513af8,tm_patch_callsite);
  else if(p==4)ok=ok&&new_pages_match(1);
  else ok=ok&&site_matches(0xe0c8c07c,proxy3_patch_regular)&&site_matches(0xe0c8c178,proxy3_patch_cached);
  if(!ok){failed=1;break;}
 }
 if(!failed)S.stage=4;
 else{
  while(published){published--;publish(leaf[published].entry,leaf[published].old_desc);}
  int ok=capacities_match(0,0)&&site_matches(0xe0c8c07c,native_regular)&&site_matches(0xe0c8c178,native_cached)&&new_pages_match(0);
  for(unsigned p=0;p<6;p++)if(rd64(leaf[p].entry)!=leaf[p].old_desc)ok=0;
  S.stage=ok?5u:6u;
 }
 __asm__ volatile("ic ialluis\n\tdsb ish\n\tisb":::"memory");
 clean((uintptr_t)&S,sizeof(S));
}

/* Called after the caller's three successful native getters. This does not
 * measure S1 source readiness: expectedSource is a compiled exact-pair recipe
 * assumption for the explicitly limited first experiment. No USB or latch. */
void proxy3_prepare(OgRect6 *local,uint32_t aspect,uintptr_t caller_sp,uint32_t offset){
 S.calls++;
 if(S.stage!=4u || S.recipe!=RECIPE || S.magic!=MAGIC){S.reason=20;return;}
 if((caller_sp&15u) || (offset!=0x38u && offset!=0x48u) ||
    (uintptr_t)local!=caller_sp+offset){S.reason=21;return;}
 /* A newly empty pool must fall back before the native getter's assertion
  * path. This does not create or retain a synthetic request. */
 uint32_t initial_read=rd32(0x2db43cu),initial_write=rd32(0x2db440u);
 if(initial_read>=10u || initial_write>=10u || initial_read==initial_write){S.reason=22;return;}
 uint32_t *(*current)(void)=(void *)(uintptr_t)0xe1416a30u;
 uint32_t *before=current();uint32_t index=rd32(0x2db43cu);
 uint64_t base=rd64(0x2db448u);
 if(!before || index>=10u || (uintptr_t)before!=base+index*0xccull){S.reason=22;return;}
 uint32_t snapshot[51];
 for(unsigned i=0;i<51;i++)snapshot[i]=((volatile uint32_t *)before)[i];
 barrier();S.last_cap=snapshot[0x64/4];
 if(snapshot[0x64/4]!=54u){S.reason=OG_RECT_CAP;return;}
 uint32_t class1=((uint32_t (*)(void))(uintptr_t)0xe0c8b280u)();
 uint32_t class2=((uint32_t (*)(void))(uintptr_t)0xe0c8b3f0u)();
 uint32_t device=((uint32_t (*)(uint32_t))(uintptr_t)0xe0c8b680u)(aspect);
 uint32_t *after=current();barrier();uint32_t index_after=rd32(0x2db43cu);
 S.cc_before=(uintptr_t)before;S.cc_after=(uintptr_t)after;
 S.index_before=index;S.index_after=index_after;
 if(after!=before || index_after!=index || rd64(0x2db448u)!=base){S.reason=23;return;}
 for(unsigned i=0;i<51;i++)if(snapshot[i]!=((volatile uint32_t *)after)[i]){S.reason=23;return;}
 barrier();
 if(rd32(0x2db43cu)!=index || rd64(0x2db448u)!=base){S.reason=23;return;}
 S.last_device=device;S.last_key=(device<<12)|(class2<<4)|class1;
 if((device!=0u && device!=4u && device!=7u) || class2!=1u || class1!=4u){S.reason=OG_RECT_DISPLAY;return;}
 /* Scalar volatile stores also prevent link-time aggregate lowering from
  * selecting SIMD while this hook promises to preserve all Q registers. */
 volatile OgRectContext c;c.magic=OG_RECT_MAGIC;c.version=OG_RECT_VERSION;
 c.owned_enabled=1;c.consumer_ready=1;c.source_ready=1;c.same_request_stable=1;
 c.consumer_kind=device?OG_RECT_EVF:OG_RECT_PRIMARY_TFT;c.device=device;c.key=(device<<12)|0x14u;c.reserved=0;
 /* COMPILED EXPECTATION ONLY. A rejected S1 gate may still leave2160; that
  * mismatch is an explicit experiment risk checked by the S1 marker reader. */
 c.source_w=proxy3_pair.expected_w;c.source_h=proxy3_pair.expected_h;
 c.before.record=(uintptr_t)before;c.before.read_index=index;c.before.cap=snapshot[0x64/4];
 c.after.record=(uintptr_t)before;c.after.read_index=index;c.after.cap=snapshot[0x64/4];
 c.source_request.record=(uintptr_t)before;c.source_request.read_index=index;c.source_request.cap=snapshot[0x64/4];
 uint32_t result=og_rect_prepare(local,(const OgRectContext *)&c);S.reason=result;
 if(result==OG_RECT_APPLIED)S.applied++;
}
