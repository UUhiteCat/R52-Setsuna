#include "movie_size_readout.h"
#include "movie_meter.h"

/* The freestanding UI has no libc. Keep the two large value resets inline
 * when compiling with the target Clang toolchain. */
#if defined(__clang__) && !__STDC_HOSTED__
#define CLEAR_VALUE(ptr, type) __builtin_memset_inline((ptr), 0, sizeof(type))
#else
#define CLEAR_VALUE(ptr, type) (*(ptr) = (type){0})
#endif

/* The original runtime has six recording states. Upstream V6.6 packs the
 * independent monitor ratio above them and provides its own validator. */
#ifdef OGBOOT_STATE_MAX
static inline int ogboot_state_valid(uint32_t state)
{
    return state <= OGBOOT_STATE_MAX;
}
#endif

enum { RAW_MAIN_FORMAT = 4, NTSC = 1, PAL = 2 };
static const RawSize sizes[] = {
    {8, NTSC, 11, 0, 4, 1}, {9, PAL, 13, 0, 5, 1},
    {10, NTSC, 0, 0, 6, 0}, {11, NTSC, 0, 0, 6, 1},
    {12, PAL, 0, 0, 7, 0}, {13, PAL, 0, 0, 7, 1},
    {14, NTSC|PAL, 0, 0, 8, 0}, {15, NTSC|PAL, 0, 0, 8, 1},
    {16, NTSC, 0, 0, 9, 0}, {17, NTSC, 0, 0, 9, 1},
    {71, NTSC, 75, 1, 4, 0}, {72, NTSC, 76, 1, 4, 1},
    {73, PAL, 77, 1, 5, 0}, {74, PAL, 78, 1, 5, 1},
    {75, NTSC, 0, 1, 6, 0}, {76, NTSC, 0, 1, 6, 1},
    {77, PAL, 0, 1, 7, 0}, {78, PAL, 0, 1, 7, 1},
    {79, NTSC|PAL, 0, 1, 8, 0}, {80, NTSC|PAL, 0, 1, 8, 1},
    {81, NTSC, 0, 1, 9, 0}, {82, NTSC, 0, 1, 9, 1}
};
static const char *const readouts[] = {
    [OGBOOT_RAW_NATIVE]="17:9 Standard", [OGBOOT_RAW_FULL]="3:2 Full sampling",
    [OGBOOT_RAW_VERTICAL]="3:2 Vertical binning"
};

const RawSize *movie_raw_size_info(uint32_t id)
{
    /* The inventory consists of two contiguous catalog runs. */
    if (id-8<10) return &sizes[id-8];
    if (id-71<12) return &sizes[10+id-71];
    return NULL;
}

unsigned movie_raw_preview_id(unsigned resolution,unsigned cadence,unsigned quality)
{
    for (unsigned i=0; i<sizeof sizes/sizeof sizes[0]; ++i) {
        const RawSize *row=&sizes[i];
        if (row->resolution_key==resolution && row->rate_key==cadence && row->quality_key==quality)
            return row->id;
    }
    return UINT32_MAX;
}

int movie_raw_row(uint32_t id, OgSizeRow *out)
{
    const RawSize *size = movie_raw_size_info(id);
    if (!size || !out)
        return 0;
    *out = (OgSizeRow){size->id,size->resolution_key,size->rate_key,size->quality_key};
    return 1;
}

uint32_t movie_effective_raw_size(uint32_t id, uint32_t readout)
{
    const RawSize *size = movie_raw_size_info(id);
    if (!size || readout > OGBOOT_RAW_VERTICAL)
        return UINT32_MAX;
    return readout == OGBOOT_RAW_FULL && size->fallback ? size->fallback : id;
}

int movie_raw_summary(uint32_t id, uint32_t readout, MovieRawSummary *summary)
{
    const RawSize *size = movie_raw_size_info(id);
    if (!summary)
        return 0;
    *summary = (MovieRawSummary){0};
    if (!size || readout > OGBOOT_RAW_VERTICAL || (size->fallback && readout == OGBOOT_RAW_FULL))
        return 0;
    static const char *const raw_dims[] = {"8192 x 4320", "8192 x 5440", "8192 x 2720"};
    /* Both SRAW Open Gate readouts encode the same visible raster. */
    static const char *const sraw_dims[] = {"4096 x 2160", "4096 x 2720", "4096 x 2720"};
    static const char names[2][2][17] = {
        {"8K Standard RAW", "8K Light RAW"}, {"4K Standard SRAW", "4K Light SRAW"}
    };
    static const char rates[][7] = {
        [4]="59.94p", [5]="50p", [6]="29.97p", [7]="25p", [8]="24p", [9]="23.98p"
    };
    *summary = (MovieRawSummary){names[size->resolution_key][size->quality_key], rates[size->rate_key],
                                size->resolution_key ? sraw_dims[readout] : raw_dims[readout]};
    return 1;
}

static const OgSizeRow *visible_row(const MovieSizeDialog *d, uint32_t id)
{
    if (!d || !d->owner || !d->primary_dialog || !d->movie_idle || !d->rows ||
        d->frequency_family > 1 || d->row_count > 627 || id >= 627)
        return NULL;
    const RawSize *size = NULL;
    if (d->format == RAW_MAIN_FORMAT) {
        size = movie_raw_size_info(id);
        if (d->encoded || !size || !(size->families & (1u << d->frequency_family)) ||
            d->row_count > (d->frequency_family ? 11u : 15u))
            return NULL;
    } else if (!d->encoded) {
        return NULL;
    }
    const OgSizeRow *row = NULL;
    for (size_t i = 0; i < d->row_count; ++i) {
        if (d->rows[i].sizekind == id) {
            if (row)
                return NULL;
            if (size) {
                if (d->rows[i].resolution_key != size->resolution_key ||
                    d->rows[i].rate_key != size->rate_key ||
                    d->rows[i].quality_key != size->quality_key)
                    return NULL;
            }
            row = &d->rows[i];
        }
    }
    return row;
}

static const OgSizeRow *raw_cursor_row(const MovieSizeDialog *dialog, uint32_t resolution,
                                       uint32_t rate, uint32_t quality)
{
    if (!dialog || dialog->format != RAW_MAIN_FORMAT || dialog->frequency_family > 1)
        return NULL;
    if (!dialog->rows || dialog->row_count > (dialog->frequency_family ? 11u : 15u))
        return NULL;
    const OgSizeRow *match = NULL;
    for (size_t i = 0; i < dialog->row_count; ++i) {
        const OgSizeRow *row = &dialog->rows[i];
        if (row->resolution_key == resolution && row->rate_key == rate && row->quality_key == quality) {
            if (match)
                return NULL;
            match = row;
        }
    }
    return match ? visible_row(dialog,match->sizekind) : NULL;
}

int movie_bind_raw_cursor(MovieSizeDialog *dialog, uint32_t resolution, uint32_t rate,
                          uint32_t quality)
{
    const OgSizeRow *match = raw_cursor_row(dialog,resolution,rate,quality);
    if (dialog)
        dialog->selected_sizekind = match ? match->sizekind : UINT32_MAX;
    return match != NULL;
}

int movie_stable_selection(OGBOOTSelection *s)
{
    return ogboot_selection(s) && s->applied_valid && !s->sealed &&
           ogboot_state_valid(s->applied) && s->requested == s->applied;
}

static int hq_eligible(const MovieSizeDialog *d)
{
    static const uint32_t tags[][2] = {
        {259,133633}, {259,133634}, {259,68098}, {131329,68098},
        {257,68098}, {65793,68098}, {259,67585}
    };
    if (!d->encoded || !d->hq_route_eligible || d->height != 2160 ||
        (d->width != 3840 && d->width != 4096) ||
        d->fps100 != (d->frequency_family ? 5000u : 5994u))
        return 0;
    for (size_t i = 0; i < sizeof tags / sizeof tags[0]; ++i)
        if (d->tag_a == tags[i][0] && d->tag_b == tags[i][1])
            return 1;
    return 0;
}

static const OgSizeRow *effective_row(const MovieSizeDialog *d, const OgSizeRow *source,
                                      uint32_t feature, uint32_t value)
{
    if (!d->encoded && feature == OGBOOT_RAW_FEATURE && value == OGBOOT_RAW_FULL) {
        uint32_t target = movie_effective_raw_size(source->sizekind,value);
        if (target != source->sizekind)
            return visible_row(d,target);
    }
    return source;
}

int movie_next_raw_field(const MovieSizeDialog *d, MovieReadoutField *field)
{
    if (!field)
        return 0;
    *field = (MovieReadoutField){0};
    OGBOOTSelection s;
    if (!d || !d->encoded || !visible_row(d,d->selected_sizekind) || !movie_stable_selection(&s))
        return 0;
    *field = (MovieReadoutField){
        "Next RAW readout", readouts[ogboot_raw_mode(s.applied)], readouts[0], readouts[1], readouts[2]
    };
    return 1;
}

const char *movie_resolution_label(unsigned key)
{
    static const char captions[][22] = {
        "8K RAW 17:9", "4K SRAW 17:9", "8K RAW 3:2 Open Gate", "4K SRAW 3:2 Open Gate"
    };
    return key < 4 ? captions[key] : NULL;
}

static int raw_resolution(const MovieSizeDialog *d, const OgSizeRow *row, MovieRawResolution *choices,
                          OGBOOTSelection *selection)
{
    if (!choices)
        return 0;
    *choices = (MovieRawResolution){0};
    if (!row || d->encoded || !movie_stable_selection(selection))
        return 0;
    choices->native_sizekind = row->sizekind;
    choices->applied_readout = ogboot_raw_mode(selection->applied);
    choices->standard = movie_resolution_label(row->resolution_key);
    choices->open_gate = movie_resolution_label(row->resolution_key+2);
    if (effective_row(d,row,OGBOOT_RAW_FEATURE,OGBOOT_RAW_FULL))
        choices->full_sampling = "Full sampling";
    choices->vertical_binning = "Vertical binning";
    return 1;
}

int movie_raw_resolution(const MovieSizeDialog *d, MovieRawResolution *choices)
{
    OGBOOTSelection selection;
    const OgSizeRow *row = d ? visible_row(d,d->selected_sizekind) : NULL;
    return raw_resolution(d,row,choices,&selection);
}

int movie_resolution_choice(const MovieSizeDialog *d, MovieResolutionOption option,
                            MovieResolutionChoice *choice)
{
    if (!choice)
        return 0;
    CLEAR_VALUE(choice, MovieResolutionChoice);
    if ((unsigned)option > MOVIE_4K_OPEN_GATE || !d || d->encoded)
        return 0;
    const OgSizeRow *source = visible_row(d,d->selected_sizekind);
    if (!source)
        return 0;
    uint32_t resolution = option == MOVIE_4K_STANDARD || option == MOVIE_4K_OPEN_GATE;
    OGBOOTSelection selection;
    const OgSizeRow *target = raw_cursor_row(d,resolution,source->rate_key,source->quality_key);
    if (!raw_resolution(d,target,&choice->target,&selection))
        return 0;
    choice->option = option;
    choice->label = option == MOVIE_8K_OPEN_GATE || option == MOVIE_4K_OPEN_GATE
                  ? choice->target.open_gate : choice->target.standard;
    choice->owner = d->owner;
    choice->source = d->selected_sizekind;
    choice->observed = d->observed_sizekind;
    choice->family = d->frequency_family;
    choice->revision = selection.revision;
    return 1;
}

void movie_resolution_panel_open(const MovieSizeDialog *d, MovieResolutionPanel *panel)
{
    if (!panel) return;
    panel->count = 0;
    if (movie_resolution_choice(d,MOVIE_8K_STANDARD,&panel->sizes[0])) ++panel->count;
    if (movie_resolution_choice(d,MOVIE_4K_STANDARD,&panel->sizes[panel->count])) ++panel->count;
}

const MovieResolutionChoice *movie_resolution_panel_item(MovieResolutionPanel *panel, unsigned item)
{
    if (!panel || panel->count > 2 || item < 5 || item > 14 || (item-5)%3) return NULL;
    unsigned slot = (item-5)/3;
    int open_gate = slot >= panel->count;
    if (open_gate) slot -= panel->count;
    if (slot >= panel->count) return NULL;
    MovieResolutionChoice *row = &panel->sizes[slot];
    int sraw = row->option == MOVIE_4K_STANDARD || row->option == MOVIE_4K_OPEN_GATE;
    row->option = sraw ? (open_gate ? MOVIE_4K_OPEN_GATE : MOVIE_4K_STANDARD) :
                         (open_gate ? MOVIE_8K_OPEN_GATE : MOVIE_8K_STANDARD);
    row->label = open_gate ? row->target.open_gate : row->target.standard;
    return row;
}

/* The frozen RAW inventory is ordered by native ID. One bit names one exact
 * native tuple, including its rate and quality. Preserve Canon's filtering. */
static uint32_t native_size_set(const MovieSizeDialog *d)
{
    _Static_assert(sizeof sizes/sizeof sizes[0] <= 32,"RAW snapshot mask");
    if (!d || !d->owner || !d->primary_dialog || !d->movie_idle || d->encoded ||
        d->format != RAW_MAIN_FORMAT || !d->rows || d->frequency_family > 1 ||
        d->row_count > (d->frequency_family ? 11u : 15u)) return 0;
    int observed = 0;
    uint32_t mask = 0;
    for (size_t i = 0; i < d->row_count; ++i) {
        const OgSizeRow *row = &d->rows[i];
        const RawSize *size = movie_raw_size_info(row->sizekind);
        if (!size || (i && d->rows[i-1].sizekind >= row->sizekind) ||
            !(size->families & (1u << d->frequency_family)) || row->resolution_key != size->resolution_key ||
            row->rate_key != size->rate_key || row->quality_key != size->quality_key) return 0;
        mask |= 1u << (size-sizes);
        observed |= row->sizekind == d->observed_sizekind;
    }
    return observed ? mask : 0;
}

int movie_resolution_open_icons(const MovieSizeDialog *d, MovieOriginalSizes *original)
{
    OGBOOTSelection selection;
    if (!original) return 0;
    movie_resolution_close(original);
    if (!movie_stable_selection(&selection)) return 0;
    uint32_t eligible = native_size_set(d);
    if (!eligible) return 0;
    unsigned aspect = ogboot_raw_mode(selection.applied) != OGBOOT_RAW_NATIVE ? 2u : 0u;
    *original = (MovieOriginalSizes){.owner=d->owner, .eligible=eligible, .observed=d->observed_sizekind,
        .family=d->frequency_family, .revision=selection.revision, .applied=selection.applied,
        .staged_icon=movie_raw_size_info(d->observed_sizekind)->resolution_key + aspect};
    return 1;
}

size_t movie_resolution_project_list(const MovieSizeDialog *d, MovieOriginalSizes *original,
                                     OgSizeRow *out, size_t capacity)
{
    if (!d || !out || d->row_count > capacity/2) {
        movie_resolution_close(original);
        return 0;
    }
    if (!movie_resolution_open_icons(d,original)) return 0;
    int open_gate = ogboot_raw_mode(original->applied) != OGBOOT_RAW_NATIVE;
    for (size_t i = 0; i < d->row_count; ++i) {
        OgSizeRow native = d->rows[i], gate = native;
        gate.resolution_key += 2;
        out[i] = open_gate ? gate : native;
        out[i+d->row_count] = open_gate ? native : gate;
    }
    return 2*d->row_count;
}

static int same_row(OgSizeRow a, OgSizeRow b)
{
    return a.sizekind == b.sizekind && a.resolution_key == b.resolution_key &&
           a.rate_key == b.rate_key && a.quality_key == b.quality_key;
}

static int original_list_matches(const MovieSizeDialog *d, const MovieOriginalSizes *original)
{
    return d && original && original->owner && original->owner == d->owner &&
           original->observed == d->observed_sizekind && original->family == d->frequency_family &&
           original->eligible && original->eligible == native_size_set(d);
}

static int current_original_list(const MovieSizeDialog *d, const MovieOriginalSizes *original)
{
    OGBOOTSelection selection;
    return original_list_matches(d,original) && movie_stable_selection(&selection) &&
           selection.revision == original->revision && selection.applied == original->applied;
}

/* Both display groups must still match the current, independently filtered
 * Canon rows. Only the standard group's unmodified tuples can go to the guard. */
const OgSizeRow *movie_resolution_native_list(const MovieSizeDialog *d, const MovieOriginalSizes *original,
                                             const OgSizeRow *displayed, size_t count)
{
    if (!displayed || !current_original_list(d,original) || count != 2*d->row_count) return NULL;

    const OgSizeRow *standard = displayed, *gate = displayed + d->row_count;
    if (ogboot_raw_mode(original->applied) != OGBOOT_RAW_NATIVE) {
        standard = gate;
        gate = displayed;
    }
    for (size_t i = 0; i < d->row_count; ++i) {
        OgSizeRow expected = d->rows[i];
        if (!same_row(standard[i],expected)) return NULL;
        expected.resolution_key += 2;
        if (!same_row(gate[i],expected)) return NULL;
    }
    return standard;
}

int movie_resolution_projected_choice(const MovieSizeDialog *d, const MovieOriginalSizes *original,
                                      const OgSizeRow *staged,
                                      MovieResolutionChoice *choice)
{
    static const MovieResolutionOption by_key[] = {
        MOVIE_8K_STANDARD,MOVIE_4K_STANDARD,MOVIE_8K_OPEN_GATE,MOVIE_4K_OPEN_GATE
    };
    if (!choice) return 0;
    CLEAR_VALUE(choice, MovieResolutionChoice);
    if (!original_list_matches(d,original) || !staged ||
        staged->resolution_key >= sizeof by_key/sizeof by_key[0]) return 0;
    const OgSizeRow *native = visible_row(d,staged->sizekind);
    if (!native || native->resolution_key != staged->resolution_key % 2 ||
        native->rate_key != staged->rate_key || native->quality_key != staged->quality_key) return 0;
    if (movie_resolution_choice(d,by_key[staged->resolution_key],choice) &&
        choice->target.native_sizekind == staged->sizekind && choice->revision == original->revision &&
        choice->target.applied_readout == ogboot_raw_mode(original->applied)) return 1;
    CLEAR_VALUE(choice, MovieResolutionChoice);
    return 0;
}

MovieResolutionLayout movie_resolution_layout(const MovieOriginalSizes *original, unsigned field)
{
    if (field != 3 || !original || !original->owner) return MOVIE_LAYOUT_STOCK;
    unsigned available = 0;
    for (unsigned i = 0; i < sizeof sizes / sizeof sizes[0]; ++i)
        if (original->eligible & (1u << i)) available |= 1u << sizes[i].resolution_key;
    return (MovieResolutionLayout)available;
}

static int resolution_artwork_key(const MovieSizeDialog *d, const MovieOriginalSizes *original,
                                  unsigned focused_field, uint32_t image)
{
    /* The last two images also occur in stock HEVC Resolution. Restrict
     * their replacements to a current, projected primary RAW list. */
    static const uint32_t images[] = {0x40000899,0x4000089a,0x4000087d,0x4000087e};
    if (focused_field != 3 || !current_original_list(d,original)) return -1;
    unsigned available = movie_resolution_layout(original,focused_field);
    for (unsigned key = 0; key < sizeof images/sizeof images[0]; ++key)
        if (images[key] == image && (available & (1u << (key % 2))))
            return (int)key;
    return -1;
}

const char *movie_resolution_draw_caption(const MovieSizeDialog *d, const MovieOriginalSizes *original,
                                          unsigned focused_field, uint32_t image)
{
    int key = resolution_artwork_key(d,original,focused_field,image);
    return key < 0 ? NULL : movie_resolution_label((unsigned)key);
}

#include "resolution_bitmaps.inc"

int movie_resolution_key_visible(const MovieSizeDialog *d, const MovieOriginalSizes *original,
                                 unsigned key, uint32_t rate, uint32_t quality)
{
    if (key >= 4 || !current_original_list(d,original)) return 0;
    /* The snapshot check validates each complete tuple against the ordered
     * RAW inventory. Resolution, rate and quality are unique in each family. */
    for (size_t i=0; i<d->row_count; ++i) {
        const OgSizeRow *row = &d->rows[i];
        if (row->resolution_key==key%2 && row->rate_key==rate && row->quality_key==quality)
            return 1;
    }
    return 0;
}

const MovieResolutionBitmap *movie_resolution_icon(const MovieSizeDialog *d, const MovieOriginalSizes *original,
                                                   unsigned key, uint32_t rate, uint32_t quality)
{
    if (!movie_resolution_key_visible(d,original,key,rate,quality)) return NULL;
    return &resolution_bitmaps[key];
}

int movie_resolution_tap_icon(const MovieSizeDialog *d, MovieOriginalSizes *original,
                              unsigned key, uint32_t rate, uint32_t quality)
{
    if (!movie_resolution_icon(d,original,key,rate,quality)) return 0;
    original->staged_icon = key;
    return 1;
}

const MovieResolutionBitmap *movie_resolution_draw_icon(const MovieSizeDialog *d, const MovieOriginalSizes *original,
                                                        unsigned focused_field, uint32_t image)
{
    int key = resolution_artwork_key(d,original,focused_field,image);
    return key < 0 ? NULL : &resolution_bitmaps[key];
}

void movie_resolution_close(MovieOriginalSizes *original)
{
    if (!original) return;
    original->owner = 0;
    original->staged_icon = UINT32_MAX;
    original->submission = NULL;
}

static void select_native_row(MovieSizeDialog *draft, const MovieSizeDialog *dialog, uint32_t native)
{
#if defined(__clang__) && !__STDC_HOSTED__
    __builtin_memcpy_inline(draft,dialog,sizeof *draft);
#else
    *draft = *dialog;
#endif
    draft->selected_sizekind = native;
}

int movie_resolution_readback_current(const MovieSizeDialog *dialog, const MovieOriginalSizes *source,
                                      uintptr_t owner, uint32_t native)
{
    OGBOOTSelection selection;
    return dialog && source && owner && owner == dialog->owner && dialog->observed_sizekind == native &&
           source->family == dialog->frequency_family && source->eligible == native_size_set(dialog) &&
           movie_stable_selection(&selection) && selection.revision == source->revision && selection.applied == source->applied;
}

int movie_resolution_submission_current(const MovieSizeDialog *dialog, const MovieOriginalSizes *source,
                                        const MovieResolutionSubmission *request)
{
    return request && source && source->submission == request &&
           movie_resolution_readback_current(dialog,source,request->owner,request->native);
}

static MovieReadoutResult confirm_feature(const MovieSizeDialog *d, MovieReadoutEdit *edit, uint32_t feature);

MovieReadoutResult movie_resolution_finish(const MovieSizeDialog *d, MovieOriginalSizes *original,
                                          MovieResolutionSubmission *pending, int accepted, uint32_t observed)
{
    if (!pending || !pending->owner) return MOVIE_READOUT_UNAVAILABLE;
    uintptr_t owner = pending->owner;
    pending->owner = 0;
    if (!original || original->submission != pending) return MOVIE_READOUT_UNAVAILABLE;
    original->submission = NULL;
    if (!accepted || !d || d->owner != owner || observed != pending->native) return MOVIE_READOUT_UNAVAILABLE;
    if (pending->result == MOVIE_READOUT_ALREADY_APPLIED) return pending->result;
    MovieSizeDialog readback;
    select_native_row(&readback,d,observed);
    readback.observed_sizekind = observed;
    return confirm_feature(&readback,&pending->readout,OGBOOT_RAW_FEATURE);
}

MovieReadoutResult movie_resolution_set(const MovieSizeDialog *d, MovieOriginalSizes *original,
                                        const OgSizeRow *staged, uint32_t sampling,
                                        MovieSizeSubmit submit, void *context)
{
    if (!submit) return MOVIE_READOUT_UNAVAILABLE;
    MovieResolutionSubmission pending;
    pending.owner = 0;
    MovieReadoutResult result = movie_resolution_admit(d,original,staged,sampling,&pending);
    if (!pending.owner) return result;
    uint32_t observed = submit(context,pending.native);
    return movie_resolution_finish(d,original,&pending,observed!=UINT32_MAX,observed);
}

MovieReadoutResult movie_resolution_admit_icon(const MovieSizeDialog *d, MovieOriginalSizes *original,
                                               uint32_t rate, uint32_t quality, uint32_t sampling,
                                               MovieResolutionSubmission *pending)
{
    if (!original) return MOVIE_READOUT_UNAVAILABLE;
    return movie_resolution_admit_cursor(d,original,original->staged_icon,rate,quality,sampling,pending);
}

int movie_quality_field(const MovieSizeDialog *d, MovieQualityField *field)
{
    if (!field)
        return 0;
    *field = (MovieQualityField){0};
    OGBOOTSelection s;
    if (!d || !visible_row(d,d->selected_sizekind) || !hq_eligible(d) || !movie_stable_selection(&s))
        return 0;
    field->standard = d->width == 4096 ? "4K-D" : "4K-U";
    field->oversampled = d->width == 4096 ? "4K-D Oversampled" : "4K-U Oversampled";
    field->current = s.applied & OGBOOT_HQ_BIT ? field->oversampled : field->standard;
    return 1;
}

int movie_applied_summary(const MovieSizeDialog *d, const char *native_size,
                          const char *native_rate, MovieAppliedSummary *out)
{
    if (!out)
        return 0;
    *out = (MovieAppliedSummary){0};
    if (!d || !visible_row(d,d->observed_sizekind))
        return 0;
    OGBOOTSelection s;
    if (!ogboot_selection(&s) || !s.applied_valid || !ogboot_state_valid(s.applied))
        return 0;
    uint32_t mode = ogboot_raw_mode(s.applied);
    if (d->encoded) {
        /* Encoded labels and HQ routing describe the highlighted Canon row. */
        if (d->selected_sizekind != d->observed_sizekind || !native_size || !native_rate)
            return 0;
        out->recording = (MovieRawSummary){native_size,native_rate,NULL};
        if ((s.applied & OGBOOT_HQ_BIT) && hq_eligible(d))
            out->recording.size = d->width == 4096 ? "4K-D Oversampled" : "4K-U Oversampled";
        out->readout_caption = "Next RAW readout";
        out->readout = readouts[mode];
    } else {
        if (!movie_raw_summary(d->observed_sizekind,mode,&out->recording))
            return 0;
        out->aspect = mode == OGBOOT_RAW_NATIVE ? "17:9" : "3:2 Open Gate";
        if (mode != OGBOOT_RAW_NATIVE) {
            out->readout_caption = "Open Gate sampling";
            out->readout = mode == OGBOOT_RAW_FULL ? "Full sampling" : "Vertical binning";
        }
    }
    return 1;
}

void movie_readout_cancel(MovieReadoutEdit *edit)
{
    if (edit)
        CLEAR_VALUE(edit, MovieReadoutEdit);
}

static MovieReadoutResult prepare(const MovieSizeDialog *d, uint32_t id, uint32_t feature, uint32_t value,
                                  MovieReadoutEdit *edit)
{
    if (!edit)
        return MOVIE_READOUT_UNAVAILABLE;
    movie_readout_cancel(edit);
    const OgSizeRow *row = visible_row(d,id);
    OGBOOTSelection s;
    if (!row || !movie_stable_selection(&s))
        return MOVIE_READOUT_UNAVAILABLE;
    uint32_t old;
    if (feature == OGBOOT_HQ_BIT && value <= 1 && hq_eligible(d))
        old = s.applied & OGBOOT_HQ_BIT;
    else if (feature == OGBOOT_RAW_FEATURE && value <= OGBOOT_RAW_VERTICAL)
        old = ogboot_raw_mode(s.applied);
    else
        return MOVIE_READOUT_UNAVAILABLE;
    const OgSizeRow *target = effective_row(d,row,feature,value);
    if (!target)
        return MOVIE_READOUT_UNAVAILABLE;
    if (old == value)
        return MOVIE_READOUT_ALREADY_APPLIED;
    *edit = (MovieReadoutEdit){
        .owner=d->owner, .row=*row, .effective_row=*target, .revision=s.revision, .applied=s.applied,
        .feature=feature, .value=value, .format=d->format, .family=d->frequency_family,
        .width=d->width, .height=d->height, .fps100=d->fps100, .tag_a=d->tag_a, .tag_b=d->tag_b,
        .enable_low_res=feature == OGBOOT_RAW_FEATURE && value == OGBOOT_RAW_FULL && !d->low_res_standby_on
    };
    return MOVIE_READOUT_RESTART_REQUIRED;
}

static MovieReadoutResult prepare_aspect(const MovieSizeDialog *d, uint32_t native, uint32_t revision,
                                        uint32_t applied_mode, int open_gate, uint32_t sampling,
                                        MovieReadoutEdit *edit)
{
    uint32_t mode = open_gate ? applied_mode : OGBOOT_RAW_NATIVE;
    if (open_gate && mode == OGBOOT_RAW_NATIVE) {
        if (sampling == UINT32_MAX)
            return MOVIE_READOUT_CHOOSE_SAMPLING;
        if (sampling != OGBOOT_RAW_FULL && sampling != OGBOOT_RAW_VERTICAL)
            return MOVIE_READOUT_UNAVAILABLE;
        mode = sampling;
    } else if (sampling != UINT32_MAX) {
        return MOVIE_READOUT_UNAVAILABLE;
    }
    MovieReadoutResult result = prepare(d,native,OGBOOT_RAW_FEATURE,mode,edit);
    if ((result == MOVIE_READOUT_RESTART_REQUIRED && edit->revision != revision) ||
        (result == MOVIE_READOUT_ALREADY_APPLIED && applied_mode != mode)) {
        movie_readout_cancel(edit);
        return MOVIE_READOUT_UNAVAILABLE;
    }
    return result;
}

MovieReadoutResult movie_resolution_admit_cursor(const MovieSizeDialog *d, MovieOriginalSizes *original,
                                                 uint32_t resolution, uint32_t rate, uint32_t quality,
                                                 uint32_t sampling, MovieResolutionSubmission *pending)
{
    if (!pending || pending->owner || resolution > 3 || !current_original_list(d,original))
        return MOVIE_READOUT_UNAVAILABLE;
    const OgSizeRow *native = raw_cursor_row(d,resolution % 2,rate,quality);
    if (!native) return MOVIE_READOUT_UNAVAILABLE;

    uint32_t applied = ogboot_raw_mode(original->applied);
    int open_gate = resolution >= 2;
    if (!open_gate || applied != OGBOOT_RAW_NATIVE) sampling = UINT32_MAX;
    movie_readout_cancel(&pending->readout);
    MovieReadoutResult result = prepare_aspect(d,native->sizekind,original->revision,applied,
                                               open_gate,sampling,&pending->readout);
    if (result != MOVIE_READOUT_ALREADY_APPLIED && result != MOVIE_READOUT_RESTART_REQUIRED)
        return result;
    if (!current_original_list(d,original)) {
        movie_readout_cancel(&pending->readout);
        return MOVIE_READOUT_UNAVAILABLE;
    }

    /* Consume this opening before submission, which may reenter the UI. */
    movie_resolution_close(original);
    original->submission = pending;
    pending->owner = d->owner;
    pending->native = native->sizekind;
    pending->result = result;
    return result;
}

MovieReadoutResult movie_resolution_admit(const MovieSizeDialog *d, MovieOriginalSizes *original,
                                         const OgSizeRow *staged, uint32_t sampling,
                                         MovieResolutionSubmission *pending)
{
    MovieResolutionChoice choice;
    if (!pending || pending->owner || !movie_resolution_projected_choice(d,original,staged,&choice))
        return MOVIE_READOUT_UNAVAILABLE;
    return movie_resolution_admit_cursor(d,original,staged->resolution_key,staged->rate_key,
                                         staged->quality_key,sampling,pending);
}

MovieReadoutResult movie_resolution_prepare(const MovieSizeDialog *d,
                                            const MovieResolutionChoice *choice,
                                            uint32_t sampling, MovieReadoutEdit *edit)
{
    MovieResolutionChoice live;
    movie_readout_cancel(edit);
    if (!edit || !choice || !movie_resolution_choice(d,choice->option,&live) ||
        choice->owner != live.owner || choice->revision != live.revision ||
        choice->source != live.source || choice->observed != live.observed ||
        choice->family != live.family || choice->target.native_sizekind != live.target.native_sizekind ||
        choice->target.applied_readout != live.target.applied_readout ||
        choice->target.full_sampling != live.target.full_sampling)
        return MOVIE_READOUT_UNAVAILABLE;

    int open_gate = choice->option == MOVIE_4K_OPEN_GATE || choice->option == MOVIE_8K_OPEN_GATE;
    return prepare_aspect(d,live.target.native_sizekind,live.revision,live.target.applied_readout,
                          open_gate,sampling,edit);
}

MovieReadoutResult movie_readout_prepare(const MovieSizeDialog *d, uint32_t value, MovieReadoutEdit *edit)
{
    return prepare(d,d ? d->selected_sizekind : UINT32_MAX,OGBOOT_RAW_FEATURE,value,edit);
}

MovieReadoutResult movie_quality_prepare(const MovieSizeDialog *d, uint32_t value, MovieReadoutEdit *edit)
{
    return prepare(d,d ? d->selected_sizekind : UINT32_MAX,OGBOOT_HQ_BIT,value,edit);
}

static MovieReadoutResult confirm_feature(const MovieSizeDialog *d, MovieReadoutEdit *edit, uint32_t feature)
{
    if (!edit)
        return MOVIE_READOUT_UNAVAILABLE;
    MovieReadoutEdit draft = *edit, now;
    movie_readout_cancel(edit);
    if (!draft.owner || !d || draft.feature != feature ||
        prepare(d,d->selected_sizekind,feature,draft.value,&now) != MOVIE_READOUT_RESTART_REQUIRED ||
        d->observed_sizekind != draft.row.sizekind || draft.owner != now.owner ||
        draft.revision != now.revision || draft.applied != now.applied ||
        draft.family != now.family || draft.format != now.format ||
        draft.width != now.width || draft.height != now.height || draft.fps100 != now.fps100 ||
        draft.tag_a != now.tag_a || draft.tag_b != now.tag_b || draft.enable_low_res != now.enable_low_res ||
        !same_row(draft.row,now.row) || !same_row(draft.effective_row,now.effective_row))
        return MOVIE_READOUT_UNAVAILABLE;
    return ogboot_request_feature(feature,draft.value) ? MOVIE_READOUT_REQUESTED : MOVIE_READOUT_UNAVAILABLE;
}

MovieReadoutResult movie_readout_confirm(const MovieSizeDialog *d, MovieReadoutEdit *edit)
{
    return edit ? confirm_feature(d,edit,edit->feature) : MOVIE_READOUT_UNAVAILABLE;
}
