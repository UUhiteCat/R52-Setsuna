/* R5 Mark II 1.3.2 DlgPlayInfoScrollWindow. The native refresh has already
 * selected and shown the RAW artwork and hidden the other two movie icons.
 * Scrolling repositions the controls, so only change content and insets. */
#include <stdint.h>
typedef uintptr_t H;
typedef uint32_t U;
#define CALL(a,t) ((t)(uintptr_t)(a))
#define DATA(t,a) (*(const volatile t *)(uintptr_t)(a))
enum { RAW=0x15c, LETTER=0xa2, DIGIT=0x9e, LIGHT=0x40000814 };
static const uint16_t slot[]={RAW,LETTER,DIGIT};
static const uint16_t number[]={0x307,0x328,0x346};
static const uint8_t inset[]={0,42,4};
extern int narrow_ready(void);
extern void narrow_enable(H widget);

/* Only use the address for identity. Always reacquire the current handle.
 * Keys are Icon.c 1-based property indices, not the public glyph alias. */
typedef struct { H owner; U field[6]; } Style;
static Style saved[3] __attribute__((section(".badge_state")));
static const uint8_t key[]={3,10,12,24,25,26};
static const uint8_t bytes[]={4,4,4,1,2,2};

static U prop(H view,U id,U k,U val,U size)
{
    return CALL(0xe0b85a80,U(*)(H,U,const U*,U,U))(view,k,&val,size,id);
}
static U style(H v,U i,const U *values)
{
    U errors=0;
    for (U j=0;j<6;j++)
        errors|=prop(v,slot[i],key[j]<<8,values[j],bytes[j]);
    return errors;
}
static U show(H v,U id,U yes)
{
    return CALL(0xe064de10,U(*)(H,U,U))(v,id,yes);
}
static H icon(H v,U id)
{
    H handle=CALL(0xe0b85cf0,H(*)(H,U))(v,id);
    if (handle<=0x19 || (handle&1)) return 0;
    H p=DATA(H,handle+8);
    if (p<=0x19 || (p&3) || DATA(U,p)!=1) return 0;
    return p;
}

void playback_badge(H view,U level)
{
    H widgets[3];
    if (level-1u>=3 && !saved[0].owner && !saved[1].owner && !saved[2].owner)
        return;
    narrow_enable(0);
    U ok=level-1u<3;
    for (U i=0;i<3;i++) {
        H p=widgets[i]=icon(view,slot[i]);
        if (!p || !!DATA(U,p+0x38)!=(i==0) || DATA(U,p+0x20)!=(i==2?42:71)
            || DATA(U,p+0x24)!=32) ok=0;
        Style *s=saved+i;
        /* A transiently unavailable item may return on the next refresh.
         * Do not lose its backup or access it through an old pointer. */
        if (p && p!=s->owner) s->owner=0;
    }
    if (ok && DATA(U,widgets[0]+0x7c)==LIGHT && narrow_ready()) {
        for (U i=0;i<3;i++) {
            H p=widgets[i];
            Style *s=saved+i;
            if (!s->owner) {
                s->field[0]=DATA(U,p+0x40);
                s->field[1]=DATA(U,p+0x6c);
                s->field[2]=DATA(U,p+0x74);
                s->field[3]=DATA(uint8_t,p+0xa6);
                s->field[4]=DATA(uint16_t,p+0xa0);
                s->field[5]=DATA(uint16_t,p+0xa2);
                s->owner=p;
            }
            /* Keep Canon's actual Light icon in the original slot. At the
             * native 32px height its 1760-unit canvas is 70px wide. */
            U values[]={0,0,inset[i],0,i?16:70,32};
            if (style(view,i,values) ||
                (i && prop(view,slot[i],0x14,0x40000000|(i==1 ? 0x4ca : number[level-1]),4)))
                goto fail;
        }
        if (!show(view,LETTER,1) && !show(view,DIGIT,1)) {
            narrow_enable(widgets[0]);
            return;
        }
fail:
        show(view,LETTER,0);
        show(view,DIGIT,0);
        prop(view,RAW,0x14,LIGHT,4);
    }
    /* Canon chose the new visibility and glyphs before this callback.
     * Leave those untouched on MP4, proxy, Standard and original Light. */
    for (U i=0;i<3;i++) {
        Style *s=saved+i;
        if (widgets[i] && s->owner && !style(view,i,s->field)) s->owner=0;
    }
}
