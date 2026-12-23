/* FW132 PictureStyle resources, ListView/position bar, touch classifier and
 * SliderMenu. Own callbacks edit only the existing photo LUT RAM/card model.
 * Never enter Canon's PictureStyle application starter or parameter setter. */
#include "native_ui.h"
typedef uint64_t U;
typedef U(*F1)(U);typedef U(*F2)(U,U);typedef U(*F3)(U,U,U);
typedef U(*F4)(U,U,U,U);typedef U(*F5)(U,U,U,U,U);
typedef U(*F6)(U,U,U,U,U,U);typedef U(*F7)(U,U,U,U,U,U,U);
#define N1(a) ((F1)(uintptr_t)(a))
#define N2(a) ((F2)(uintptr_t)(a))
#define N3(a) ((F3)(uintptr_t)(a))
#define N4(a) ((F4)(uintptr_t)(a))
#define N5(a) ((F5)(uintptr_t)(a))
#define N6(a) ((F6)(uintptr_t)(a))
#define N7(a) ((F7)(uintptr_t)(a))
enum {CLOSED,LOOKS,LIBRARY,DETAIL,CONFIRM,BUSY};
enum {DONE_EVENT=0x10204c55u,DELETE_BUTTON=24,DELETE_TEXT=25,DELETE_FRAME=27,DELETE_ICON=28};
typedef struct {
    uintptr_t shell,list,bar;
    uint32_t page,building,theme,palette,focus,count,return_page,look_focus;
    uint32_t detail_slot,field,operation,awaiting;
    uint32_t row_value[35],row_slot[35];
    char names[35][64],summary[18][28],pending[64],detail_text[3][40];
    uint64_t footer_control[5],drag_control[9],row_control[5];
    uint32_t opens,events,failures,notifications,footer_shown;
} PhotoUI;
static PhotoUI ui;
static uint32_t opening_from_lut;
static uintptr_t parent_view;
static uint32_t parent_widget,parent_resource,parent_context[2],parent_context_saved,parent_is_q;
static const uint32_t footer_table[][3]={{23,24,0},{15,8,1},{19,8,1},{DELETE_BUTTON,8,1}};
static const uint32_t footer_visibility[][2]={{16,1},{15,1},{20,1},{19,1},{23,1},{DELETE_FRAME,1},{DELETE_BUTTON,1}};
static const uint32_t detail_row_table[][3]={{15,8,1},{16,8,1},{17,8,1}};
static const uint32_t detail_footer_table[][3]={{4,8,1}};
static const uint32_t detail_footer_visibility[][2]={{5,1},{4,1}};
static const uint32_t row_table[][3]={{3,14,2},{4,14,2},{5,14,2},{6,14,2},{7,14,2},{8,14,2}};
static U shell_event(U,U,U,U,U,U);
static U list_event(U,U,U,U,U,U);
static int build(uint32_t page,uint32_t focus);
static void accept(void);
static void back(void);
static void footer_sync(void);
static void restore_parent_context(void){
    if(!parent_context_saved)return;
    *(volatile uint32_t *)0x10f0e8=parent_context[0];
    *(volatile uint32_t *)0x10f0ec=parent_context[1];parent_context_saved=0;
}
void photo_ui_note_parent(uintptr_t dialog,uint32_t widget){
    if(ui.page||!dialog)return;
    parent_view=dialog;parent_widget=widget;
    parent_is_q=0;
    parent_resource=*(const uint32_t *)(dialog+0x10);
}
static void copy(char *d,const char *s,uint32_t size){uint32_t i=0;while(i+1<size&&s[i]){d[i]=s[i];i++;}d[i]=0;}
static char *append(char *d,const char *s){while(*s)*d++=*s++;*d=0;return d;}
static char *signed_value(char *d,int32_t v){*d++=v<0?'-':'+';if(v<0)v=-v;*d++=(char)('0'+v);*d=0;return d;}
static void summary(char *d,uint32_t slot){
    if(!slot){copy(d,"Canon",28);return;}
    LutSelection s=photo_unpack(photo.profiles[slot-1]);d=append(d,"E");
    int32_t e=s.ev;*d++=e<0?'-':'+';if(e<0)e=-e;
    *d++=(char)('0'+e/3);if(e%3){*d++=' ';*d++=(char)('0'+e%3);*d++='/';*d++='3';}*d=0;
    d=append(d," S");d=signed_value(d,s.saturation);d=append(d," C");signed_value(d,s.contrast);
}
static void prop(U d,uint32_t w,uint32_t id,const void *p,uint32_t n){N5(0xe0b85a80)(d,id,(uintptr_t)p,n,w);}
static void word(U d,uint32_t w,uint32_t id,int32_t v){prop(d,w,id,&v,4);}
static void pair(U d,uint32_t w,uint32_t id,uint32_t x,uint32_t y){uint32_t p[2]={x,y};prop(d,w,id,p,8);}
static void text(U d,uint32_t w,const char *s){N3(0xe064d8d0)(d,w,(uintptr_t)s);}
static void visible(U d,uint32_t w,uint32_t on){N3(0xe064de10)(d,w,on);}
static void geometry(U d,uint32_t w,int32_t x,int32_t y,uint32_t width,uint32_t height){
    N4(0xe0b856a0)(d,(uint32_t)x,(uint32_t)y,w);N4(0xe0b858d0)(d,width,height,w);
}
static void hold(void){N1(0xe0b94300)(0);N1(0xe0b942e0)(0);}
static void release(void){N1(0xe0b942f0)(0);N1(0xe0b944c0)(0);}
static int handle(U p){return p&&!(p&1u);}
static void drop(void){
    U shell=ui.shell,list=ui.list,bar=ui.bar;ui.shell=ui.list=ui.bar=0;
    if(ui.palette){ui.palette=0;N1(0xe0b8d320)(shell);}
    if(handle(shell))N1(0xe0b844a0)(shell);
    if(handle(list))N1(0xe0b844a0)(list);
    if(handle(bar))N1(0xe0865c60)(bar);
}
static uint32_t focus(void){
    if(!ui.list||ui.page==DETAIL)return ui.focus;
    uint32_t *p=0;uint16_t size=0;
    N5(0xe0b85b30)(ui.list,0x1f1700,(uintptr_t)&p,(uintptr_t)&size,2);
    if(p&&size==4&&*p<ui.count)ui.focus=*p;
    return ui.focus;
}
static void short_name(char *d,const char *s,uint32_t max){
    uint32_t n=0;while(s[n])n++;
    if(n<max){copy(d,s,max);return;}
    uint32_t k=max-4;while(k&&((uint8_t)s[k]&0xc0)==0x80)k--;
    for(uint32_t i=0;i<k;i++)d[i]=s[i];copy(d+k,"...",4);
}
static void add_row(uint32_t i,const char *name,const char *overview,int disabled){
    uint32_t row[72]={0};char shown[64];
    short_name(shown,name,overview&&*overview?23:43);
    row[0]=i+1;row[1]=disabled?2:1;
    if(ui.page==LIBRARY&&ui.row_value[i]&&ui.row_value[i]<33&&photo_lut_imported(name)){
        /* FW132 SetRow E0B9EDA0: +0x60 is text colour, +0x80 is bitmap.
         * Use the native disabled-caption palette explicitly; keep selectable. */
        row[24]=0x4000016bu;row[32]=0x400004dau;
        /* Native bitmap descriptor +0xc0: keep aspect, target height 32.
         * E0BD22E0/E0BD1600 resolve actual dimensions before drawing. */
        row[49]=32u<<16;row[50]=1u<<16;
    }
    *(const char **)(void *)&row[4]=shown;
    *(const char **)(void *)&row[6]=overview;
    /* Native text columns copy strings during SetRow, never retain stack. */
    for(uint32_t k=0;k<8;k++)row[40+k]=0x40000190u;
    if(N3(0xe0b9fca0)(ui.list,(uintptr_t)row,2))ui.failures++;
}
static U touch_choose(U ignored){(void)ignored;accept();return 0;}
static U touch_focus(U index){
    if(index<ui.count){N3(0xe08659e0)(ui.list,2,index);ui.focus=(uint32_t)index;footer_sync();}return 0;
}
static void touch_setup(void){
    N6(0xe086c820)(ui.shell,8,(uintptr_t)ui.footer_control,sizeof(ui.footer_control),(uintptr_t)footer_table,4);
    N6(0xe086c820)(ui.shell,24,(uintptr_t)ui.drag_control,sizeof(ui.drag_control),(uintptr_t)footer_table,4);
    N6(0xe086c820)(ui.list,14,(uintptr_t)ui.row_control,sizeof(ui.row_control),(uintptr_t)row_table,6);
    N3(0xe086d060)(ui.shell,(uintptr_t)footer_table,4);
    N3(0xe086d060)(ui.list,(uintptr_t)row_table,6);
    N4(0xe0865240)(ui.shell,23,ui.list,0);
    /* Canon separately publishes visibility and input enable. C4 set only
     * enable, leaving the resource's touch areas and border widgets hidden. */
    N3(0xe086e9b0)(ui.shell,(uintptr_t)footer_visibility,7);
    if(ui.page!=LOOKS){visible(ui.shell,DELETE_BUTTON,0);visible(ui.shell,DELETE_FRAME,0);}
}
static void footer_geometry(uint32_t button,uint32_t frame,uint32_t icon,uint32_t caption,
                            int32_t x,uint32_t iw,uint32_t tw){
    geometry(ui.shell,button,x-12,405,iw+tw+36,74);
    geometry(ui.shell,frame,x,414,iw+tw+12,52);
    geometry(ui.shell,icon,x+4,420,iw,40);
    geometry(ui.shell,caption,x+iw+8,418,tw,44);
}
static void footer(void){
    N7(0xe0b896e0)(ui.shell,22,0,405,1,74,DELETE_BUTTON);
    N7(0xe0b896e0)(ui.shell,10,0,414,1,52,DELETE_FRAME);
    N7(0xe0b896e0)(ui.shell,14,0,418,1,44,DELETE_TEXT);
    N7(0xe0b896e0)(ui.shell,1,0,420,40,40,DELETE_ICON);
    /* Resource604 frame property0900 enables native fill; generic ID9
     * is unmapped for type10 and silently returned 0x19 in C11. */
    word(ui.shell,DELETE_FRAME,0x30c0900,1);
    /* Match resource604 INFO/SET and resource605 MENU bitmap scaling. */
    uint8_t fit_height=1;uint16_t icon_height=40;
    prop(ui.shell,DELETE_ICON,0x1800,&fit_height,1);
    prop(ui.shell,DELETE_ICON,0x1a00,&icon_height,2);
    N4(0xe1648470)(ui.shell,DELETE_TEXT,0,ui.theme);
    N4(0xe1648450)(ui.shell,DELETE_ICON,0,ui.theme);
    text(ui.shell,DELETE_TEXT,"Delete");text(ui.shell,22,"OK");
    N3(0xe086d2a0)(ui.shell,21,2);
    uint32_t sw=(uint32_t)N2(0xe07706b0)(ui.shell,22);
    footer_geometry(19,20,21,22,680-(int32_t)(108+sw),96,sw);
    if(ui.page==LOOKS){
        N3(0xe086d2a0)(ui.shell,17,4);
        N3(0xe086d2a0)(ui.shell,DELETE_ICON,8); /* Native delete-key trash glyph. */
        uint32_t iw=(uint32_t)N2(0xe07706b0)(ui.shell,18);
        uint32_t dw=(uint32_t)N2(0xe07706b0)(ui.shell,DELETE_TEXT);
        footer_geometry(15,16,17,18,40,96,iw);
        /* The delete-key resource is a wide keycap, not a square glyph.
         * Use the same native aspect calculation as its paint path so the
         * caption/frame reserve the actual width at 40px height. */
        uint32_t kw=96,kh=40;U bitmap=N1(0xe0b90650)(0x400001b8u);
        if(bitmap)N6(0xe0bd1600)((uintptr_t)&kw,(uintptr_t)&kh,bitmap,0,40,1);
        int32_t dx=(40+(int32_t)(108+iw)+680-(int32_t)(108+sw)-(int32_t)(kw+12+dw))/2;
        footer_geometry(DELETE_BUTTON,DELETE_FRAME,DELETE_ICON,DELETE_TEXT,dx,kw,dw);
    }else{
        N3(0xe086d2a0)(ui.shell,17,0);
        if(ui.page==CONFIRM){
            text(ui.shell,18,"Cancel");
            footer_geometry(15,16,17,18,40,96,(uint32_t)N2(0xe07706b0)(ui.shell,18));
            visible(ui.shell,DELETE_ICON,0);
        }else{
            /* Resource605 return: MENU at +4, curved arrow at +104. */
            geometry(ui.shell,15,25,401,190,78);geometry(ui.shell,16,46,414,148,52);
            geometry(ui.shell,17,50,420,96,40);geometry(ui.shell,DELETE_ICON,150,420,40,40);
            word(ui.shell,DELETE_ICON,0x80c0e00,0x40000136u);visible(ui.shell,18,0);
        }
        visible(ui.shell,DELETE_BUTTON,0);visible(ui.shell,DELETE_TEXT,0);visible(ui.shell,DELETE_FRAME,0);
    }
    N3(0xe086d6d0)(ui.shell,16,1);N3(0xe086d6d0)(ui.shell,20,1);N3(0xe086d6d0)(ui.shell,DELETE_FRAME,1);
}
static void footer_sync(void){
    if(ui.page!=LOOKS)return;
    uint32_t i=focus(),show=i>0&&i<=photo.count;
    if(ui.footer_shown==show)return;
    ui.footer_shown=show;ui.footer_control[3]=0;
    static const uint16_t group[]={15,16,17,18,DELETE_BUTTON,DELETE_TEXT,DELETE_FRAME,DELETE_ICON};
    for(uint32_t n=0;n<sizeof(group)/sizeof(group[0]);n++)visible(ui.shell,group[n],show);
    N1(0xe0b85e60)(ui.shell);
}
static void detail_touch_sync(void){
    /* Resource606 owns a transparent touch area for each SliderMenu row.
     * Keep only inactive-row selectors visible, leaving the current slider
     * available for its original value-edit gesture. */
    for(uint32_t i=0;i<3;i++)visible(ui.list,i+15,i!=ui.field);
}
static void focus_field(uint32_t field){
    hold();ui.field=field;N2(0xe0b875b0)(ui.list,field+6);detail_touch_sync();
    N1(0xe0b85e60)(ui.list);release();
}
static uint32_t footer_action(uint32_t frame,uint32_t arg){
    U handler=ui.footer_control[4];
    uint32_t action=(uint32_t)((F2)(uintptr_t)handler)(arg,(uintptr_t)ui.footer_control);
    if(action==1||action==2||action==4){
        hold();N3(0xe086d6d0)(ui.shell,frame,action==2?0:1);N1(0xe0b85e60)(ui.shell);release();
    }
    return action;
}
static void detail_update(void){
    LutSelection s=photo_unpack(photo.profiles[ui.detail_slot-1]);int32_t values[3]={s.ev,s.saturation,s.contrast};
    for(uint32_t i=0;i<3;i++){
        char *p=append(ui.detail_text[i],i==0?"Exposure ":i==1?"Saturation ":"Contrast ");
        if(i==0){int32_t e=values[i];*p++=e<0?'-':'+';if(e<0)e=-e;*p++=(char)('0'+e/3);
            if(e%3){*p++=' ';*p++=(char)('0'+e%3);*p++='/';*p++='3';}*p=0;append(p," EV");}
        else signed_value(p,values[i]);
        word(ui.list,6+i,0xc2800,values[i]);text(ui.list,6+i,ui.detail_text[i]);
    }
    N1(0xe0b85e60)(ui.list);
}
static int build(uint32_t page,uint32_t selected){
    hold();ui.building=1;drop();ui.page=page;ui.focus=selected;ui.footer_shown=~0u;
    ui.theme=page==DETAIL?1:(uint32_t)N1(0xe08627b0)(7);
    N1(0xe0850920)(0);ui.palette=1;
    ui.shell=N5(0xe0b84480)(0,0,(uintptr_t)shell_event,page==DETAIL?605:604,(uintptr_t)&ui);
    if(!handle(ui.shell))goto failed;
    ui.list=N5(0xe0b84480)(0,0,(uintptr_t)list_event,page==DETAIL?606:607,(uintptr_t)&ui);
    if(!handle(ui.list))goto failed;
    N2(0xe1648080)(ui.shell,ui.theme);
    if(page==DETAIL){
        N3(0xe1648e80)(ui.shell,2,ui.theme);N3(0xe1647bb0)(ui.shell,3,ui.theme);N3(0xe1647bb0)(ui.shell,8,ui.theme);
        text(ui.shell,3,"LUT parameters");char title[24];short_name(title,photo.assets[ui.detail_slot-1].name,24);text(ui.shell,8,title);
        visible(ui.shell,7,0);visible(ui.shell,10,0);visible(ui.shell,11,0);
        N4(0xe1648450)(ui.shell,9,0,ui.theme);N3(0xe086d2a0)(ui.shell,9,0);
        N3(0xe086d6d0)(ui.shell,5,1);
        N6(0xe086c820)(ui.shell,8,(uintptr_t)ui.footer_control,sizeof(ui.footer_control),(uintptr_t)detail_footer_table,1);
        N3(0xe086d060)(ui.shell,(uintptr_t)detail_footer_table,1);
        N3(0xe086e9b0)(ui.shell,(uintptr_t)detail_footer_visibility,2);
        for(uint32_t w=2;w<=17;w++)visible(ui.list,w,w>=6&&w<=8);
        for(uint32_t i=0;i<3;i++){
            geometry(ui.list,6+i,0,(int32_t)(i*52),720,52);
            N4(0xe164a050)(ui.list,6+i,ui.theme,1);
            word(ui.list,6+i,0xc1d00,i?-4:-9);word(ui.list,6+i,0xc1e00,i?4:9);word(ui.list,6+i,0xc2700,0);
        }
        N3(0xe0b84a10)(ui.list,720,156);N3(0xe0b84d40)(ui.list,720,156);
        for(uint32_t i=0;i<3;i++)geometry(ui.list,i+15,0,(int32_t)(i*52),720,52);
        N6(0xe086c820)(ui.list,8,(uintptr_t)ui.row_control,sizeof(ui.row_control),(uintptr_t)detail_row_table,3);
        N3(0xe086d060)(ui.list,(uintptr_t)detail_row_table,3);
        ui.field=0;N2(0xe0b875b0)(ui.list,6);detail_touch_sync();detail_update();
    }else{
        N3(0xe1647bb0)(ui.shell,2,ui.theme);N3(0xe1648e80)(ui.shell,14,ui.theme);
        N4(0xe1648450)(ui.shell,17,0,ui.theme);N4(0xe1648450)(ui.shell,21,0,ui.theme);
        N4(0xe1648470)(ui.shell,18,0,ui.theme);N4(0xe1648470)(ui.shell,22,0,ui.theme);
        N3(0xe1648c90)(ui.list,2,ui.theme);N3(0xe1649910)(ui.list,2,ui.theme);N3(0xe1649200)(ui.list,2,ui.theme);
        for(uint32_t w=3;w<=13;w++)visible(ui.shell,w,0);
        footer();
        text(ui.shell,2,page==LOOKS?"Photo LUT":page==LIBRARY?"Import LUT":page==CONFIRM?(ui.operation==3?"Import this LUT?":"Delete this LUT?"):"Working...");
        if(page==LOOKS){
            ui.count=photo.count+2;
            for(uint32_t i=0;i<=photo.count;i++){
                ui.row_slot[i]=photo_slot(i);copy(ui.names[i],photo.options[i].text,64);summary(ui.summary[i],ui.row_slot[i]);
            }
            copy(ui.names[photo.count+1],photo.count==PLUT_CAPACITY?"LUT槽位已满":"Import LUT",64);
        }else if(page==LIBRARY){
            uint32_t n=0;const LutOption *options=photo_manage_options(&n);
            if(n>35)goto failed;ui.count=0;
            text(ui.shell,2,"Select CUBE to import");
            for(uint32_t i=0;i<n;i++)if(options[i].value){
                uint32_t at=ui.count++;copy(ui.names[at],options[i].text,64);ui.row_value[at]=options[i].value;
            }
            if(!ui.count){ui.count=1;ui.row_value[0]=0;copy(ui.names[0],"No CUBE files",64);}
        }else if(page==CONFIRM){ui.count=2;copy(ui.names[0],"Cancel",64);copy(ui.names[1],"Confirm",64);
            text(ui.shell,18,"Cancel");
            /* The subject is a caption, never a disabled ListView row: row
             * focus decoration must not join it to the Cancel rectangle. */
            N7(0xe0b896e0)(ui.shell,14,50,84,620,44,26);
            N3(0xe1647bb0)(ui.shell,26,ui.theme);
            char subject[44];short_name(subject,ui.pending,44);text(ui.shell,26,subject);
            N3(0xe0b84780)(ui.list,0,144);
            N3(0xe0b84a10)(ui.list,720,104);N3(0xe0b84d40)(ui.list,720,104);
        }else {ui.count=1;copy(ui.names[0],"Working...",64);}
        word(ui.list,2,0xc1500,(int32_t)ui.count);word(ui.list,2,0xc1a00,page==LOOKS?2:1);
        pair(ui.list,2,0x50c5800,50,page==LIBRARY?10:6);pair(ui.list,2,0x60c5900,page==LIBRARY?32:page==LOOKS?340:620,page==LIBRARY?32:40);
        pair(ui.list,2,0x50c5801,400,6);pair(ui.list,2,0x60c5901,280,40);
        for(uint32_t i=0;i<ui.count;i++)add_row(i,ui.names[i],page==LOOKS&&i<=photo.count?ui.summary[i]:"",
            (page==LOOKS&&i==photo.count+1&&photo.count==PLUT_CAPACITY)||(page==LIBRARY&&!ui.row_value[i]));
        N2(0xe0865b10)(ui.list,2);ui.bar=N3(0xe0865e80)(ui.list,ui.theme,0);if(!handle(ui.bar))goto failed;
        N2(0xe0866010)(ui.list,ui.bar);
        if(ui.focus>=ui.count)ui.focus=ui.count-1;
        N5(0xe0866790)(ui.list,2,ui.bar,ui.focus,2);touch_setup();footer_sync();
    }
    N1(0xe0b84620)(ui.shell);N1(0xe0b84620)(ui.list);ui.building=0;release();return 1;
failed:
    ui.failures++;restore_parent_context();drop();ui.page=CLOSED;ui.building=0;release();return 0;
}
int photo_ui_open(void){
    if(ui.page||!photo.ready)return 0;ui.opens++;ui.awaiting=0;ui.look_focus=photo_selected_index();
    if(photo_manage_busy()){ui.awaiting=1;ui.return_page=LOOKS;return build(BUSY,0);}
    return build(LOOKS,ui.look_focus);
}
int photo_ui_start_native(void){
    if(ui.page||!photo.ready)return 0;
    /* 0x62 is the real PictureStyle action in FW132's MnStartDialog table.
     * Let Canon register the action/context and perform its normal admission
     * checks. Only its factory stub is substituted during this synchronous
     * request; no Canon PictureStyle setter or save is invoked. */
    parent_context[0]=*(volatile uint32_t *)0x10f0e8;
    parent_context[1]=*(volatile uint32_t *)0x10f0ec;parent_context_saved=1;
    opening_from_lut=1;N1(0xe0860020)(0x62);opening_from_lut=0;
    if(ui.page==CLOSED)restore_parent_context();
    return ui.page!=CLOSED;
}
int photo_ui_is_open(void){return ui.page!=CLOSED;}
int photo_ui_start_q(uintptr_t dialog){
    if(ui.page||!dialog||dialog!=*(volatile uintptr_t *)0x25bdc8)return 0;
    parent_view=dialog;parent_widget=0;parent_is_q=1;
    parent_resource=*(const uint32_t *)(dialog+0x10);
    return photo_ui_start_native();
}
int photo_ui_native_factory(NativeFrame *frame){
    if(!opening_from_lut)return 0;
    opening_from_lut=0;frame->result=photo_ui_open()?0:1;return 1;
}
void photo_ui_notify(void){
    /* OGSettings enqueues a single completion. Native WinSys copies the
     * message envelope; payload is resident, never a dialog/stack pointer.
     * No periodic poll, direct worker drawing, or synchronous GUI dispatch. */
    if(*(volatile uint32_t *)&ui.awaiting)
        N4(0xe0b825b0)(DONE_EVENT,0,(uintptr_t)&ui,0);
}
static void close_ui(int return_to_parent){
    hold();ui.building=1;ui.awaiting=0;ui.page=CLOSED;
    /* Restore the caller's RAM menu context before GotTop is delivered. */
    restore_parent_context();drop();
    if(return_to_parent&&parent_view&&*(const uint64_t *)parent_view==0xe2cc5b50ull&&
       *(const uint32_t *)(parent_view+0x10)==parent_resource){
        if(parent_is_q){
            if(parent_view==*(volatile uintptr_t *)0x25bdc8)photo_q_return(parent_view);
        }else{N2(0xe0b875b0)(parent_view,parent_widget);N1(0xe0b85e60)(parent_view);}
    }
    ui.building=0;release();
}
static void start_library(uint32_t value){
    ui.awaiting=1;ui.return_page=LIBRARY;
    if(photo_manage_start(3,value))build(BUSY,0);else{ui.awaiting=0;build(LOOKS,ui.look_focus);}
}
static void confirm(uint32_t operation,const char *name,uint32_t from){
    copy(ui.pending,name,64);ui.operation=operation;ui.return_page=from;build(CONFIRM,0);
}
static void accept(void){
    uint32_t i=focus();
    if(ui.page==LOOKS){
        ui.look_focus=i;
        if(i==photo.count+1){if(photo.count<PLUT_CAPACITY)start_library(0);return;}
        photo_choose_look(i);close_ui(1);
    }else if(ui.page==LIBRARY){
        uint32_t value=ui.row_value[i];
        if(!value)return;
        if(value>=33){start_library(value);return;}
        confirm(3,ui.names[i],LIBRARY);
    }else if(ui.page==CONFIRM){
        if(i!=1){back();return;}
        ui.awaiting=1;
        if(photo_manage_named(ui.operation,ui.pending)){ui.return_page=LOOKS;build(BUSY,0);}
        else{ui.awaiting=0;back();}
    }else if(ui.page==DETAIL)back();
}
static void back(void){
    if(ui.page==LOOKS){close_ui(1);return;}
    if(ui.page==BUSY){close_ui(1);return;}
    if(ui.page==CONFIRM&&ui.return_page==LIBRARY){build(LIBRARY,0);return;}
    build(LOOKS,ui.look_focus);
}
static void details(void){
    uint32_t i=focus();if(ui.page!=LOOKS||i>photo.count||!ui.row_slot[i])return;
    ui.look_focus=i;ui.detail_slot=ui.row_slot[i];photo_choose_look(i);build(DETAIL,0);
}
static void erase(void){
    uint32_t i=focus();if(ui.page!=LOOKS||i>photo.count||!ui.row_slot[i])return;
    ui.look_focus=i;confirm(4,photo.assets[ui.row_slot[i]-1].filename,LOOKS);
}
static int step(uint32_t e){
    switch(e){case 2057:case 2072:case 2075:case 2077:case 2079:case 2087:return 1;
    case 2059:case 2066:case 2076:case 2078:case 2080:case 2091:return -1;default:return 0;}
}
static void adjust(int32_t amount){
    LutSelection s=photo_unpack(photo.profiles[ui.detail_slot-1]);
    int32_t value=ui.field==0?s.ev:ui.field==1?s.saturation:s.contrast,limit=ui.field?4:9;
    value+=amount;if(value< -limit)value=-limit;if(value>limit)value=limit;
    photo_profile_adjust(ui.detail_slot,ui.field,value);detail_update();
}
static int keys(uint32_t event,uint32_t count){
    if(ui.page==DETAIL){
        /* Native PictureStyle detail navigation groups: rear dials and the
         * vertical keys select the field, horizontal/front dial edit it. */
        int direction=0;
        switch(event){
        case 0x80d:case 0x814:case 0x81c:case 0x81e:case 0x820:case 0x825:direction=-1;break;
        case 0x80f:case 0x816:case 0x81b:case 0x81d:case 0x81f:case 0x829:direction=1;break;
        default:break;
        }
        if(direction){
            int32_t next=(int32_t)ui.field+direction;
            if(next<0)next=0;if(next>2)next=2;ui.field=(uint32_t)next;
            focus_field(ui.field);return 1;
        }
    }
    if(event==2083||event==2084){
        if(!count)count=1;if(count>35)count=35;
        /* FW132 DlgDialFuncMain names 823/824 MAIN_DIAL_LEFT/RIGHT.
         * Keep the front dial distinct from SUB/SUB2 focus navigation. */
        if(ui.page==DETAIL)adjust(event==2084?(int32_t)count:-(int32_t)count);
        else if(ui.page!=BUSY)for(uint32_t i=0;i<count;i++)N5(0xe08664f0)(ui.list,2,ui.bar,event==2084?2063:2061,2);
        return 1;
    }
    if(ui.page==DETAIL){
        if(event==2061||event==2063){if(event==2061&&ui.field)ui.field--;else if(event==2063&&ui.field<2)ui.field++;
            focus_field(ui.field);return 1;}
        int n=step(event);if(n){adjust(n);return 1;}
    }else if(ui.page!=BUSY&&event>=2061&&event<=2089&&((0x110fc285u>>(event-2061))&1u)){
        N5(0xe08664f0)(ui.list,2,ui.bar,event,2);return 1;
    }
    return 0;
}
static U list_event(U dialog,U data,U event,U arg,U payload,U aux){
    if(ui.building||dialog!=ui.list)return 1;
    if(ui.page!=DETAIL&&event>=3&&event<=8&&payload){
        U handler=ui.row_control[4];uint32_t row=(uint32_t)event-2;
        uint32_t action=(uint32_t)((F5)(uintptr_t)handler)(event,2,row,arg,(uintptr_t)ui.row_control);
        if(action==2){N3(0xe086e3b0)(ui.list,2,row);focus();footer_sync();}
        else if(action==1){N3(0xe086e3b0)(ui.list,2,row);focus();accept();}
        else if(action==3||action==4||action==5)N5(0xe164b080)(ui.list,2,action==3,ui.theme,1);
        return 0;
    }
    if(ui.page==DETAIL&&event>=15&&event<=17&&payload){
        U handler=ui.row_control[4];
        uint32_t action=(uint32_t)((F2)(uintptr_t)handler)(arg,(uintptr_t)ui.row_control);
        if(action==1)focus_field((uint32_t)event-15);
        return 0;
    }
    if(ui.page==DETAIL&&event>=6&&event<=8){
        ui.field=(uint32_t)event-6;
        focus_field(ui.field);
        int32_t *p=0;uint16_t n=0;
        N5(0xe0b85b30)(ui.list,0xc2800,(uintptr_t)&p,(uintptr_t)&n,event);
        if(p&&n==4)photo_profile_adjust(ui.detail_slot,ui.field,*p);
        detail_update();return 0;
    }
    return shell_event(dialog,data,event,arg,payload,aux);
}
static U shell_event(U dialog,U data,U event,U arg,U payload,U aux){
    (void)data;(void)aux;
    if(ui.building||!ui.page||(dialog!=ui.shell&&dialog!=ui.list))return 1;
    ui.events++;
    if(event==2052){restore_parent_context();ui.shell=ui.list=ui.bar=0;ui.page=CLOSED;ui.palette=0;ui.awaiting=0;return 1;}
    if(event==DONE_EVENT&&payload==(uintptr_t)&ui){
        if(ui.awaiting&&!photo_manage_busy()){
            ui.awaiting=0;ui.notifications++;
            uint32_t next=ui.return_page;build(next,next==LOOKS?photo_selected_index():0);
            if(next==LOOKS)text(ui.shell,2,photo_manage_status());
        }
        return 0;
    }
    /* Completion is also consumed on a real GUI event if native queue posting
     * failed. No retry or background polling and no need to leave the menu. */
    if(ui.awaiting&&!photo_manage_busy()){
        ui.awaiting=0;build(ui.return_page,0);return 0;
    }
    if(keys((uint32_t)event,(uint32_t)arg)){footer_sync();return 0;}
    if(event==0x102000fd){close_ui(0);return 0;}
    if(event==2109){back();return 0;}
    if(event==2107||event==2069){accept();return 0;}
    if(event==0x1000000e){if(ui.page==LOOKS)details();else back();return 0;}
    if(event==0x10000012){erase();return 0;}
    /* The shell owns the whole private page. Unclaimed touch must stop here,
     * while a child list still bubbles to its shell for native handling.
     * Returning 1 at blank shell coordinates exposed the parent menu. */
    if(event>=0x840&&event<=0x850)return dialog==ui.shell?0:1;
    if(ui.page==DETAIL){if(event==4&&payload){if(footer_action(5,(uint32_t)arg)==1)back();return 0;}return 1;}
    if((event==15||event==19||event==DELETE_BUTTON)&&payload){
        uint32_t action=footer_action(event==15?16:event==19?20:DELETE_FRAME,(uint32_t)arg);
        if(action==1){if(event==15){if(ui.page==LOOKS)details();else back();}
            else if(event==DELETE_BUTTON)erase();else accept();}
        return 0;
    }
    if(event==23&&payload&&ui.page!=BUSY){
        struct {uintptr_t *shell,*list,*bar;uint16_t widget,pad[3];uintptr_t choose,changed,unused,unused2;uint32_t height,pad2;} config;
        config.shell=&ui.shell;config.list=&ui.list;config.bar=&ui.bar;config.widget=2;
        for(uint32_t i=0;i<3;i++)config.pad[i]=0;
        config.choose=(uintptr_t)touch_choose;config.changed=(uintptr_t)touch_focus;config.unused=config.unused2=0;config.height=52;config.pad2=0;
        N7(0xe0866df0)(event,arg,payload,(uintptr_t)ui.drag_control,(uintptr_t)&config,ui.theme,1);
        return 0;
    }
    if(event==23&&ui.page==BUSY)return 0;
    return 1;
}
