#include <stdint.h>

#define PLAYBACK_HEAP_END 0x02120000u
#define PLAYBACK_SHADOW 0x02138000u
#define PLAYBACK_RESIDENT 0x02139000u
#define PLAYBACK_STATE_ADDRESS 0x0213abc0u
#define PLAYBACK_L2 0x0213ac00u
#define PLAYBACK_L1_GROUP 0xdffc3800u
#define PLAYBACK_MAGIC 0x50424732u

typedef struct {
    uint32_t magic;
    uint32_t stage;
    uint32_t mask;
    uint32_t error;
    uint32_t old_descriptor;
    uint32_t new_descriptor;
    uint32_t file_width;
    uint32_t file_height;
    uint32_t playback_active;
    uint32_t geometry_calls;
    uint32_t ordinary_calls;
    uint32_t live_calls;
    uint32_t last_playback_pitch;
    uint32_t last_playback_allocated_height;
    uint32_t last_playback_width;
    uint32_t last_playback_height;
} PlaybackState;

#define PLAYBACK_STATE ((volatile PlaybackState *)PLAYBACK_STATE_ADDRESS)

void playback_clean_range(uint32_t start, uint32_t length);
void playback_enter_live(void);
void playback_enter_file(uint32_t width, uint32_t height);
uint32_t playback_is_fullheight_sraw(void);
