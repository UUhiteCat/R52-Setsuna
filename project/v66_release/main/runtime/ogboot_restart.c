#include "ogboot_restart.h"
void ogboot_restart_init(OGBOOTRestart *s,const OGBOOTRestartOps *ops,const OGBOOTImageControl *boot,const OGBOOTImageIO *image_io,const OGBOOTImageRegion *region){
 if(!s)return;for(uint32_t i=0;i<sizeof(*s);i++)((volatile uint8_t *)s)[i]=0;
 if(ops)for(uint32_t i=0;i<sizeof(*ops);i++)((volatile uint8_t *)&s->ops)[i]=((const volatile uint8_t *)ops)[i];
 if(region)for(uint32_t i=0;i<sizeof(*region);i++)((volatile uint8_t *)&s->region)[i]=((const volatile uint8_t *)region)[i];s->image_io=image_io;
 if(boot&&ogboot_state_valid(boot->value)&&region&&boot->build_tag==region->build_tag&&boot->image_bytes==region->image_bytes){s->boot_value=boot->value;s->boot_generation=boot->generation;s->boot_have=1;}
 /* CFG remains a secondary preference log; the loaded image is authoritative. */
 ogboot_menu_init(s->boot_value);
 s->initialized=ogboot_store.ready;s->state=OGBOOT_RESTART_WAIT_STARTUP;
}
static int matches(const OGBOOTSelection *p){
 OGBOOTStore *s=&ogboot_store;uint32_t n=__atomic_load_n(&s->seq,__ATOMIC_SEQ_CST);
 return !(n&1u)&&s->ready&&s->have&&!s->error&&!s->failures&&!s->inflight&&
  s->saved==n&&s->durable==p->requested&&s->durable_revision==p->revision&&
  __atomic_load_n(&s->request_revision,__ATOMIC_SEQ_CST)==p->revision&&
  n==__atomic_load_n(&s->seq,__ATOMIC_SEQ_CST);
}
static int same(const OGBOOTSelection *p){OGBOOTSelection q;return ogboot_selection(&q)&&p->requested==q.requested&&p->revision==q.revision;}
int ogboot_restart_step(OGBOOTRestart *s,const OGBOOTIO *io,uint32_t now){
 if(!s||!s->initialized)return 0;
 if(s->emitted){s->state=OGBOOT_RESTART_ISSUED;return 0;}
 int saved=ogboot_persistence_tick(io,now);
 if(saved<0){if(s->ops.idle_release)s->ops.idle_release(s->ops.context,0);s->state=OGBOOT_RESTART_SAVE_FAILED;return -1;}
 if(!s->startup_confirmed){
  if(!s->ops.startup_consistent){s->state=OGBOOT_RESTART_NO_BACKEND;return 0;}
  int ready=s->ops.startup_consistent(s->ops.context,s->boot_value,s->boot_generation,s->boot_have);
  if(ready<=0){s->state=ready<0?OGBOOT_RESTART_STARTUP_MISMATCH:OGBOOT_RESTART_WAIT_STARTUP;return 0;}
  /* Only positive actual current-boot evidence can publish applied. */
  if(!ogboot_mark_applied(s->boot_value,0))return 0;s->startup_confirmed=1;
 }
 OGBOOTSelection p;if(!ogboot_selection(&p))return 0;
 /* A failed pair transaction is not automatically retried each worker tick. */
 if(s->image.error&&s->image.revision==p.revision){s->state=OGBOOT_RESTART_SAVE_FAILED;return -1;}
 if(!p.revision&&p.requested==p.applied&&p.applied_valid){s->state=OGBOOT_RESTART_IDLE;return 0;}
 if(!matches(&p)){s->state=OGBOOT_RESTART_WAIT_SAVE;return 0;}
 if(!s->image_io){s->state=OGBOOT_RESTART_NO_BACKEND;return 0;}
 /* Own native GUI exclusion must be acknowledged BEFORE changing the startup
  * image, not merely before reboot. CFG remains a small auxiliary preference. */
 if(!s->ops.idle_acquire||!s->ops.idle_validate||!s->ops.idle_release||!s->ops.request_reboot){s->state=OGBOOT_RESTART_NO_BACKEND;return 0;}
 uintptr_t token=s->ops.idle_acquire(s->ops.context,p.requested,p.revision);
 if(!token){s->state=OGBOOT_RESTART_WAIT_IDLE;s->blocked++;return 0;}
 if(!same(&p)||!matches(&p)||!s->ops.idle_validate(s->ops.context,token)){
  s->ops.idle_release(s->ops.context,token);s->state=OGBOOT_RESTART_CHANGED;return 0;
 }
 if(!s->image.valid||s->image.value!=p.requested||s->image.revision!=p.revision){
  if(ogboot_image_save(s->image_io,&s->region,p.requested,p.revision,&s->image)){s->ops.idle_release(s->ops.context,token);s->state=OGBOOT_RESTART_SAVE_FAILED;return -1;}
  if(!same(&p)||!matches(&p)){s->ops.idle_release(s->ops.context,token);s->state=OGBOOT_RESTART_CHANGED;return 0;}
 }
 /* A canceled request may already have changed the image flag. Restore that
  * authoritative disk value too, even when current applied mode needs no reset. */
 if(p.requested==p.applied&&p.applied_valid){s->ops.idle_release(s->ops.context,token);s->state=OGBOOT_RESTART_IDLE;return 0;}
 if(!same(&p)||!matches(&p)||!ogboot_request_seal(p.requested,p.revision)){
  s->ops.idle_release(s->ops.context,token);s->state=OGBOOT_RESTART_CHANGED;return 0;
 }
 if(!s->ops.idle_validate(s->ops.context,token)||!same(&p)||!matches(&p)){
  ogboot_request_unseal();s->ops.idle_release(s->ops.context,token);s->state=OGBOOT_RESTART_CHANGED;return 0;
 }
 /* Linearization point is the successful seal: subsequent GUI confirmations
  * return busy/rejected instead of accepting a value an enqueued reboot misses. */
 if(s->ops.request_reboot(s->ops.context,0)!=1){
  ogboot_request_unseal();s->ops.idle_release(s->ops.context,token);s->state=OGBOOT_RESTART_CHANGED;return 0;
 }
 s->emitted=1;s->emitted_value=p.requested;s->emitted_revision=p.revision;s->requests++;s->state=OGBOOT_RESTART_ISSUED;
 s->ops.idle_release(s->ops.context,token);return 1;
}
int ogboot_native111_request_reboot(void *context,uint32_t reason){
 (void)context;if(reason)return 0;((void(*)(uint32_t))(uintptr_t)0xe0657fc0)(0);return 1;
}
int ogboot_restart_status(const OGBOOTRestart *s,OGBOOTControlStatus *out){
 if(!s||!out||!ogboot_selection(&out->selection))return 0;
 out->durable_valid=s->image.valid;out->durable=s->image.value;out->durable_revision=s->image.revision;out->durable_generation=s->image.generation;
 out->cfg_valid=ogboot_store.have;out->cfg_value=ogboot_store.durable;out->cfg_revision=ogboot_store.durable_revision;
 out->state=s->state;out->reboot_issued=s->emitted;out->last_image_error=s->image.error;out->last_cfg_error=ogboot_store.error;return 1;
}
