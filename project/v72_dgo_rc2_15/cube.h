#ifndef PHOTO_CUBE_H
#define PHOTO_CUBE_H
#include <stdint.h>
/* read returns bytes, zero at EOF, negative on error; output is PLUTC01. */
typedef int (*CubeRead)(void *,void *,uint32_t);
enum {CUBE_OK=0,CUBE_IO=1,CUBE_FORMAT=2,CUBE_SIZE=3,CUBE_DOMAIN=4};
/* The caller supplies one 33-cube slot (431276 bytes). */
int photo_cube_convert(CubeRead,void *,void *,uint32_t *);
#endif
