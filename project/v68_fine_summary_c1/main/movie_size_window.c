/* FW1.3.2 Movie rec. size window. Canon owns the views, controls and input
 * queue. Register through the same window API used by the stock factory. */
#include "movie_size_native.h"
#include "movie_meter.h"

typedef uintptr_t Handle;
typedef unsigned (*Handler)(unsigned, unsigned, Handle, Handle);
typedef void (*Choice)(unsigned);
typedef void (*Footer)(unsigned, Handle);
#define UI(address, type) ((type)(uintptr_t)(address))
#define STOCK_PARENT UI(0xe091c0a0, Handler)
#define STOCK_CHILD UI(0xe091a1e0, Handler)
#define STOCK_CHOICE UI(0xe0919c60, Choice)
#define VISIBLE UI(0xe064de10, void (*)(Handle, unsigned, unsigned))
#define SET_HANDLER UI(0xe08a0030, void (*)(Handle, Handler))
#define SET_CHOICE UI(0xe08a0300, void (*)(Handle, Choice))
#define VIEW UI(0xe089d3c0, Handle (*)(Handle))
#define ITEM UI(0xe0b85cf0, Handle (*)(Handle, unsigned))
#define SET_PROP UI(0xe0b85a80, unsigned (*)(Handle,unsigned,const void *,unsigned,unsigned))
#define PAINT UI(0xe0b85e60, void (*)(Handle))

/* Keep a single call site for each frequently reused Canon view service. */
static __attribute__((noinline)) void visible(Handle view, unsigned item, unsigned on)
{
    VISIBLE(view,item,on);
}
static __attribute__((noinline)) void paint(Handle view) { PAINT(view); }
static __attribute__((noinline)) Handle view_of(Handle owner) { return VIEW(owner); }

/* Match Canon's chooser dispatcher. Only close a refresh batch that this
 * repaint opened, so no observer can display half of a new grid. */
static int begin_paint(void)
{
    if (movie_batch_open()) return 0;
    UI(0xe0b94300,void (*)(void))();
    UI(0xe0b942e0,void (*)(void))();
    return 1;
}
static __attribute__((noinline)) void end_paint(int owned)
{
    if (!owned) return;
    UI(0xe0b942f0,void (*)(void))();
    UI(0xe0b944c0,void (*)(void))();
}

enum { FORMAT = MOVIE_MAIN_FORMAT_CONTROL, FIRST_LABEL = 39, SLOTS = TEXT_FORMAT_COUNT,
       FOCUS_FRAME = 22, SECOND_ROW = 69 };
static Handle displayed_view;
static unsigned char rows_hidden;
static unsigned char styled_labels;
static unsigned char frames_saved;
static struct { uint32_t fill, inset; } frame_style[SLOTS+1];
static unsigned char pressed_slot; /* One-based, only until release or cancellation. */
static Handle bound_parent, bound_child;
static uint16_t focused_field(Handle view);
static void draw_rows(void);
static int confirm_editor(void);
static Handle opening_parent;
static unsigned queued_apply;

/* Format choices are editable drafts. SET validates the completed tuple. */
static __attribute__((noinline)) unsigned focusable_rows(void)
{
    const MovieTextPicker *picker=&movie_text_main.picker;
    return picker->count==SLOTS ? (1u<<SLOTS)-1 : picker->enabled;
}

static __attribute__((noinline)) Handle parent(void) { return *(const volatile Handle *)0x26e6f8; }
static __attribute__((noinline)) Handle chooser(void) { return *(const volatile Handle *)0x26e6f0; }
__attribute__((noinline)) int movie_proxy(void) { return *(const volatile unsigned *)0x2706f8 != 0; }
__attribute__((noinline)) unsigned movie_batch_open(void) { return UI(0xe0b94310,unsigned (*)(void))(); }
__attribute__((noinline)) unsigned movie_gui_busy(void) { return UI(0xe064e0a0,unsigned (*)(void))(); }
static int valid(Handle h) { return h > 0x19 && !(h & 1); }

static int editor_live(void)
{
    return bound_parent && bound_parent == parent() && bound_child == chooser() &&
           *(const Handle *)(bound_child+8) == bound_parent;
}

static __attribute__((noinline)) int owns_view(Handle view)
{
    return view && editor_live() && view_of(bound_child) == view;
}

static __attribute__((noinline)) void bounds(Handle view, unsigned id, int x, int y, int w, int h)
{
    UI(0xe0b856a0, void (*)(Handle,int,int,unsigned))(view,x,y,id);
    UI(0xe0b858d0, void (*)(Handle,int,int,unsigned))(view,w,h,id);
}

static __attribute__((noinline)) Handle item_of(Handle view, unsigned item) { return ITEM(view,item); }

static __attribute__((noinline)) unsigned property(Handle view, unsigned key, const void *data, unsigned bytes, unsigned id)
{
    return SET_PROP(view,key,data,bytes,id);
}

/* Both levels use Canon's rounded normal and focused frame masks. */
static void outline(Handle view, unsigned id, unsigned focused)
{
    /* The theme image is a mask. Its ink and interior are independent. */
    static const uint8_t styles[][6] = {
        {1,15,2,2,23,23}, {1,20,4,2,12,12}
    };
    static const uint8_t keys[] = {13,15,11,16,17,18};
    for (unsigned i=0;i<sizeof keys;++i) {
        unsigned value=styles[focused][i];
        if (keys[i]>=15) value|=0x40000000;
        property(view,keys[i]<<8,&value,sizeof value,id);
    }
    if (frames_saved) {
        unsigned slot=(id-4)/3;
        unsigned fill=movie_text_main.picker.count==SLOTS ? 0 : frame_style[slot].fill;
        unsigned inset=movie_text_main.picker.count==SLOTS ? 0 : frame_style[slot].inset;
        property(view,0x900,&fill,sizeof fill,id);
        property(view,0xe00,&inset,sizeof inset,id);
    }
}

/* The native chooser is a 720 by 146 surface. This rect service takes
 * view coordinates before translation to its backing surface. */
static void paint_panel(Handle view)
{
    const int *origin = (const int *)(view+0xb8);
    UI(0xe0b85d30,void (*)(Handle,int,int,int,int))(view,origin[0],origin[1],720,146);
}

static void close_rows(void)
{
    Handle view = displayed_view;
    pressed_slot = 0;
    queued_apply = 0;
    displayed_view = 0;
    rows_hidden = 0;
    movie_text_main.picker.count = 0;
    movie_text_main.picker.pending = 0;
    if (movie_text_main.picker.submitting) movie_text_main_end();
    if (!owns_view(view)) {
        frames_saved = 0;
        return;
    }
    for (unsigned i = 0; i <= SLOTS; ++i) {
        unsigned hit = 3 + 3*i;
        if (i<SLOTS) {
            visible(view,FIRST_LABEL+i,0);
        }
        /* Restore Canon's neutral frame and tint before its next field. */
        outline(view,hit+1,0);
        UI(0xe08512a0,void (*)(Handle,unsigned,unsigned))(view,hit+1,0);
        visible(view,hit+1,0);
        /* The first six positions in the stock twelve-button layout. */
        bounds(view,hit,41+100*i,5,100,68);
        bounds(view,hit+1,42+100*i,8,98,62);
    }
    frames_saved = 0;
    /* The destination field builds its own rows after the focus change. */
}

static void restore_stock_format(void)
{
    close_rows();
    UI(0xe0918e50,void (*)(void))();
    paint(view_of(chooser()));
}

unsigned movie_title(Handle view, unsigned id, const char *text)
{
    unsigned bytes = 1;
    while (text[bytes-1]) ++bytes;
    return property(view,11,text,bytes,id);
}

static void show_summary(int format)
{
    (void)format;
    Handle status = *(const volatile Handle *)0x26e6e8;
    if (!valid(status)) return;
    Handle view = view_of(status);
    MovieTextPicker *picker=&movie_text_main.picker;
    const volatile unsigned *cursor=(const volatile unsigned *)0x1112c0;
    unsigned key=movie_text_main_draft_key(),rate=cursor[1],quality=cursor[2];
    if (picker->pending || picker->submitting) {
        key=picker->source.staged_icon;
        rate=picker->rate;
        quality=picker->quality;
    }
    if (key>=TEXT_FORMAT_COUNT) return;
    if (movie_meter_menu(view,key,rate,quality)) {
        paint(view_of(parent()));
        paint(view);
    }
}

static void choose_slot(unsigned slot)
{
    MovieTextPicker *picker = &movie_text_main.picker;
    if (rows_hidden || slot >= picker->count || !(picker->enabled & (1u << slot))) return;
    pressed_slot = 0;
    uint32_t value = movie_text_value(picker,slot);
    rows_hidden = 1;
    if (value % TEXT_VISIT_STRIDE == TEXT_APPLY) {
        /* Keep the visit-tagged value. Submit after the input handler has
         * returned, from the same GUI queue that delivers size readback. */
        queued_apply = value;
    } else {
        movie_text_main_format_choose(FORMAT,value);
    }
    opening_parent = parent();
}

/* The committed Full catalogue deliberately omits high-rate recording rows.
 * Its rate tab still needs an editable 50/59.94 draft, in Canon's key order.
 * Extend only the volatile UI flags; never reinsert a recording-size tuple. */
static __attribute__((noinline)) void draw_rates(void)
{
    const StockDialogRows *list = (const StockDialogRows *)0x26da60;
    volatile unsigned *flags = (volatile unsigned *)0x26e760;
    unsigned family = movie_property(0x297);
    unsigned draft = movie_text_main_draft_key();
    int full = draft<TEXT_FORMAT_COUNT && movie_format_mode(draft)==OGBOOT_RAW_FULL;
    if (!list->count || list->count>15 || family>1) return;
    if ((full || ogboot_rates_applied()==OGBOOT_RAW_FULL) && flags[4+family]!=1) {
        flags[4+family]=1;
        /* Canon rebuilds artwork, count, focus and touch/dial ordinals from
         * these flags. It places the high rate before the low-rate choices. */
        UI(0xe0918e50,void (*)(void))();
    }
    /* An incompatible draft stays focusable, just as in the stock chooser.
     * The existing header/SET validation owns the final compatibility rule. */
    if (full) UI(0xe0850d10,void (*)(Handle,unsigned,unsigned))(view_of(chooser()),5,1);
}

static void select_row(unsigned item)
{
    if (movie_proxy()) {
        STOCK_CHOICE(item);
        return;
    }
    if (focused_field(view_of(parent())) == FORMAT) {
        /* This callback follows native list/focus publication. Replace the
         * restored stock art before its caller submits the same surface. */
        if (owns_view(displayed_view)) {
            if (!rows_hidden) draw_rows();
            return;
        }
        opening_parent = parent();
    } else {
        int batch = begin_paint();
        STOCK_CHOICE(item);
        show_summary(0);
        end_paint(batch);
    }
}

/* Cycle over a row or a whole dial range without landing on disabled tiles. */
static __attribute__((noinline)) unsigned step_slot(unsigned start,unsigned low,unsigned count,int delta,unsigned enabled)
{
    unsigned next=start;
    do {
        next=low+(next-low+count+delta)%count;
    } while (next!=start && !(enabled & (1u<<next)));
    return next;
}

static void draw_focus(Handle view)
{
    MovieTextPicker *picker = &movie_text_main.picker;
    unsigned slot = picker->selected_slot;
    /* Slot seven already belongs to Canon's twelve-button view. It is
     * later in draw order than both rows and becomes their single red frame. */
    bounds(view,FOCUS_FRAME,45+205*(slot%3),slot<3 ? 8 : SECOND_ROW,200,62);
    outline(view,FOCUS_FRAME,1);
    visible(view,FOCUS_FRAME,(focusable_rows() >> slot)&1);
}

static void focus_slot(unsigned next)
{
    MovieTextPicker *picker = &movie_text_main.picker;
    if (next == picker->selected_slot) return;
    int batch = begin_paint();
    if (!picker->pending && !movie_text_main_preview(picker->keys[next])) {
        end_paint(batch);
        return;
    }
    picker->selected_slot = next;
    draw_focus(displayed_view);
    paint_panel(displayed_view);
    show_summary(1);
    end_paint(batch);
}

static int panel_key(unsigned event)
{
    if (event < 0x809 || event > 0x83d) return 0;
    int format = owns_view(displayed_view);
    if (!format) return 0;
    MovieTextPicker *picker = &movie_text_main.picker;
    if (event == 0x83b) {
        return 0; /* The complete editor handles SET across all three fields. */
    }
    /* Each dial or joystick pair is ordered previous, next. */
    static const uint8_t steps[] = {
        0x0d,0x0f, 0x14,0x16, 0x25,0x29, /* vertical */
        0x0b,0x09, 0x12,0x18, 0x2b,0x27, /* horizontal */
        0x1c,0x1b, 0x1e,0x1d, 0x20,0x1f  /* rear wheel and dial */
    };
    unsigned key = 0;
    while (key < sizeof steps/sizeof *steps && steps[key] != event-0x800) ++key;
    if (key == sizeof steps/sizeof *steps) return 0;
    pressed_slot = 0;
    int direction = key%2 ? 1 : -1;
    if (rows_hidden) return 1;
    unsigned slot = movie_text_main.picker.selected_slot;
    unsigned count = picker->count;
    unsigned focusable = focusable_rows();
    if (slot < count) {
        unsigned next;
        if (key<6) {
            next=slot+3*direction;
            if (count!=SLOTS || next>=count || !(focusable & (1u<<next))) return 1;
        } else if (key<12 && count==SLOTS) {
            next=step_slot(slot,slot<3 ? 0 : 3,3,direction,focusable);
        } else {
            next=step_slot(slot,0,count,direction,focusable);
        }
        focus_slot(next);
    }
    return 1;
}

static unsigned child_event(unsigned event, unsigned arg, Handle data, Handle aux)
{
    if (movie_proxy()) goto stock;
    if (event==0x83b && editor_live())
        return confirm_editor() ? 101 : STOCK_PARENT(event,arg,data,aux);
    if (panel_key(event)) return 101;
    if (!owns_view(displayed_view)) goto stock;
    if (event==FOCUS_FRAME)
        event = 3+3*movie_text_main.picker.selected_slot;
    if (event >= FIRST_LABEL && event < FIRST_LABEL+SLOTS)
        event = 3+3*(event-FIRST_LABEL);
    if (event < 3 || event >= 3+3*SLOTS) goto stock;
    unsigned slot = (event-3)/3;
    event = 3+3*slot; /* Frame, ink and hit box belong to the same tile. */
    MovieTextPicker *picker = &movie_text_main.picker;
    if (!data || rows_hidden || slot >= picker->count || !(focusable_rows() & (1u<<slot))) {
        pressed_slot = 0;
        return 101;
    }
    Handle table = UI(0xe08a09b0,Handle (*)(Handle))(chooser());
    if (!table || !*(Handler const *)(table+0x20) || UI(0xe091a130,unsigned (*)(unsigned))(event)) {
        pressed_slot = 0;
        return 101;
    }
    /* Focus on DOWN. The registered Canon classifier tracks the gesture
     * and produces the configured touch feedback on UP. Execute only its
     * SET result for the same tile. A late UP cannot submit the new page. */
    if (arg == 1) focus_slot(slot);
    Handler classify = *(Handler const *)(table+0x20);
    if (arg==2 && pressed_slot!=slot+1) {
        /* An unmatched UP can still produce the stock focus-release sound. */
        pressed_slot = 0;
        return 101;
    }
    unsigned action = classify(3+3*picker->selected_slot,event,arg,table);
    if (arg == 1 && (action == 2 || action == 3)) pressed_slot = slot+1;
    else {
        unsigned pressed = pressed_slot;
        pressed_slot = 0;
        if (arg == 2 && action == 1 && pressed == slot+1 && picker->pending)
            choose_slot(slot);
    }
    return 101;
stock:
    return STOCK_CHILD(event,arg,data,aux);
}

static int caption(Handle view, unsigned label, int x, int y, const char *text)
{
    unsigned bit = 1u << (label-FIRST_LABEL);
    Handle widget = item_of(view,label);
    if (!valid(widget)) {
        styled_labels &= ~bit;
        widget = UI(0xe0b896e0, Handle (*)(Handle,unsigned,int,int,int,int,unsigned))
                   (view,14,x+4,y,192,62,label);
        if (!valid(widget)) return 0;
    }
    if (!(styled_labels & bit)) {
        /* UI resource 0x251, item 8 is the stock literal recording-status
         * caption. Install its properties once for the lifetime of the widget. */
        static const unsigned palette[] = {0,1,0xfe,0x50000001};
        static const struct { uint8_t key, color; } style[] = {
            {3,0}, {4,0}, {14,1}, {21,2}, {15,3}
        };
        for (unsigned k=0; k<sizeof style/sizeof *style; ++k) {
            unsigned color = style[k].color;
            if (property(view,style[k].key << 8,&palette[color],color==2 ? 1 : 4,label)) return 0;
        }
        styled_labels |= bit;
    }
    unsigned ink = 0x50000001;
    if (property(view,0x800,&ink,4,label)) return 0;
    if (property(view,0xf00,&ink,4,label)) return 0;
    return movie_title(view,label,text)==0;
}

static void draw_rows(void)
{
    MovieTextPicker *picker = &movie_text_main.picker;
    unsigned count = picker->count;
    Handle view = view_of(chooser());
    if (!valid(view)) return;
    int batch = begin_paint();
    displayed_view = view;
    if (!frames_saved) {
        for (unsigned i=0;i<=SLOTS;++i) {
            Handle frame=item_of(view,4+3*i);
            frame_style[i].fill=*(const uint32_t *)(frame+0x68);
            frame_style[i].inset=*(const uint32_t *)(frame+0x7c);
        }
        frames_saved = 1;
    }
    UI(0xe0b858d0,void (*)(Handle,int,int,unsigned))(view,626,count>2 ? 118 : 50,2);
    /* Canon's twelve-slot focus painter can restore either image state.
     * Clear both art resources while text owns this field. The native field
     * builder installs its own images when changing to rates or quality. */
    for (unsigned i=0; i<12; ++i) {
        unsigned hit = 3+3*i;
        UI(0xe0918dc0,void (*)(Handle,unsigned))(item_of(view,hit+2),0);
        visible(view,hit+2,0);
        if (i>=SLOTS) {
            visible(view,hit,0);
            visible(view,hit+1,0);
        }
    }
    for (unsigned i = 0; i < SLOTS; ++i) {
        unsigned hit = 3+3*i, label = FIRST_LABEL+i;
        int x = 45+205*(i%3), y = i < 3 ? 8 : SECOND_ROW;
        if (i < count) {
            if (!caption(view,label,x,y,movie_format_labels[picker->keys[i]])) {
                picker->count = 0;
                restore_stock_format();
                end_paint(batch);
                return;
            }
            /* Visible borders overlap one row; touch halves are disjoint. */
            bounds(view,hit,x-1,y,202,i<3 ? 61 : 62);
            bounds(view,hit+1,x,y,200,62);
        }
        visible(view,hit,i<count && ((focusable_rows() >> i)&1));
        outline(view,hit+1,0);
        visible(view,hit+1,i<count);
        visible(view,label,i<count);
    }
    draw_focus(view);
    paint_panel(view);
    show_summary(1);
    end_paint(batch);
}

static __attribute__((noinline)) uint16_t focused_field(Handle view)
{
    uint16_t field = 0;
    UI(0xe0b854e0,void (*)(Handle,uint16_t *))(view,&field);
    return field;
}

static void present_format(int within_batch)
{
    Handle main = opening_parent;
    if (!bound_parent) return;
    if (!editor_live() || movie_proxy()) {
        displayed_view = 0;
        close_rows();
        movie_text_main_end();
        opening_parent = 0;
        return;
    }
    if (movie_text_main.picker.submitting) return;
    unsigned field = focused_field(view_of(bound_parent));
    if (field!=FORMAT) {
        int changed = main || displayed_view;
        if (main) close_rows();
        else if (displayed_view) restore_stock_format();
        if (changed && field==4) draw_rates();
        opening_parent = 0;
        return;
    }
    if (!main) {
        /* Dial navigation can invoke only Canon's child focus callback. */
        if (displayed_view) return;
        main = opening_parent = bound_parent;
    }
    /* Submit one complete frame once the backing layer can display it.
     * Keep both the visit and any queued Apply while it is suppressed. */
    Handle surface = view_of(chooser());
    Handle layer = valid(surface) ? *(const Handle *)(surface+8) : 0;
    if (!valid(layer) || *(const volatile unsigned *)(surface+0x44) ||
        !*(const volatile unsigned *)(layer+8)) return;
    const volatile unsigned *extent = (const volatile unsigned *)(layer+0x1c);
    unsigned rotated = *(const unsigned *)(surface+0x170) != 0;
    if (extent[rotated]<655 || extent[!rotated]<138) return;
    if (movie_batch_open() && !within_batch) return;
    opening_parent = 0;
    if (queued_apply) {
        unsigned value = queued_apply;
        queued_apply = 0;
        Handle view = displayed_view;
        if (!owns_view(view)) return;
        /* A busy Canon GUI keeps the draft for an explicit retry. */
        if (!movie_gui_busy()) {
            movie_title(view,FIRST_LABEL,"Applying...");
            paint_panel(view);
            if (movie_text_main_format_choose(FORMAT,value) != MOVIE_TEXT_AWAITING_SIZE)
                opening_parent = main;
            return;
        }
    }
    rows_hidden = 0;
    pressed_slot = 0;
    if (movie_text_main_format_open()) draw_rows();
    else {
        /* The native editor can publish its list before restoring the
         * resolution cursor. Keep the binding while that cursor settles. */
        if (displayed_view) restore_stock_format();
        opening_parent = main;
    }
}

void movie_format_present_initial(void)
{
    present_format(0);
}

/* Return zero only when the original native SET should run once. */
static int confirm_editor(void)
{
    MovieTextPicker *picker=&movie_text_main.picker;
    if (queued_apply || picker->submitting || (rows_hidden && owns_view(displayed_view))) return 1;
    if (picker->pending) {
        if (owns_view(displayed_view)) choose_slot(picker->selected_slot);
        return 1;
    }
    MovieTextSet action=movie_text_main_prepare_set();
    if (action==MOVIE_SET_STOCK) return 0;
    int batch=begin_paint();
    if (action==MOVIE_SET_CONFIRM) {
        rows_hidden=1;
        opening_parent=parent();
        UI(0xe0919560,void (*)(unsigned))(FORMAT);
        present_format(1);
    } else {
        show_summary(1);
    }
    end_paint(batch);
    return 1;
}

void movie_format_finish_readback(MovieTextResult result)
{
    if (result == MOVIE_TEXT_AWAITING_SIZE || !displayed_view || !rows_hidden ||
        movie_proxy() || !valid(parent()) || !owns_view(displayed_view) || focused_field(view_of(parent())) != FORMAT) return;
    unsigned sraw = movie_text_main.request.native >= 71;
    if (result == MOVIE_TEXT_READOUT_REQUESTED) {
        /* This is the editor's resolution cursor. A readout restart already
         * owns the display. Leave its outgoing windows out of the repaint. */
        *(volatile unsigned *)0x1112c0 = sraw;
        return;
    }
    if (result == MOVIE_TEXT_APPLIED) {
        /* Canon indexes its visible resolution icons from 5 in steps of 3.
         * Updating this window cursor also updates the stock status header. */
        const volatile unsigned *available = (const volatile unsigned *)0x26e708;
        if (available[sraw] == 1) STOCK_CHOICE(sraw && available[0] == 1 ? 8 : 5);
    }
    opening_parent = parent();
}

int movie_format_readback_live(void)
{
    return owns_view(displayed_view) && !movie_proxy() &&
           focused_field(view_of(bound_parent))==FORMAT;
}

static unsigned parent_event(unsigned event, unsigned arg, Handle data, Handle aux)
{
    if (movie_proxy()) return STOCK_PARENT(event,arg,data,aux);
    if (event==0x83b && editor_live())
        return confirm_editor() ? 101 : STOCK_PARENT(event,arg,data,aux);
    if (panel_key(event)) return 101;
    /* Canon's DOWN switches the field before UP arrives. Always let the
     * parent classifier finish that gesture, including its touch feedback. */
    int field_event = event>=3 && event<=6;
    int capacity_event = event==0x10400001 && data && *(const unsigned *)data==0x80030007;
    int repaint = field_event || event==0x823 || event==0x824 || capacity_event;
    int batch = repaint ? begin_paint() : 0;
    if ((event>=4 && event<=6 && (!data || arg==1)) || event==0x823 || event==0x824 ||
        event==0x83d || event==0x815 || event==0x102000fd) {
        opening_parent = 0;
        close_rows();
        if (event==0x83d || event==0x815 || event==0x102000fd) movie_text_main_end();
    }
    unsigned result = STOCK_PARENT(event,arg,data,aux);
    if (repaint && editor_live()) {
        unsigned field = focused_field(view_of(parent()));
        if (field==FORMAT) {
            if (!displayed_view) opening_parent=parent();
            present_format(1);
            if (capacity_event) show_summary(displayed_view!=0);
        } else {
            if (displayed_view) close_rows();
            if (field==4) draw_rates();
            show_summary(0);
        }
    }
    end_paint(batch);
    return result;
}

/* The SET footer calls its registered callback directly, bypassing the
 * parent's 0x83b handler. Keep Canon's callback for the other fields. */
#define STOCK_FOOTER UI(0xe091bf70, Footer)
static void footer_set(unsigned item, Handle data)
{
    if (editor_live() && !movie_proxy() && confirm_editor()) return;
    STOCK_FOOTER(item,data);
}

static void bind_footer(Handle main, Footer before, Footer after)
{
    unsigned slot = UI(0xe089f510,unsigned (*)(Handle,unsigned))(main,0x83b);
    if (slot<4 && *(Footer const *)(main+0x58+0x40*slot)==before)
        UI(0xe089f7a0,void (*)(Handle,Footer,unsigned))(main,after,slot);
    if (*(Footer const *)(main+0x160)==before)
        UI(0xe089faa0,void (*)(Handle,Footer))(main,after);
}

void movie_format_window_attach(int eligible)
{
    /* Publication follows construction of both windows. The per-window
     * callback slots disappear with the native window on normal teardown. */
    Handle main=parent(), child=chooser();
    if (!valid(main) || !valid(child)) return;
    Handler original=*(Handler const *)(main+0x1c0);
    Handler child_original=*(Handler const *)(child+0x1c0);
    if ((original!=STOCK_PARENT && original!=parent_event) ||
        (child_original!=STOCK_CHILD && child_original!=child_event)) return;
    if (*(const Handle *)(child+8) != main) return;
    if (eligible && original == parent_event && child_original == child_event && editor_live()) {
        /* Canon is still copying the list. Leave an in-flight Apply alone. */
        if (!movie_text_main.picker.submitting && !queued_apply) {
            rows_hidden = 1;
            opening_parent = main;
        }
        return;
    }
    opening_parent = 0;
    styled_labels = 0;
    if (original == STOCK_PARENT) displayed_view = 0;
    rows_hidden = 0;
    close_rows();
    movie_text_main_end();
    bound_parent = bound_child = 0;
    if (!eligible && original==STOCK_PARENT) return;
    SET_HANDLER(main,eligible ? parent_event : STOCK_PARENT);
    SET_HANDLER(child,eligible ? child_event : STOCK_CHILD);
    SET_CHOICE(child,eligible ? select_row : STOCK_CHOICE);
    bind_footer(main,eligible ? STOCK_FOOTER : footer_set,eligible ? footer_set : STOCK_FOOTER);
    if (eligible) {
        bound_parent = opening_parent = main;
        bound_child = child;
    }
}
