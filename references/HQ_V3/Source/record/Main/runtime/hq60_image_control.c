#include "hq60_image_control.h"
static uint32_t get(const uint8_t *p){return p[0]|(uint32_t)p[1]<<8|(uint32_t)p[2]<<16|(uint32_t)p[3]<<24;}
static void put(uint8_t *p,uint32_t v){for(uint32_t i=0;i<4;i++)p[i]=(uint8_t)(v>>(8*i));}
static uint32_t crc(const uint8_t *p){volatile uint32_t c=~0u;for(uint32_t i=0;i<28;i++){c^=p[i];for(uint32_t j=0;j<8;j++)c=(c>>1)^(0xedb88320u&(0u-(c&1)));}return ~c;}
void hq60_image_encode(uint8_t r[32],const HQ60ImageControl *c){
 if(!r||!c)return;put(r,0x43493648);put(r+4,0x00200001);put(r+8,c->value);put(r+12,~c->value);
 put(r+16,c->generation);put(r+20,c->build_tag);put(r+24,c->image_bytes);put(r+28,crc(r));
}
int hq60_image_decode(const uint8_t r[32],uint32_t tag,uint32_t bytes,HQ60ImageControl *out){
 if(!r||!out||!tag||bytes<32||bytes>0x7fffffffu||get(r)!=0x43493648||get(r+4)!=0x00200001||
  get(r+8)>1||get(r+12)!=~get(r+8)||get(r+20)!=tag||get(r+24)!=bytes||get(r+28)!=crc(r))return 0;
 out->value=get(r+8);out->generation=get(r+16);out->build_tag=tag;out->image_bytes=bytes;return 1;
}
uint32_t hq60_image_boot_value(const uint8_t r[32],uint32_t tag,uint32_t bytes,uint32_t *generation){
 HQ60ImageControl c;if(generation)*generation=0;if(!hq60_image_decode(r,tag,bytes,&c))return 0;
 if(generation)*generation=c.generation;return c.value;
}
static int args(const HQ60ImageIO *io,const HQ60ImageRegion *r){
 if(!(io&&io->open_read&&io->open_update&&io->seek&&io->read&&io->write&&io->close&&r&&r->path))return 0;
 const char *expected="A:/AUTOEXEC.BIN";uint32_t k=0;while(expected[k]&&r->path[k]==expected[k])k++;if(expected[k]||r->path[k])return 0;
 return
  r->build_tag&&r->image_bytes>=32&&r->image_bytes<=0x7fffffffu&&!(r->offset&3u)&&r->offset<=r->image_bytes-32;
}
static int exact_read(const HQ60ImageIO *o,int32_t fd,uint8_t *p,uint32_t n){
 uint32_t done=0;while(done<n){int64_t got=o->read(o->context,fd,p+done,n-done);if(got<=0||(uint64_t)got>n-done)return 0;done+=(uint32_t)got;}return 1;
}
static int seek_region(const HQ60ImageIO *o,const HQ60ImageRegion *r,int32_t fd){
 int64_t end=o->seek(o->context,fd,0,2);if(end<0||(uint64_t)end!=r->image_bytes)return HQ60_IMAGE_SIZE;
 int64_t pos=o->seek(o->context,fd,r->offset,0);return pos<0||(uint64_t)pos!=r->offset?HQ60_IMAGE_SEEK:0;
}
static int read_raw(const HQ60ImageIO *o,const HQ60ImageRegion *r,uint8_t out[32]){
 int32_t fd=o->open_read(o->context,r->path);if(fd<0)return HQ60_IMAGE_OPEN;
 int error=seek_region(o,r,fd);if(!error&&!exact_read(o,fd,out,32))error=HQ60_IMAGE_READ;
 if(o->close(o->context,fd)&&!error)error=HQ60_IMAGE_CLOSE;return error;
}
int hq60_image_read(const HQ60ImageIO *o,const HQ60ImageRegion *r,HQ60ImageControl *out){
 if(!args(o,r)||!out)return HQ60_IMAGE_ARGUMENT;uint8_t data[32];int error=read_raw(o,r,data);if(error)return error;
 return hq60_image_decode(data,r->build_tag,r->image_bytes,out)?0:HQ60_IMAGE_IDENTITY;
}
int hq60_image_save(const HQ60ImageIO *o,const HQ60ImageRegion *r,uint32_t value,uint32_t revision,HQ60ImageReceipt *receipt){
 if(!receipt)return HQ60_IMAGE_ARGUMENT;receipt->valid=0;receipt->attempts++;
 int error=HQ60_IMAGE_ARGUMENT;if(!args(o,r)||value>1)goto failed;
 HQ60ImageControl before;error=hq60_image_read(o,r,&before);if(error)goto failed;
 HQ60ImageControl next={value,before.generation+1,r->build_tag,r->image_bytes};uint8_t data[32];hq60_image_encode(data,&next);
 int32_t fd=o->open_update(o->context,r->path);if(fd<0){error=HQ60_IMAGE_OPEN;goto failed;}
 error=seek_region(o,r,fd);uint32_t done=0;
 while(!error&&done<32){uint32_t end=done<28?28:32;int64_t got=o->write(o->context,fd,data+done,end-done);if(got<=0||(uint64_t)got>end-done){error=HQ60_IMAGE_WRITE;break;}done+=(uint32_t)got;}
 if(o->close(o->context,fd)&&!error)error=HQ60_IMAGE_CLOSE;if(error)goto failed;
 uint8_t check[32];error=read_raw(o,r,check);if(error)goto failed;
 for(uint32_t i=0;i<32;i++)if(check[i]!=data[i]){error=HQ60_IMAGE_VERIFY;goto failed;}
 receipt->value=value;receipt->revision=revision;receipt->generation=next.generation;receipt->error=0;receipt->valid=1;receipt->saves++;return 0;
failed:receipt->error=(uint32_t)error;return error;
}
