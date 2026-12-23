#include "hq60_restart.h"
void hq60_restart_init(HQ60Restart *s,const HQ60RestartOps *ops,const HQ60ImageControl *boot,const HQ60ImageIO *image_io,const HQ60ImageRegion *region){
 if(!s)return;for(uint32_t i=0;i<sizeof(*s);i++)((volatile uint8_t *)s)[i]=0;
 if(ops)for(uint32_t i=0;i<sizeof(*ops);i++)((volatile uint8_t *)&s->ops)[i]=((const volatile uint8_t *)ops)[i];
 if(region)for(uint32_t i=0;i<sizeof(*region);i++)((volatile uint8_t *)&s->region)[i]=((const volatile uint8_t *)region)[i];s->image_io=image_io;
 if(boot&&boot->value<=1&&region&&boot->build_tag==region->build_tag&&boot->image_bytes==region->image_bytes){s->boot_value=boot->value;s->boot_generation=boot->generation;s->boot_have=1;}
 /* CFG remains a secondary preference log; the loaded image is authoritative. */
 hq60_menu_init(s->boot_value);
 s->initialized=hq60_store.ready;s->state=HQ60_RESTART_WAIT_STARTUP;
}
static int matches(const HQ60Selection *p){
 HQ60Store *s=&hq60_store;uint32_t n=__atomic_load_n(&s->seq,__ATOMIC_SEQ_CST);
 return !(n&1u)&&s->ready&&s->have&&!s->error&&!s->failures&&!s->inflight&&
  s->saved==n&&s->durable==p->requested&&s->durable_revision==p->revision&&
  __atomic_load_n(&s->request_revision,__ATOMIC_SEQ_CST)==p->revision&&
  n==__atomic_load_n(&s->seq,__ATOMIC_SEQ_CST);
}
static int same(const HQ60Selection *p){HQ60Selection q;return hq60_selection(&q)&&p->requested==q.requested&&p->revision==q.revision;}
int hq60_restart_step(HQ60Restart *s,const HQ60IO *io,uint32_t now){
 if(!s||!s->initialized)return 0;
 if(s->emitted){s->state=HQ60_RESTART_ISSUED;return 0;}
 int saved=hq60_persistence_tick(io,now);
 if(saved<0){if(s->ops.idle_release)s->ops.idle_release(s->ops.context,0);s->state=HQ60_RESTART_SAVE_FAILED;return -1;}
 if(!s->startup_confirmed){
  if(!s->ops.startup_consistent){s->state=HQ60_RESTART_NO_BACKEND;return 0;}
  int ready=s->ops.startup_consistent(s->ops.context,s->boot_value,s->boot_generation,s->boot_have);
  if(ready<=0){s->state=ready<0?HQ60_RESTART_STARTUP_MISMATCH:HQ60_RESTART_WAIT_STARTUP;return 0;}
  /* Only positive actual current-boot evidence can publish applied. */
  if(!hq60_mark_applied(s->boot_value,0))return 0;s->startup_confirmed=1;
 }
 HQ60Selection p;if(!hq60_selection(&p))return 0;
 if(!p.revision&&p.requested==p.applied&&p.applied_valid){s->state=HQ60_RESTART_IDLE;return 0;}
 if(!matches(&p)){s->state=HQ60_RESTART_WAIT_SAVE;return 0;}
 if(!s->image_io){s->state=HQ60_RESTART_NO_BACKEND;return 0;}
 /* Own native GUI exclusion must be acknowledged BEFORE changing the startup
  * image, not merely before reboot. CFG remains a small auxiliary preference. */
 if(!s->ops.idle_acquire||!s->ops.idle_validate||!s->ops.idle_release||!s->ops.request_reboot){s->state=HQ60_RESTART_NO_BACKEND;return 0;}
 uintptr_t token=s->ops.idle_acquire(s->ops.context,p.requested,p.revision);
 if(!token){s->state=HQ60_RESTART_WAIT_IDLE;s->blocked++;return 0;}
 if(!same(&p)||!matches(&p)||!s->ops.idle_validate(s->ops.context,token)){
  s->ops.idle_release(s->ops.context,token);s->state=HQ60_RESTART_CHANGED;return 0;
 }
 if(!s->image.valid||s->image.value!=p.requested||s->image.revision!=p.revision){
  if(hq60_image_save(s->image_io,&s->region,p.requested,p.revision,&s->image)){s->ops.idle_release(s->ops.context,token);s->state=HQ60_RESTART_SAVE_FAILED;return -1;}
  if(!same(&p)||!matches(&p)){s->ops.idle_release(s->ops.context,token);s->state=HQ60_RESTART_CHANGED;return 0;}
 }
 /* A canceled request may already have changed the image flag. Restore that
  * authoritative disk value too, even when current applied mode needs no reset. */
 if(p.requested==p.applied&&p.applied_valid){s->ops.idle_release(s->ops.context,token);s->state=HQ60_RESTART_IDLE;return 0;}
 if(!same(&p)||!matches(&p)||!hq60_request_seal(p.requested,p.revision)){
  s->ops.idle_release(s->ops.context,token);s->state=HQ60_RESTART_CHANGED;return 0;
 }
 if(!s->ops.idle_validate(s->ops.context,token)||!same(&p)||!matches(&p)){
  hq60_request_unseal();s->ops.idle_release(s->ops.context,token);s->state=HQ60_RESTART_CHANGED;return 0;
 }
 /* Linearization point is the successful seal: subsequent GUI confirmations
  * return busy/rejected instead of accepting a value an enqueued reboot misses. */
 if(s->ops.request_reboot(s->ops.context,0)!=1){
  hq60_request_unseal();s->ops.idle_release(s->ops.context,token);s->state=HQ60_RESTART_CHANGED;return 0;
 }
 s->emitted=1;s->emitted_value=p.requested;s->emitted_revision=p.revision;s->requests++;s->state=HQ60_RESTART_ISSUED;
 s->ops.idle_release(s->ops.context,token);return 1;
}
int hq60_native111_request_reboot(void *context,uint32_t reason){
 (void)context;if(reason)return 0;((void(*)(uint32_t))(uintptr_t)0xe0657fc0)(0);return 1;
}
int hq60_restart_status(const HQ60Restart *s,HQ60ControlStatus *out){
 if(!s||!out||!hq60_selection(&out->selection))return 0;
 out->durable_valid=s->image.valid;out->durable=s->image.value;out->durable_revision=s->image.revision;out->durable_generation=s->image.generation;
 out->cfg_valid=hq60_store.have;out->cfg_value=hq60_store.durable;out->cfg_revision=hq60_store.durable_revision;
 out->state=s->state;out->reboot_issued=s->emitted;out->last_image_error=s->image.error;out->last_cfg_error=hq60_store.error;return 1;
}
