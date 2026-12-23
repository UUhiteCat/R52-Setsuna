#include <stdint.h>

#define READ(addr) (*(const volatile uint32_t *)(uintptr_t)(addr))
#define R19_ALL_OG
#include "../standby_capture/waveform_panel_frame.h"

typedef struct { uint32_t word[12]; } Row;
extern const Row *inherited_lookup(const Row *, uintptr_t, uintptr_t, uintptr_t);
extern int movie_owns_panel(const Row *);

/* The upstream monitor fits the visible height to the nearest even number
 * of lines. Keep these returned rows immutable for the entire native call. */
#define FIT(h,n,d) (2 * (((h)*(d)+(n))/(2*(n))))
#define PANEL(h) {{1024,682,1024,682,1024,h,1024,h,0,0,0,(682-(h))/2}}
#define RATIOS(f) f(1,1),f(5,4),f(133,100),f(3,2),f(8,5),f(9,5),f(2,1)
#define FULL(n,d) PANEL(FIT(680,n,d))
#define NARROW(n,d) FIT(540,n,d)
static const Row fitted[] = {RATIOS(FULL)};
static const uint16_t narrow[] = {RATIOS(NARROW)};

static int centered(const Row *row, unsigned lens)
{
    unsigned height = row->word[5];
    if (height != 540 && height != 680 && height != narrow[lens] &&
        height != fitted[lens].word[5]) return 0;
    for (unsigned i = 0; i < 12; ++i) {
        unsigned expect = fitted[0].word[i];
        if (i == 5 || i == 7) expect = height;
        if (i == 11) expect = (682 - height) / 2;
        if (row->word[i] != expect) return 0;
    }
    return 1;
}

const Row *waveform_lookup(const Row *row, uintptr_t frame, uintptr_t controller, uintptr_t caller)
{
    if (caller == 0xe017aa2f && row && !((uintptr_t)row & 3) && og_panel_frame(frame)) {
        unsigned lens = READ(0x2122e4c);
        if (lens < 7 && centered(row,lens) && (!lens || !movie_owns_panel(row))) {
            const Row *shown = &fitted[lens];
            if (READ(frame+0x70) != 4) return shown;
            Row *private_row = (Row *)(frame+0x40);
            if (centered(private_row,lens)) {
                private_row->word[5] = private_row->word[7] = shown->word[5];
                private_row->word[11] = shown->word[11];
                return shown;
            }
        }
    }
    return inherited_lookup(row,frame,controller,caller);
}
