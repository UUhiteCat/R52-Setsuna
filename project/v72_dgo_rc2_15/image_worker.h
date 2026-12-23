#ifndef PHOTO_IMAGE_WORKER_H
#define PHOTO_IMAGE_WORKER_H
#include "lut.h"
typedef struct {uint8_t *image;uint64_t mapped;uint32_t selection,valid,revision;uint64_t token;} ConsumerTable;
extern ConsumerTable tables[4];
#define PHOTO_PREPARED_VALID (1ull<<20)
#define PHOTO_PREPARED_BANK (1ull<<21)
#define PHOTO_PREPARED_PACKED 0xfffffu
#define PHOTO_TABLE_BYTES 19904u
uint32_t photo_atomic_load32(const uint32_t *p);
void photo_atomic_store32(uint32_t *p,uint32_t value);
uint64_t photo_atomic_load64(const uint64_t *p);
void photo_atomic_store64(uint64_t *p,uint64_t value);
int photo_worker_prepare(void);
void photo_image_request_changed(void);
void photo_lut_log(uint32_t event,uint32_t first,uint32_t second);
void photo_image_worker_tick(uint32_t now);
uint64_t photo_prepared_token(void);
int photo_prepared_copy(uint64_t token,uint8_t *destination);
void photo_defer_revision(uint32_t revision);
int photo_selection_settled(void);
#endif
