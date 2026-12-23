/* Six LUT choices and two page buttons in the existing native Q window.
 * Only GUI events change selection; no timers, image buffers or new tasks. */
#include "qmenu.h"
#include "qstrip.h"
typedef uint64_t U;
typedef U(*F1)(U);typedef U(*F2)(U,U);typedef U(*F3)(U,U,U);typedef U(*F4)(U,U,U,U);
typedef U(*F5)(U,U,U,U,U);typedef U(*F6)(U,U,U,U,U,U);typedef U(*F7)(U,U,U,U,U,U,U);
#define N1(a) ((F1)(uintptr_t)(a))
#define N2(a) ((F2)(uintptr_t)(a))
#define N3(a) ((F3)(uintptr_t)(a))
#define N4(a) ((F4)(uintptr_t)(a))
#define N5(a) ((F5)(uintptr_t)(a))
#define N6(a) ((F6)(uintptr_t)(a))
#define N7(a) ((F7)(uintptr_t)(a))
enum {BUTTON=0xf400,FRAME=0xf410,CAPTION=0xf420,PAGE_SIZE=6};
static uintptr_t owner;
static uint64_t touch[8][5];
static uint32_t shown,dirty,page,pressed,last_index,last_count;
static void visible(U d,uint32_t w,uint32_t on){N3(0xe064de10)(d,w,on);}
static void theme(U d,uint32_t i,uint32_t state){
    /* Native Q border, fill and text state helpers. No custom rasterizer. */
    N5(0xe06fcbb0)(d,FRAME+i,12,state,0);
    N4(0xe06fc880)(d,FRAME+i,12,state);
    N4(0xe06fc8d0)(d,FRAME+i,12,state);
    N4(0xe06fc880)(d,CAPTION+i,12,state);
}
static void create(U d){
    if(owner==d)return;
    owner=d;shown=0;dirty=1;pressed=0;last_count=0;
    page=photo_selected_index()/PAGE_SIZE;
    for(uint32_t i=0;i<8;i++){
        uint32_t x=i==0?8:i==7?648:82+(i-1)*92;
        uint32_t width=i==0||i==7?64:84;
        N7(0xe0b896e0)(d,10,x,408,width,64,FRAME+i);
        N7(0xe0b896e0)(d,14,x+5,418,width-10,44,CAPTION+i);
        N7(0xe0b896e0)(d,22,x,408,width,64,BUTTON+i);
        N6(0xe086c820)(d,8,(uintptr_t)touch[i],40,0,0);
        theme(d,i,0);
    }
}
void photo_qstrip_reset(void){owner=0;shown=0;dirty=1;pressed=0;}
void photo_qstrip_hide(uintptr_t d){
    if(owner!=d||!shown)return;
    for(uint32_t i=0;i<8;i++){
        visible(d,BUTTON+i,0);visible(d,FRAME+i,0);visible(d,CAPTION+i,0);
        touch[i][3]=0;
    }
    shown=0;dirty=1;pressed=0;
}
int photo_qstrip_dirty(void){return dirty!=0||(shown&&last_count!=photo.count+1);}
void photo_qstrip_draw(uintptr_t d){
    create(d);
    uint32_t index=photo_selected_index(),count=photo.count+1;
    if(!shown||index!=last_index)page=index/PAGE_SIZE;
    uint32_t pages=(count+PAGE_SIZE-1)/PAGE_SIZE;
    if(page>=pages)page=pages-1;
    if(shown&&!dirty&&index==last_index&&count==last_count)return;
    for(uint32_t i=0;i<8;i++){
        uint32_t value=page*PAGE_SIZE+(i?i-1:0),on=i==0||i==7||value<count;
        visible(d,BUTTON+i,on);visible(d,FRAME+i,on);visible(d,CAPTION+i,on);
        if(!on)continue;
        char label[4];const char *s=label;
        if(!i)s="<<";else if(i==7)s=">>";else if(!value)s="Off";
        else{label[0]='L';label[1]=(char)('0'+value/10);label[2]=(char)('0'+value%10);label[3]=0;}
        N3(0xe064d8d0)(d,CAPTION+i,(uintptr_t)s);
        uint32_t state=pressed==i+1?2:(i&&i<7&&value==index)?4:0;
        theme(d,i,state);
    }
    shown=1;dirty=0;last_index=index;last_count=count;
}
static int choose(uint32_t index){
    uint32_t old=photo_selected_index();
    if(index==old)return 0;
    if(!photo_choose_look_deferred(index))return 0;
    page=index/PAGE_SIZE;dirty=1;return 1;
}
int photo_qstrip_event(uint32_t event,uint32_t argument){
    if(event>=BUTTON&&event<BUTTON+8){
        uint32_t i=event-BUTTON;
        if(!shown||!owner)return 1;
        uint32_t old_pressed=pressed,old_page=page;
        uint32_t action=(uint32_t)N2(0xe086b6a0)(argument,(uintptr_t)touch[i]);
        if(action==2)pressed=i+1;
        else if(action==1||action==4){
            pressed=0;
            if(action==1){
                uint32_t pages=(photo.count+PAGE_SIZE)/PAGE_SIZE;
                if(!i){if(page)page--;}
                else if(i==7){if(page+1<pages)page++;}
                else{uint32_t value=page*PAGE_SIZE+i-1;if(value<=photo.count)choose(value);}
            }
        }
        if(old_pressed!=pressed||old_page!=page)dirty=1;
        return dirty?2:1;
    }
    /* Front dial and the native horizontal adjustment keys, one update per
     * event even when the dial packet contains multiple steps. */
    if(event==0x823||event==0x824||event==2057||event==2059){
        uint32_t count=(event==0x823||event==0x824)?argument:1;
        if(!count)count=1;
        uint32_t total=photo.count+1,step=count%total,index=photo_selected_index();
        uint32_t next=(event==0x824||event==2057)?(index+step)%total:(index+total-step)%total;
        return choose(next)?2:1;
    }
    /* SET falls through to Canon's normal Q-exit request. */
    if(event==189||event==325||event==326)return 1;
    return 0;
}
