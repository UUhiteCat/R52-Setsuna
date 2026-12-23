#ifndef MOVIE_SIZE_TEXT_H
#define MOVIE_SIZE_TEXT_H

#include "movie_size_readout.h"
#include "stock_recording_menu.h"

enum {
    TEXT_RAW_NATIVE, TEXT_SRAW_NATIVE, TEXT_RAW_BINNED, TEXT_SRAW_BINNED, TEXT_RAW_FULL, TEXT_SRAW_FULL,
    TEXT_FORMAT_COUNT, TEXT_APPLY = TEXT_FORMAT_COUNT, TEXT_DISCARD, TEXT_VISIT_STRIDE = 8
};
static inline unsigned movie_format_key(unsigned resolution, unsigned mode)
{
    return resolution + (mode == OGBOOT_RAW_FULL ? TEXT_RAW_FULL :
                         mode == OGBOOT_RAW_VERTICAL ? TEXT_RAW_BINNED : TEXT_RAW_NATIVE);
}
static inline unsigned movie_format_mode(unsigned key)
{
    return key>=TEXT_RAW_FULL ? OGBOOT_RAW_FULL :
           key>=TEXT_RAW_BINNED ? OGBOOT_RAW_VERTICAL : OGBOOT_RAW_NATIVE;
}
typedef struct { uintptr_t owner; uint32_t native; } MovieTextRequest;

/* The main Format field owns this zero-initialized state across visits.
 * dialog.owner identifies the active recording catalog across both visits.
 * Build the table once per opening. Its storage lives through the confirmation
 * callback. The choice handler consumes the value with its visit ID. */
typedef struct {
    MovieOriginalSizes source;
    uint8_t keys[TEXT_FORMAT_COUNT];
    uint32_t cursor, visit, count, selected_slot;
    uint8_t rate, quality, pending, enabled; /* One bit per displayed slot. */
    MovieTextRequest *submitting;
} MovieTextPicker;
extern const char movie_format_labels[TEXT_DISCARD+1][13];
static inline unsigned movie_text_value(const MovieTextPicker *picker, unsigned slot)
{
    return picker->visit * TEXT_VISIT_STRIDE + picker->keys[slot];
}
const StockNativeOption *movie_text_options(const MovieTextPicker *picker);
unsigned movie_text_open(MovieTextPicker *picker, const MovieSizeDialog *dialog);
uint32_t movie_text_target(const MovieSizeDialog *dialog, const MovieTextPicker *picker, unsigned key);
typedef enum { MOVIE_TEXT_REJECTED, MOVIE_TEXT_STAGED, MOVIE_TEXT_DISCARDED,
               MOVIE_TEXT_APPLIED, MOVIE_TEXT_READOUT_REQUESTED, MOVIE_TEXT_AWAITING_SIZE } MovieTextResult;
/* The request owner keeps submission alive until complete, including during
 * native notifications. Passing NULL accepts only staging or Discard. */
MovieTextResult movie_text_begin(MovieTextPicker *picker, const MovieSizeDialog *dialog,
                                 uint32_t value, MovieTextRequest *submission);
MovieTextResult movie_text_complete(MovieTextPicker *picker, const MovieSizeDialog *dialog,
                                    MovieTextRequest *submission, uint32_t observed);
MovieTextResult movie_text_choose(MovieTextPicker *picker, const MovieSizeDialog *dialog,
                                  uint32_t value, MovieSizeSubmit submit, void *context);
#endif
