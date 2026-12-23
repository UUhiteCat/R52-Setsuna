#include "ogboot_native_guard.h"
#include "ogboot_rates.h"
#define N0(a) ((uint32_t(*)(void))(uintptr_t)(a))
#define U32(a) (*(volatile uint32_t *)(uintptr_t)(a))
#define U64(a) (*(volatile uint64_t *)(uintptr_t)(a))
#define UPTR(a) (*(volatile uintptr_t *)(uintptr_t)(a))
#define ALOAD(p) __atomic_load_n(&(p),__ATOMIC_ACQUIRE)
#define ASTORE(p,v) __atomic_store_n(&(p),(v),__ATOMIC_RELEASE)
#define OWN_MASK 0x15fu
static OGBOOTNative111 *bound;
static uint32_t fio_init_complete;
void ogboot_native111_fio_init_done(void){
 uintptr_t api=UPTR(0x2b79c0),request=UPTR(0x2b79c8),response=UPTR(0x2b79b0),completion=UPTR(0x2b79b8);
 /* Real E1148C00 has now returned through its last callback registration.
  * No semaphore take or RPC probe is attempted from this notification. */
 if(api&&!(api&1u)&&request&&response&&completion&&!(completion&1u))ASTORE(fio_init_complete,1);
}
uint32_t ogboot_native111_fio_ready(void){return ALOAD(fio_init_complete);}
static int gui_initialized(void){return UPTR(0x232ec0)!=0;}
int ogboot_native111_not_recording(void){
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
static int request_owned(OGBOOTNative111 *s,uint32_t mask){
 /* Original API rejects a second non-NULL instance while any owner exists,
  * even the same instance. Native release uses instanceNULL, not same-owner. */
 return ((int(*)(uint32_t,uintptr_t,uint32_t))(uintptr_t)0xe06531b0)(mask,mask?(uintptr_t)s:0,0)==1;
}
static int rate_rising(OGBOOTNative111 *s){
 return N0(0xe0b30b00)()==4&&ogboot_raw_mode(ALOAD(s->value))==OGBOOT_RAW_FULL&&ogboot_rates_applied()!=OGBOOT_RAW_FULL;
}
static int standby_required(OGBOOTNative111 *s){
 uint32_t value=ALOAD(s->value);
 if(ogboot_raw_mode(value)!=OGBOOT_RAW_FULL)return 0;
 if(ogboot_rates_applied()!=OGBOOT_RAW_FULL)return 1;
 /* HQ-only restart while full sampling is already applied: require lowres
  * only for the native RAW main format (including standard/Light SRAW). */
 if ((value>>3)!=U32(0x793018))return 1;
 return ((value^U32(0x793008))&OGBOOT_HQ_BIT)&&N0(0xe0b30b00)()==4;
}
static void standby_cancel(OGBOOTNative111 *s){
 (void)s;
 if(ogboot_rates_applied()==OGBOOT_RAW_FULL)
  ogboot_cancel_pending();
 else ogboot_request_feature(OGBOOT_RAW_FEATURE,ogboot_rates_applied());
}
/* Ordinary setting change. GUI property 01C4 is the original
 * 800000D9 MOVIE_POWER_SAVE_STANDBY_SETTING (native reverse map E0CE3B80; D9 resolves to01C4).
 * Canon may persist this normal setting. No NVM save/commit API is called. */
static uint32_t standby_value(void){return ((uint32_t(*)(uint32_t))(uintptr_t)0xe067c9c0)(0x1c4u);}
/* Decode the actual original property callback envelope (E06B6230),
 * delivered as GUI queue type4. GUI mode3 is NOT a shutdown notification.
 * Only normal power-switch reason2, or its initial shutdown phase0 while
 * native reason is2, qualify. Do not act on door/battery/emergency shutdown.
 * The ordinary setting can be autonomously persisted by Canon; no explicit
 * save, callback registration, property acknowledgment or power command here. */
typedef struct {
 uint32_t events,eligible,already_on,sets,observed_on,not_observed,before,after;
 uint32_t property_events,reason_events,request_events,last_property,last_value,last_reject,last_format,last_mode;
} OGShutdownStatus;
__attribute__((used)) volatile OGShutdownStatus ogboot_shutdown_status;
void ogboot_normal_shutdown_gui(uintptr_t packet){
 if(!packet||U32(packet)!=4u)return;
 uintptr_t envelope=UPTR(packet+8),pool=UPTR(0x2559f0);
 /* Native ring holds1025 fixed24-byte records. Scalar<=4B has an inline
  * pointer at+8 to+16 and allocation length0 at+20. Never follow a free-form
  * nested payload pointer for this setting check. */
 if(!pool||envelope<pool||envelope-pool>=0x6018u||
    (envelope-pool)%24u||UPTR(envelope+8)!=envelope+16||U32(envelope+20))return;
 uint32_t prop=U32(envelope),value=U32(envelope+16);
 if(prop!=0x8002005bu&&prop!=0x80010001u)return;
 ogboot_shutdown_status.property_events++;
 ogboot_shutdown_status.last_property=prop;ogboot_shutdown_status.last_value=value;
 if(prop==0x8002005bu){
  ogboot_shutdown_status.reason_events++;
  if(value!=2u){ogboot_shutdown_status.last_reject=1;return;}
 }else{
  ogboot_shutdown_status.request_events++;
  if(value!=0u||U32(0x21ba38)!=2u){ogboot_shutdown_status.last_reject=2;return;}
 }
 ogboot_shutdown_status.events++;
 OGBOOTNative111 *s=__atomic_load_n(&bound,__ATOMIC_ACQUIRE);
 if(!s||!ALOAD(s->late_entered)||!gui_initialized()){
  ogboot_shutdown_status.last_reject=3;return;
 }
 uint32_t mode=ogboot_rates_applied();ogboot_shutdown_status.last_mode=mode;
 if(mode!=OGBOOT_RAW_FULL){ogboot_shutdown_status.last_reject=4;return;}
 uint32_t format=N0(0xe0b30b00)();ogboot_shutdown_status.last_format=format;
 if(format!=4u){ogboot_shutdown_status.last_reject=5;return;}
 ogboot_shutdown_status.eligible++;
 uint32_t before=standby_value();ogboot_shutdown_status.before=before;
 if(before==1u){ogboot_shutdown_status.already_on++;ogboot_shutdown_status.last_reject=0;return;}
 if(before!=0u){ogboot_shutdown_status.not_observed++;ogboot_shutdown_status.last_reject=6;return;}
 ogboot_shutdown_status.sets++;
 ((uint32_t(*)(uint32_t,uint32_t))(uintptr_t)0xe067c540)(0x1c4u,1u);
 uint32_t after=standby_value();ogboot_shutdown_status.after=after;
 if(after==1u){ogboot_shutdown_status.observed_on++;ogboot_shutdown_status.last_reject=0;}
 else{ogboot_shutdown_status.not_observed++;ogboot_shutdown_status.last_reject=7;}
}
static int standby_ready(OGBOOTNative111 *s){return !standby_required(s)||standby_value()==1u;}
static int standby_gui(OGBOOTNative111 *s){
 if(!standby_required(s))return 1;
 uint32_t state=ALOAD(s->standby_requested);
 if(state==UINT32_MAX){standby_cancel(s);return 0;}
 uint32_t value=standby_value();
 if(value==1u)return 1;
 if(value!=0u){standby_cancel(s);return 0;}
 if(state)return 0;
 ASTORE(s->standby_wait,0);ASTORE(s->standby_requested,1);
 ((uint32_t(*)(uint32_t,uint32_t))(uintptr_t)0xe067c540)(0x1c4u,1u);
 return 0; /* Require a later GUI pass to observe the normal property update. */
}
static int rate_ready(OGBOOTNative111 *s){
 if(!rate_rising(s))return 1;
 uint32_t target=ALOAD(s->rate_target);
 return target?ogboot_rate_observed(target):ogboot_low_rate_ready();
}
/* Called only by the GUI pump after idle ownership is acknowledged. */
static int rate_gui(OGBOOTNative111 *s){
 if(!standby_gui(s))return 0;
 if(!rate_rising(s))return 1;
 uint32_t target=ALOAD(s->rate_target);
 if(target==UINT32_MAX){ogboot_request_feature(2u,0);return 0;}
 if(target)return ogboot_rate_observed(target);
 if(ogboot_low_rate_ready())return 1;
 target=ogboot_rate_fallback_target();
 if(!target){ogboot_request_feature(2u,0);return 0;}
 ASTORE(s->rate_wait,0);ASTORE(s->rate_target,target);
 /* Publish before calling: GUI notifications must not repeat the setter. */
 if(((uint32_t(*)(uint32_t))0xe0b337c0)(target)!=1){
  ASTORE(s->rate_target,UINT32_MAX);ogboot_request_feature(2u,0);
 }
 return 0; /* A later GUI pass must observe the actual property tuple. */
}
void ogboot_native111_gui_pump(void){
 OGBOOTNative111 *s=__atomic_load_n(&bound,__ATOMIC_ACQUIRE);
 if(!s||!ALOAD(s->late_entered)||!gui_initialized()||ALOAD(s->issued))return;
 uintptr_t o=owner();uint32_t r=requested();
 if(!ALOAD(s->want)){
  if(ALOAD(s->phase)==OGBOOT_NGUI_RELEASE){
   if(!o&&!r&&applied_lock(0))ASTORE(s->phase,OGBOOT_NGUI_IDLE);
   return;
  }
  if(o!=(uintptr_t)s){ASTORE(s->phase,OGBOOT_NGUI_IDLE);return;}
  if(r){if(!request_owned(s,0)){s->errors++;return;}ASTORE(s->phase,OGBOOT_NGUI_RELEASE);return;}
  return;
 }
 if(o==(uintptr_t)s&&r==OWN_MASK){
  if(applied_lock(OWN_MASK)&&ogboot_native111_not_recording()&&rate_gui(s))ASTORE(s->phase,OGBOOT_NGUI_HELD);
  else ASTORE(s->phase,OGBOOT_NGUI_REQUESTED);return;
 }
 if(o||r||N0(0xe064e0a0)()||!ogboot_native111_not_recording()){
  ASTORE(s->phase,OGBOOT_NGUI_CONFLICT);return;
 }
 if(!request_owned(s,OWN_MASK)){s->errors++;ASTORE(s->phase,OGBOOT_NGUI_CONFLICT);return;}
 ASTORE(s->phase,OGBOOT_NGUI_REQUESTED);
}
void ogboot_menu_confirmed_gui(uint32_t value,uint32_t revision){
 OGBOOTNative111 *s=__atomic_load_n(&bound,__ATOMIC_ACQUIRE);OGBOOTSelection p;
 if(!s||!ogboot_selection(&p)||ALOAD(s->issued))return;
 uint32_t previous_value=ALOAD(s->value),previous_mode=ogboot_raw_mode(previous_value);
 ASTORE(s->value,value);ASTORE(s->revision,revision);
 ASTORE(s->phase,OGBOOT_NGUI_REQUESTED);
 if(ogboot_raw_mode(value)!=OGBOOT_RAW_FULL||previous_mode!=OGBOOT_RAW_FULL){ASTORE(s->rate_target,0);ASTORE(s->rate_wait,0);}
 if(ogboot_raw_mode(value)!=OGBOOT_RAW_FULL||previous_mode!=OGBOOT_RAW_FULL||
    (ogboot_rates_applied()==OGBOOT_RAW_FULL&&((previous_value^value)&(OGBOOT_HQ_BIT|0x38u)))){ASTORE(s->standby_requested,0);ASTORE(s->standby_wait,0);}
 ASTORE(s->want,!p.applied_valid||value!=p.applied);ogboot_native111_gui_pump();
}
uintptr_t ogboot_native111_idle_acquire(void *context,uint32_t value,uint32_t revision){
 OGBOOTNative111 *s=context;if(!s||ALOAD(s->issued))return 0;
 if(ALOAD(s->value)!=value||ALOAD(s->revision)!=revision)return 0;
 ASTORE(s->want,1);
 /* Worker ticks every 100ms. Bound an unacknowledged rate change; GUI owns
  * cancellation/release. No retry or restoration of the high rate. */
 if(ALOAD(s->rate_target)&&!rate_ready(s)&&__atomic_add_fetch(&s->rate_wait,1,__ATOMIC_ACQ_REL)>=50)
  ASTORE(s->rate_target,UINT32_MAX);
 if(ALOAD(s->standby_requested)&&!standby_ready(s)&&__atomic_add_fetch(&s->standby_wait,1,__ATOMIC_ACQ_REL)>=50)
  ASTORE(s->standby_requested,UINT32_MAX);
 return ogboot_native111_idle_validate(s,(uintptr_t)s)?(uintptr_t)s:0;
}
int ogboot_native111_idle_validate(void *context,uintptr_t token){
 OGBOOTNative111 *s=context;
 return s&&token==(uintptr_t)s&&ALOAD(s->want)&&ALOAD(s->phase)==OGBOOT_NGUI_HELD&&
  owner()==token&&requested()==OWN_MASK&&applied_lock(OWN_MASK)&&ogboot_native111_not_recording()&&rate_ready(s)&&standby_ready(s);
}
void ogboot_native111_idle_release(void *context,uintptr_t token){
 OGBOOTNative111 *s=context;if(!s||(token&&token!=(uintptr_t)s)||ALOAD(s->issued))return;
 /* Worker only publishes release; GUI pump performs native property calls. */
 ASTORE(s->want,0);
}
int ogboot_native111_reboot(void *context,uint32_t reason){
 OGBOOTNative111 *s=context;if(reason||!ogboot_native111_idle_validate(s,(uintptr_t)s)||ALOAD(s->issued))return 0;
 ASTORE(s->issued,1);ASTORE(s->phase,OGBOOT_NGUI_ISSUED);
 /* Original normal Accessory sequence. TurnOFF is asynchronous display/power
  * preparation, not the acquired movie/UI exclusion and not a flush ack. */
 ((void(*)(void))(uintptr_t)0xe05818c0)();((void(*)(void))(uintptr_t)0xe066d3d0)();
 ((void(*)(uint32_t))(uintptr_t)0xe0657fc0)(0);
 /* Keep own GUI request through asynchronous native shutdown; do not unlock
  * just because the request function returned. No duplicate reset retries. */
 return 1;
}
static int native_startup(void *context,uint32_t value,uint32_t gen,uint32_t have){
 OGBOOTNative111 *s=context;(void)have;
 if(!s||!ALOAD(s->late_entered))return 0;
 if(U32(0x793000)!=0x4f474253 || U32(0x793004)!=4 || U32(0x793008)!=(value&7u) || U32(0x79300c)!=gen || s->startup_check_count!=15)return -1;
 for(uint32_t i=0;i<32;i++)if(*(volatile uint8_t *)(uintptr_t)(0x793100+i)!=s->loaded_bytes[i])return -1;
 OGBOOTImageControl decoded;int valid=ogboot_image_decode((const uint8_t *)(uintptr_t)0x793100,s->region.build_tag,s->region.image_bytes,&decoded);
 if(valid?(decoded.value!=value||decoded.generation!=gen):(value!=0||gen!=0))return -1;
 for(uint32_t i=0;i<s->startup_check_count;i++)if(U64(s->startup_checks[i].address)!=s->startup_checks[i].expected)return -1;
 return 1;
}
static int native_fs(void *context){
 OGBOOTNative111 *s=context;if(!s||!ALOAD(s->late_entered)||!ogboot_native111_fio_ready())return 0;
 OGBOOTImageControl c;s->fs_probes++;
 /* Actual late worker open/seek/read/close of its exact existing image. File
  * success establishes this path's usability, not a guessed sleep/ready bit. */
 int error=ogboot_image_read(&ogboot_image_native111_io,&s->region,&c);
 if(error&&error!=OGBOOT_IMAGE_IDENTITY)return 0;s->fs_valid=1;return 1;
}
int ogboot_native111_prepare(OGBOOTNative111 *s,OGBOOTService *service,const OGBOOTImageRegion *region,const uint8_t record[32],const OGBOOTNativeStartupSpec *spec){
 if(!s||!service||!region||!record||!spec||spec->count<9||spec->count>16||!spec->checks||__atomic_load_n(&bound,__ATOMIC_ACQUIRE))return 0;
 for(uint32_t i=0;i<sizeof(*s);i++)((volatile uint8_t *)s)[i]=0;
 for(uint32_t i=0;i<sizeof(*region);i++)((volatile uint8_t *)&s->region)[i]=((const volatile uint8_t *)region)[i];
 for(uint32_t i=0;i<spec->count;i++){
  if(!spec->checks[i].address||(spec->checks[i].address&7u))return 0;
  s->startup_checks[i].address=spec->checks[i].address;s->startup_checks[i].expected=spec->checks[i].expected;
 }
 s->startup_check_count=spec->count;for(uint32_t i=0;i<32;i++)s->loaded_bytes[i]=record[i];
 s->loaded_valid=(uint32_t)ogboot_image_decode(record,region->build_tag,region->image_bytes,&s->loaded);
 OGBOOTServiceConfig c;for(uint32_t i=0;i<sizeof(c);i++)((volatile uint8_t *)&c)[i]=0;
 c.restart.context=s;c.restart.startup_consistent=native_startup;c.restart.idle_acquire=ogboot_native111_idle_acquire;
 c.restart.idle_validate=ogboot_native111_idle_validate;c.restart.idle_release=ogboot_native111_idle_release;c.restart.request_reboot=ogboot_native111_reboot;
 c.cfg_io=&ogboot_native111_io;c.image_io=&ogboot_image_native111_io;
 for(uint32_t i=0;i<sizeof(*region);i++)((volatile uint8_t *)&c.region)[i]=((const volatile uint8_t *)region)[i];
 for(uint32_t i=0;i<sizeof(s->loaded);i++)((volatile uint8_t *)&c.loaded_boot)[i]=((volatile uint8_t *)&s->loaded)[i];
 c.loaded_boot_valid=s->loaded_valid;c.fs_ready=native_fs;c.fs_context=s;
 if(!ogboot_service_prepare(service,&c))return 0;
 ASTORE(s->late_entered,1);__atomic_store_n(&bound,s,__ATOMIC_RELEASE);return 1;
}
