#ifndef MOVIE_SIZE_NATIVE_H
#define MOVIE_SIZE_NATIVE_H

#include "movie_size_text.h"

/* Zero-initialize per recording menu owner. On the GUI queue, deliver a fresh
 * primary catalog to open/choose and update. Retire an outstanding request
 * with a NULL dialog when the recording context ends. */
typedef struct {
    MovieTextPicker picker;
    MovieTextRequest request;
    unsigned polls_left;
} MovieTextNative;

MovieTextResult movie_text_native_choose(MovieTextNative *menu, const MovieSizeDialog *dialog, uint32_t value);
MovieTextResult movie_text_native_update(MovieTextNative *menu, const MovieSizeDialog *dialog);
extern MovieTextNative movie_text_main;
/* The Card 1 editor supplies its focused control on each widget query and tap.
 * Querying again during a repaint preserves the option values for this visit. */
enum { MOVIE_MAIN_FORMAT_CONTROL = 3 };
void movie_format_window_attach(int eligible);
void movie_fine_observe_input(uintptr_t packet);
unsigned movie_fine_commit(unsigned target,unsigned event);
void movie_format_present_initial(void);
void movie_format_finish_readback(MovieTextResult result);
int movie_format_readback_live(void);
unsigned movie_text_main_format_open(void);
typedef enum { MOVIE_SET_REJECT, MOVIE_SET_STOCK, MOVIE_SET_CONFIRM } MovieTextSet;
int movie_text_main_preview(unsigned key);
unsigned movie_text_main_draft_key(void);
MovieTextSet movie_text_main_prepare_set(void);
void movie_text_main_end(void);
unsigned movie_text_main_options(unsigned field, const StockNativeOption **rows, uint32_t *selected_slot);
MovieTextResult movie_text_main_format_choose(unsigned field, uint32_t value);
MovieTextResult movie_text_main_choose(uint32_t value);
MovieTextResult movie_text_main_update(void);
int movie_proxy(void);
unsigned movie_batch_open(void);
unsigned movie_gui_busy(void);
unsigned movie_main_size(void);
unsigned movie_codec(void);
unsigned movie_property(unsigned id);
unsigned movie_fine_list(const OgSizeRow **source,unsigned count,unsigned codec);
void movie_fine_update(void);
#endif
