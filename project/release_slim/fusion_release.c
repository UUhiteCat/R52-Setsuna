/* The existing worker ABI is retained. No timing probes, no second kernel trial.
 * Use the validated integer full-frame row implementation for every uncorrected band.
 * The APS-C and calibrated branches are the original CFG2 kernels. */
#include "fusion.h"
#define CALL(a,t) ((t)(uintptr_t)(a))
#define READ32(a) (*(const volatile uint32_t *)(uintptr_t)(a))
#define READ64(a) (*(const volatile uint64_t *)(uintptr_t)(a))
#include "mix_types.h"
extern uint32_t *profiles;
extern uint8_t *hi_plane,*lo_plane;
extern DarkProfile dark;
extern uint32_t dark_mask, optical_ready;
extern void dark_read(DarkMix *,const uint8_t *,unsigned);
extern void dark_band(uint8_t *,const uint8_t *,unsigned,unsigned,const uint32_t *,const DarkMix *);
extern void opt_observe(DarkMix *,const uint8_t *,unsigned,unsigned,unsigned);
extern unsigned opt_crop(uint8_t *,const uint8_t *,unsigned,unsigned,const uint32_t *,const DarkMix *);
extern unsigned crop_band(uint8_t *,const uint8_t *,unsigned,unsigned,const uint32_t *);
extern void rebase_mask(uint8_t *,unsigned,unsigned,const int32_t *,unsigned);

typedef struct {uint64_t dst,src;uint32_t size,reserved;} Request;
static __attribute__((noinline)) int transfer(uint8_t *ptr,uint64_t raw,unsigned bytes,unsigned write){
    uint64_t mapped=0;
    unsigned line_bytes=(bytes+63)&~63u,direction=write?0:1;
    if(CALL(0xe14871a4,uint32_t(*)(uint64_t*,void*,uint64_t,uint32_t,uint32_t))
       (&mapped,ptr,line_bytes,direction,1)||!mapped)return 0;
    Request req={write?raw:mapped,write?mapped:raw,bytes,0};
    int rc=CALL(0xe05e5950,int(*)(const Request*,uint32_t,uint32_t))(&req,2,1);
    uint32_t end=CALL(0xe14872f0,uint32_t(*)(void*,uint64_t,uint32_t,uint32_t))(ptr,line_bytes,direction,1);
    return !rc&&!end;
}

int fusion_receive(uint64_t job,uint64_t hi,uint64_t lo,volatile FusionState *s,
                   volatile uint32_t *early,volatile uint32_t *half,volatile FusionTiming *tm,unsigned crop){
    (void)early;(void)half;(void)tm;
    uint64_t img=0,ae=0;
    uint32_t w=0,h=0,reason=4;
    s->selected_hi=0;s->table_index=0xffffffffu;
    if(!s->ready)goto end;
    unsigned pitch=crop?APS_PITCH:DGO_PITCH,frame=crop?APS_FRAME:DGO_FRAME;
    CALL(crop?0xe0e46540:0xe0e464e0,void(*)(uint32_t*,uint32_t*))(&w,&h);
    if(w!=(crop?APS_W:DGO_W)||h!=(crop?APS_H:DGO_H)||(hi>>32)!=3||(lo>>32)!=3||
       ((hi+frame-1)>>32)!=3||((lo+frame-1)>>32)!=3||
       (hi<lo+frame&&lo<hi+frame))goto end;
    reason=5;
    if(CALL(0xe0635180,uint32_t(*)(uint64_t,uint64_t*,uint32_t))(job,&img,1)||!img||
       READ64(img+0x3a70)!=hi||READ64(img+0x3a78)!=lo)goto end;
    ae=CALL(0xe05b0d40,uint64_t(*)(uint64_t))(job);
    if(!ae)goto end;
    uint32_t sv=READ32(ae+4);
    s->target_sv=(int16_t)sv;s->low_sv=(int16_t)(sv>>16);
    int idx=fusion_index(s->target_sv,s->low_sv);
    reason=6;
    if(idx<0)goto end;
    s->table_index=(uint32_t)idx;
    const uint32_t *table=profiles+idx*4*DGO_LEVELS;
    int32_t bias[4];
    DarkMix mix={0};
    unsigned optical=(idx<6&&optical_ready==2)||(idx==4&&optical_ready==1);
    if(idx<6)for(unsigned c=0;c<4;c++){
        uint32_t declared=READ32(img+0x3b30+4*c);
        if(declared<1500||declared>2400){reason=10;goto end;}
        bias[c]=level((unsigned)idx,c)-(int32_t)declared;
    }
    for(unsigned y=0;y<h;y+=DGO_ROWS){
        unsigned rows=(h-y<DGO_ROWS)?h-y:DGO_ROWS;
        unsigned bytes=rows*pitch,off=y*pitch;
        reason=7;
        if(!transfer(hi_plane,hi+off,bytes,0))goto end;
        reason=8;
        if(!transfer(lo_plane,lo+off,bytes,0))goto end;
        if(optical&&y>=64&&y<128)opt_observe(&mix,lo_plane,y,crop,(unsigned)idx);
        if(crop){
            if(optical)opt_crop(hi_plane,lo_plane,y,rows,table,&mix);
            else crop_band(hi_plane,lo_plane,y,rows,table);
        }else if(dark_mask&(1u<<idx)){
            if(dark.magic[7]=='3'&&y>=64&&y<128)dark_read(&mix,lo_plane,y);
            dark_band(hi_plane,lo_plane,y,rows,table,&mix);
        }else fusion_band(hi_plane,lo_plane,y,rows,table);
        if(idx<6)rebase_mask(hi_plane,y,rows,bias,pitch);
        reason=9;
        if(!transfer(hi_plane,hi+off,bytes,1))goto end;
    }
    s->selected_hi=1;reason=0;
end:
    s->reason=reason;
    return !reason;
}
