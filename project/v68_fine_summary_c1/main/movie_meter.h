#ifndef MOVIE_METER_H
#define MOVIE_METER_H
#include <stdint.h>

/* The measured audio, container and padding overhead fits in one byte. */
typedef struct __attribute__((packed)) {
    uint16_t video_mbps;
    uint8_t file_overhead_mbps;
} MovieMeterRate;
const MovieMeterRate *movie_meter_preview(unsigned format_key, unsigned rate, unsigned quality);
unsigned movie_raw_preview_id(unsigned resolution, unsigned rate, unsigned quality);
int movie_meter_menu(uintptr_t view, unsigned format_key, unsigned rate, unsigned quality);
unsigned movie_title(uintptr_t view, unsigned id, const char *text);
#endif
