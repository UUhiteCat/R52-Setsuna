#include "movie_size_text.h"

/* Resolve the selected rate and compression against the current main list. */
static uint32_t lookup_target(const MovieSizeDialog *dialog, const MovieTextPicker *picker, unsigned key)
{
    if (key >= TEXT_RAW_FULL && (unsigned)(picker->rate - 6) > 3) return UINT32_MAX;
    for (size_t i=0; i<dialog->row_count; ++i) {
        const OgSizeRow *row = &dialog->rows[i];
        if (row->resolution_key == key%2 && row->rate_key == picker->rate &&
            row->quality_key == picker->quality) return row->sizekind;
    }
    return UINT32_MAX;
}

uint32_t movie_text_target(const MovieSizeDialog *dialog, const MovieTextPicker *picker, unsigned key)
{
    if (!dialog || key>=TEXT_FORMAT_COUNT || dialog->selected_sizekind>=627 ||
        dialog->selected_sizekind != picker->cursor ||
        !movie_resolution_readback_current(dialog,&picker->source,picker->source.owner,picker->source.observed))
        return UINT32_MAX;
    uint32_t target=lookup_target(dialog,picker,key);
    return target==dialog->selected_sizekind ? target : UINT32_MAX;
}

const char movie_format_labels[TEXT_DISCARD+1][13] = {
    "8K RAW 17:9", "4K SRAW 17:9", "8K OG Binned", "4K OG Binned", "8K OG Full", "4K OG Full", "Apply", "Discard"
};

const StockNativeOption *movie_text_options(const MovieTextPicker *picker)
{
    static StockNativeOption options[TEXT_FORMAT_COUNT];
    for (unsigned i=0; i<picker->count; ++i) {
        options[i].value = movie_text_value(picker,i);
        options[i].text = movie_format_labels[picker->keys[i]];
    }
    return options;
}

unsigned movie_text_open(MovieTextPicker *picker, const MovieSizeDialog *dialog)
{
    if (!picker || picker->submitting) return 0;
    picker->enabled = 0;
    picker->count = 0;
    picker->selected_slot = 0;
    if (picker->visit == UINT32_MAX / TEXT_VISIT_STRIDE) return 0;
    ++picker->visit;
    if (picker->pending) {
        if (movie_text_target(dialog,picker,picker->source.staged_icon) != UINT32_MAX)
            picker->keys[picker->count++] = TEXT_APPLY;
        picker->selected_slot = picker->count; /* Default to Discard on re-entry. */
        picker->keys[picker->count++] = TEXT_DISCARD;
        picker->enabled = (1u << picker->count) - 1;
    } else {
        static const uint8_t order[] = {TEXT_RAW_NATIVE,TEXT_RAW_BINNED,TEXT_RAW_FULL,
                                        TEXT_SRAW_NATIVE,TEXT_SRAW_BINNED,TEXT_SRAW_FULL};
        for (unsigned i = 0; i < sizeof order; ++i) {
            unsigned key = order[i];
            if (lookup_target(dialog,picker,key) != UINT32_MAX)
                picker->enabled |= 1u << i;
            if (key == picker->source.staged_icon) picker->selected_slot = i;
            picker->keys[picker->count++] = key;
        }
    }
    return picker->count;
}

MovieTextResult movie_text_begin(MovieTextPicker *picker, const MovieSizeDialog *dialog,
                                 uint32_t value, MovieTextRequest *submission)
{
    if (!picker || !picker->count || value / TEXT_VISIT_STRIDE != picker->visit)
        return MOVIE_TEXT_REJECTED;
    unsigned slot = 0;
    while (slot < picker->count && picker->keys[slot] != value % TEXT_VISIT_STRIDE) ++slot;
    if (slot == picker->count || !(picker->enabled & (1u << slot))) return MOVIE_TEXT_REJECTED;
    picker->count = 0; /* Consume before any potentially reentrant native call. */
    unsigned key = value % TEXT_VISIT_STRIDE;
    if (!picker->pending) return MOVIE_TEXT_REJECTED;
    if (key == TEXT_DISCARD) {
        picker->pending = 0;
        movie_resolution_close(&picker->source);
        return MOVIE_TEXT_DISCARDED;
    }
    if (key != TEXT_APPLY || !submission || submission->owner) return MOVIE_TEXT_REJECTED;
    unsigned choice = picker->source.staged_icon;
    uint32_t target = movie_text_target(dialog,picker,choice);
    if (target == UINT32_MAX) return MOVIE_TEXT_REJECTED;
    submission->native = target;
    submission->owner = dialog->owner;
    picker->pending = 0;
    picker->submitting = submission;
    return MOVIE_TEXT_AWAITING_SIZE;
}

MovieTextResult movie_text_complete(MovieTextPicker *picker, const MovieSizeDialog *dialog,
                                    MovieTextRequest *submission, uint32_t observed)
{
    if (!picker || !submission || picker->submitting != submission)
        return MOVIE_TEXT_REJECTED;
    int matched = dialog && submission->native == observed &&
                  movie_resolution_readback_current(dialog,&picker->source,submission->owner,observed);
    submission->owner = 0;
    picker->submitting = NULL;
    if (!matched) return MOVIE_TEXT_REJECTED;
    unsigned mode = movie_format_mode(picker->source.staged_icon);
    if (mode == ogboot_raw_mode(picker->source.applied)) return MOVIE_TEXT_APPLIED;
    return ogboot_request_feature(OGBOOT_RAW_FEATURE,mode) ? MOVIE_TEXT_READOUT_REQUESTED : MOVIE_TEXT_REJECTED;
}

MovieTextResult movie_text_choose(MovieTextPicker *picker, const MovieSizeDialog *dialog,
                                  uint32_t value, MovieSizeSubmit submit, void *context)
{
    MovieTextRequest request;
    request.owner = 0;
    MovieTextResult result = movie_text_begin(picker,dialog,value,submit ? &request : NULL);
    if (result != MOVIE_TEXT_AWAITING_SIZE) return result;
    uint32_t observed = submit(context,request.native);
    MovieSizeDialog readback;
#ifdef __clang__
    __builtin_memcpy_inline(&readback,dialog,sizeof readback);
#else
    readback = *dialog;
#endif
    readback.observed_sizekind = observed;
    return movie_text_complete(picker,&readback,&request,readback.observed_sizekind);
}
