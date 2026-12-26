#pragma once
#include <stdint.h>

/* Menu indices are stable until power-off. A count of zero means the boot
 * volume or the Canon table is not yet ready. The GUI never touches the card. */
enum { SOUND_AUTO, SOUND_CANON, SOUND_FIRST, SOUND_LIMIT = SOUND_FIRST + 8 };
enum { SOUND_OK, SOUND_BUSY, SOUND_FAILED, SOUND_UNSAVED };
uint32_t sound_count(void);
const char *sound_name(uint32_t index);
uint32_t sound_selected(void);
uint32_t sound_status(void);
void sound_select(uint32_t index);
