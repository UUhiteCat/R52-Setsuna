#ifndef MOVIE_SIZE_READOUT_H
#define MOVIE_SIZE_READOUT_H

#include "ogboot_menu.h"
#include "movie_size_types.h"

/* The dialog owner supplies the filtered native rows and the eligibility
 * observed for the highlighted encoded row. Unknown eligibility defaults off. */
typedef struct {
    uintptr_t owner;
    const OgSizeRow *rows;
    size_t row_count;
    uint32_t selected_sizekind, observed_sizekind;
    uint32_t format, frequency_family;
    int primary_dialog, movie_idle;
    int encoded, low_res_standby_on;
    uint32_t width, height, fps100, tag_a, tag_b;
    int hq_route_eligible; /* Includes lens, crop, Fine, CP and Digital IS gates. */
} MovieSizeDialog;

typedef struct {
    const char *caption, *current, *standard, *full, *vertical;
} MovieReadoutField;

/* Both display variants refer to the same filtered Canon size. */
typedef struct {
    const char *standard, *open_gate;
    const char *full_sampling, *vertical_binning;
    uint32_t native_sizekind, applied_readout;
} MovieRawResolution;
int movie_raw_resolution(const MovieSizeDialog *dialog, MovieRawResolution *choices);

typedef struct {
    const char *standard, *oversampled, *current;
} MovieQualityField;

typedef struct {
    const char *size, *rate, *dimensions;
} MovieRawSummary;

typedef struct {
    uintptr_t owner;
    OgSizeRow row, effective_row;
    uint32_t revision, applied, feature, value, format, family;
    uint32_t width, height, fps100, tag_a, tag_b;
    int enable_low_res;
} MovieReadoutEdit;

typedef enum {
    MOVIE_READOUT_UNAVAILABLE,
    MOVIE_READOUT_ALREADY_APPLIED,
    MOVIE_READOUT_RESTART_REQUIRED,
    MOVIE_READOUT_REQUESTED,
    MOVIE_READOUT_CHOOSE_SAMPLING
} MovieReadoutResult;

/* Logical resolution choices for a UI owner. These are independent of native
 * widget IDs and of the order in which the owner places visible items. */
typedef enum {
    MOVIE_8K_STANDARD, MOVIE_8K_OPEN_GATE, MOVIE_4K_STANDARD, MOVIE_4K_OPEN_GATE
} MovieResolutionOption;
typedef struct {
    MovieResolutionOption option;
    uintptr_t owner;
    uint32_t source, observed, family, revision;
    MovieRawResolution target;
    const char *label;
} MovieResolutionChoice;
int movie_resolution_choice(const MovieSizeDialog *dialog, MovieResolutionOption option,
                            MovieResolutionChoice *choice);
/* Each visible native size supplies two rows at the same rate and quality. */
typedef struct { MovieResolutionChoice sizes[2]; unsigned count; } MovieResolutionPanel;
void movie_resolution_panel_open(const MovieSizeDialog *dialog, MovieResolutionPanel *panel);
/* Consume the returned row before looking up another item in this panel. */
const MovieResolutionChoice *movie_resolution_panel_item(MovieResolutionPanel *panel, unsigned item);
/* Presentation rows only. Supply a separate output buffer. The current aspect
 * comes first because Canon restores focus by the first matching native ID. */
typedef struct {
    uintptr_t owner;
    uint32_t eligible, observed, family, revision, applied, staged_icon;
    const struct MovieResolutionSubmission *submission;
} MovieOriginalSizes;
const char *movie_resolution_label(unsigned key);
size_t movie_resolution_project_list(const MovieSizeDialog *dialog, MovieOriginalSizes *original,
                                     OgSizeRow *out, size_t capacity);
/* Returns row_count original-format rows within displayed for this opening. */
const OgSizeRow *movie_resolution_native_list(const MovieSizeDialog *dialog, const MovieOriginalSizes *original,
                                             const OgSizeRow *displayed, size_t count);
int movie_resolution_projected_choice(const MovieSizeDialog *dialog, const MovieOriginalSizes *original,
                                      const OgSizeRow *staged,
                                      MovieResolutionChoice *choice);
/* These layout choices belong to the resolution child only. */
typedef enum {
    MOVIE_LAYOUT_STOCK, MOVIE_LAYOUT_RAW, MOVIE_LAYOUT_SRAW, MOVIE_LAYOUT_RAW_SRAW
} MovieResolutionLayout;
MovieResolutionLayout movie_resolution_layout(const MovieOriginalSizes *original, unsigned field);
/* A NULL caption leaves the stock image in the chooser's draw operation. */
const char *movie_resolution_draw_caption(const MovieSizeDialog *dialog, const MovieOriginalSizes *original,
                                          unsigned focused_field, uint32_t image);
/* 32 x 24 monochrome artwork, MSB at the left. The chooser supplies its
 * foreground colour for the current focus state. NULL keeps Canon's image. */
typedef struct { uint32_t rows[24]; } MovieResolutionBitmap;
/* Icon keys 0..3 are RAW/SRAW 17:9, then RAW/SRAW 3:2. Retain the key on
 * its visible control when compacting filtered choices. This picker uses
 * the live native list directly and needs no projected rows in that list. */
int movie_resolution_open_icons(const MovieSizeDialog *dialog, MovieOriginalSizes *original);
int movie_resolution_key_visible(const MovieSizeDialog *dialog, const MovieOriginalSizes *original,
                                 unsigned key, uint32_t rate, uint32_t quality);
const MovieResolutionBitmap *movie_resolution_icon(const MovieSizeDialog *dialog, const MovieOriginalSizes *original,
                                                   unsigned key, uint32_t rate, uint32_t quality);
int movie_resolution_tap_icon(const MovieSizeDialog *dialog, MovieOriginalSizes *original,
                              unsigned key, uint32_t rate, uint32_t quality);
const MovieResolutionBitmap *movie_resolution_draw_icon(const MovieSizeDialog *dialog,
                                                        const MovieOriginalSizes *original,
                                                        unsigned focused_field, uint32_t image);
/* Submit a native ID, then return the size actually observed, or UINT32_MAX
 * on failure. The window owner supplies its normal size service and retains
 * the dialog and original-list storage for the duration of this call. */
typedef uint32_t (*MovieSizeSubmit)(void *context, uint32_t native_size);
/* One zero-initialized record per native request. Admission never submits.
 * The native caller reports both setter success and the observed size. */
typedef struct MovieResolutionSubmission {
    uintptr_t owner;
    uint32_t native;
    MovieReadoutResult result;
    MovieReadoutEdit readout;
} MovieResolutionSubmission;
/* SET resolves the staged icon against the current Canon list, then consumes
 * the opening. Finish only after native admission, submission and readback. */
MovieReadoutResult movie_resolution_admit_icon(const MovieSizeDialog *dialog, MovieOriginalSizes *original,
                                               uint32_t rate, uint32_t quality, uint32_t sampling,
                                               MovieResolutionSubmission *pending);
MovieReadoutResult movie_resolution_admit(const MovieSizeDialog *dialog, MovieOriginalSizes *original,
                                         const OgSizeRow *staged, uint32_t sampling,
                                         MovieResolutionSubmission *pending);
/* SET supplies the three chooser keys while both aspects are distinguishable. */
MovieReadoutResult movie_resolution_admit_cursor(const MovieSizeDialog *dialog, MovieOriginalSizes *original,
                                                 uint32_t resolution, uint32_t rate, uint32_t quality,
                                                 uint32_t sampling, MovieResolutionSubmission *pending);
int movie_resolution_readback_current(const MovieSizeDialog *dialog, const MovieOriginalSizes *source,
                                      uintptr_t owner, uint32_t native);
int movie_resolution_submission_current(const MovieSizeDialog *dialog, const MovieOriginalSizes *source,
                                        const MovieResolutionSubmission *request);
MovieReadoutResult movie_resolution_finish(const MovieSizeDialog *dialog, MovieOriginalSizes *original,
                                          MovieResolutionSubmission *pending, int accepted, uint32_t observed);
MovieReadoutResult movie_resolution_set(const MovieSizeDialog *dialog, MovieOriginalSizes *original,
                                        const OgSizeRow *staged, uint32_t sampling,
                                        MovieSizeSubmit submit, void *context);
void movie_resolution_close(MovieOriginalSizes *original);
/* Pass UINT32_MAX on initial activation. If sampling is needed, present the
 * target's sampling choices and call again with the original choice. On
 * success the owner has target.native_sizekind for the native cursor. */
MovieReadoutResult movie_resolution_prepare(const MovieSizeDialog *dialog,
                                            const MovieResolutionChoice *choice,
                                            uint32_t sampling, MovieReadoutEdit *edit);

int movie_next_raw_field(const MovieSizeDialog *dialog, MovieReadoutField *field);
int movie_quality_field(const MovieSizeDialog *dialog, MovieQualityField *field);
/* Both the menu and Quick Control use this applied-state projection. For an
 * encoded row the caller supplies its ordinary Canon size/rate labels. */
typedef struct {
    MovieRawSummary recording;
    const char *aspect, *readout_caption, *readout;
} MovieAppliedSummary;
int movie_applied_summary(const MovieSizeDialog *observed, const char *native_size,
                          const char *native_rate, MovieAppliedSummary *out);
uint32_t movie_effective_raw_size(uint32_t id, uint32_t readout);
typedef struct {
    uint8_t id, families, fallback;
    uint8_t resolution_key:1, rate_key:4, quality_key:1;
} RawSize;

const RawSize *movie_raw_size_info(uint32_t id);
int movie_raw_row(uint32_t sizekind, OgSizeRow *out);
/* Change only the highlighted RAW size. Confirmation reads the separate observed size. */
int movie_bind_raw_cursor(MovieSizeDialog *dialog, uint32_t resolution, uint32_t rate,
                          uint32_t quality);
int movie_raw_summary(uint32_t sizekind, uint32_t readout, MovieRawSummary *summary);
MovieReadoutResult movie_readout_prepare(const MovieSizeDialog *dialog,
                                         uint32_t readout, MovieReadoutEdit *edit);
MovieReadoutResult movie_quality_prepare(const MovieSizeDialog *dialog,
                                         uint32_t oversampled, MovieReadoutEdit *edit);
void movie_readout_cancel(MovieReadoutEdit *edit);
/* Call after confirmation and successful observation of the chosen native size.
 * The parent worker owns rate fallback, standby, paired persistence and restart. */
MovieReadoutResult movie_readout_confirm(const MovieSizeDialog *dialog,
                                         MovieReadoutEdit *edit);
int movie_stable_selection(OGBOOTSelection *s);
#endif
