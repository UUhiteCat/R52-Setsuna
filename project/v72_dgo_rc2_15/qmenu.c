/* FW132 Q registration and GUI-owned captions with an inline LUT strip.
 * Reuse C8 change-only rendering; Q selection does not open a submenu. */
#include "qmenu.h"
#include "native_ui.h"
#include "qstrip.h"
enum {QID=224,TILE=0xf300,LABEL=0xf301,TITLE=0xf302,CUSTOM=0xf303,VALUE=0xf304};
static uint8_t available[92];
static uint32_t ready,panel,native_owned,drawn,last_focus,last_revision,last_index;
static int32_t last_x,last_y;
static uint64_t widget_dialog,custom_dialog;
static uint32_t private_focus,private_last_focus;
static const uint32_t tile_layout[5]={TILE,0,0,78,56};
#define U64(a) (*(volatile uint64_t *)(uintptr_t)(a))
#define U32(a) (*(volatile uint32_t *)(uintptr_t)(a))
#define U16(a) (*(volatile uint16_t *)(uintptr_t)(a))
typedef uint64_t(*F1)(uint64_t);
typedef uint64_t(*F2)(uint64_t,uint64_t);
typedef uint64_t(*F3)(uint64_t,uint64_t,uint64_t);
typedef uint64_t(*F4)(uint64_t,uint64_t,uint64_t,uint64_t);
typedef uint64_t(*F5)(uint64_t,uint64_t,uint64_t,uint64_t,uint64_t);
typedef uint64_t(*F6)(uint64_t,uint64_t,uint64_t,uint64_t,uint64_t,uint64_t);
typedef uint64_t(*F7)(uint64_t,uint64_t,uint64_t,uint64_t,uint64_t,uint64_t,uint64_t);
#define N1(a) ((F1)(uintptr_t)(a))
#define N2(a) ((F2)(uintptr_t)(a))
#define N3(a) ((F3)(uintptr_t)(a))
#define N4(a) ((F4)(uintptr_t)(a))
#define N5(a) ((F5)(uintptr_t)(a))
#define N6(a) ((F6)(uintptr_t)(a))
#define N7(a) ((F7)(uintptr_t)(a))
static void visible(uint64_t d,uint32_t w,uint32_t v){N3(0xe064de10)(d,w,v);}
static void move(uint64_t d,uint32_t w,int32_t x,int32_t y){N4(0xe0b856a0)(d,(uint32_t)x,(uint32_t)y,w);}
static void text(uint64_t d,uint32_t w,const char *s){N3(0xe064d8d0)(d,w,(uintptr_t)s);}
static void label(uint64_t d,uint32_t w,int32_t width){
    N7(0xe0b896e0)(d,14,0,0,(uint32_t)width,44,w);
    N3(0xe1647bb0)(d,w,1); /* Same native text theme as the photo menus. */
}
static int init(void){
    /* The customizer's available-items list is a GUI concern. Register LUT
     * even while card loading has not completed; selecting still uses the
     * shared ready-checked photo_choose_look. No automatic layout insertion. */
    const uint8_t *p=0;
    if(N2(0xe067c9d0)(0x0200000b,(uintptr_t)&p)!=12||!p)return 0;
    const uint8_t *native=(const uint8_t *)0xe172a328;
    for(uint32_t i=0;i<92;i++)available[i]=native[i];
    /* FW132's photo row has 36 entries and a terminator; one native unit. */
    available[36]=QID;available[37]=37;
    if(!photo_q_layout.present)for(uint32_t i=0;i<12;i++)photo_q_layout.slots[i]=p[i];
    ready=1;return 1;
}
static void widgets(uint64_t d){
    if(widget_dialog==d)return;
    N7(0xe0b896e0)(d,1,0,0,78,56,TILE);
    label(d,LABEL,78);
    label(d,TITLE,528);move(d,TITLE,96,316);
    label(d,VALUE,528);move(d,VALUE,96,360);
    text(d,LABEL,"LUT");text(d,TITLE,"Photo LUT");
    widget_dialog=d;drawn=0;visible(d,TITLE,0);visible(d,VALUE,0);
}
static void hide(uint64_t d){
    if(!d||widget_dialog!=d)return;
    visible(d,TILE,0);visible(d,LABEL,0);
    photo_qstrip_hide(d);
    if(panel){visible(d,TITLE,0);visible(d,VALUE,0);panel=0;}
    drawn=0;
}
static void redraw(uint64_t d){
    if(!d||d!=U64(0x25bdc8)||photo_ui_is_open())return;
    uint32_t found=0,focus=U32(0x25bdd0);
    int32_t x=0,y=0;
    for(uint32_t side=0;side<2;side++)for(uint32_t i=0;i<6;i++){
        uintptr_t row=(side?0x25c240u:0x25c210u)+8*i;
        if(U32(row)!=QID||!U32(row+4))continue;
        uint64_t point=N3(0xe0716890)(side,i,U32(row+4));
        x=(int32_t)point;y=(int32_t)(point>>32);found=1;
    }
    if(!found){if(drawn){hide(d);N1(0xe0b85e60)(d);}return;}
    widgets(d);
    uint32_t index=photo_selected_index(),revision=photo.revision;
    if(drawn&&last_x==x&&last_y==y&&last_focus==focus&&last_index==index&&last_revision==revision&&
       (focus!=QID||!photo_qstrip_dirty()))return;
    move(d,LABEL,x-39,y-22);visible(d,TILE,0);visible(d,LABEL,1);
    if(focus==QID){
        char name[30];const char *s=photo.options[index].text;uint32_t n=0;
        while(n<26&&s[n]){name[n]=s[n];n++;}
        if(s[n]){name[n++]='.';name[n++]='.';name[n++]='.';}name[n]=0;
        text(d,VALUE,name);visible(d,TITLE,1);visible(d,VALUE,1);panel=1;
        photo_qstrip_draw(d);
    }else if(panel){photo_qstrip_hide(d);visible(d,TITLE,0);visible(d,VALUE,0);panel=0;}
    last_x=x;last_y=y;last_focus=focus;last_index=index;last_revision=revision;drawn=1;
    N1(0xe0b85e60)(d);
}
void photo_q_return(uintptr_t d){drawn=0;redraw(d);}
static void hide_native(uint64_t d,uint32_t section){
    if(section==1){
        /* Exact widget list used by Canon's bottom-editor reset. */
        visible(d,107,0);visible(d,108,0);
        const uint16_t *p=(const uint16_t *)0xe17257d2;
        for(uint32_t i=0;i<(0xe1725936u-0xe17257d2u)/2;i++)visible(d,p[i],0);
    }else{
        /* Native legend's shared geometry and its previous type-specific
         * descriptor set. Do this once on entry, not for every GUI event. */
        const uint32_t *p=(const uint32_t *)0xe1725990;
        for(uint32_t i=0;i<22;i++)visible(d,p[6*i],0);
        const uint32_t *rows=0;
        uint32_t n=(uint32_t)N2(0xe0717a40)(U32(0x25c7b0),(uintptr_t)&rows);
        for(uint32_t i=0;rows&&i<n;i++)visible(d,rows[6*i],0);
        static const uint16_t title[]={247,248,249,262,266,269,270,271,272};
        for(uint32_t i=0;i<sizeof(title)/sizeof(title[0]);i++)visible(d,title[i],0);
    }
}
static int action(uint32_t event,uint32_t argument){
    int result=photo_qstrip_event(event,argument);
    if(result==2){drawn=0;redraw(U64(0x25bdc8));}
    return result!=0;
}
static void custom_title(void){
    uint32_t n=U16(0x262cf0),focus=U16(0x262f42);
    if(focus>=n)return;
    uint32_t index=U16(0x262e80+2*focus);
    if(index<45&&U32(0x262d10+4*index)==QID){
        uint64_t d=U64(0x262d00);text(d,5,"Photo LUT");N1(0xe0b85e60)(d);
    }
}
static void custom_caption(const NativeFrame *f){
    uint64_t d=f->x[0];uint32_t widget=(uint32_t)f->x[5];
    if(widget==TILE)return;
    if(custom_dialog!=d){label(d,CUSTOM,96);custom_dialog=d;}
    int32_t x=0,y=0;N4(0xe0b857d0)(d,(uintptr_t)&x,(uintptr_t)&y,widget);
    /* Keep Canon's separate border, checkbox, focus and hit area. Only its
     * borrowed icon is hidden; the 44-row caption fits inside that tile. */
    visible(d,widget,0);
    move(d,CUSTOM,x-9,y+6);text(d,CUSTOM,"LUT");visible(d,CUSTOM,f->x[4]!=6);
}
uint32_t photo_qmenu(uint64_t site,uint32_t phase,NativeFrame *f,const NativeFrame *entry){
    if(!ready){
        /* Both entry points run in Canon's GUI path. Its original property
         * getter passes through until this one-time RAM setup is complete. */
        if(phase!=1||(site!=0xe0732590&&site!=0xe0732804)||!init())return 0;
        /* The first caller obtained its workspace before mediation was on.
         * Seed that same OEM workspace from the restored photo layout. */
        if(site==0xe0732590&&f->x[5]==0){
            uint8_t *p=(uint8_t *)(uintptr_t)f->x[19];
            for(uint32_t i=0;i<12;i++)p[i]=photo_q_layout.slots[i];
        }
        if(site==0xe0732804&&f->x[19]==0){
            uint32_t *p=(uint32_t *)(uintptr_t)f->x[25];
            for(uint32_t i=0;i<12;i++)p[i]=photo_q_layout.slots[i];
        }
    }
    if(phase==1){
        if(site==0xe0732590)f->x[0]=(uintptr_t)available;
        if(site==0xe0732804)f->x[1]=(uintptr_t)available;
        return 0;
    }
    if(phase==2){
        if(site==0xe07fbda0)custom_title();
        else if(site==0xe07ffbc0&&entry&&entry->x[1]==QID)custom_caption(entry);
        else if(site==0xe070e010)redraw(U64(0x25bdc8));
        return 0;
    }
    if(phase!=0)return 0;
    uint32_t id=(uint32_t)f->x[0];
    /* Keep private focus only in our RAM. The paired OEM getters must see
     * it too: returning from a blocked setter alone leaves navigation one
     * item behind. Never write the OEM persisted setting copy. */
    if(site==0xe0655870||site==0xe0715a20){
        uint32_t *own=site==0xe0655870?&private_focus:&private_last_focus;
        *own=id==QID;
        if(*own){f->result=0;return 1;}return 0;
    }
    if((site==0xe06558a0&&private_focus)||(site==0xe0715940&&private_last_focus)){
        uintptr_t gui=U64(0x232ec0);
        if(gui&&U32(gui+0x960)==1){f->result=QID;return 1;}
        return 0;
    }
    if(site==0xe067c9d0&&id==0x0200000b){
        if(f->x[1])*(const uint8_t **)(uintptr_t)f->x[1]=photo_q_layout.slots;
        f->result=f->x[1]?12:0;return 1;
    }
    if(site==0xe067c590&&id==0x0200000b){
        if(f->x[1]&&f->x[2]==12){
            const uint8_t *p=(const uint8_t *)(uintptr_t)f->x[1];
            for(uint32_t i=0;i<12;i++)photo_q_layout.slots[i]=p[i];
            photo_q_layout.present=1;photo_q_layout.revision++;
        }
        f->result=0;return 1;
    }
    if(site==0xe07ff790&&f->x[1]==QID){f->x[1]=16;return 0;}
    if(site==0xe072a970&&id==QID){f->x[0]=16;return 0;}
    if(site==0xe07fc760){custom_dialog=0;return 0;}
    if(site==0xe070dc40){hide(U64(0x25bdc8));photo_qstrip_reset();widget_dialog=0;native_owned=0;return 0;}
    if(site==0xe071bb70||site==0xe071f2d0){
        uint32_t section=site==0xe071bb70?1:2;
        if(U32(0x25bdd0)==QID){
            if(!(native_owned&section)){hide_native(f->x[0],section);native_owned|=section;drawn=0;}
            redraw(f->x[0]);f->result=0;return 1;
        }
        if(native_owned&section){native_owned&=~section;f->x[1]=1;drawn=0;}
        return 0;
    }
    if(site==0xe070f7c0){
        if(U32(0x25bdd0)==QID&&action((uint32_t)f->x[2],(uint32_t)f->x[3])){f->result=0;return 1;}
        return 0;
    }
    if(site==0xe070ee80&&f->x[1]==QID){f->result=(uint32_t)action(id,(uint32_t)f->x[2]);return 1;}
    /* These two OEM switch tables end at ID128. Our own tile supplies their
     * colour-change and icon work for ID224; other IDs retain the tables. */
    if(site==0xe0726f10&&f->x[1]==QID){f->result=0;return 1;}
    if(id!=QID)return 0;
    switch(site){
    case 0xe0718060:f->result=1;return 1;
    case 0xe0722420:f->result=1;return 1; /* Inline choices, no submenu. */
    case 0xe0724150:f->result=0;return 1;
    case 0xe0724b60:f->result=photo_selected_index();return 1;
    case 0xe0725f30:
        if(U64(0x25bdc8))widgets(U64(0x25bdc8));
        *(const void **)(uintptr_t)f->x[2]=tile_layout;f->result=1;return 1;
    default:return 0;
    }
}
