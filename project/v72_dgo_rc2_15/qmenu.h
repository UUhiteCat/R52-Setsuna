#ifndef PHOTO_QMENU_H
#define PHOTO_QMENU_H
#include "lut.h"
typedef struct {uint8_t slots[12];uint32_t present,revision,saved,generation,slot;} PhotoQLayout;
extern PhotoQLayout photo_q_layout;
int photo_available(void);
int photo_choose_look(uint32_t index);
int photo_choose_look_deferred(uint32_t index);
uint32_t photo_qmenu(uint64_t,uint32_t,NativeFrame *,const NativeFrame *);
void photo_q_storage_boot(void);
void photo_q_storage_tick(void);
int photo_card_load(const char *,void *,uint32_t);
int photo_card_save(const char *,const void *,uint32_t);
uint32_t photo_card_crc(const void *,uint32_t);
#endif
