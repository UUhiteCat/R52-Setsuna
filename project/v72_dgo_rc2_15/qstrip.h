#ifndef PHOTO_QSTRIP_H
#define PHOTO_QSTRIP_H
#include <stdint.h>
void photo_qstrip_reset(void);
void photo_qstrip_hide(uintptr_t dialog);
int photo_qstrip_dirty(void);
void photo_qstrip_draw(uintptr_t dialog);
/* 0: not ours; 1: consumed unchanged; 2: consumed with a visible change. */
int photo_qstrip_event(uint32_t event,uint32_t argument);
#endif
