/* Photo rows use the already-installed V7.0 native menu dispatcher. */
#include "lut.h"
#include "native_ui.h"
#include "image_worker.h"
#include "dgo.h"
enum {LUT=0x4c550001u,PARAM=0x4c550002u,VALUE=0x4c550003u,DGO=0x4c550004u};
static uint32_t parameter;
typedef struct {uint32_t func;uint16_t widget,pad;} Row;
static const char *const captions[]={"Photo LUT","LUT parameter","LUT value","DGO RAW"};
static const LutOption parameters[]={{0,0,"Exposure",0,0},{1,0,"Saturation",0,0},{2,0,"Contrast",0,0},
    {3,0,"Import CUBE",0,0},{4,0,"Delete BIN",0,0}};
#define OPT(i,s) {i,0,s,0,0}
static const LutOption exposure[]={
OPT(0,"-3 EV"),OPT(1,"-2 2/3 EV"),OPT(2,"-2 1/3 EV"),OPT(3,"-2 EV"),
OPT(4,"-1 2/3 EV"),OPT(5,"-1 1/3 EV"),OPT(6,"-1 EV"),OPT(7,"-2/3 EV"),OPT(8,"-1/3 EV"),
OPT(9,"0 EV"),OPT(10,"+1/3 EV"),OPT(11,"+2/3 EV"),OPT(12,"+1 EV"),OPT(13,"+1 1/3 EV"),
OPT(14,"+1 2/3 EV"),OPT(15,"+2 EV"),OPT(16,"+2 1/3 EV"),OPT(17,"+2 2/3 EV"),OPT(18,"+3 EV")};
static const LutOption levels[]={OPT(0,"-4"),OPT(1,"-3"),OPT(2,"-2"),OPT(3,"-1"),OPT(4,"0"),OPT(5,"+1"),OPT(6,"+2"),OPT(7,"+3"),OPT(8,"+4")};
static int own(uint32_t id){return id>=LUT&&id<=DGO;}
/* Row resources: LUT 241 and DGO 242 (the hardware-tested second flat row),
 * VALUE 243; PARAM is no longer a row and keeps an unused 244. */
static uint32_t resource(uint32_t id){return id==LUT?241:id==DGO?242:id==VALUE?243:244;}
static uint32_t from_resource(uint32_t r){return r==241?LUT:r==242?DGO:r==243?VALUE:PARAM;}
static uint32_t selected(uint32_t id){
    LutSelection s=photo_unpack(*(volatile uint32_t *)&photo.request);
    if(id==LUT)return photo_selected_index();
    if(id==DGO)return dgo_menu_selected();
    if(id==PARAM)return parameter;
    return parameter>=3?0:parameter==0?(uint32_t)(s.ev+9):parameter==1?(uint32_t)(s.saturation+4):(uint32_t)(s.contrast+4);
}
static void info(uintptr_t p,uint32_t id){
    uint32_t *v=(uint32_t *)p;v[0]=id;v[1]=7;v[2]=1;for(unsigned i=3;i<8;i++)v[i]=0;
    if(id==LUT){v[1]=23;v[2]=6;}
}
int photo_profile_adjust(uint32_t slot,uint32_t field,int32_t value){
    if(!photo.ready||!slot||slot>PLUT_CAPACITY||!(photo.present&(1u<<(slot-1)))||field>2)return 0;
    int32_t limit=field?4:9;if(value< -limit||value>limit)return 0;
    LutSelection s=photo_unpack(photo.profiles[slot-1]);
    if(field==0)s.ev=value;else if(field==1)s.saturation=value;else s.contrast=value;
    uint32_t packed=photo_pack(slot,s.ev,s.saturation,s.contrast);
    if(photo.profiles[slot-1]!=packed){photo.profiles[slot-1]=packed;
        if((photo.request&63u)==slot)photo.request=packed;photo.revision++;photo_image_request_changed();}
    return 1;
}
static int choose_look(uint32_t value,int defer){
    if(!photo.ready||value>photo.count)return 0;
    uint32_t slot=photo_slot(value);
    uint32_t packed=slot?photo.profiles[slot-1]:photo_pack(0,0,0,0);
    if(photo.request!=packed){
        if(defer)photo_defer_revision(photo.revision+1);
        *(volatile uint32_t *)&photo.request=packed;photo.revision++;photo_image_request_changed();
    }
    return 1;
}
int photo_choose_look(uint32_t value){return choose_look(value,0);}
int photo_choose_look_deferred(uint32_t value){return choose_look(value,1);}
static int change(uint32_t id,uint32_t value){
    if(id==DGO)return dgo_menu_change(value);
    if(id==PARAM){if(value>4)return 0;if(value>=3&&!photo_manage_start(value,0))return 0;parameter=value;return 1;}
    if(!photo.ready)return 0;
    LutSelection s=photo_unpack(*(volatile uint32_t *)&photo.request);
    if(id==LUT){
        return photo_choose_look(value);
    }else{
        if(parameter>=3)return photo_manage_start(parameter,value);
        if(!s.look||value>(parameter==0?18u:8u))return 0;
        if(parameter==0)s.ev=(int32_t)value-9;
        else if(parameter==1)s.saturation=(int32_t)value-4;
        else s.contrast=(int32_t)value-4;
        uint32_t packed=photo_pack(s.look,s.ev,s.saturation,s.contrast);
        photo.profiles[s.look-1]=packed;*(volatile uint32_t *)&photo.request=packed;
    }
    photo.revision++;photo_image_request_changed();return 1;
}
uint32_t photo_menu(uint64_t site,uint32_t phase,NativeFrame *f,const NativeFrame *entry){
    if(site==0xe083a630&&phase==2&&entry&&entry->x[0]==0){
        volatile Row *rows=(volatile Row *)0x265140;
        /* These are the native photo page's first four functions. */
        if(rows[0].func==10&&rows[1].func==12&&rows[2].func==25&&rows[3].func==230)
            {if(rows[4].func==1||own(rows[4].func)){rows[4].widget=13;rows[4].func=LUT;}
             if(rows[5].func==1||own(rows[5].func)){rows[5].widget=14;rows[5].func=DGO;}
             if(own(rows[6].func))rows[6].func=1;}
        return 0;
    }
    if(phase!=0||!f)return 0;
    uint32_t id=(uint32_t)f->x[0];
    switch(site){
    case 0xe08396b0:
        if(!own(id))return 0;
        if(f->x[2]<32||!f->x[1]){f->result=1;return 1;}
        info((uintptr_t)f->x[1],id);f->result=0;return 1;
    case 0xe0839750:
        if(!own(id))return 0;f->result=resource(id);return 1;
    case 0xe0839620:
        if(id<241||id>244)return 0;
        if(f->x[2]<32||!f->x[1]){f->result=1;return 1;}
        info((uintptr_t)f->x[1],from_resource(id));f->result=0;return 1;
    case 0xe08397b0:
        if(!own(id))return 0;f->result=id==LUT?6:1;return 1;
    case 0xe0837720:
        if(!own((uint32_t)f->x[1]))return 0;f->result=(id==0||id==53)?6:3;return 1;
    case 0xe0837680:case 0xe08376e0:case 0xe0839d50:
        if(!own(id))return 0;f->result=0;return 1;
    case 0xe0838620:
        id=(uint32_t)f->x[2];if(!own(id))return 0;
        ((void(*)(uint64_t,uint16_t,const char *))0xe064d8d0)(f->x[0],(uint16_t)f->x[1],captions[id-LUT]);
        f->result=0;return 1;
    case 0xe083e240:
        id=(uint32_t)f->x[2];if(!own(id))return 0;
        if(id==LUT){
            photo_ui_note_parent((uintptr_t)f->x[0],(uint32_t)f->x[1]);
            const char *s=photo.ready?photo.options[photo_selected_index()].text:"Off (not ready)";
            uint32_t n=0;while(n<63&&s[n])n++;
            f->result=((uint64_t(*)(uint64_t,uint32_t,const void *,uint32_t,uint32_t))0xe0b85a80)
                (f->x[0],0x10c5100,s,n+1,(uint16_t)f->x[1]);return 1;
        }
        ((void(*)(uint64_t,uint32_t,uint16_t))0xe064dd50)(f->x[0],(uint16_t)f->x[1],(uint16_t)selected(id));
        f->result=0;return 1;
    case 0xe088b9b0:{
        if(!own(id))return 0;
        const LutOption *options=id==LUT?photo.options:id==PARAM?parameters:parameter==0?exposure:levels;
        uint32_t count=id==LUT?photo.count+1:id==PARAM?5:parameter==0?19:9;
        if(id==DGO)options=dgo_menu_options(&count);
        if(id==VALUE&&parameter>=3)options=photo_manage_options(&count);
        if(!photo.ready&&id==LUT){static const LutOption off={0,0,"Off (Canon)",0,0};options=&off;count=1;}
        *(const LutOption **)(uintptr_t)f->x[2]=options;
        *(uint32_t *)(uintptr_t)f->x[3]=count;f->result=(uintptr_t)options;return 1;
    }
    case 0xe083ab40:
        if(!own(id))return 0;f->result=change(id,(uint32_t)f->x[1])?0:1;return 1;
    default:return 0;
    }
}
