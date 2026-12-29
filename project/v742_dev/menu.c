/* Extend the native page-0 photo dispatcher after it has populated LUT/DGO.
 * Its retired PARAM ID already has the flat selector metadata for resource
 * 244. Only the four callbacks that used to expose PARAM need new behavior. */
#include "../v72_dgo_rc2_15/lut.h"
#include "sound.h"

typedef uint32_t u32;
typedef struct { u32 func; uint16_t widget, pad; } Row;
enum { SHUTTER = 0x4c550002, NAME_SIZE = 40 };
_Static_assert(sizeof(Row) == 8 && sizeof(LutOption) == 24, "FW132 menu ABI");

/* WinSys retains pointers after the callback. The GUI owns these views,
 * while OGSettings owns the immutable catalogue and actual playback data. */
static LutOption choices[SOUND_LIMIT];
static char labels[SOUND_LIMIT - SOUND_FIRST][NAME_SIZE];

static const char *const strings[][3] = {
    {"Electronic shutter sound", "电子快门音", "電子快門音"},
    {"Auto", "自动", "自動"},
    {"Canon", "原声", "原聲"},
    {"Loading...", "加载中…", "載入中…"},
    {"Sound unavailable", "快门音不可用", "快門音無法使用"},
    {"Shutter sound (failed)", "电子快门音 (切换失败)", "電子快門音 (切換失敗)"},
    {"Shutter sound (unsaved)", "电子快门音 (未保存)", "電子快門音 (未儲存)"},
};

/* Same GUI model and language IDs as the V7.4.1 language gates. */
static u32 locale(void) {
    uintptr_t p = 0x255650;
    for (u32 i = 0; i < 2; i++) {
        p = *(volatile const uintptr_t *)p;
        if (!p || (p & 1)) return 0;
    }
    uint8_t id = *(volatile const uint8_t *)(p + 0xa58);
    return id == 12 ? 1 : id == 13 ? 2 : 0;
}

/* Prefix long names with the slot number so equal prefixes remain distinct.
 * Never cut through a UTF-8 continuation sequence. */
static const char *label(u32 i) {
    const char *name = sound_name(i);
    u32 n = 0;
    while (n < NAME_SIZE && name[n]) n++;
    if (n < NAME_SIZE) return name;
    char *d = labels[i - SOUND_FIRST];
    d[0] = '1' + i - SOUND_FIRST;
    d[1] = ' ';
    n = NAME_SIZE - 6;
    while (n && ((uint8_t)name[n] & 0xc0) == 0x80) n--;
    for (u32 j = 0; j < n; j++) d[j+2] = name[j];
    d[n+2] = d[n+3] = d[n+4] = '.';
    d[n+5] = 0;
    return d;
}

static void options(NativeFrame *f) {
    if (!f->x[2] || !f->x[3]) { f->result = 0; return; }
    u32 lang = locale(), count = sound_count();
    if (!count) {
        count = 1;
        choices[0].text = strings[sound_status() == SOUND_FAILED ? 4 : 3][lang];
    } else {
        for (u32 i = 0; i < count; i++) {
            choices[i].value = i;
            choices[i].text = i < SOUND_FIRST ? strings[1+i][lang] : label(i);
        }
    }
    *(const LutOption **)f->x[2] = choices;
    *(u32 *)f->x[3] = count;
    f->result = (uintptr_t)choices;
}

u32 shutter_menu(uint64_t site, u32 phase, NativeFrame *f, const NativeFrame *entry) {
    if (site == 0xe083a630 && phase == 2 && entry && entry->x[0] == 0) {
        u32 result = photo_menu(site, phase, f, entry);
        volatile Row *rows = (volatile Row *)0x265140;
        if (rows[0].func == 10 && rows[1].func == 12 && rows[2].func == 25 &&
            rows[3].func == 230 && rows[6].func == 1) {
            rows[6].widget = 15;
            rows[6].func = SHUTTER;
        }
        return result;
    }
    if (phase == 0 && f) {
        if (site == 0xe0838620 && (u32)f->x[2] == SHUTTER) {
            u32 state = sound_status();
            u32 title = state == SOUND_FAILED ? 5 : state == SOUND_UNSAVED ? 6 : 0;
            ((void (*)(uint64_t, uint16_t, const char *))0xe064d8d0)
                (f->x[0], (uint16_t)f->x[1], strings[title][locale()]);
        } else if (site == 0xe083e240 && (u32)f->x[2] == SHUTTER) {
            u32 index = sound_selected();
            ((void (*)(uint64_t, u32, uint16_t))0xe064dd50)
                (f->x[0], (uint16_t)f->x[1], index < sound_count() ? index : 0);
        } else if (site == 0xe088b9b0 && (u32)f->x[0] == SHUTTER) {
            options(f);
            return 1;
        } else if (site == 0xe083ab40 && (u32)f->x[0] == SHUTTER) {
            u32 index = (u32)f->x[1];
            if (index >= sound_count()) { f->result = 1; return 1; }
            sound_select(index);
        } else {
            return photo_menu(site, phase, f, entry);
        }
        f->result = 0;
        return 1;
    }
    return photo_menu(site, phase, f, entry);
}
