#include "hq60_native_guard.h"
#define N0(a) ((uint32_t(*)(void))(uintptr_t)(a))
#define U32(a) (*(volatile uint32_t *)(uintptr_t)(a))
#define U64(a) (*(volatile uint64_t *)(uintptr_t)(a))
#define UPTR(a) (*(volatile uintptr_t *)(uintptr_t)(a))
#define ALOAD(p) __atomic_load_n(&(p),__ATOMIC_ACQUIRE)
#define ASTORE(p,v) __atomic_store_n(&(p),(v),__ATOMIC_RELEASE)
#define OWN_MASK 0x15fu
static HQ60Native111 *bound;
static uint32_t fio_init_complete;
void hq60_native111_fio_init_done(void){
 uintptr_t api=UPTR(0x2b79c0),request=UPTR(0x2b79c8),response=UPTR(0x2b79b0),completion=UPTR(0x2b79b8);
 /* Real E1148C00 has now returned through its last callback registration.
  * No semaphore take or RPC probe is attempted from this notification. */
 if(api&&!(api&1u)&&request&&response&&completion&&!(completion&1u))ASTORE(fio_init_complete,1);
}
uint32_t hq60_native111_fio_ready(void){return ALOAD(fio_init_complete);}
static int gui_initialized(void){return UPTR(0x232ec0)!=0;}
int hq60_native111_not_recording(void){
 if(!gui_initialized())return 0;
 /* Raw MOP state, not GUI_GetRecordingState's movtype3/4/7 filtering.
  * Reject preparation, recording, stopping and anytime/timelapse activity.
  * These are application preconditions, never proof of physical card flush. */
 return N0(0xe0b2f740)()==0&&N0(0xe0b2f800)()==0&&N0(0xe0b2faf0)()==0&&N0(0xe0b30900)()==0;
}
static uintptr_t owner(void){return ((uintptr_t(*)(void))(uintptr_t)0xe0653610)();}
static uint32_t requested(void){return N0(0xe06535b0)();}
static int applied_lock(uint32_t low){
 uint32_t actual=N0(0xe06536c0)();
 return (actual&0x00ffffffu)==low&&(actual>>24)==N0(0xe06536d0)()&&N0(0xe064e0a0)()==0;
}
static int request_owned(HQ60Native111 *s,uint32_t mask){
 /* Original API rejects a second non-NULL instance while any owner exists,
  * even the same instance. Native release uses instanceNULL, not same-owner. */
 return ((int(*)(uint32_t,uintptr_t,uint32_t))(uintptr_t)0xe06531b0)(mask,mask?(uintptr_t)s:0,0)==1;
}
void hq60_native111_gui_pump(void){
 HQ60Native111 *s=__atomic_load_n(&bound,__ATOMIC_ACQUIRE);
 if(!s||!ALOAD(s->late_entered)||!gui_initialized()||ALOAD(s->issued))return;
 uintptr_t o=owner();uint32_t r=requested();
 if(!ALOAD(s->want)){
  if(ALOAD(s->phase)==HQ60_NGUI_RELEASE){
   if(!o&&!r&&applied_lock(0))ASTORE(s->phase,HQ60_NGUI_IDLE);
   return;
  }
  if(o!=(uintptr_t)s){ASTORE(s->phase,HQ60_NGUI_IDLE);return;}
  if(r){if(!request_owned(s,0)){s->errors++;return;}ASTORE(s->phase,HQ60_NGUI_RELEASE);return;}
  return;
 }
 if(o==(uintptr_t)s&&r==OWN_MASK){
  if(applied_lock(OWN_MASK)&&hq60_native111_not_recording())ASTORE(s->phase,HQ60_NGUI_HELD);
  else ASTORE(s->phase,HQ60_NGUI_REQUESTED);return;
 }
 if(o||r||N0(0xe064e0a0)()||!hq60_native111_not_recording()){
  ASTORE(s->phase,HQ60_NGUI_CONFLICT);return;
 }
 if(!request_owned(s,OWN_MASK)){s->errors++;ASTORE(s->phase,HQ60_NGUI_CONFLICT);return;}
 ASTORE(s->phase,HQ60_NGUI_REQUESTED);
}
void hq60_menu_confirmed_gui(uint32_t value,uint32_t revision){
 HQ60Native111 *s=__atomic_load_n(&bound,__ATOMIC_ACQUIRE);HQ60Selection p;
 if(!s||!hq60_selection(&p)||ALOAD(s->issued))return;
 ASTORE(s->value,value);ASTORE(s->revision,revision);
 ASTORE(s->want,!p.applied_valid||value!=p.applied);hq60_native111_gui_pump();
}
uintptr_t hq60_native111_idle_acquire(void *context,uint32_t value,uint32_t revision){
 HQ60Native111 *s=context;if(!s||ALOAD(s->issued))return 0;
 if(ALOAD(s->value)!=value||ALOAD(s->revision)!=revision)return 0;
 ASTORE(s->want,1);
 return hq60_native111_idle_validate(s,(uintptr_t)s)?(uintptr_t)s:0;
}
int hq60_native111_idle_validate(void *context,uintptr_t token){
 HQ60Native111 *s=context;
 return s&&token==(uintptr_t)s&&ALOAD(s->want)&&ALOAD(s->phase)==HQ60_NGUI_HELD&&
  owner()==token&&requested()==OWN_MASK&&applied_lock(OWN_MASK)&&hq60_native111_not_recording();
}
void hq60_native111_idle_release(void *context,uintptr_t token){
 HQ60Native111 *s=context;if(!s||(token&&token!=(uintptr_t)s)||ALOAD(s->issued))return;
 /* Worker only publishes release; GUI pump performs native property calls. */
 ASTORE(s->want,0);
}
int hq60_native111_reboot(void *context,uint32_t reason){
 HQ60Native111 *s=context;if(reason||!hq60_native111_idle_validate(s,(uintptr_t)s)||ALOAD(s->issued))return 0;
 ASTORE(s->issued,1);ASTORE(s->phase,HQ60_NGUI_ISSUED);
 /* Original normal Accessory sequence. TurnOFF is asynchronous display/power
  * preparation, not the acquired movie/UI exclusion and not a flush ack. */
 ((void(*)(void))(uintptr_t)0xe05818c0)();((void(*)(void))(uintptr_t)0xe066d3d0)();
 ((void(*)(uint32_t))(uintptr_t)0xe0657fc0)(0);
 /* Keep own GUI request through asynchronous native shutdown; do not unlock
  * just because the request function returned. No duplicate reset retries. */
 return 1;
}
static int native_startup(void *context,uint32_t value,uint32_t gen,uint32_t have){
 HQ60Native111 *s=context;(void)have;
 if(!s||!ALOAD(s->late_entered))return 0;
 /* Frozen paired Main publisher readback. S1 has no independent UI flag;
  * its conditional job getter is a paired-build contract, not a fabricated ack. */
 if(U32(0x443d00)!=0x31495148||U32(0x443d04)!=1||U32(0x443d08)!=value||U32(0x443d0c)!=gen||
  U32(0x443400)!=value||U32(0x443404)!=(value?0x37u:0x1cu)||s->startup_check_count!=22)return -1;
 for(uint32_t i=0;i<32;i++)if(*(volatile uint8_t *)(uintptr_t)(0x443e00+i)!=s->loaded_bytes[i])return -1;
 HQ60ImageControl decoded;int valid=hq60_image_decode((const uint8_t *)(uintptr_t)0x443e00,s->region.build_tag,s->region.image_bytes,&decoded);
 if(valid?(decoded.value!=value||decoded.generation!=gen):(value!=0||gen!=0))return -1;
 for(uint32_t i=0;i<s->startup_check_count;i++)if(U64(s->startup_checks[i].address)!=s->startup_checks[i].expected)return -1;
 return 1;
}
static int native_fs(void *context){
 HQ60Native111 *s=context;if(!s||!ALOAD(s->late_entered)||!hq60_native111_fio_ready())return 0;
 HQ60ImageControl c;s->fs_probes++;
 /* Actual late worker open/seek/read/close of its exact existing image. File
  * success establishes this path's usability, not a guessed sleep/ready bit. */
 int error=hq60_image_read(&hq60_image_native111_io,&s->region,&c);
 if(error&&error!=HQ60_IMAGE_IDENTITY)return 0;s->fs_valid=1;return 1;
}
int hq60_native111_prepare(HQ60Native111 *s,HQ60Service *service,const HQ60ImageRegion *region,const uint8_t record[32],const HQ60NativeStartupSpec *spec){
 if(!s||!service||!region||!record||!spec||spec->count!=22||!spec->checks||__atomic_load_n(&bound,__ATOMIC_ACQUIRE))return 0;
 for(uint32_t i=0;i<sizeof(*s);i++)((volatile uint8_t *)s)[i]=0;
 for(uint32_t i=0;i<sizeof(*region);i++)((volatile uint8_t *)&s->region)[i]=((const volatile uint8_t *)region)[i];
 for(uint32_t i=0;i<spec->count;i++){
  if(!spec->checks[i].address||(spec->checks[i].address&7u))return 0;
  s->startup_checks[i].address=spec->checks[i].address;s->startup_checks[i].expected=spec->checks[i].expected;
 }
 s->startup_check_count=spec->count;for(uint32_t i=0;i<32;i++)s->loaded_bytes[i]=record[i];
 s->loaded_valid=(uint32_t)hq60_image_decode(record,region->build_tag,region->image_bytes,&s->loaded);
 HQ60ServiceConfig c;for(uint32_t i=0;i<sizeof(c);i++)((volatile uint8_t *)&c)[i]=0;
 c.restart.context=s;c.restart.startup_consistent=native_startup;c.restart.idle_acquire=hq60_native111_idle_acquire;
 c.restart.idle_validate=hq60_native111_idle_validate;c.restart.idle_release=hq60_native111_idle_release;c.restart.request_reboot=hq60_native111_reboot;
 c.cfg_io=&hq60_native111_io;c.image_io=&hq60_image_native111_io;
 for(uint32_t i=0;i<sizeof(*region);i++)((volatile uint8_t *)&c.region)[i]=((const volatile uint8_t *)region)[i];
 for(uint32_t i=0;i<sizeof(s->loaded);i++)((volatile uint8_t *)&c.loaded_boot)[i]=((volatile uint8_t *)&s->loaded)[i];
 c.loaded_boot_valid=s->loaded_valid;c.fs_ready=native_fs;c.fs_context=s;
 if(!hq60_service_prepare(service,&c))return 0;
 ASTORE(s->late_entered,1);__atomic_store_n(&bound,s,__ATOMIC_RELEASE);return 1;
}
