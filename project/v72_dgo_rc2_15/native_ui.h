#ifndef PHOTO_NATIVE_UI_H
#define PHOTO_NATIVE_UI_H
#include "lut.h"
int photo_ui_open(void);
int photo_ui_start_native(void);
int photo_ui_start_q(uintptr_t dialog);
int photo_ui_is_open(void);
void photo_q_return(uintptr_t dialog);
void photo_ui_note_parent(uintptr_t dialog,uint32_t widget);
int photo_ui_native_factory(NativeFrame *frame);
int photo_choose_look(uint32_t index);
void photo_ui_notify(void);
int photo_manage_busy(void);
int photo_manage_named(uint32_t mode,const char *name);
int photo_profile_adjust(uint32_t slot,uint32_t field,int32_t value);
int photo_lut_imported(const char *cube);
#endif
