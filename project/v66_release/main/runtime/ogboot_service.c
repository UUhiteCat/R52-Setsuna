#include "ogboot_service.h"
int ogboot_service_prepare(OGBOOTService *s,const OGBOOTServiceConfig *config){
 if(!s||!config||!config->cfg_io||!config->image_io||__atomic_load_n(&s->prepared,__ATOMIC_ACQUIRE))return 0;
 volatile uint8_t copy[sizeof(*config)];for(uint32_t i=0;i<sizeof(*config);i++)copy[i]=((const volatile uint8_t *)config)[i];
 for(uint32_t i=0;i<sizeof(*s);i++)((volatile uint8_t *)s)[i]=0;
 for(uint32_t i=0;i<sizeof(*config);i++)((volatile uint8_t *)&s->config)[i]=copy[i];
 __atomic_store_n(&s->prepared,1,__ATOMIC_RELEASE);return 1;
}
int ogboot_service_start_once(OGBOOTService *s){
 if(!s||!__atomic_load_n(&s->prepared,__ATOMIC_ACQUIRE))return -1;uint32_t zero=0;
 if(!__atomic_compare_exchange_n(&s->start_claim,&zero,1,0,__ATOMIC_ACQ_REL,__ATOMIC_ACQUIRE))return 0;
 uint64_t task=((uint64_t(*)(const char *,uint32_t,uint32_t,void(*)(void *),void *))(uintptr_t)0xe144eca0)("OGSettings",29,16384,ogboot_service_entry,s);
 __atomic_store_n(&s->task,task,__ATOMIC_RELEASE);
 if(!task||(task&1u)){s->error=1;__atomic_store_n(&s->exited,1,__ATOMIC_RELEASE);return -2;}return 1;
}
int ogboot_service_tick(OGBOOTService *s,uint32_t now){
 if(!s||!__atomic_load_n(&s->prepared,__ATOMIC_ACQUIRE)||__atomic_load_n(&s->stop,__ATOMIC_ACQUIRE))return 0;
 if(!s->storage_booted){
  if(!s->config.fs_ready||s->config.fs_ready(s->config.fs_context)!=1)return 0;
  if(ogboot_persistence_boot(s->config.cfg_io)<0){s->error=2;return -1;}
  ogboot_restart_init(&s->restart,&s->config.restart,s->config.loaded_boot_valid?&s->config.loaded_boot:0,s->config.image_io,&s->config.region);
  s->storage_booted=1;
 }
 s->ticks++;s->clock_ms=now;return ogboot_restart_step(&s->restart,s->config.cfg_io,now);
}
void ogboot_service_entry(void *arg){
 OGBOOTService *s=arg;if(!s||!__atomic_load_n(&s->prepared,__ATOMIC_ACQUIRE))return;
 __atomic_store_n(&s->running,1,__ATOMIC_RELEASE);
 while(!__atomic_load_n(&s->stop,__ATOMIC_ACQUIRE)&&!s->restart.emitted){
  (void)ogboot_service_tick(s,s->clock_ms);
  ((void(*)(uint32_t))(uintptr_t)0xe144ea38)(100);s->clock_ms+=100;
 }
 __atomic_store_n(&s->running,0,__ATOMIC_RELEASE);__atomic_store_n(&s->exited,1,__ATOMIC_RELEASE);
}
void ogboot_service_stop(OGBOOTService *s){if(s)__atomic_store_n(&s->stop,1,__ATOMIC_RELEASE);}
