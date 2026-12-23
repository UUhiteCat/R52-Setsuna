#include "movie_size_native.h"

/* The unchanged candidate5 list producer is compiled under this private
 * name for the V6.6 link. Its public entry and output ABI stay the same. */
typedef struct { const OgSizeRow *rows; uint64_t count; } NativeList;
extern void og_size_prepare_list_v65(const OgSizeRow *, uint32_t, NativeList *);
extern int ogboot_native111_not_recording(void);
MovieTextNative movie_text_main;
/* These are the native editor's three temporary catalogue keys. */
static volatile uint32_t *const cursor=(volatile uint32_t *)0x1112c0;

void movie_text_main_end(void)
{
    MovieTextPicker *p=&movie_text_main.picker;
    p->count=p->pending=0;
    movie_text_main.polls_left=0;
    movie_text_main.request.owner=0;
    p->submitting=NULL;
    movie_resolution_close(&p->source);
}

__attribute__((noinline)) unsigned movie_property(unsigned id)
{
    return ((unsigned (*)(unsigned))(uintptr_t)0xe067c9c0)(id);
}
__attribute__((noinline)) unsigned movie_codec(void)
{
    return ((unsigned (*)(void))(uintptr_t)0xe0b30b00)();
}
__attribute__((noinline)) unsigned movie_main_size(void)
{
    unsigned size;
    return ((unsigned (*)(unsigned *))(uintptr_t)0xe0b33480)(&size)==1 && size<627 ? size : UINT32_MAX;
}

static int primary_context(MovieSizeDialog *dialog)
{
    __builtin_memset_inline(dialog,0,sizeof *dialog);
    if (movie_proxy() ||
        !ogboot_native111_not_recording() ||
        movie_codec() != 4) return 0;
    unsigned size = movie_main_size();
    /* Distinguish a Standard draft from the main draft of a dual-card setup. */
    uint32_t route = movie_property(0x284);
    if (route >= STOCK_RECORD_FUNCTION_COUNT) return 0;
    dialog->owner = 1u + route;
    dialog->selected_sizekind = dialog->observed_sizekind = size;
    dialog->frequency_family = movie_property(0x297);
    dialog->format = 4;
    dialog->primary_dialog = dialog->movie_idle = 1;
    return 1;
}

void og_size_prepare_list(const OgSizeRow *rows, uint32_t count, NativeList *out)
{
    og_size_prepare_list_v65(rows,count,out);
    /* Publication precedes native cursor restoration and initial focus. Bind
     * the main RAW editor here; resolve the active size on presentation. */
    int proxy = movie_proxy();
    unsigned codec=movie_codec();
    int main_raw = !proxy && out->count && out->count <= 15 && codec==4;
    out->count=movie_fine_list(&out->rows,out->count,proxy ? STOCK_PROXY : codec);
    movie_format_window_attach(main_raw);
    if (!main_raw) movie_text_main_end();
}

static int current_list(MovieSizeDialog *dialog)
{
    const volatile StockDialogRows *published = (const volatile StockDialogRows *)(uintptr_t)0x26da60;
    if (!published->count || published->count > 15 || !primary_context(dialog)) return 0;
    dialog->rows = (const OgSizeRow *)published->rows;
    dialog->row_count = published->count;
    return 1;
}

static int editable_format(MovieSizeDialog *current)
{
    if (!current_list(current) || cursor[0]>1 || cursor[1]-4>5 || cursor[2]>1) return 0;
    /* 627 is a legitimate editing state. SET requires the exact native ID. */
    current->selected_sizekind = ((unsigned (*)(void))(uintptr_t)0xe0918ce0)();
    return 1;
}

unsigned movie_text_main_draft_key(void)
{
    unsigned resolution=cursor[0];
    if (resolution>1) return UINT32_MAX;
    const MovieOriginalSizes *source=&movie_text_main.picker.source;
    unsigned mode=source->owner ? movie_format_mode(source->staged_icon) : ogboot_rates_applied();
    return movie_format_key(resolution,mode);
}

static int sync_draft(MovieSizeDialog *current)
{
    MovieTextPicker *p=&movie_text_main.picker;
    if (p->submitting || !editable_format(current)) return 0;
    if (p->source.owner!=current->owner) {
        p->pending=0;
        if (!movie_resolution_open_icons(current,&p->source)) return 0;
        p->source.staged_icon=movie_format_key(cursor[0],ogboot_raw_mode(p->source.applied));
    }
    if (!p->pending) {
        p->source.staged_icon=movie_text_main_draft_key();
        p->cursor=current->selected_sizekind;
        p->rate=cursor[1];
        p->quality=cursor[2];
    }
    return 1;
}

unsigned movie_text_main_format_open(void)
{
    MovieSizeDialog current;
    return sync_draft(&current) ? movie_text_open(&movie_text_main.picker,&current) : 0;
}

int movie_text_main_preview(unsigned key)
{
    MovieTextPicker *p=&movie_text_main.picker;
    if (key>=TEXT_FORMAT_COUNT || p->count!=TEXT_FORMAT_COUNT || p->pending || p->submitting) return 0;
    unsigned resolution=key%2;
    if (cursor[0]!=resolution) {
        /* Canon's native format chooser accepts a visible ordinal. It
         * updates the editor cursor and native artwork without applying. */
        const volatile unsigned *available=(const volatile unsigned *)0x26e708;
        if (available[resolution]==1) {
            ((void (*)(unsigned))(uintptr_t)0xe0919c60)(resolution && available[0]==1 ? 8 : 5);
        } else {
            /* A missing ordinal cannot be sent to Canon. Keep this choice
             * as an editable RAM cursor so another rate/quality can repair it. */
            cursor[0]=resolution;
            ((void (*)(unsigned))(uintptr_t)0xe09197d0)(627);
        }
        if (cursor[0]!=resolution) return 0;
    }
    p->source.staged_icon=key;
    return 1;
}

MovieTextSet movie_text_main_prepare_set(void)
{
    MovieSizeDialog current;
    MovieTextPicker *p=&movie_text_main.picker;
    if (!sync_draft(&current) || p->pending) return MOVIE_SET_REJECT;
    /* The native postfilters can republish a different eligible subset
     * during editing. Freeze the current list at explicit SET. An outstanding
     * confirmation still requires that exact snapshot until Apply finishes. */
    MovieOriginalSizes fresh;
    if (!movie_resolution_open_icons(&current,&fresh) || fresh.family!=p->source.family ||
        fresh.observed!=p->source.observed || fresh.revision!=p->source.revision ||
        fresh.applied!=p->source.applied) return MOVIE_SET_REJECT;
    p->source.eligible=fresh.eligible;
    if (movie_text_target(&current,p,p->source.staged_icon)==UINT32_MAX) return MOVIE_SET_REJECT;
    if (movie_format_mode(p->source.staged_icon)==ogboot_raw_mode(p->source.applied))
        return MOVIE_SET_STOCK;
    p->pending=1;
    return MOVIE_SET_CONFIRM;
}

static int format_context(unsigned field, MovieSizeDialog *current)
{
    return field == MOVIE_MAIN_FORMAT_CONTROL && movie_text_main.picker.count &&
           editable_format(current) && current->owner == movie_text_main.picker.source.owner;
}

unsigned movie_text_main_options(unsigned field, const StockNativeOption **rows, uint32_t *selected_slot)
{
    if (!rows || !selected_slot) return 0;
    *rows = NULL;
    *selected_slot = 0;
    MovieSizeDialog current;
    if (!format_context(field,&current)) return 0;
    *rows = movie_text_options(&movie_text_main.picker);
    *selected_slot = movie_text_main.picker.selected_slot;
    return movie_text_main.picker.count;
}

MovieTextResult movie_text_main_format_choose(unsigned field, uint32_t value)
{
    MovieTextPicker *p=&movie_text_main.picker;
    unsigned key=value % TEXT_VISIT_STRIDE;
    if (field==MOVIE_MAIN_FORMAT_CONTROL && key<TEXT_FORMAT_COUNT &&
        value/TEXT_VISIT_STRIDE==p->visit && movie_text_main_preview(key)) {
        p->selected_slot=key/2+(key%2)*3;
        return MOVIE_TEXT_STAGED;
    }
    /* Discard consumes its visit even during cursor/list rebuilds, then
     * restores only the editor keys and artwork from the applied size. */
    if (field==MOVIE_MAIN_FORMAT_CONTROL && value % TEXT_VISIT_STRIDE==TEXT_DISCARD &&
        movie_text_main.picker.pending) {
        uintptr_t owner=movie_text_main.picker.source.owner;
        MovieTextResult result=movie_text_begin(&movie_text_main.picker,NULL,value,NULL);
        if (result==MOVIE_TEXT_DISCARDED && !movie_proxy() && movie_codec()==4 &&
            owner==1u+movie_property(0x284)) {
            const RawSize *row=movie_raw_size_info(movie_main_size());
            if (row) {
                cursor[0]=row->resolution_key;
                cursor[1]=row->rate_key;
                cursor[2]=row->quality_key;
                /* Canon normally updates these three parent-field icons in
                 * separate choice callbacks. Discard restores them together. */
                ((void (*)(unsigned))(uintptr_t)0xe09197d0)(row->id);
                ((void (*)(unsigned))(uintptr_t)0xe09198d0)(row->id);
                ((void (*)(unsigned))(uintptr_t)0xe0919a50)(row->id);
            }
        }
        return result;
    }
    MovieSizeDialog current;
    if (!format_context(field,&current)) return MOVIE_TEXT_REJECTED;
    return movie_text_native_choose(&movie_text_main,&current,value);
}

MovieTextResult movie_text_main_choose(uint32_t value)
{
    return movie_text_main_format_choose(MOVIE_MAIN_FORMAT_CONTROL,value);
}

MovieTextResult movie_text_main_update(void)
{
    if (!movie_text_main.polls_left) return MOVIE_TEXT_REJECTED;
    MovieSizeDialog current;
    return movie_text_native_update(&movie_text_main,
            movie_format_readback_live() && current_list(&current) ? &current : NULL);
}

/* The pre-existing GUI queue invokes this public candidate5 service. Keep
 * internal candidate5 notifications on their original implementation. */
extern void ogboot_native111_gui_pump_v65(void);
void ogboot_native111_gui_pump(void)
{
    static unsigned pumping;
    if (pumping) return;
    pumping = 1;
    ogboot_native111_gui_pump_v65();
    if (movie_text_main.polls_left && !movie_batch_open() &&
        !movie_gui_busy())
        movie_format_finish_readback(movie_text_main_update());
    movie_fine_update();
    movie_format_present_initial();
    pumping = 0;
}
