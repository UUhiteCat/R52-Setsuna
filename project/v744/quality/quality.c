/* R5 Mark II 1.3.2, installed primary Movie rec. size handlers.
 * The native compression cursor and its published catalogue stay 0 / 1.
 * Keep the two native slots. Each additional choice uses Light's narrow
 * RAW badge and a literal suffix in place of its compression arrow. */
#include <stdint.h>

typedef unsigned U;
typedef uintptr_t H;
#define FN(address,type) ((type)(uintptr_t)(address))
#define RD(p) (*(volatile U *)(uintptr_t)(p))
#define HANDLE(p) (*(volatile H *)(uintptr_t)(p))
#define CALL(p) FN(p,U (*)(void))()
#define PAINT(v) FN(0x7a2f14,void (*)(H))(v)
#define SHOW(v,id,on) FN(0x7a32d4,void (*)(H,U,U))(v,id,on)
#define BOUNDS(v,id,x,y,w,h) FN(0x7a32e0,void (*)(H,U,U,U,U,U))(v,id,x,y,w,h)
#define STYLE(v,id,f) FN(0x7a3348,void (*)(H,U,U))(v,id,f)
#define CHOOSE(item) FN(0xe0919c60,void (*)(U))(item)
#define SUMMARY() FN(0x7779a4,void (*)(void))()
extern U rate_preview_level(void);
extern void rate_preview_set(U);

enum { PLATE=45, LABEL=48, MARKER=22, FIELD=6, PITCH=100, CAPTION=40 };
static struct { H view; U fill, inset, start; } quality_state __attribute__((section(".quality_state")));
static H widget(H v,U id) {
    H h=FN(0x7a32c8,H (*)(H,U))(v,id);
    return h>0x19 && !(h&1) ? h : 0;
}
static H current(void) {
    if (!CALL(0x7a2ccc) || RD(0x2706f8) || CALL(0x7a4558)!=FIELD) return 0;
    H v=FN(0xe089d3c0,H (*)(H))(HANDLE(0x26e6f0));
    return v>0x19 && !(v&1) ? v : 0;
}

/* Mirror the native grey rule from the actual main catalogue for the draft.
 * A disabled Standard row must remain visible at 8K 50/59.94. */
static U enabled(void) {
    /* A Full draft can still be using the Binned startup catalogue. */
    if (RD(0x1112c4)<6 && CALL(0x7a1e4c)>=4) return 0;
    const volatile U *p=(const volatile U *)0x26da60;
    U mask=0, n=p[0];
    for (p+=2; n; --n,p+=4)
        if (p[1]==RD(0x1112c0) && p[2]==RD(0x1112c4))
            mask |= p[3] ? 30u : 1u;
    return mask;
}
static U selected(void) { return RD(0x1112c8) ? 1+rate_preview_level() : 0; }
static U first(void) { return RD(0x26e7b0)!=1; } /* Compact Light-only list. */
static U cell_x(U slot,U start) {
    return 42+PITCH*(slot-start);
}

/* Original FW132 layout from E091A718..E091A808. When the native catalogue
 * changes from compact to full, item 8 already belongs to Light again. */
static void release_cells(H v,U keep_light) {
    for (U i=0;i<3;i++) {
        U pos=2+i-quality_state.start,hit=3+3*pos;
        if (widget(v,LABEL+i)) SHOW(v,LABEL+i,0);
        if (widget(v,PLATE+i)) SHOW(v,PLATE+i,0);
        if (!keep_light || pos!=1) {
            SHOW(v,hit,0);
            SHOW(v,hit+2,0);
            FN(0xe0850d10,void (*)(H,U,U))(v,hit+2,0);
        }
        BOUNDS(v,hit,41+100*pos,5,100,68);
        BOUNDS(v,hit+2,42+100*pos,8,98,62);
    }
}

static void marker_fill(H v,U fill,U inset) {
    FN(0xe0b85a80,U (*)(H,U,const U*,U,U))(v,0x900,&fill,4,MARKER);
    FN(0xe0b85a80,U (*)(H,U,const U*,U,U))(v,0xe00,&inset,4,MARKER);
}
static void clear_quality(void) {
    H v=quality_state.view;
    if (!v) return;
    quality_state.view=0;
    if (HANDLE(0x26e6f0) && FN(0xe089d3c0,H (*)(H))(HANDLE(0x26e6f0))==v) {
        release_cells(v,0);
        SHOW(v,MARKER,0);
        STYLE(v,MARKER,0);
        marker_fill(v,quality_state.fill,quality_state.inset);
        BOUNDS(v,MARKER,642,8,98,62);
    }
}

/* confirm_editor can switch fields or close through SET/footer without
 * going through parent_event's field-navigation / Cancel cases. Restore
 * the chooser before the switch, including when the next owner reuses it. */
void quality_confirm(void) {
    clear_quality();
    FN(0xe0919560,void (*)(U))(3);
}
U quality_leave(void) {
    clear_quality();
    return 0;
}

/* FW132 resource 0x40000814 combines the 980-unit RAW badge and an arrow.
 * In a centred 98px cell, RAW ends at x+56 and the arrow is at x+61..91
 * (40px on an 800-unit grid). Reuse the native Rect class from Format C5
 * under the label, inside the outline. Never edit the underlying asset. */
static int cover_arrow(H v,U id,U x) {
    if (!widget(v,id)) {
        H item=FN(0xe0b896e0,H (*)(H,U,U,U,U,U,U))(v,10,x+58,17,36,44,id);
        if (item<=0x19 || (item&1)) return 0;
    }
    static const U values[]={1,0,0x50000002};
    static const uint8_t keys[]={9,11,16};
    for (U i=0;i<3;i++)
        if (FN(0xe0b85a80,U (*)(H,U,const U*,U,U))(v,keys[i]<<8,values+i,4,id)) return 0;
    BOUNDS(v,id,x+58,17,36,44);
    SHOW(v,id,1);
    return 1;
}

/* Use the existing literal caption class, as on the Format panel. */
static int label(H v,U id,U x,U on) {
    if (!widget(v,id)) {
        H item=FN(0xe0b896e0,H (*)(H,U,U,U,U,U,U))(v,14,x,8,CAPTION,62,id);
        if (item<=0x19 || (item&1)) return 0;
        /* Use the same key/palette pairs as Format's 0x7a3104 loop. */
        const uint8_t *style=(const uint8_t *)0x777e64;
        const U *palette=(const U *)0x777e54;
        for (U i=0;i<5;i++)
            FN(0xe0b85a80,U (*)(H,U,const U*,U,U))(v,style[2*i]<<8,palette+style[2*i+1],i==3?1:4,id);
        static const char names[3][3]={"S1","S2","S3"};
        FN(0x7a29cc,U (*)(H,U,const char *))(v,id,names[id-LABEL]);
    }
    BOUNDS(v,id,x,8,CAPTION,62);
    U color=on?0x50000001:0xffdcdcdc;
    FN(0xe0b85a80,U (*)(H,U,const U*,U,U))(v,0x800,&color,4,id);
    FN(0xe0b85a80,U (*)(H,U,const U*,U,U))(v,0xf00,&color,4,id);
    FN(0xe0850d10,void (*)(H,U,U))(v,id,!on);
    SHOW(v,id,1);
    return 1;
}

static void draw(H v) {
    U start=first(), chosen=selected(), active=enabled(), light=!!(active&2);
    if (RD(0x26e7b4)!=1) { clear_quality(); return; }
    H icons[3];
    for (U i=0;i<3;i++) {
        icons[i]=widget(v,5+3*(2+i-start));
        if (!icons[i]) { clear_quality(); return; }
    }
    if (quality_state.view!=v) {
        H frame=widget(v,MARKER);
        if (!frame) return;
        quality_state.fill=RD(frame+0x68);
        quality_state.inset=RD(frame+0x7c);
        quality_state.view=v;
    } else if (quality_state.start!=start) {
        release_cells(v,!start);
    }
    quality_state.start=start;
    for (U i=0;i<3;i++) {
        U x=cell_x(2+i,start),hit=3+3*(2+i-start);
        /* Second entry of the firmware table, for both focus states. */
        FN(0xe0918dc0,void (*)(H,U))(icons[i],RD(0xe179f2f4));
        BOUNDS(v,hit+2,x,8,98,62);
        FN(0xe0850d10,void (*)(H,U,U))(v,hit+2,!light);
        SHOW(v,hit+2,1);
        if (!cover_arrow(v,PLATE+i,x) || !label(v,LABEL+i,x+56,light)) { clear_quality(); return; }
        BOUNDS(v,hit,x-1,5,PITCH,68);
        SHOW(v,hit,light);
    }
    /* Hide the native focus frames, leaving the original icon ink in place.
     * The same seventh frame as Format is drawn above the five choices. */
    if (!active) {
        FN(0xe0850d10,void (*)(H,U,U))(v,5,1);
        if (!start) FN(0xe0850d10,void (*)(H,U,U))(v,8,1);
    }
    SHOW(v,4,0);
    SHOW(v,7,0);
    if (chosen<start || chosen>4) chosen=start;
    BOUNDS(v,MARKER,cell_x(chosen,start),8,PITCH-2,62);
    STYLE(v,MARKER,1);
    marker_fill(v,0,0);
    SHOW(v,MARKER,!!(active & (1u<<chosen)));
    PAINT(v);
}

void quality_refresh(void) {
    H v=current();
    if (v) draw(v);
    SUMMARY();
}

/* Programmatic native focus restoration of Light is not a new user choice.
 * A genuine selection enters via the touch/dial handlers below. */
void quality_choice(U item) {
    if (item>=8 && item<=17 && current()) {
        U slot=(item-5)/3+first();
        if (slot>1) {
            if (slot>4 || !(enabled()&2)) return;
            rate_preview_set(slot-1);
            item=8-3*first();
        }
    }
    CHOOSE(item);
}

static void focus(H v,U slot) {
    U batch=CALL(0x7a3298);
    if (slot) rate_preview_set(slot-1);
    CHOOSE(5+3*((slot!=0)-first()));
    draw(v);
    SUMMARY();
    FN(0x7a3414,void (*)(U))(batch);
}

/* Match the Format panel's existing front/rear dial and joystick pairs.
 * This one-row panel has no vertical destination. */
static U dial(U event) {
    static const uint8_t steps[]={
        0x0d,0x0f,0x14,0x16,0x25,0x29,
        0x0b,0x09,0x12,0x18,0x2b,0x27,0x1c,0x1b,0x1e,0x1d,0x20,0x1f
    };
    for (U i=0;i<sizeof steps;i++) if (event==0x800u+steps[i]) {
        H v=current();
        if (!v || v!=quality_state.view || RD(0x26e7b4)!=1) break;
        if (i>=6) {
            U mask=enabled(), slot=selected();
            for (U k=0;k<5;k++) {
                slot=(slot+(i&1?1:4))%5;
                if (mask & (1u<<slot)) {focus(v,slot);break;}
            }
        }
        return 1;
    }
    return FN(0x7a3cb4,U (*)(U))(event);
}
U quality_parent(U event) {
    if ((event>=3 && event<=6) || event==0x823 || event==0x824 ||
        event==0x83d || event==0x815 || event==0x102000fd)
        clear_quality();
    return dial(event);
}

U quality_child(U event,U arg,H data) {
    if (event==0x83d || event==0x815 || event==0x102000fd) clear_quality();
    if ((event>=3 && event<=17) || event==MARKER || (event>=PLATE && event<LABEL+3)) {
        H v=current();
        if (v && v==quality_state.view && RD(0x26e7b4)==1) {
            U start=first(), sel=selected();
            U slot=event>=PLATE ? (event-PLATE)%3+2 : event==MARKER ? sel : (event-3)/3+start;
            if (!data || slot>=5 || !(enabled()&(1u<<slot))) return 1;
            H tbl=FN(0xe08a09b0,H (*)(H))(HANDLE(0x26e6f0));
            if (!tbl || !HANDLE(tbl+0x20)) return 1;
            U action=FN(HANDLE(tbl+0x20),U (*)(U,U,U,H))(3+3*(sel-start),3+3*(slot-start),arg,tbl);
            if (arg==1 || (!arg && action==1)) focus(v,slot);
            return 1;
        }
    }
    return dial(event);
}
__attribute__((naked)) U quality_child_entry(U event) {
    __asm__("mov w1, w19\nmov x2, x21\nb quality_child");
}
