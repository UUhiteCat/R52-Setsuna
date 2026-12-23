/* RC1 Main, FW 1.3.2. The shipped program never writes the personal table.
 * On failure the encoder's private request continues to point at pristine L. */
#include "pixels.h"
#define CALL(a,t) ((t)(uintptr_t)(a))
#define READ32(a) (*(const volatile uint32_t *)(uintptr_t)(a))
#define READ64(a) (*(const volatile uint64_t *)(uintptr_t)(a))
#define TABLE_HASH 0x2d13d830u
static uint32_t *profiles;
static uint8_t *hi_plane,*lo_plane;
extern int photo_card_load(const char *,void *,uint32_t);
#include "spatial.h"
#include "optical.h"
_Static_assert(DGO_FRAME==83846000 && DGO_BAND%64==0,"RAW14 geometry");
void fusion_boot(volatile FusionState *s){
    if(s->ready)return;
    s->heap_bytes=DGO_ALLOC;
    /* Keep the native 64-byte aligned cacheable allocation. The former
     * BA00 wrapper changes the CPU view to uncacheable after allocation.
     * Only the raw bands go through native MapCpuBuffer / finish, with
     * cache-line extents. The table is CPU-only after its initial load. */
    uint8_t *base=CALL(0xe144b880,uint8_t *(*)(uint64_t,uint64_t))(64,DGO_ALLOC);
    if(!base){s->reason=1;return;}
    uint32_t *data=(uint32_t*)(((uintptr_t)base+63)&~(uintptr_t)63);
    s->reason=2;
    if(photo_card_load("A:/PHOTO_LUT/DGO28.TBL",data,DGO_TABLE)){
        uint32_t hash=2166136261u;
        for(unsigned i=0;i<DGO_TABLE/4;i++)hash=(hash^data[i])*16777619u;
        s->table_hash=hash;
        if(hash==TABLE_HASH){
            profiles=data;hi_plane=(uint8_t*)data+DGO_TABLE;lo_plane=hi_plane+DGO_BAND;
            dark_boot();opt_boot();s->reason=0;s->ready=1;return;
        }
        s->reason=3;
    }
    CALL(0xe144b950,void(*)(void*))(base);
}
typedef struct {uint64_t dst,src;uint32_t size,reserved;} Request;
static uint64_t ticks(void){uint64_t t;__asm__ volatile("mrs %0,cntpct_el0":"=r"(t)::"memory");return t;}
static int dma_band(uint8_t *ptr,uint64_t raw,unsigned bytes,unsigned write,volatile FusionTiming *timer){
    uint64_t t0=ticks();
    uint64_t mapped=0;
    unsigned line_bytes=(bytes+63)&~63u,direction=write?0:1;
    if(CALL(0xe14871a4,uint32_t(*)(uint64_t*,void*,uint64_t,uint32_t,uint32_t))
       (&mapped,ptr,line_bytes,direction,1)||!mapped)return 0;
    Request req;
    req.dst=write?raw:mapped;req.src=write?mapped:raw;req.size=bytes;req.reserved=0;
    uint64_t t1=ticks();
    int rc=CALL(0xe05e5950,int(*)(const Request*,uint32_t,uint32_t))(&req,2,1);
    uint64_t t2=ticks();
    uint32_t end=CALL(0xe14872f0,uint32_t(*)(void*,uint64_t,uint32_t,uint32_t))(ptr,line_bytes,direction,1);
    uint64_t t3=ticks();
    timer->map+=t1-t0;timer->copy+=t2-t1;timer->finish+=t3-t2;
    return !rc&&!end;
}

/* Match measured gain combinations only. Round Sv to the native third stop.
 * Gaps around the two conversion-gain groups must not cross the low-ISO step. */
int fusion_index(int32_t target,int32_t low){
    if(target<3840-32||target>10752+32)return -1;
    int i=(target-3840+128)/256;
    int expected=(i<=9)?3840:(i>=12&&i<=16)?5632:3840+(i-9)*256;
    if(low<expected-127||low>expected+127)return -1;
    return i;
}
/* Alternate order on every pair of adjacent half-bands. Each row runs once.
 * Each kernel processes exactly 2,732 active rows and the same CFA phases.
 * First 176 and last 10 rows contain no active samples and are timed apart. */
static void neon_band(uint8_t *dst,const uint8_t *src,unsigned row,unsigned n,const uint32_t *table){
    enum { LEFT=272*14/32, RIGHT=8464*14/32, WORDS=DGO_PITCH/4 };
    for(unsigned i=0;i<n;i++){
        uint32_t *h=(uint32_t*)(dst+i*DGO_PITCH);
        const uint32_t *l=(const uint32_t*)(src+i*DGO_PITCH);
        const uint32_t *p=table+((row+i)&1)*2*DGO_LEVELS;
        copy_words(h,l,LEFT);
        neon_row((uint8_t*)(h+LEFT),(const uint8_t*)(l+LEFT),p,8192/16);
        copy_words(h+RIGHT,l+RIGHT,WORDS-RIGHT);
    }
}
static void timed_pixels(unsigned y,unsigned rows,const uint32_t *table,volatile FusionTiming *tm){
    unsigned active=(y>=176&&y<5640)?((y+rows>5640)?5640-y:rows):0;
    if(active){
        unsigned n=active/2;
        for(unsigned i=0;i<2;i++){
            unsigned offset=i*n*DGO_PITCH;
            uint64_t a=ticks();
            if(((y/DGO_ROWS+i)&1)==0){
                fusion_band(hi_plane+offset,lo_plane+offset,y+i*n,n,table);
                tm->scalar+=ticks()-a;tm->scalar_rows+=n;
            }else{
                neon_band(hi_plane+offset,lo_plane+offset,y+i*n,n,table);
                tm->neon+=ticks()-a;tm->neon_rows+=n;
            }
        }
    }
    if(active<rows){
        uint64_t a=ticks();
        fusion_band(hi_plane+active*DGO_PITCH,lo_plane+active*DGO_PITCH,y+active,rows-active,table);
        tm->margins+=ticks()-a;
    }
}
/* FW 1.3.2 MEM1H and MEM1L share a packed size. Both optical borders
 * remain L. The first and last active bands are partial (rows 172..3563).
 * Do not extrapolate the full-frame shading profiles onto a new readout. */
_Static_assert(APS_FRAME==33624192 && APS_PITCH==9408 && APS_PITCH%64==0 &&
               APS_RIGHT+16==APS_W && (APS_RIGHT-APS_LEFT)%16==0 &&
               APS_PITCH*DGO_ROWS<=DGO_BAND,"APS-C RAW14");
static BLACK_FN __attribute__((minsize)) unsigned crop_band(uint8_t *dst,const uint8_t *src,
                                            unsigned y,unsigned n,const uint32_t *tab){
    enum { LEFT=APS_LEFT*14/32, RIGHT=APS_RIGHT*14/32, WORDS=APS_PITCH/4 };
    unsigned active=0;
    for(unsigned i=0;i<n;i++){
        uint32_t *h=(uint32_t*)(dst+i*APS_PITCH);
        const uint32_t *l=(const uint32_t*)(src+i*APS_PITCH);
        unsigned row=y+i;
        if(row<APS_TOP || row>=APS_BOTTOM){copy_words(h,l,WORDS);continue;}
        copy_words(h,l,LEFT);
        neon_row((uint8_t*)(h+LEFT),(const uint8_t*)(l+LEFT),
                 tab+(row&1)*2*DGO_LEVELS,(APS_RIGHT-APS_LEFT)/16);
        copy_words(h+RIGHT,l+RIGHT,WORDS-RIGHT);
        active++;
    }
    return active;
}
int fusion_receive(uint64_t job,uint64_t hi,uint64_t lo,volatile FusionState *s,volatile uint32_t *early,volatile uint32_t *half,volatile FusionTiming *tm,unsigned crop){
    uint64_t t=ticks(),img=0,ae=0,hz;
    uint32_t w=0,h=0,reason=4;
    __asm__ volatile("mrs %0,cntfrq_el0":"=r"(hz));
    tm->hz=hz;tm->read_h=tm->read_l=tm->write_h=tm->map=tm->copy=tm->finish=0;
    tm->scalar=tm->neon=tm->margins=tm->mask=tm->wall=tm->slowest=0;
    tm->scalar_rows=tm->neon_rows=0;
    s->attempts++;s->rows=0;s->read_dma=0;s->write_dma=0;s->elapsed_ms=0;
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
    DarkMix mix;
    mix.v[0]=0;mix.v[1]=0;
    for(unsigned i=0;i<4;i++)mix.shift[i]=0;
    unsigned optical=(idx<6&&opt.ready==2)||(idx==4&&opt.ready==1);
    if(idx<6)for(unsigned c=0;c<4;c++){
        uint32_t declared=READ32(img+0x3b30+4*c);
        if(declared<1500||declared>2400){reason=10;goto end;}
        bias[c]=level((unsigned)idx,c)-(int32_t)declared;
    }
    for(unsigned y=0;y<h;y+=DGO_ROWS){
        unsigned rows=(h-y<DGO_ROWS)?h-y:DGO_ROWS;
        unsigned bytes=rows*pitch,off=y*pitch;
        uint64_t a=ticks();
        reason=7;
        if(!dma_band(hi_plane,hi+off,bytes,0,tm))goto end;
        uint64_t b=ticks();tm->read_h+=b-a;
        s->read_dma++;reason=8;
        if(!dma_band(lo_plane,lo+off,bytes,0,tm))goto end;
        tm->read_l+=ticks()-b;s->read_dma++;
        if(optical&&y>=64&&y<128)opt_observe(&mix,lo_plane,y,crop,(unsigned)idx);
        if(crop){
            uint64_t start=ticks();
            tm->neon_rows+=optical?opt_crop(hi_plane,lo_plane,y,rows,table,&mix):
                                    crop_band(hi_plane,lo_plane,y,rows,table);
            tm->neon+=ticks()-start;
        }else if(dark_mask&(1u<<idx)){
            uint64_t start=ticks();
            if(dark.magic[7]=='3'&&y>=64&&y<128)dark_read(&mix,lo_plane,y);
            dark_band(hi_plane,lo_plane,y,rows,table,&mix);
            tm->scalar+=ticks()-start;
            if(y>=176&&y<5640)tm->scalar_rows+=(y+rows<=5640?rows:5640-y);
        }else timed_pixels(y,rows,table,tm);
        if(idx<6){
            uint64_t start=ticks();rebase_mask(hi_plane,y,rows,bias,pitch);
            tm->mask+=ticks()-start;
        }
        reason=9;
        b=ticks();
        if(!dma_band(hi_plane,hi+off,bytes,1,tm))goto end;
        uint64_t tail=ticks();tm->write_h+=tail-b;
        if(tail-a>tm->slowest)tm->slowest=tail-a;
        s->write_dma++;s->rows=y+rows;
        if(hz&&y==0)*early=(uint32_t)((ticks()-t)*1000/hz);
        if(hz&&y==(crop?1776:2816))*half=(uint32_t)((ticks()-t)*1000/hz);
    }
    s->completed++;s->selected_hi=1;reason=0;
end:
    tm->wall=ticks()-t;
    if(hz)s->elapsed_ms=(uint32_t)(tm->wall*1000/hz);
    s->reason=reason;
    if(reason)s->fallbacks++;
    return !reason;
}
