#ifndef HQ60_IMAGE_CONTROL_H
#define HQ60_IMAGE_CONTROL_H
#include "hq60_menu.h"
#define HQ60_IMAGE_CONTROL_BYTES 32u
typedef struct {uint32_t value,generation,build_tag,image_bytes;} HQ60ImageControl;
typedef struct {const char *path;uint32_t offset,image_bytes,build_tag;} HQ60ImageRegion;
typedef struct {
 void *context;
 int32_t (*open_read)(void *,const char *);
 int32_t (*open_update)(void *,const char *); /* existing only, WR1, no create */
 int64_t (*seek)(void *,int32_t,int64_t,uint32_t);
 int64_t (*read)(void *,int32_t,void *,uint32_t);
 int64_t (*write)(void *,int32_t,const void *,uint32_t);
 int32_t (*close)(void *,int32_t);
} HQ60ImageIO;
enum {HQ60_IMAGE_ARGUMENT=1,HQ60_IMAGE_OPEN=2,HQ60_IMAGE_SIZE=3,HQ60_IMAGE_SEEK=4,
 HQ60_IMAGE_READ=5,HQ60_IMAGE_CLOSE=6,HQ60_IMAGE_IDENTITY=7,HQ60_IMAGE_WRITE=8,HQ60_IMAGE_VERIFY=9};
typedef struct {uint32_t valid,value,revision,generation,error,attempts,saves;} HQ60ImageReceipt;
void hq60_image_encode(uint8_t out[32],const HQ60ImageControl *);
/* Validates magic/version/value/complement/build-tag/size/CRC. Invalid=>return0;
 * the boot publisher must explicitly choose Off, never stale decoded memory. */
int hq60_image_decode(const uint8_t in[32],uint32_t tag,uint32_t image_bytes,HQ60ImageControl *);
uint32_t hq60_image_boot_value(const uint8_t in[32],uint32_t tag,uint32_t image_bytes,uint32_t *generation);
int hq60_image_read(const HQ60ImageIO *,const HQ60ImageRegion *,HQ60ImageControl *);
/* One existing file owner; bounds and file identity first, changes only32B,
 * closes and reopens to readback. GUI must never call. No create/remove API. */
int hq60_image_save(const HQ60ImageIO *,const HQ60ImageRegion *,uint32_t value,
 uint32_t revision,HQ60ImageReceipt *);
extern const HQ60ImageIO hq60_image_native111_io;
#endif
