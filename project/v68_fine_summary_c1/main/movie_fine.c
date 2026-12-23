/* Card 1 uses Canon's encoded resolution, rate and compression selectors.
 * A Fine alias selects the same native encoded size as its standard peer.
 * Only confirmation can request the separate, boot-applied HQ setting. */
#include "movie_size_native.h"

extern unsigned og_size_primary_commit_admit_v65(unsigned target);

#define PUBLISHED ((StockDialogRows *)(uintptr_t)0x26da60)
extern int ogboot_native111_not_recording(void);
static struct {
    unsigned target, revision;
    uint8_t context, polls;
    uint8_t first_alias, list_context;
} confirmation __attribute__((used));

/* GUI queue type zero carries button commands. Observe SW1 before servicing
 * a delayed SET, even if the editor has already closed. */
void movie_fine_observe_input(uintptr_t packet)
{
    const uint32_t *message = (const uint32_t *)packet;
    if (confirmation.polls && message && message[0] == 0 && message[1] == 0x80)
        confirmation.polls = 0;
}

/* Zero denotes a different editor or an ineligible live context. The other
 * values distinguish every supported codec, system and recording route. */
static unsigned context(unsigned codec)
{
    if (codec>=4 || movie_proxy() || movie_property(0x19c) || !ogboot_native111_not_recording()) return 0;
    unsigned route=movie_property(0x284), family=movie_property(0x297);
    if (route>3 || route==STOCK_RECORD_MAIN_PROXY || family>1) return 0;
    return 1+codec+4*route+16*family;
}

static int ordinary(const OgSizeRow *r,unsigned codec,unsigned family)
{
    /* FW1.3.2 full-frame DCI/UHD descriptors for the seven HQ codec groups.
     * Long GOP is common to all four formats. Intra belongs to AVC 422. */
    if (r->resolution_key!=6 && r->resolution_key!=9) return 0;
    if (r->rate_key!=4+family || r->quality_key-2u>3 ||
        (codec!=3 && r->quality_key!=5)) return 0;
    unsigned base=r->resolution_key==6 ? 167 : 283;
    return r->sizekind==base+14*family+3*(r->quality_key-2);
}

unsigned movie_fine_list(const OgSizeRow **source,unsigned count,unsigned codec)
{
    confirmation.first_alias=0;
    unsigned owner=context(codec);
    if (!count || count>STOCK_DIALOG_CAPACITY-8 || !owner) return count;
    OGBOOTSelection s;
    if (!movie_stable_selection(&s)) return count;
    unsigned family=(owner-1)/16, used=count;
    OgSizeRow *out=PUBLISHED->rows;
    const OgSizeRow *rows=*source;
    for (unsigned i=0;i<count;++i) out[i]=rows[i];
    rows=out;
    *source=out;
    for (unsigned i=0;i<count && used<STOCK_DIALOG_CAPACITY;++i) {
        OgSizeRow row=rows[i];
        if (!ordinary(&row,codec,family)) continue;
        unsigned fine=row.resolution_key-1;
        unsigned lower=0;
        for (unsigned j=0;j<count;++j) {
            if (rows[j].resolution_key!=fine || rows[j].quality_key!=row.quality_key) continue;
            if (rows[j].rate_key==row.rate_key) { lower=0; break; }
            if (rows[j].rate_key>=6 && rows[j].rate_key<=9) lower=1;
        }
        if (!lower) continue;
        out[used]=row;
        /* The native opener restores the first row matching the observed ID. */
        out[(s.applied & OGBOOT_HQ_BIT) ? i : used].resolution_key=fine;
        ++used;
    }
    if (used!=count) {
        confirmation.list_context=owner;
        confirmation.first_alias=count;
    }
    return used;
}

/* Canon saves the initiating event in w21 before lookup. The inherited
 * size wrapper preserves w21 and passes the validated size in w0. */
__attribute__((naked)) unsigned og_size_primary_commit_admit(unsigned target)
{
    __asm__("mov w1,w21\n"
            "b movie_fine_commit");
}

__attribute__((used,noinline)) unsigned movie_fine_commit(unsigned target, unsigned event)
{
    confirmation.polls=0;
    if (!og_size_primary_commit_admit_v65(target)) return 0;
    if (!confirmation.first_alias) return 1;
    const unsigned *cursor=(const unsigned *)0x1112c0;
    unsigned desired=cursor[0]==5 || cursor[0]==8;
    for (unsigned i=confirmation.first_alias;i<PUBLISHED->count && i<STOCK_DIALOG_CAPACITY;++i) {
        if (PUBLISHED->rows[i].sizekind!=target) continue;
        /* Both native SET footers pass the focused field (3..6) to the
         * same commit entry. Preserve that value for Canon's return policy. */
        if ((event != 0x83b && event-3u>3) ||
            context(movie_codec())!=confirmation.list_context) return 0;
        OGBOOTSelection s;
        if (movie_stable_selection(&s) && desired!=(s.applied & OGBOOT_HQ_BIT)) {
            confirmation.target=target;
            confirmation.revision=s.revision;
            confirmation.context=confirmation.list_context;
            confirmation.polls=50;
        }
        break;
    }
    return 1;
}

void movie_fine_update(void)
{
    if (!confirmation.polls) return;
    --confirmation.polls;
    if (movie_batch_open() || movie_gui_busy()) return;
    OGBOOTSelection s;
    if (context(movie_codec())==confirmation.context && movie_stable_selection(&s) &&
        s.revision==confirmation.revision) {
        if (movie_main_size()!=confirmation.target) return;
        confirmation.polls=0;
        /* Admission armed only a toggle from this same stable revision. */
        ogboot_request_feature(OGBOOT_HQ_BIT,!(s.applied & OGBOOT_HQ_BIT));
        return;
    }
    confirmation.polls=0;
}

/* Level-zero summaries use the committed native size ID, not the editor's
 * temporary Fine alias. Return Canon's existing detailed Fine artwork only
 * for a boot-applied HQ 50/59.94 tuple; this never changes a setting. */
__attribute__((noinline)) unsigned movie_fine_summary_icon(void)
{
    unsigned codec=movie_codec(), owner=context(codec);
    OGBOOTSelection s;
    if (!owner || !ogboot_selection(&s) || !s.applied_valid ||
        !ogboot_state_valid(s.applied) || !(s.applied & OGBOOT_HQ_BIT)) return 0;
    unsigned size=movie_main_size(), family=(owner-1)/16;
    unsigned uhd=size>=283;
    unsigned delta=size-(uhd ? 283 : 167)-14*family;
    if (delta>9 || delta%3 || (codec!=3 && delta!=9)) return 0;
    return uhd ? 0x4000087bu : 0x40000867u;
}

/* The native row renderer calls this in place of its original item builder.
 * Frame-rate, quality, multiple-recording icons and their order stay native. */
__attribute__((used,retain)) void movie_fine_summary_items(unsigned kind,unsigned extra,
                                                         unsigned *icons,unsigned *count)
{
    ((void (*)(unsigned,unsigned,unsigned *,unsigned *))(uintptr_t)0xe085b160)
        (kind,extra,icons,count);
    unsigned icon=movie_fine_summary_icon();
    if (icon && icons && count && *count && *count<=5) icons[0]=icon;
}

extern uint32_t movie_original_dispatch(uint64_t,unsigned,OGBOOTFrame *,const OGBOOTFrame *);
extern void movie_fine_native_row(uintptr_t,unsigned,uintptr_t);

/* Bound only to the existing E083E240 setting-summary gateway. Preserve the
 * native prelude, then reuse its row renderer with the one item-builder call
 * redirected above. Other menu functions retain their installed dispatcher. */
__attribute__((used,retain)) uint32_t movie_fine_summary_dispatch(uint64_t site,unsigned phase,
                                                OGBOOTFrame *f,const OGBOOTFrame *entry)
{
    if (site!=0xe083e240 || phase!=OGBOOT_ENTRY || !f || !f->x[0] ||
        (unsigned)f->x[2]!=0x2c || !movie_fine_summary_icon())
        return movie_original_dispatch(site,phase,f,entry);
    unsigned gui=((unsigned (*)(unsigned))(uintptr_t)0xe0889070)(0x2c);
    unsigned style=((unsigned (*)(unsigned))(uintptr_t)0xe16652a0)(gui);
    ((void (*)(uintptr_t,unsigned,unsigned))(uintptr_t)0xe08b6e40)(f->x[0],0x2c,style);
    movie_fine_native_row(f->x[0],(uint16_t)f->x[1],f->x[3]);
    f->result=0;
    return OGBOOT_RETURN;
}
