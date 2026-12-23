#include "ogboot_image_control.h"
static int32_t rdopen(void *c,const char *p){(void)c;return ((int32_t(*)(const char *,uint32_t))(uintptr_t)0xe115dfe0)(p,0);}
static int32_t upopen(void *c,const char *p){(void)c;return ((int32_t(*)(const char *,uint32_t))(uintptr_t)0xe115dfe0)(p,1);}
static int64_t seekfile(void *c,int32_t fd,int64_t offset,uint32_t origin){
 (void)c;/* Restrict to signed32-bit image sizes/offsets; native CLI checks w0. */
 int64_t raw=((int64_t(*)(int32_t,int64_t,uint32_t))(uintptr_t)0xe115e760)(fd,offset,origin);return (int32_t)raw;
}
static int64_t rd(void *c,int32_t fd,void *p,uint32_t n){(void)c;return ((int64_t(*)(int32_t,void *,uint64_t))(uintptr_t)0xe115e2b0)(fd,p,n);}
static int64_t wr(void *c,int32_t fd,const void *p,uint32_t n){(void)c;return ((int64_t(*)(int32_t,const void *,uint64_t))(uintptr_t)0xe115e4b0)(fd,p,n);}
static int32_t closefile(void *c,int32_t fd){(void)c;return ((int32_t(*)(int32_t))(uintptr_t)0xe115e160)(fd);}
const OGBOOTImageIO ogboot_image_native111_io={0,rdopen,upopen,seekfile,rd,wr,closefile};
