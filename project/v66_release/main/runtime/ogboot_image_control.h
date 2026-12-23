#ifndef OGBOOT_IMAGE_CONTROL_H
#define OGBOOT_IMAGE_CONTROL_H
#include "ogboot_menu.h"
#define OGBOOT_IMAGE_CONTROL_BYTES 32u
typedef struct {uint32_t value,generation,build_tag,image_bytes;} OGBOOTImageControl;
typedef struct {const char *path;uint32_t offset,image_bytes,build_tag;} OGBOOTImageRegion;
typedef struct {
 void *context;
 int32_t (*open_read)(void *,const char *);
 int32_t (*open_update)(void *,const char *); /* existing only, WR1, no create */
 int64_t (*seek)(void *,int32_t,int64_t,uint32_t);
 int64_t (*read)(void *,int32_t,void *,uint32_t);
 int64_t (*write)(void *,int32_t,const void *,uint32_t);
 int32_t (*close)(void *,int32_t);
} OGBOOTImageIO;
enum {OGBOOT_IMAGE_ARGUMENT=1,OGBOOT_IMAGE_OPEN=2,OGBOOT_IMAGE_SIZE=3,OGBOOT_IMAGE_SEEK=4,
 OGBOOT_IMAGE_READ=5,OGBOOT_IMAGE_CLOSE=6,OGBOOT_IMAGE_IDENTITY=7,OGBOOT_IMAGE_WRITE=8,OGBOOT_IMAGE_VERIFY=9};
typedef struct {uint32_t valid,value,revision,generation,error,attempts,saves;} OGBOOTImageReceipt;
void ogboot_image_encode(uint8_t out[32],const OGBOOTImageControl *);
/* Validates magic/version/value/complement/build-tag/size/CRC. Invalid=>return0;
 * the boot publisher must explicitly choose Off, never stale decoded memory. */
int ogboot_image_decode(const uint8_t in[32],uint32_t tag,uint32_t image_bytes,OGBOOTImageControl *);
uint32_t ogboot_image_boot_value(const uint8_t in[32],uint32_t tag,uint32_t image_bytes,uint32_t *generation);
int ogboot_image_read(const OGBOOTImageIO *,const OGBOOTImageRegion *,OGBOOTImageControl *);
/* One existing file owner; bounds and file identity first, changes only32B,
 * closes and reopens to readback. GUI must never call. No create/remove API. */
int ogboot_image_save(const OGBOOTImageIO *,const OGBOOTImageRegion *,uint32_t value,
 uint32_t revision,OGBOOTImageReceipt *);
extern const OGBOOTImageIO ogboot_image_native111_io;
#endif
