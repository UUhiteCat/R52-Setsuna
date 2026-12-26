/* OGSettings owns the card, allocator and playback table. The GUI publishes
 * requests only. Share the integer WAV parser and resampler with V7.2. */
#include "sound.h"
#define SOUND_CODEC_ONLY
#include "../v72_dgo_rc2_20/sound.c"

extern int photo_card_load(const char *, void *, u32);
extern int photo_card_save(const char *, const void *, u32);

typedef struct { uint16_t attr, pad[3]; u64 size, time1, time2; char name[104]; } Entry;
_Static_assert(sizeof(Entry) == 0x88, "FW132 directory ABI");
#define FIRST ((uintptr_t (*)(const char *, Entry *))0xe115ea50ul)
#define NEXT  ((int (*)(uintptr_t, Entry *))0xe115eb70ul)
#define END   ((int (*)(uintptr_t))0xe115ec40ul)

#define ROOT "?:/CFG/SOUND/"
#define NAME_BYTES 104
#define API __attribute__((section(".sound_api")))
#define GET(x) __atomic_load_n(&(x), __ATOMIC_ACQUIRE)
#define SET(x, v) __atomic_store_n(&(x), (v), __ATOMIC_RELEASE)

typedef struct { int16_t *pcm; u32 bytes; } Clip;
typedef struct {
    char names[SOUND_LIMIT][NAME_BYTES];
    char settings[sizeof("?:/CFG/SOUND.CFG")];
    char path[sizeof(ROOT) - 1 + NAME_BYTES];
    u32 count, automatic;
    volatile Sample *slot;
    Clip clips[SOUND_LIMIT];
    int16_t *backup;
    u32 current, publishing, pending;
} Library;
typedef struct {
    Library *library;
    u32 requested, completed, selected, status, ticks;
} State;
_Static_assert(sizeof(State) <= 48, "original sound receipt");
extern State sound_state;

API u32 sound_count(void) {
    Library *lib = GET(sound_state.library);
    return lib ? lib->count : 0;
}
API const char *sound_name(u32 i) {
    Library *lib = GET(sound_state.library);
    return lib && i >= SOUND_FIRST && i < lib->count ? lib->names[i] : "";
}
API u32 sound_selected(void) {
    u32 r = GET(sound_state.requested);
    return GET(sound_state.completed) == r ? GET(sound_state.selected) : (r & 255);
}
API u32 sound_status(void) {
    if (!GET(sound_state.library) && GET(sound_state.status) != SOUND_FAILED) return SOUND_BUSY;
    u32 r = GET(sound_state.requested);
    return GET(sound_state.completed) == r ? GET(sound_state.status) : SOUND_BUSY;
}
API void sound_select(u32 i) {
    if (i < sound_count()) {
        /* One GUI writer. A new sequence allows a retry of the same item. */
        u32 seq = GET(sound_state.requested) >> 8;
        SET(sound_state.requested, ((seq + 1) << 8) | i);
    }
}

static void copy(char *to, const char *from) {
    while ((*to++ = *from++)) {}
}
static int compare(const char *a, const char *b) {
    while (*a && *a == *b) { a++; b++; }
    return (uint8_t)*a - (uint8_t)*b;
}
static int same_ascii(const char *a, const char *lower) {
    while (*lower)
        if ((*a++ | 32) != *lower++) return 0;
    return *a == 0;
}

/* Keep SHUTTER.WAV first even when the directory exceeds the menu cap. The
 * other names are ordered by their original bytes, independent of FAT order. */
__attribute__((noinline, section(".sound_open")))
static void scan(Library *lib) {
    lib->count = SOUND_FIRST;
    lib->automatic = SOUND_CANON;
    Entry e;
    e.name[0] = 0;
    uintptr_t h = FIRST(lib->path, &e);
    if (!h || (h & 1)) return;
    u32 first = SOUND_FIRST;
    int done = 0;
    for (u32 visits = 0; visits < 128 && e.name[0]; visits++) {
        char *name = e.name;
        u32 n = 0;
        if (!(e.attr & 0x16) && *name != '.') {
            while (n < NAME_BYTES && name[n]) {
                if (name[n] == '/' || name[n] == '\\' || name[n] == ':') { n = 0; break; }
                n++;
            }
        }
        if (n > 4 && n < NAME_BYTES && same_ascii(name + n - 4, ".wav")) {
            u32 pos = first;
            if (same_ascii(name, "shutter.wav")) {
                pos = SOUND_FIRST;
                first = SOUND_FIRST + 1;
            } else {
                while (pos < lib->count && compare(name, lib->names[pos]) > 0) pos++;
            }
            if (pos < SOUND_LIMIT) {
                if (lib->count < SOUND_LIMIT) lib->count++;
                for (u32 i = lib->count - 1; i > pos; i--)
                    copy(lib->names[i], lib->names[i - 1]);
                copy(lib->names[pos], name);
            }
        }
        int rc = NEXT(h, &e);
        if (rc) { done = rc == 1; break; }
    }
    if (!e.name[0]) done = 1;
    if (END(h)) done = 0;
    if (first > SOUND_FIRST || (done && lib->count == SOUND_FIRST + 1))
        lib->automatic = SOUND_FIRST;
}

/* The player obtains the PCM pointer and byte length independently. Pad
 * every new buffer to the largest possible length and retain it for this
 * boot. Even a queued request holding any old menu pointer remains valid.
 * Reusing one immutable buffer per visited file bounds RAM across switches. */
__attribute__((noinline, section(".sound_pcm")))
static int prepare(Library *lib, u32 index) {
    Clip *clip = &lib->clips[index];
    if (clip->pcm) return 1;
    copy(lib->path + sizeof(ROOT) - 1, lib->names[index]);
    int fd = OPEN(lib->path, 0);
    if (fd < 0) return 0;
    Format f;
    u32 n = parse(fd, &f);
    int16_t *pcm = n ? ALLOC(4 * RATE) : 0;
    int ok = 0;
    if (pcm) {
        u32 count = ((u32)(((u64)(n / f.stride) * RATE) / f.rate) + 1) & ~1u;
        clip->bytes = count * 2 < ORIGINAL ? ORIGINAL : count * 2;
        ok = convert(fd, &f, n, pcm, 2 * RATE) == PUBLISHED;
    }
    if (CLOSE(fd)) ok = 0;
    if (!ok) {
        if (pcm) FREE(pcm);
        return 0;
    }
    clip->pcm = pcm;
    return 1;
}

static int owns(Library *lib) {
    volatile Sample *t = TABLE;
    volatile Sample *slot = lib->slot;
    return t && &t[3] == slot && slot->khz == 24 && slot->bits == 16 &&
           slot->channels == 1 && slot->bytes == lib->clips[lib->current].bytes &&
           slot->pcm == (u64)lib->clips[lib->publishing].pcm;
}

static void finish(State *s, Library *lib, u32 request, u32 status) {
    if (status == SOUND_OK) {
        u32 index = request & 255;
        SET(s->selected, index);
        if (request >= 256 && GET(s->requested) == request &&
            !photo_card_save(lib->settings, lib->names[index], NAME_BYTES))
            status = SOUND_UNSAVED;
    }
    SET(s->status, status);
    SET(s->completed, request);
}

static void boot(State *s) {
    volatile Sample *t = TABLE;
    u32 drive = volume_receipt[5];
    if (!t || ((uintptr_t)t & 7) || (uintptr_t)t < 0x10000 || (uintptr_t)t > 0x5ffffe20 ||
        !t[3].pcm || t[3].bytes != ORIGINAL || t[3].khz != 24 ||
        t[3].bits != 16 || t[3].channels != 1 || (drive != 'A' && drive != 'B')) return;
    Library *lib = ALLOC(sizeof(*lib));
    if (!lib) return;
    for (u32 i = 0; i < sizeof(*lib); i++) ((uint8_t *)lib)[i] = 0;
    lib->slot = &t[3];
    lib->current = lib->publishing = SOUND_CANON;
    lib->clips[SOUND_CANON].pcm = (int16_t *)t[3].pcm;
    lib->clips[SOUND_CANON].bytes = ORIGINAL;
    copy(lib->names[SOUND_AUTO], "AUTO");
    copy(lib->names[SOUND_CANON], "CANON");
    copy(lib->path, ROOT);
    copy(lib->settings, "?:/CFG/SOUND.CFG");
    lib->settings[0] = lib->path[0] = (char)drive;
    scan(lib);
    char saved[NAME_BYTES];
    u32 index = SOUND_AUTO;
    if (photo_card_load(lib->settings, saved, sizeof(saved))) {
        saved[NAME_BYTES - 1] = 0;
        while (index < lib->count && compare(saved, lib->names[index])) index++;
    }
    SET(s->selected, SOUND_CANON);
    SET(s->completed, ~0u);
    SET(s->requested, index < lib->count ? index : SOUND_CANON);
    SET(s->library, lib);
}

__attribute__((noinline))
static void update(State *s) {
    Library *lib = GET(s->library);
    if (!lib) {
        if (s->ticks < 30) boot(s);
        if (!GET(s->library)) {
            if (s->ticks < 30 && ++s->ticks == 30) SET(s->status, SOUND_FAILED);
            return;
        }
        lib = GET(s->library);
    }
    /* Increase the length a full OGSettings period after first exposing a
     * pointer. A later GUI request waits until this pair is consistent. */
    if (lib->pending) {
        u32 request = lib->pending - 1;
        lib->pending = 0;
        if (!owns(lib)) { finish(s, lib, request, SOUND_FAILED); return; }
        lib->current = lib->publishing;
        SET(lib->slot->bytes, lib->clips[lib->current].bytes);
        finish(s, lib, request, SOUND_OK);
        return;
    }
    u32 request = GET(s->requested);
    if (request == GET(s->completed)) return;
    u32 index = request & 255;
    if (!index) index = lib->automatic;
    if (!owns(lib) || !prepare(lib, index)) goto fail;
    if (index == lib->current) { finish(s, lib, request, SOUND_OK); return; }
    /* Keep a padded copy before replacing the firmware buffer. Returning
     * to Canon then needs neither the original allocation nor spare RAM. */
    if (!lib->backup) {
        int16_t *p = ALLOC(4 * RATE);
        if (!p) goto fail;
        if (!owns(lib)) { FREE(p); goto fail; }
        int16_t *from = lib->clips[SOUND_CANON].pcm;
        for (u32 i = 0; i < 2 * RATE; i++) p[i] = i < ORIGINAL / 2 ? from[i] : 0;
        lib->backup = p;
    }
    if (!owns(lib)) goto fail;
    lib->clips[SOUND_CANON].pcm = lib->backup;
    lib->publishing = index;
    SET(lib->slot->pcm, (u64)lib->clips[index].pcm);
    lib->pending = request + 1;
    return;
fail:
    finish(s, lib, request, SOUND_FAILED);
}

extern void battery_tick(uint32_t now);

__attribute__((section(".sound_tick")))
int sound_tick(void *service, u32 now) {
    update(&sound_state);
    battery_tick(now);
    return photo_service_tick(service, now);
}
