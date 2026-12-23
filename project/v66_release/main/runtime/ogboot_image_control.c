#include "ogboot_image_control.h"
static uint32_t get(const uint8_t *p){return p[0]|(uint32_t)p[1]<<8|(uint32_t)p[2]<<16|(uint32_t)p[3]<<24;}
static void put(uint8_t *p,uint32_t v){for(uint32_t i=0;i<4;i++)p[i]=(uint8_t)(v>>(8*i));}
static uint32_t crc(const uint8_t *p){volatile uint32_t c=~0u;for(uint32_t i=0;i<28;i++){c^=p[i];for(uint32_t j=0;j<8;j++)c=(c>>1)^(0xedb88320u&(0u-(c&1)));}return ~c;}
void ogboot_image_encode(uint8_t r[32],const OGBOOTImageControl *c){
 if(!r||!c)return;put(r,0x42434752);put(r+4,0x00200001);put(r+8,c->value);put(r+12,~c->value);
 put(r+16,c->generation);put(r+20,c->build_tag);put(r+24,c->image_bytes);put(r+28,crc(r));
}
int ogboot_image_decode(const uint8_t r[32],uint32_t tag,uint32_t bytes,OGBOOTImageControl *out){
 if(!r||!out||!tag||bytes<32||bytes>0x7fffffffu||get(r)!=0x42434752||get(r+4)!=0x00200001||
  !ogboot_state_valid(get(r+8))||get(r+12)!=~get(r+8)||get(r+20)!=tag||get(r+24)!=bytes||get(r+28)!=crc(r))return 0;
 out->value=get(r+8);out->generation=get(r+16);out->build_tag=tag;out->image_bytes=bytes;return 1;
}
uint32_t ogboot_image_boot_value(const uint8_t r[32],uint32_t tag,uint32_t bytes,uint32_t *generation){
 OGBOOTImageControl c;if(generation)*generation=0;if(!ogboot_image_decode(r,tag,bytes,&c))return 0;
 if(generation)*generation=c.generation;return c.value;
}
static int args(const OGBOOTImageIO *io,const OGBOOTImageRegion *r){
 if(!(io&&io->open_read&&io->open_update&&io->seek&&io->read&&io->write&&io->close&&r&&r->path))return 0;
 const char *expected=r->image_bytes==0xc800?"A:/S1_AUTOEXEC.BIN":"A:/AUTOEXEC.BIN";
 uint32_t k=0;while(expected[k]&&r->path[k]==expected[k])k++;if(expected[k]||r->path[k])return 0;
 if(r->image_bytes==0xc800 && r->offset!=0xfe0)return 0;
 return
  r->build_tag&&r->image_bytes>=32&&r->image_bytes<=0x7fffffffu&&!(r->offset&3u)&&r->offset<=r->image_bytes-32;
}
static int exact_read(const OGBOOTImageIO *o,int32_t fd,uint8_t *p,uint32_t n){
 uint32_t done=0;while(done<n){int64_t got=o->read(o->context,fd,p+done,n-done);if(got<=0||(uint64_t)got>n-done)return 0;done+=(uint32_t)got;}return 1;
}
static int seek_region(const OGBOOTImageIO *o,const OGBOOTImageRegion *r,int32_t fd){
 int64_t end=o->seek(o->context,fd,0,2);if(end<0||(uint64_t)end!=r->image_bytes)return OGBOOT_IMAGE_SIZE;
 int64_t pos=o->seek(o->context,fd,r->offset,0);return pos<0||(uint64_t)pos!=r->offset?OGBOOT_IMAGE_SEEK:0;
}
static int read_raw(const OGBOOTImageIO *o,const OGBOOTImageRegion *r,uint8_t out[32]){
 int32_t fd=o->open_read(o->context,r->path);if(fd<0)return OGBOOT_IMAGE_OPEN;
 int error=seek_region(o,r,fd);if(!error&&!exact_read(o,fd,out,32))error=OGBOOT_IMAGE_READ;
 if(o->close(o->context,fd)&&!error)error=OGBOOT_IMAGE_CLOSE;return error;
}
int ogboot_image_read(const OGBOOTImageIO *o,const OGBOOTImageRegion *r,OGBOOTImageControl *out){
 if(!args(o,r)||!out)return OGBOOT_IMAGE_ARGUMENT;uint8_t data[32];int error=read_raw(o,r,data);if(error)return error;
 return ogboot_image_decode(data,r->build_tag,r->image_bytes,out)?0:OGBOOT_IMAGE_IDENTITY;
}
/* Only touches the owned record; used for commit and bounded restoration after
 * a detected failure. It never creates, truncates or replaces a startup file. */
static int write_raw(const OGBOOTImageIO *o,const OGBOOTImageRegion *r,const uint8_t data[32]){
 int32_t fd=o->open_update(o->context,r->path);if(fd<0)return OGBOOT_IMAGE_OPEN;
 int error=seek_region(o,r,fd);uint32_t done=0;
 while(!error&&done<32){uint32_t end=done<28?28:32;int64_t got=o->write(o->context,fd,data+done,end-done);if(got<=0||(uint64_t)got>end-done){error=OGBOOT_IMAGE_WRITE;break;}done+=(uint32_t)got;}
 if(o->close(o->context,fd)&&!error)error=OGBOOT_IMAGE_CLOSE;if(error)return error;
 uint8_t check[32];error=read_raw(o,r,check);if(error)return error;
 for(uint32_t i=0;i<32;i++)if(check[i]!=data[i])return OGBOOT_IMAGE_VERIFY;
 return 0;
}
int ogboot_image_save(const OGBOOTImageIO *o,const OGBOOTImageRegion *r,uint32_t value,uint32_t revision,OGBOOTImageReceipt *receipt){
 if(!receipt)return OGBOOT_IMAGE_ARGUMENT;
 receipt->valid=0;receipt->attempts++;receipt->revision=revision;
 int error=OGBOOT_IMAGE_ARGUMENT;
 if(!args(o,r)||r->image_bytes!=0x148000||r->offset!=0x1fc0||!ogboot_state_valid(value))goto failed;
 OGBOOTImageRegion peer={"A:/S1_AUTOEXEC.BIN",0xfe0,0xc800,r->build_tag};
 uint8_t before_main[32],before_peer[32],next_main[32],next_peer[32];
 OGBOOTImageControl main,secondary;
 error=read_raw(o,r,before_main);if(error)goto failed;
 error=read_raw(o,&peer,before_peer);if(error)goto failed;
 if(!ogboot_image_decode(before_main,r->build_tag,r->image_bytes,&main)||
    !ogboot_image_decode(before_peer,peer.build_tag,peer.image_bytes,&secondary)||
    main.value!=secondary.value||main.generation!=secondary.generation){error=OGBOOT_IMAGE_IDENTITY;goto failed;}
 uint32_t generation=main.generation;
 if(main.value!=value){
  generation++;
  main.value=value;main.generation=generation;secondary.value=value;secondary.generation=generation;
  ogboot_image_encode(next_main,&main);ogboot_image_encode(next_peer,&secondary);
  error=write_raw(o,&peer,next_peer);
  if(!error)error=write_raw(o,r,next_main);
  if(error){
   /* Both old records were read/validated before any write. Restore exact
    * bytes even if a partial write has invalidated the on-card CRC. */
   int rollback_main=write_raw(o,r,before_main);
   int rollback_peer=write_raw(o,&peer,before_peer);
   if(rollback_main||rollback_peer)error|=0x100;
   goto failed;
  }
 }
 receipt->value=value;receipt->generation=generation;receipt->error=0;receipt->valid=1;receipt->saves++;return 0;
failed:receipt->error=(uint32_t)error;return error;
}
