/* FW 1.3.2 still SimpleReview, inside the existing synchronous LUT route.
 * The native caller supplies the captured still's parameters at *(ctx).
 * Use only its DGO job, before the later fusion/encoder handoff.
 * The gateway leaves bytes 256..767 of its saved GPR-only entry for the
 * duration of the original call. Route 3's LUT state already lives at 256.
 * The native DEGEEN loader reads 96 bytes synchronously. Keep the original
 * block intact, including its common add-back, clipping and conversion. */
#include "dgo.h"
typedef struct {
    uintptr_t original;
    uint32_t block[24];
    uintptr_t native_gain;
    uint32_t gain[25];
    uint32_t tone;
    uintptr_t native_grid;
} ReviewCopy;
enum { QR_COPY=384, QR_DEGEEN=0x1480 };
_Static_assert(256+128<=QR_COPY && QR_COPY+sizeof(ReviewCopy)<=768,"SimpleReview scratch");
typedef struct {
    uint32_t seen,applied,restored,reason;
    int32_t av,sv;
    uint32_t dgo_path,original;
    uint32_t black[4];
} QuickReceipt;
volatile QuickReceipt quick_status;
_Static_assert(sizeof(QuickReceipt)==48,"volatile review receipt");
static uint32_t qr_u32(uintptr_t p){return *(const uint32_t*)p;}
static uintptr_t qr_ptr(uintptr_t p){return *(const uintptr_t*)p;}
static int qr_object(uintptr_t p,unsigned n){
    return p>=0x100000 && p<=0xffffffffull-n && !(p&3);
}
/* Effective H-pedestal estimates in DN, in RGGB order. Native Av is
 * 768 units/EV. Round to nearest code within the measured range. */
static const struct {int av;uint16_t v[4];} qr_points[]={
    {384,{914,875,875,925}}, {1280,{894,859,859,912}},
    {2304,{870,843,843,895}}, {3072,{866,839,839,890}}
};
/* SimpleReview uses the high readout before the fused shot is available.
 * Normalize the linear input for this shot. The firmware packs four Q10
 * gains and shifts with an integer-only leaf, then consumes 25 words.
 * The original descriptor and its WB ratios survive the call unchanged. */
enum { QR_WB=0x14a8 };
typedef struct {
    uint32_t applied,restored,reason;
    int32_t low_sv;
    uint32_t thirds,scale_q16,green_before,green_after;
} GainReceipt;
volatile GainReceipt quick_gain_status;
_Static_assert(sizeof(GainReceipt)==32,"volatile review gain");
static const uint16_t qr_fall[9]={52016,41285,32768,26008,20643,16384,13004,10321,8192};
/* The reduced H readout plateaus near 16368 DN. Its WB multipliers
 * still differ after the brightness correction. Move just the four
 * native output limits (+54..60) to a common reachable white. The
 * 14-bit format, both offsets and the scaled gains stay intact. */
typedef struct { uint32_t applied,base,green_limit,common; } WhiteReceipt;
volatile WhiteReceipt quick_white_status;
_Static_assert(sizeof(WhiteReceipt)==16,"volatile review white");
static __attribute__((noinline)) void quick_white(ReviewCopy *tmp){
    uint32_t *h=tmp->gain;
    unsigned base=h[17],white=0x3fff;
    quick_white_status.base=base;
    quick_white_status.green_limit=h[22];
    quick_white_status.common=0;
    if(base!=512)return;
    for(unsigned i=0;i<4;i++){
        if(h[17+i]!=base || h[1+i]!=0u-base)return;
        unsigned black=(0u-tmp->block[i])/4;
        unsigned gain=h[9+i]<<h[13+i];
        /* 112 DN below the measured plateau, 14-bit signal units. */
        unsigned limit=base+(((16256u-black)*gain)>>10);
        if(limit<white)white=limit;
    }
    if(white<=base || white==0x3fff)return;
    for(unsigned i=0;i<4;i++)
        if(h[21+i]<white || h[21+i]>0x7fff)return;
    for(unsigned i=0;i<4;i++)h[21+i]=white;
    tmp->tone=1;
    quick_white_status.common=white;
    quick_white_status.applied++;
}
static __attribute__((noinline)) void quick_gain(uintptr_t ctx,uintptr_t params,ReviewCopy *tmp,int sv){
    int low=*(const int16_t*)(params+0x2f6);
    if(low<=0)low=*(const int16_t*)(params+0x3a8);
    quick_gain_status.low_sv=low;
    quick_gain_status.reason=2;
    if(fusion_index(sv,low)<0 || sv<low-32)return;
    int n=9-(sv-low+128)/256;
    quick_gain_status.reason=3;
    if(n<=0||n>9)return;
    uintptr_t wb=qr_ptr(ctx+QR_WB),bank=qr_ptr(0x22e050);
    quick_gain_status.reason=4;
    if(!qr_object(bank,0x21c)||wb!=bank+0x1b8||qr_u32(wb)!=0x3fff)return;
    uint32_t ratio=qr_fall[n-1],g[4];
    quick_gain_status.reason=5;
    for(unsigned i=0;i<4;i++){
        uintptr_t c=wb+i*4;
        uint32_t m=qr_u32(c+0x24),s=qr_u32(c+0x34);
        if(qr_u32(c+0x14)!=1||!m||m>2047||s>7)return;
        g[i]=(uint32_t)((((uint64_t)m<<s)*ratio+32768)>>16);
        if(!g[i])return;
    }
    for(unsigned i=0;i<25;i++)tmp->gain[i]=qr_u32(wb+i*4);
    ((void(*)(uint64_t,uint64_t,void*))(uintptr_t)0xe12fc5d0)(
        g[0]|((uint64_t)g[1]<<32),g[2]|((uint64_t)g[3]<<32),tmp->gain);
    /* Only the six low ISO modes with a calibrated pedestal. */
    if(tmp->original)quick_white(tmp);
    quick_gain_status.green_before=qr_u32(wb+0x28)<<qr_u32(wb+0x38);
    quick_gain_status.green_after=tmp->gain[10]<<tmp->gain[14];
    quick_gain_status.thirds=(unsigned)n;
    quick_gain_status.scale_q16=ratio;
    tmp->native_gain=wb;
    *(uintptr_t*)(ctx+QR_WB)=(uintptr_t)tmp->gain;
    quick_gain_status.applied++;quick_gain_status.reason=0;
}
static __attribute__((noinline)) void quick_begin(uintptr_t ctx,ReviewCopy *tmp){
    tmp->original=0;tmp->native_gain=0;tmp->native_grid=0;tmp->tone=0;
    if(dgo.enabled!=1||dgo.installed!=1)return;
    quick_gain_status.reason=1;quick_status.seen++;quick_status.reason=1;
    if(!qr_object(ctx,0x1610))return;
    uintptr_t params=qr_ptr(ctx);
    if(!qr_object(params,0x538))return;
    uint32_t path=qr_u32(params+0x2ac);
    quick_status.dgo_path=path;
    quick_status.reason=2;
    if(path!=1)return;
    uintptr_t dcs=qr_ptr(params+0x348);
    quick_status.reason=3;
    if(!qr_object(dcs,0x8d8)||*(const uint8_t*)(dcs+0x8d4)!=2||
        *(const uint8_t*)(dcs+0x8d7)!=1)return;
    int sv=*(const int16_t*)(params+0x2f2);
    int av=*(const int16_t*)(params+0x2ee);
    quick_status.sv=sv;quick_status.av=av;quick_status.reason=4;
    if(sv<3808)return;
    if(sv>5152){
        quick_gain(ctx,params,tmp,sv);
        return;
    }
    uintptr_t original=qr_ptr(ctx+QR_DEGEEN);
    uintptr_t bank=qr_ptr(0x22e050);
    quick_status.reason=5;
    if(!qr_object(bank,0x1c0)||original!=bank+0x154||qr_u32(ctx+QR_DEGEEN+8)!=1)return;
    quick_status.original=(0u-qr_u32(original))/4;quick_status.reason=6;
    for(unsigned i=0;i<4;i++){
        if(qr_u32(original+4*i)!=0u-4u*512 || qr_u32(original+0x40+4*i)!=4u*512)return;
    }
    if(av<384)av=384;
    if(av>3072)av=3072;
    unsigned j=0;
    while(j<2&&av>qr_points[j+1].av)j++;
    int span=qr_points[j+1].av-qr_points[j].av;
    int pos=av-qr_points[j].av;
    for(unsigned i=0;i<24;i++)tmp->block[i]=qr_u32(original+4*i);
    for(unsigned i=0;i<4;i++){
        unsigned b=(qr_points[j].v[i]*(span-pos)+qr_points[j+1].v[i]*pos+span/2)/span;
        tmp->block[i]=0u-4u*b;
        quick_status.black[i]=b;
    }
    tmp->original=original;
    *(uintptr_t*)(ctx+QR_DEGEEN)=(uintptr_t)tmp->block;
    quick_status.applied++;quick_status.reason=0;
    quick_gain(ctx,params,tmp,sv);
    if(tmp->tone && (sv>3872 || !qr_object(dcs,0x1fc4) || qr_u32(dcs+0x1fc0)))
        tmp->tone=0;
}
/* Post-WB highlight recovery for ISO 100 quick review only.
 * The native 17^3 uploader synchronously reads 4913 words with LDR.
 * Use its actual CPU input and the idle private review grid, preserving
 * the source header, input words, chroma and top two bits. */
enum { QR_GRID=0x1568 };
#include "quick_source.h"
static const uint8_t qr_lift[17]={0,0,0,0,0,0,0,8,16,32,108,148,124,96,64,32,0};
typedef struct { uint32_t seen,applied,restored,reason; } ToneReceipt;
volatile ToneReceipt quick_tone_status;
static __attribute__((noinline)) void quick_tone(uintptr_t ctx,ReviewCopy *tmp){
    quick_tone_status.seen++;
    quick_tone_status.reason=1;
    ConsumerTable *t=&tables[3];
    if(!photo.ready || photo.fault || (photo.request&63u) || !t->image)return;
    quick_tone_status.reason=2;
    if(qr_u32(ctx+0x1548)!=1 || qr_u32(ctx+0x1570)!=PLUT_WORDS ||
       qr_u32(ctx+0x1574)!=17)return;
    uintptr_t p=qr_ptr(ctx+QR_GRID);
    uint32_t *dst=(uint32_t *)(t->image+192);
    quick_tone_status.reason=3;
    const uint32_t *src=(const uint32_t *)quick_grid_cpu(p,(uintptr_t)dst);
    if(!src)return;
    quick_grid_status.neutral_in=(src[QR_WATCH_NODE]>>20)&1023;
    t->valid=0; /* The next active LUT must rebind its prepared copy. */
    for(unsigned i=0;i<PLUT_WORDS;i++){
        uint32_t w=src[i];
        unsigned y=(w>>20)&1023,j=y>>6,f=y&63;
        int lift=(qr_lift[j]*(64-f)+qr_lift[j+1]*f+32)>>6;
        if(lift){
            int u=(int)(((w>>10)&1023)^512)-512;
            int v=(int)((w&1023)^512)-512;
            /* Keep neutral whites. With only one channel near saturation,
             * restrain the lift on tinted light surfaces. Use the same Q11
             * inverse matrix as the still renderer. No change to Cb or Cr. */
            int allowance=lift;
            if(y>576){
                int r=2872*v,g=-705*u-1462*v,b=3629*u;
                int lo=r<g?r:g;
                if(b<lo)lo=b;
                int lowest=(int)y+((lo+1024)>>11);
                int rise=lowest-576;
                if(rise<(int)y-620)rise=(int)y-620;
                allowance=32+4*(rise>0?rise:0);
                int over=lowest-512;
                int ramp=(int)y-600;
                if(over>ramp)over=ramp;
                if(over>0){
                    /* RC2.14: soften the rise above Y=600, retaining the RC2.13 limit. */
                    int room_hi=(((1024-(int)y)*161)>>8)-lift;
                    if(room_hi>0)lift+=(2*over<room_hi?2*over:room_hi);
                }
            }
            if(u<0)u=-u;
            if(v<0)v=-v;
            int room=1023-(int)y-2*(u>v?u:v);
            if(room<lift)lift=room>0?room:0;
            if(lift>allowance)lift-=(3*(lift-allowance)+2)>>2;
            w+=(uint32_t)lift<<20;
        }
        dst[i]=w;
    }
    quick_grid_status.neutral_out=(dst[QR_WATCH_NODE]>>20)&1023;
    tmp->native_grid=p;
    *(uintptr_t *)(ctx+QR_GRID)=(uintptr_t)dst;
    quick_tone_status.reason=0;
    quick_tone_status.applied++;
}
static void quick_end(uintptr_t ctx,ReviewCopy *tmp){
    if(tmp->native_grid){
        *(uintptr_t *)(ctx+QR_GRID)=tmp->native_grid;
        quick_tone_status.restored++;
    }
    if(tmp->native_gain){
        *(uintptr_t*)(ctx+QR_WB)=tmp->native_gain;
        quick_gain_status.restored++;
    }
    if(!tmp->original)return;
    *(uintptr_t*)(ctx+QR_DEGEEN)=tmp->original;
    quick_status.restored++;
}
