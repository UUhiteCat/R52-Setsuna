/* Calls are reached only if integration owner explicitly runs boot/tick.
 * This file is not a host-side device tool and creates no task. */
#include "ogboot_menu.h"
static int32_t rdopen(void *c,const char *p){(void)c;return ((int32_t(*)(const char *,uint32_t))(uintptr_t)0xe115dfe0)(p,0);}
static int32_t create(void *c,const char *p){(void)c;return ((int32_t(*)(const char *))(uintptr_t)0xe115e0a0)(p);}
static int64_t readbytes(void *c,int32_t fd,void *p,uint32_t n){(void)c;return ((int64_t(*)(int32_t,void *,uint64_t))(uintptr_t)0xe115e2b0)(fd,p,n);}
static int64_t writebytes(void *c,int32_t fd,const void *p,uint32_t n){(void)c;return ((int64_t(*)(int32_t,const void *,uint64_t))(uintptr_t)0xe115e4b0)(fd,p,n);}
static int32_t closefile(void *c,int32_t fd){(void)c;return ((int32_t(*)(int32_t))(uintptr_t)0xe115e160)(fd);}
static int32_t removefile(void *c,const char *p){(void)c;return ((int32_t(*)(const char *))(uintptr_t)0xe115e6a0)(p);}
const OGBOOTIO ogboot_native111_io={0,rdopen,create,readbytes,writebytes,closefile,removefile};
