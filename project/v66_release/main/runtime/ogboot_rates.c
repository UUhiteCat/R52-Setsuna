#include "ogboot_rates.h"
#include "ogboot_menu.h"
typedef struct {const OgSizeRow *rows;uint64_t count;} NativeList;
typedef struct {uint32_t calls,filtered,rejected,last_family,last_count,commit_allowed,commit_rejected,reserved;} SizeStatus;
__attribute__((used)) volatile SizeStatus og_size_status;
#define D og_size_status
static OgSizeRow selected_rows[15];
static uint32_t property(uint32_t id){return ((uint32_t(*)(uint32_t))(uintptr_t)0xe067c9c0)(id);}
static uint32_t format(void){return ((uint32_t(*)(void))(uintptr_t)0xe0b30b00)();}
static uint32_t policy(void){return ogboot_rates_applied();}
static int permitted_for_mode(const OgSizeFacts *,uint32_t);
/* Keep original native rows/IDs, compact permitted RAW and SRAW rows into
 * private GUI scratch. The two low-rate groups are not one contiguous span. */
void og_size_prepare_list(const OgSizeRow *rows,uint32_t count,NativeList *out){
 out->rows=rows;out->count=count;D.calls++;
 uint32_t mode=policy();
 if(mode==OGBOOT_RAW_NATIVE||format()!=4||*(volatile uint32_t *)0x2706f8u)return;
 uint32_t family=property(0x297),expected=family?11u:15u;
 const OgSizeRow *native=(const OgSizeRow *)(uintptr_t)(family?0xe179f580:0xe17a1170);
 D.last_family=family;D.last_count=0;D.reserved=3;out->count=0;
 /* Native postfilters can already have copied the selected list to the GUI
  * cache at26DA68 and removed restricted rates. Verify an ordered subset of
  * the selected ROM rows, including all four words. Return only the exact
  * allowed span retained by those native postfilters. Never reintroduce a
  * native-removed low rate by returning a span of the original ROM list. */
 if((rows!=native&&(uintptr_t)rows!=0x26da68u)||count>expected){D.rejected++;return;}
 uint32_t n=0,cursor=0;
 for(uint32_t i=0;i<count;i++){
  while(cursor<expected&&native[cursor].sizekind!=rows[i].sizekind)cursor++;
  if(cursor==expected){D.rejected++;return;}
  const uint32_t *a=(const uint32_t *)&rows[i],*b=(const uint32_t *)&native[cursor];
  for(unsigned j=0;j<4;j++)if(a[j]!=b[j]){D.rejected++;return;}
  OgSizeFacts facts;if(!og_format_decode_native_sizekind(rows[i].sizekind,&facts)){D.rejected++;return;}
  if(permitted_for_mode(&facts,mode)){
   for(unsigned k=0;k<4;k++)((volatile uint32_t *)&selected_rows[n])[k]=a[k];n++;
  }
  cursor++;
 }
 uint32_t maximum=mode==OGBOOT_RAW_VERTICAL?expected:(family?8u:12u);
 if(n>maximum||policy()!=mode||format()!=4||property(0x297)!=family||*(volatile uint32_t *)0x2706f8u){D.rejected++;return;}
 out->rows=n?selected_rows:rows;out->count=n;D.filtered++;D.last_count=n;D.reserved=n?1u:2u;
}
/* Only the original primary-size dialog commit site calls this. The alternate
 * branch and other property transports are not hooked by this component.
 * Native non-RAW codecs and disabled policy keep original behavior.
 */
uint32_t og_size_primary_commit_admit(uint32_t target){
 uint32_t applied=policy();
 if(applied==0)return 1;
 if(applied>OGBOOT_RAW_VERTICAL){D.commit_rejected++;return 0;}
 if(format()!=4)return 1;
 uint32_t family=property(0x297),count=family?11u:15u;
 const OgSizeRow *rows=(const OgSizeRow *)(uintptr_t)(family?0xe179f580:0xe17a1170);
 /* Use the list actually copied/projected by the native dialog. A stale
  * click must not restore a rate already removed by native restrictions. */
 uint32_t shown=*(volatile uint32_t *)0x26da60u;
 uint32_t maximum=applied==OGBOOT_RAW_VERTICAL?count:(family?8u:12u);
 if(D.reserved!=1u||D.last_family!=family||shown!=D.last_count||!shown||shown>maximum){
  D.commit_rejected++;return 0;
 }
 const volatile OgSizeRow *cache=(const volatile OgSizeRow *)(uintptr_t)0x26da68u;
 uint32_t found=0,cursor=0;
 for(uint32_t i=0;i<shown;i++){
  uint32_t id=cache[i].sizekind;
  while(cursor<count&&rows[cursor].sizekind!=id)cursor++;
  if(cursor==count){D.commit_rejected++;return 0;}
  const volatile uint32_t *a=(const volatile uint32_t *)&cache[i];
  const uint32_t *b=(const uint32_t *)&rows[cursor];
  for(unsigned j=0;j<4;j++)if(a[j]!=b[j]){D.commit_rejected++;return 0;}
  OgSizeFacts facts;
  if(!og_format_decode_native_sizekind(id,&facts)||!permitted_for_mode(&facts,applied)){D.commit_rejected++;return 0;}
  if(id==target)found=1;
  cursor++;
 }
 if(!found||policy()!=applied||format()!=4||property(0x297)!=family||*(volatile uint32_t *)0x26da60u!=shown){D.commit_rejected++;return 0;}
 D.commit_allowed++;return 1;
}

/* Boot-fixed active state, not an uncommitted UI selection. */
uint32_t ogboot_rates_applied(void){
 const volatile uint32_t *s=(const volatile uint32_t *)0x793000;
 return s[0]==0x4f474253&&s[1]==4&&s[2]<=5u?ogboot_raw_mode(s[2]):0;
}
int og_format_decode_native_sizekind(uint32_t id,OgSizeFacts *out){
 if(!out||id>=627)return 0;
 uint32_t decoded[5]={0};
 if(((uint32_t(*)(uint32_t,void *))0xe0b33690)(id,decoded)!=1)return 0;
 *out=(OgSizeFacts){1,((const uint8_t *)decoded)[0x13],decoded[1],decoded[0]};return 1;
}
static int permitted_for_mode(const OgSizeFacts *f,uint32_t mode){
 if(!f||f->decoded_ok!=1||(f->raw_size!=10&&f->raw_size!=11))return 0;
 if((f->native_rate==2997&&f->nominal_rate==3000)||
  (f->native_rate==2398&&f->nominal_rate==2400)||
  (f->native_rate==2400&&f->nominal_rate==2400)||
  (f->native_rate==2500&&f->nominal_rate==2500))return 1;
 return mode==OGBOOT_RAW_VERTICAL&&
        ((f->native_rate==5994&&f->nominal_rate==6000)||
         (f->native_rate==5000&&f->nominal_rate==5000));
}
int og_format_size_permitted(const OgSizeFacts *f){return permitted_for_mode(f,OGBOOT_RAW_FULL);}
static int current_size_ready(uint32_t mode){
 if(((uint32_t(*)(void))0xe0b30b00)()!=4)return 0;
 uint32_t id=UINT32_MAX;OgSizeFacts f;
 return ((uint32_t(*)(uint32_t *))0xe0b33480)(&id)==1&&
        og_format_decode_native_sizekind(id,&f)&&permitted_for_mode(&f,mode);
}
int ogboot_low_rate_ready(void){return current_size_ready(OGBOOT_RAW_FULL);}

/* Ordinary native selection: no new size IDs and no
 * explicit NVM save. Canon may persist these ordinary frame-rate settings. */
typedef struct {
 uint32_t source;
 uint32_t target;
} RateFallback;

static const RateFallback rate_fallbacks[] = {
 {8,11},   /* 8K Light RAW 59.94 -> 29.97 */
 {9,13},   /* 8K Light RAW 50 -> 25 */
 {71,75},  /* 4K standard SRAW 59.94 -> 29.97 */
 {72,76},  /* 4K Light SRAW 59.94 -> 29.97 */
 {73,77},  /* 4K standard SRAW 50 -> 25 */
 {74,78},  /* 4K Light SRAW 50 -> 25 */
};

uint32_t ogboot_rate_fallback_target(void){
 uint32_t id=0;
 if(format()!=4||((uint32_t(*)(uint32_t *))0xe0b33480)(&id)!=1)return 0;
 for(unsigned i=0;i<sizeof(rate_fallbacks)/sizeof(rate_fallbacks[0]);i++){
  if(rate_fallbacks[i].source==id)return rate_fallbacks[i].target;
 }
 return 0;
}
int ogboot_rate_observed(uint32_t target){
 uint32_t id=0,d[5];
 uint32_t permitted=0;
 for(unsigned i=0;i<sizeof(rate_fallbacks)/sizeof(rate_fallbacks[0]);i++){
  if(rate_fallbacks[i].target==target){permitted=1;break;}
 }
 if(!permitted||format()!=4||
    ((uint32_t(*)(uint32_t *))0xe0b33480)(&id)!=1||id!=target||
    ((uint32_t(*)(uint32_t,void *))0xe0b33690)(target,d)!=1)return 0;
 const uint8_t *b=(const uint8_t *)d;
 return property(0xfb)==d[0]&&property(0xfc)==d[1]&&property(0xfd)==b[19]&&
        property(0xfe)==b[8]&&property(0x100)==b[10]&&property(0x101)==b[11];
}
int ogboot_enable_admit(uint32_t mode){
 if(mode>OGBOOT_RAW_VERTICAL)return 0;
 if(mode==OGBOOT_RAW_NATIVE||format()!=4)return 1;
 if(mode==OGBOOT_RAW_VERTICAL)return current_size_ready(mode);
 return mode==OGBOOT_RAW_FULL&&(ogboot_low_rate_ready()||ogboot_rate_fallback_target()!=0);
}

/* E0B30C90: native main-format setter, before its one property transaction.
 * Add only ordinary rate properties to a private stack request. The original
 * format/quality tuple is preserved. This prevents the native RAW fallback
 * from first publishing 50/59.94 while full sampling is already active.
 * No save/commit/NVM API is added. Canon owns ordinary-setting persistence.
 */
uint32_t ogboot_format_submit(const uint32_t *pairs,uint32_t count){
 typedef uint32_t (*Submit)(const uint32_t *,uint32_t);
 Submit submit=(Submit)(uintptr_t)0xe067c790;
 if(count!=4||policy()!=OGBOOT_RAW_FULL||pairs[2]!=0x104||pairs[3]!=4)
  return submit(pairs,count);
 uint32_t pal=property(0x297)!=0,nominal=pal?2500u:3000u;
 if(property(0xfb)<=nominal)return submit(pairs,count);
 uint32_t request[12];
 for(unsigned i=0;i<8;i++)request[i]=pairs[i];
 request[8]=0xfb;request[9]=nominal;
 request[10]=0xfc;request[11]=pal?2500u:2997u;
 return submit(request,6);
}
