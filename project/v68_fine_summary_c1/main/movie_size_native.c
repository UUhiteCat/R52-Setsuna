#include "movie_size_native.h"

/* Candidate5 uses these same services for its normal RAW rate fallback. */
extern uint32_t og_size_primary_commit_admit(uint32_t target);
extern int ogboot_native111_not_recording(void);
typedef uint32_t (*CanonSetMainSize)(uint32_t);
static const CanonSetMainSize set_main_size = (CanonSetMainSize)(uintptr_t)0xe0b337c0;

/* The original rate-fallback observer admits only its six destinations.
 * The main-size getter already supplied the reverse lookup in current_list.
 * Independently compare every property in the decoded RAW recording tuple. */
static int recording_tuple_matches(uint32_t id)
{
    uint32_t descriptor[5];
    if (id >= 627 || ((unsigned (*)(unsigned,void *))(uintptr_t)0xe0b33690)(id,descriptor) != 1) return 0;
    const uint8_t *bytes = (const uint8_t *)descriptor;
    const uint32_t expected[] = {descriptor[0],descriptor[1],bytes[19],bytes[8],bytes[10],bytes[11]};
    for (unsigned i=0;i<6;++i)
        if (movie_property(0xfb+i+(i>=4))!=expected[i]) return 0;
    return 1;
}

/* Retain the narrower contract for the inherited fallback worker. */
int ogboot_rate_observed(uint32_t id)
{
    if (id != 11 && id != 13 && (id < 75 || id > 78)) return 0;
    return movie_codec()==4 && movie_main_size()==id && recording_tuple_matches(id);
}

/* A failed Apply leaves its live draft available for retry or Discard.
 * Closing the field invalidates request.owner before outstanding readback. */
static MovieTextResult finish_apply(MovieTextNative *menu,const MovieSizeDialog *dialog,uint32_t observed)
{
    int same_owner = dialog && menu->request.owner && menu->request.owner == dialog->owner;
    MovieTextResult result = movie_text_complete(&menu->picker,dialog,&menu->request,observed);
    if (result == MOVIE_TEXT_REJECTED && same_owner) menu->picker.pending = 1;
    return result;
}

MovieTextResult movie_text_native_choose(MovieTextNative *menu, const MovieSizeDialog *dialog, uint32_t value)
{
    if (!menu) return MOVIE_TEXT_REJECTED;
    MovieTextResult result = movie_text_begin(&menu->picker,dialog,value,&menu->request);
    if (result != MOVIE_TEXT_AWAITING_SIZE) return result;

    uint32_t target = menu->request.native;
    if (ogboot_native111_not_recording() && recording_tuple_matches(dialog->observed_sizekind) &&
        movie_fine_commit(target,0) && set_main_size(target) == 1) {
        /* Match the candidate5 fallback's bound. The setter can deliver GUI
         * notifications before returning; only later polls may finish Apply. */
        menu->polls_left = 50;
        return MOVIE_TEXT_AWAITING_SIZE;
    }
    return finish_apply(menu,dialog,UINT32_MAX);
}

MovieTextResult movie_text_native_update(MovieTextNative *menu, const MovieSizeDialog *dialog)
{
    if (!menu || !menu->polls_left) return MOVIE_TEXT_REJECTED;
    uint32_t target = menu->request.native;
    uint32_t observed = UINT32_MAX;
    if (dialog && dialog->owner == menu->request.owner && dialog->primary_dialog &&
        dialog->movie_idle && !dialog->encoded && dialog->format == 4 && dialog->frequency_family == menu->picker.source.family &&
        (dialog->observed_sizekind == UINT32_MAX || dialog->observed_sizekind == target ||
         dialog->observed_sizekind == menu->picker.source.observed) &&
        ogboot_native111_not_recording() && movie_fine_commit(target,0)) {
        if (dialog->observed_sizekind == target && recording_tuple_matches(target)) {
            observed = target;
        }
        else if (--menu->polls_left) return MOVIE_TEXT_AWAITING_SIZE;
    }
    menu->polls_left = 0;
    return finish_apply(menu,dialog,observed);
}
