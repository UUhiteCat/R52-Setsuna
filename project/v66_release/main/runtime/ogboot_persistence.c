#include "ogboot_menu.h"
OGBOOTStore ogboot_store;
static uint32_t get(const uint8_t *p){return p[0]|(uint32_t)p[1]<<8|(uint32_t)p[2]<<16|(uint32_t)p[3]<<24;}
static void put(uint8_t *p,uint32_t v){for(uint32_t i=0;i<4;i++)p[i]=(uint8_t)(v>>(8*i));}
static uint32_t crc(const uint8_t *p){volatile uint32_t c=~0u;for(uint32_t i=0;i<28;i++){c^=p[i];for(uint32_t j=0;j<8;j++)c=(c>>1)^(0xedb88320u&(0u-(c&1)));}return ~c;}
static const char *path(uint32_t slot){return slot?"A:/R52SW1.CFG":"A:/R52SW0.CFG";}
static int valid(const OGBOOTIO *o){return o&&o->open_read&&o->create&&o->read&&o->write&&o->close&&o->remove;}
static int read_record(const OGBOOTIO *o,uint32_t slot,uint8_t out[32]){
 int32_t fd=o->open_read(o->context,path(slot));if(fd<0)return 0;uint32_t done=0;int okay=1;
 while(done<32){int64_t n=o->read(o->context,fd,out+done,32-done);if(n<=0||(uint64_t)n>32-done){okay=0;break;}done+=(uint32_t)n;}
 uint8_t extra;if(okay&&o->read(o->context,fd,&extra,1)!=0)okay=0;if(o->close(o->context,fd))okay=0;return okay;
}
int ogboot_persistence_boot(const OGBOOTIO *o){
 if(!valid(o))return -1;OGBOOTStore *s=&ogboot_store;
 for(uint32_t i=0;i<sizeof(*s);i++)((volatile uint8_t *)s)[i]=0;s->slot=2;
 for(uint32_t i=0;i<2;i++){
  uint8_t r[32];if(!read_record(o,i,r)||get(r)!=0x46434752||get(r+4)!=0x00200001||!ogboot_state_valid(get(r+12))||get(r+16)!=0||get(r+20)!=0||get(r+24)!=~get(r+8)||get(r+28)!=crc(r))continue;
  uint32_t gen=get(r+8);if(!s->have||(int32_t)(gen-s->generation)>0){s->have=1;s->slot=i;s->generation=gen;s->durable=get(r+12);}
 }
 /* Storage bootstrap never publishes or resets GUI state. The sole authority
  * is loaded embedded policy, published once by restart_init after this call. */
 s->request=s->durable;__atomic_store_n(&s->ready,1,__ATOMIC_RELEASE);return (int)s->have;
}
void ogboot_confirmed(uint32_t value,uint32_t revision){
 OGBOOTStore *s=&ogboot_store;if(!ogboot_state_valid(value)||!__atomic_load_n(&s->ready,__ATOMIC_ACQUIRE))return;
 uint32_t n=__atomic_load_n(&s->seq,__ATOMIC_SEQ_CST);__atomic_store_n(&s->seq,n+1,__ATOMIC_SEQ_CST);
 __atomic_store_n(&s->request,value,__ATOMIC_SEQ_CST);__atomic_store_n(&s->request_revision,revision,__ATOMIC_SEQ_CST);__atomic_store_n(&s->seq,n+2,__ATOMIC_SEQ_CST);
}
static uint32_t write_record(const OGBOOTIO *o,uint32_t slot,const uint8_t r[32]){
 int32_t fd=o->open_read(o->context,path(slot));if(fd>=0){if(o->close(o->context,fd))return 1;if(o->remove(o->context,path(slot)))return 2;}
 fd=o->create(o->context,path(slot));if(fd<0)return 3;uint32_t done=0,error=0;
 while(done<32){uint32_t end=done<28?28:32;int64_t n=o->write(o->context,fd,r+done,end-done);if(n<=0||(uint64_t)n>end-done){error=4;break;}done+=(uint32_t)n;}
 if(o->close(o->context,fd)&&!error)error=5;if(error)return error;
 uint8_t check[32];if(!read_record(o,slot,check))return 6;for(uint32_t i=0;i<32;i++)if(check[i]!=r[i])return 7;return 0;
}
int ogboot_persistence_tick(const OGBOOTIO *o,uint32_t now){
 OGBOOTStore *s=&ogboot_store;if(!valid(o)||!__atomic_load_n(&s->ready,__ATOMIC_ACQUIRE))return 0;
 uint32_t n=__atomic_load_n(&s->seq,__ATOMIC_SEQ_CST);if((n&1)||n==s->saved)return 0;
 uint32_t value=__atomic_load_n(&s->request,__ATOMIC_SEQ_CST),revision=__atomic_load_n(&s->request_revision,__ATOMIC_SEQ_CST);if(n!=__atomic_load_n(&s->seq,__ATOMIC_SEQ_CST))return 1;
 if(n!=s->seen){s->seen=n;if(!s->failures)s->due=now+250;return 1;}
 if((int32_t)(now-s->due)<0)return 1;
 uint8_t r[32];uint32_t gen=s->generation+1;put(r,0x46434752);put(r+4,0x00200001);put(r+8,gen);put(r+12,value);put(r+16,0);put(r+20,0);put(r+24,~gen);put(r+28,crc(r));
 uint32_t slot=s->have?(s->slot^1):0;s->inflight=1;s->error=write_record(o,slot,r);s->inflight=0;
 if(s->error){s->failures++;s->due=now+1000;return -1;}
 s->durable=value;s->durable_revision=revision;s->generation=gen;s->slot=slot;s->have=1;s->saved=n;s->saves++;s->failures=0;return 2;
}
