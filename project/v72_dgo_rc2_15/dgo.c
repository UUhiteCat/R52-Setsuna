/* V7.2 photo DGO RAW mechanical/EFCS single and continuous, RC2.4; C8 native post-develop resource cleanup.
 *
 * Main-only. Re-implements the Main side of the hardware-tested R3 capture
 * (V3 PO/AE overlays, AE width, DCS HDR byte, RAW quality keep, one logical
 * job, MAP_MULTISHOT) on the V7.1 gateway framework, without any Sub module,
 * FactoryIPC or fixed boot delay. At IMGCODEC_StartCodec the low-gain buffer
 * is the fallback RAW. The per-shot DCS and transferred job class become
 * ordinary; Main keeps its existing stage cursor/table. DgoMap selects H only after full fusion, then posts through the native sender.
 *
 * Writes: volatile RAM (consumer copies PO+784/804, AE+276/296, SW2 timer registration, apex width
 * fields, global/job DCS HDR bytes, this module's state), page tables built
 * in this package's own RAM at boot, and A:/PHOTO_LUT/DGORAW.CFG on the card.
 * No property setter, no Canon save/commit call, no ROM/NVRAM/calibration write.
 */
#include "dgo.h"
#include "dgo_inputs.h"
typedef uint64_t up;
#define W(a) (*(volatile uint32_t *)(up)(a))
#define H(a) (*(volatile int16_t *)(up)(a))
#define B(a) (*(volatile uint8_t *)(up)(a))
#define Q(a) (*(volatile uint64_t *)(up)(a))
#define FN(a,t) ((t)(up)(a))
volatile DgoState dgo;
uint32_t photo_atomic_load32(const uint32_t *);
void photo_atomic_store32(uint32_t *,uint32_t);
int photo_card_load(const char *,void *,uint32_t);
int photo_card_save(const char *,const void *,uint32_t);
uint32_t photo_card_crc(const void *,uint32_t);

/* GUI owns the requested value. OGSettings alone allocates the table.
 * One release after successful preparation publishes the three CPU pointers. */
static uint32_t requested(void){return __atomic_load_n(&dgo.pending,__ATOMIC_ACQUIRE);}
static int prepared(void){return __atomic_load_n(&dgo.prepared,__ATOMIC_ACQUIRE)!=0;}
static int obj(up p,up n){return p>=0x100000&&p<=0x44000000-n&&!(p&3);}
/* Job DCS pointers may use the native 0x4e.. CPU alias (R3 evidence). */
static int job_obj(up p,up n){return p>=0x100000&&p<=0xffffffffull-n&&!(p&3);}
static void clean_lines(up p,up n){
    up end=p+n;p&=~(up)63;
    while(p<end){__asm__ volatile("dc civac,%0"::"r"(p):"memory");p+=64;}
}

/* One ImgSche producer, one DgoMap consumer. A queued packet remains
 * pinned through the native post, including a synchronous completion.
 * Native callbacks own separate tails. No wait for the other frame. */
typedef struct {
    up packet[13];
    /* Queue timestamps expire before a result is exposed. The matched color
     * job then owns this word until its native development completes. */
    union {up queued_at;up shade_black;};
    up h,l;
    up encode_job,develop_job;
    uint32_t queued,seq,quality,fused,index;
    int32_t target_sv,low_sv;
    uint32_t reviewed;
} DgoFrame;
_Static_assert(sizeof(DgoFrame)==176,"frame layout");
/* Five H/L pairs under 22 units + one encode-complete development tail. */
enum { RECORDS=6, RAW_NEED=6 };
static DgoFrame frames[RECORDS];
/* RAW and rendered output have separate hJob headers but share JobBody.
 * Keep just its identity, published with the existing queued/develop_job
 * stores. Never dereference this saved address. */
static up develop_body[RECORDS];
static uint32_t running;
static volatile uint32_t last_slot;
static up owner(const up *p){return __atomic_load_n(p,__ATOMIC_ACQUIRE);}
static void publish(up *p,up job){__atomic_store_n(p,job,__ATOMIC_RELEASE);}
static int live(DgoFrame *r){
    return photo_atomic_load32(&r->queued)||owner(&r->encode_job)||owner(&r->develop_job);
}
static unsigned in_flight(void){
    unsigned n=0;for(unsigned i=0;i<RECORDS;i++)n+=live(frames+i);return n;
}
static int has_queue(void){
    for(unsigned i=0;i<RECORDS;i++)if(photo_atomic_load32(&frames[i].queued))return 1;
    return 0;
}
static int pool_tight(void){
    return W(0x2908c8)==1&&W(0x1786b4)<RAW_NEED;
}
static int pressure(void){
    /* Keep the RC1.6 file bound if a real shared HDR reservation exists. */
    if(Q(0x22a938)&&W(0x22a74c)>=2)return 1;
    return pool_tight()||W(0x22a73c)>=RECORDS||in_flight()>=RECORDS;
}
static DgoFrame *developing(up job){
    if(job)for(unsigned i=0;i<RECORDS;i++)if(owner(&frames[i].develop_job)==job)return frames+i;
    return 0;
}
static int encoding(void){
    for(unsigned i=0;i<RECORDS;i++)if(photo_atomic_load32(&frames[i].queued)||owner(&frames[i].encode_job))return 1;
    return 0;
}

/* ---------- eligibility: V3 conditions plus switch, install and map ---------- */
enum {PO_BYTES=8484,AE_BYTES=1876,APEX_BYTES=544,DCS_BYTES=10088};
#define PO_ROOT 0x291618u
#define AE_ROOT 0x2af220u
#define APEX_ROOT 0x2b0ca8u
#define DCS_ROOT 0x22a1f0u
#define MAP_ROOT 0x292fa0u
#define HDR_FUNC 2260u     /* DCS+0x8D4: HDR function, 2 = DGO */
#define HDR_SAVE 2263u     /* DCS+0x8D7: native "save each image" byte */
/* FW132 dcsGetPictType (E05A87E0) produces native masks for each
 * destination. JPEG/HEIF are final outputs. The full-size H/L buffers
 * belong to the earlier readout step. Do not request an extra CR3.
 * Preserve sizes, RAW compression, per-card settings and all output masks.
 * E05A9120 selects HEIF vs JPEG for RAW from the same DCS +1FC0 field. */
enum { PHOTO_PQ=0x1fc0, FORMAT_PQ=1u<<24, FORMAT_APSC=1u<<25 };
static int quality_ok(up dcs){
    uint32_t pq=W(dcs+PHOTO_PQ);
    if(pq>1)return 0;
    for(unsigned i=0;i<3;i++){
        uint32_t q=W(dcs+48+4*i);
        if(i&&!q)continue;
        if(q!=6&&q!=(pq?8u:1u)&&q!=(pq?9u:7u))return 0;
    }
    return 1;
}
/* DPRAW uses the second image plane too. Check the native refocus
 * state before exposure and Nav +44 for each accepted job, never a
 * later menu setting when retiring an older frame. */
static int refocus(up p){return W(p+0x38)==1||(W(0x2f5c80)&0xf0)==0x20;}
/* FW 1.3.2: the stock per-shot test E1639780 loads DCS+90C.
 * Its 13 and 15 cases both select the APS-C RAW plane. DCS_ROOT+90C
 * is maintained by Canon (E05A6FC4); read that copy only for live state.
 * The codec must use the private job even when the next shot has changed. */
static int still_crop(up dcs){
    return (W(dcs+0x90c)&~2u)==13u;
}
static int live_crop(void){
    up dcs=Q(DCS_ROOT);
    return obj(dcs,DCS_BYTES)&&still_crop(dcs);
}
static int output_job(up dcs){
    return job_obj(dcs-0xf00,0x3868)&&W(dcs-0xf00+0x238+0x44)!=1&&quality_ok(dcs);
}
static uint32_t slots(up dcs){return (W(dcs+48)&0xff)|((W(dcs+52)&0xff)<<8)|((W(dcs+56)&0xff)<<16);}
static int map_is_multishot(void){
    up m=Q(MAP_ROOT);
    return obj(m,32)&&W(m)==1&&!Q(m+24);
}
/* User choices 0/4/5 = single/H/L. PO sometimes reports single while AE
 * already has the new setting and vice versa. Canon can translate H to 8
 * in the effective field. Never promote effective 1 (H+) to an H request. */
static int allowed_drive(uint32_t v){return v==0||v==4||v==5;}
#define MODE_GUARD (4u|8u|16u|32u|64u|128u|512u|2048u)
static uint8_t dcs_old;static up dcs_owner;
static uint32_t shooting_guard(int for_map,uint32_t *drive_out){
    up p=Q(PO_ROOT),a=Q(AE_ROOT);uint32_t g=0;
    if((!for_map&&!dgo.enabled)||dgo.installed!=1||!requested())g|=1;
    if(!obj(p,PO_BYTES)||!obj(a,AE_BYTES))return g|2;
    if(W(p+1712)||W(a+1828))g|=128;
    if(W(a+4)>3||W(p+8)!=W(a+4))g|=4;
    uint32_t ae=W(a+12),po=W(p+24),drive=po?po:ae;
    if(!allowed_drive(ae)||!allowed_drive(po))g|=8;
    if(drive_out)*drive_out=drive;
    uint32_t shutter=W(p+1676);
    if((shutter!=2&&shutter!=0)||shutter!=W(a+1872))g|=16;
    if(W(p+4200)||W(a+88))g|=32;
    if(refocus(p)||W(p+112)||W(p+120)||W(p+1588)||W(p+4700)||W(p+4760)||B(p+826))g|=64;
    if(pressure())g|=1024;
    up dcs=Q(DCS_ROOT);
    if(!obj(dcs,DCS_BYTES)||!quality_ok(dcs))g|=512;
    else{
        if(!allowed_drive(W(dcs+8)))g|=8;
        /* An original HDR mode owns its own job. HDR PQ is a separate
         * colour / HEIF setting, not this multiple-exposure request. */
        if(B(dcs+HDR_FUNC)&&!(dcs_owner==dcs&&B(dcs+HDR_FUNC)==2))g|=64;
    }
    return g;
}
static up saved_po,saved_ae;
static int eligible(void){
    uint32_t g=shooting_guard(0,0);
    if(!map_is_multishot())g|=256;
    /* Capacity delays the release, never demotes a compatible DGO shot
     * to normal RAW. First and continuation decisions both enforce it. */
    if((dgo.guard&MODE_GUARD)&&!(g&MODE_GUARD))dgo.mode_base=dgo.codec_calls;
    dgo.eligible_calls++;
    dgo.guard=g;
    if(!(g&~1024u))dgo.eligible_ok++;
    return !(g&~1024u);
}
static uint8_t po_func,ae_func;
static uint32_t po_width,ae_width;
static void po_overlay(int on){
    up p=Q(PO_ROOT);
    if(saved_po!=p)saved_po=0;
    if(!obj(p,PO_BYTES))return;
    if(on){
        if(!saved_po||B(p+784)!=2)po_func=B(p+784);
        if(!saved_po||W(p+804)!=0)po_width=W(p+804);
        saved_po=p;
        B(p+784)=2;W(p+804)=0;dgo.po_on++;
    }else if(saved_po){
        if(B(p+784)==2)B(p+784)=po_func;
        if(W(p+804)==0)W(p+804)=po_width;
        saved_po=0;
    }
}
static void ae_overlay(int on){
    up a=Q(AE_ROOT);
    if(saved_ae!=a)saved_ae=0;
    if(!obj(a,AE_BYTES))return;
    if(on){
        if(!saved_ae||B(a+276)!=2)ae_func=B(a+276);
        if(!saved_ae||W(a+296)!=0)ae_width=W(a+296);
        saved_ae=a;
        B(a+276)=2;W(a+296)=0;dgo.ae_on++;
    }else if(saved_ae){
        if(B(a+276)==2)B(a+276)=ae_func;
        if(W(a+296)==0)W(a+296)=ae_width;
        saved_ae=0;
    }
}

/* ---------- ISO plan: low path from target ISO (Sv: 768 per EV, ISO100 = 3840) ----------
 * T <= 800: L = 100; 800 < T < 1600: L = T/8; 1600..4000: L = 500 (HCG); > 4000: L = T/8. */
#define SV_100 3840
#define SV_500 5632
#define SV_800 6144
#define SV_1600 6912
#define SV_4000 7936
#define THIRD 256
static int32_t plan_width(int32_t t){
    int32_t l;
    if(t<SV_800+THIRD/2)l=SV_100;
    else if(t<SV_1600-THIRD/2)l=t-3*768;
    else if(t<SV_4000+THIRD/2)l=SV_500;
    else l=t-3*768;
    int32_t w=t-l;
    if(w<0)w=0;
    if(w>3*768)w=3*768;
    return w;
}

/* Keep the pre-AE values: native AE itself derives flags from our overlay.
 * Restore only owned fields on the current object. A replaced root must
 * never be followed back to the previous allocation. */
static up ap_owner;
static int16_t orig_width,orig_aux;
static uint8_t orig_bits;
static void disarm(void){
    if(!saved_po&&!saved_ae&&!ap_owner&&!dcs_owner)return;
    up dcs=Q(DCS_ROOT),ap=Q(APEX_ROOT);
    po_overlay(0);ae_overlay(0);
    if(dcs_owner&&dcs==dcs_owner&&B(dcs+HDR_FUNC)==2){
        B(dcs+HDR_FUNC)=dcs_old;dgo.dcs_restore++;
    }
    if(ap_owner&&ap_owner==ap){
        uint8_t bits=B(ap+543)&0x70;
        if(bits==0x20||bits==0x60){
            if(H(ap+464)==dgo.width||(bits==0x60&&H(ap+464)==-1))H(ap+464)=orig_width;
            if(H(ap+512)==0)H(ap+512)=orig_aux;
            B(ap+543)=(uint8_t)((B(ap+543)&~0x70)|orig_bits);
        }
    }
    dcs_owner=ap_owner=0;dgo.disarms++;
}
static void enter_ae(void){
    if(!eligible()){disarm();return;}
    up ap=Q(APEX_ROOT);
    if(!obj(ap,APEX_BYTES)){disarm();return;}
    if(ap_owner!=ap||(B(ap+543)&0x70)!=0x20){
        orig_width=H(ap+464);orig_aux=H(ap+512);orig_bits=B(ap+543)&0x70;
    }
    ap_owner=ap;
    if(saved_po!=Q(PO_ROOT))po_overlay(1);
    ae_overlay(1);
}
static void ae_after(void){
    up ap=Q(APEX_ROOT),dcs=Q(DCS_ROOT);
    dgo.ae_after++;
    if(!saved_ae||saved_ae!=Q(AE_ROOT)||!ap_owner||ap_owner!=ap||!eligible()){
        disarm();return;
    }
    int32_t t=H(0x2fe4aa),w=plan_width(t);
    if(fusion_index(t,t-w)<0){dgo.guard|=2048;disarm();return;}
    H(ap+464)=(int16_t)w;H(ap+512)=0;B(ap+543)=(uint8_t)((B(ap+543)&~0x70)|0x20);
    dgo.hi_sv=t;dgo.width=w;dgo.lo_sv=t-w;
    if(dcs_owner!=dcs||B(dcs+HDR_FUNC)!=2){dcs_owner=dcs;dcs_old=B(dcs+HDR_FUNC);}
    B(dcs+HDR_FUNC)=2;dgo.dcs_set++;
}

/* ---------- retain original file selection (E05A9120) ---------- */
static uint32_t keep_raw_quality(NativeFrame *f){
    up p=f->x[0];
    if(dgo.enabled!=1||dgo.installed!=1||!job_obj(p,DCS_BYTES)||p==Q(DCS_ROOT))return 0;
    dgo.quality_seen++;
    if(B(p+HDR_FUNC)!=2)return 0;
    dgo.quality_slots=slots(p);
    /* Canon's own HDR request must pass through the original converter.
     * A queued DGO exposure may outlive a user switch to Off (master=0). */
    up dc=Q(DCS_ROOT);
    if(obj(dc,DCS_BYTES)&&dc!=dcs_owner&&B(dc+HDR_FUNC))return 0;
    if(!output_job(p)){dgo.quality_refused++;return 0;}
    B(p+HDR_SAVE)=1;dgo.quality_kept++;
    f->result=p;return 1;
}

/* ---------- one logical job (E05AC488 stub calls this) ---------- */
uint32_t dgo_choose_units(up work,uint32_t logical,up manager,uint32_t native_units){
    dgo.units_calls++;dgo.units_native=native_units;dgo.units_reason=0;
    if(native_units!=2||logical!=1){dgo.units_reason=1;return native_units;}
    if(dgo.enabled!=1||dgo.installed!=1){dgo.units_reason=2;return native_units;}
    up dcs=work-0x270;
    if(!job_obj(dcs,DCS_BYTES)||dcs==Q(DCS_ROOT)||manager!=0x22a688){dgo.units_reason=3;return native_units;}
    if(B(dcs+HDR_FUNC)!=2||B(dcs+HDR_SAVE)!=1||!output_job(dcs)){dgo.units_reason=4;return native_units;}
    dgo.units_adjusted++;
    return logical;
}

/* E05AC9B4, CreateJob. For an ordinary single-exposure output Sub
 * does not run ShootDgoHdrState, the consumer of the HDR workspace.
 * Leave all native input/H/L/Tw allocations and existing leases alone. */
uint32_t dgo_raw_output(up work,uint32_t logical,up manager){
    up dcs=work-0x270;
    if(dgo.enabled==1&&dgo.installed==1&&prepared()&&logical==1&&manager==0x22a688&&
       job_obj(dcs-0xf00,0x3868)&&dcs!=Q(DCS_ROOT)&&W(dcs-0xf00+0x214)==0x14&&
       B(dcs+HDR_FUNC)==2&&B(dcs+HDR_SAVE)==1&&output_job(dcs)&&
       !Q(0x22a938)){
        dgo.raw_only++;return 1; /* ABI18 name: counts jobs omitting the HDR compositor. */
    }
    dgo.hdr_native++;return 0;
}

/* ---------- codec parameters (E0E63550) ----------
 * Called just before StartCodec with a 0x58-byte block that the codec task
 * copies and hands to Sub: +0 ctx, +0x14 DGO predicate (E1639740: DCS+0x8D4==2),
 * +0x40 raw DCS+0x8D4. With these set, Sub treats the job as DGO and after the
 * shot decodes both encoded RAWs for compositing; with the DR slot empty that
 * decode fails (Diva ImageCodecDecState.c:576, C2/C3 Err70). Only this copy is
 * cleared here; StartCodec below completes the per-shot hand-off. */
static uint32_t codec_params(NativeFrame *f){
    up p=f->x[0];
    dgo.param_calls++;
    if(dgo.enabled!=1||dgo.installed!=1||!job_obj(p,0x58))return 0;
    up ctx=Q(p);if(!ctx)return 0;
    up dcs=FN(0xe05b13e0,up(*)(up))(ctx);
    if(!job_obj(dcs,DCS_BYTES)||B(dcs+HDR_FUNC)!=2||B(dcs+HDR_SAVE)!=1||!output_job(dcs))return 0;
    W(p+0x14)=0;W(p+0x40)=0;dgo.param_cleared++;
    return 0;
}

/* ---------- capture-memory release at encode completion (E0E580E0) ----------
 * NotifyEncodeCompleteCBR unlocks CapMem1 by address: packet RAW, packet Tw,
 * img+0x3A80 always; packet DR and img+0x3A88 only while the job DCS is DGO.
 * After our hand-off (RAW<-L, DR=0, DCS ordinary) it unlocks L and +0x3A80
 * only, leaving H (img+0x3A70) and img+0x3A88 locked: FreeMemRsc never runs,
 * Sub never reports development done and the file is never saved (C5,
 * C5-D2 dump: 4 CapMem1 locked, 2 unlocked, 0x1786B4 two short). Unlock those
 * two here, once, for the job we swapped. */
/* The Main per-photo color snapshot carries the two identical ColorData
 * black quadruplets. Use only this copy, not the sensor source, camera
 * settings, or a stored calibration. ACR can retain data above specular
 * white. Neither of the white levels nor the linearity fields is modified. */
static void color_black(NativeFrame *f){
    DgoFrame *r=developing(Q(0x2c4200));
    if(!r||f->x[19]!=Q(0x2c4170))return;
    dgo.color_seen++;dgo.input_gr=dgo.output_gr=(uint32_t)f->x[4];
    uint32_t index=r->index;
    if(index>=28||!r->fused)return;
    /* Record the center used by the native shading stage before installing
     * the decoder's per-color fused black levels in this job. */
    if(index<6){
        uint32_t sum=0;
        for(unsigned i=3;i<=6;i++){
            uint32_t b=(uint32_t)f->x[i];
            if(b<1500||b>2400){sum=0;break;}
            sum+=b;
        }
        r->shade_black=sum;
    }
    /* Rounded calibrated L dark centres, matched to the pinned DGO28.TBL.
     * High ISO H-derived G tags can differ from L by 8 DN. Native optical
     * references already track L near 2048 at ISO400+, leave them intact. */
    f->x[3]=index<6?866:index==27?2047:2048;
    f->x[4]=f->x[5]=index<6?839:2048;
    f->x[6]=index<6?(index<4?890:891):index<24?2048:index==27?2046:2047;
    dgo.output_gr=(uint32_t)f->x[4];dgo.black_applied++;
}
/* The still output colour block is rebuilt for each shot. Use the paired
 * Sv values even if AE has moved on. A reduced front gain can be paired
 * with a residual grid lift. No property, RAW, Tw or LV writes. */
#include "review_curves.h"
static int limit(int v,int lo,int hi){return v<lo?lo:v>hi?hi:v;}
static int chroma(unsigned x){return (int)(x&511)-(int)(x&512);}
static int nint(int x){return x<0?-((-x+1024)/2048):(x+1024)/2048;}
static int delta(const uint16_t *curve,unsigned shift,int x){
    x=limit(x,0,1023);
    int span=1<<shift,i=x>>shift,f=x&(span-1);
    return ((curve[i]*(span-f)+curve[i+1]*f+(span>>1))>>shift)-x;
}
/* FW 1.3.2 still render parameters. The WB builder E12DD2C0 supplies the
 * four black-subtracted channel gains to E1301D70. E1301CD0 / E1301A20
 * pack them in Hilton OBWB at +0x68 of the shot snapshot. The typed RAW
 * image, WB metadata and the later photo-style grid stay native.
 *
 * E12FC5D0 is the stock integer-only leaf for these coefficients. It
 * writes four enables, mantissas and shifts only. Require the enables
 * already set. Validate the whole quartet before handing it to the leaf.
 * Use the same common 1/3-EV multipliers as E125D0F0 without asking its
 * limited +/-1 EV switch to accept a 2 or 3 EV value.
 */
static int still_gain(up snapshot,unsigned thirds){
    up wb=snapshot+0x68;
    if(W(wb)!=0x3fff)return 0;
    static const uint16_t ratio[3]={1024,0x50a,0x659};
    uint32_t gain[4];
    for(unsigned k=0;k<4;k++){
        up c=wb+4*k;
        uint32_t m=W(c+0x24),s=W(c+0x34);
        if(W(c+0x14)!=1||!m||m>0x7ff||s>7)return 0;
        /* Even 2047 * 1625 << (7+3) fits an unsigned 32-bit word. */
        uint32_t v=((m*ratio[thirds%3])<<(s+thirds/3));
        gain[k]=(v+512)>>10;
        if(gain[k]>(0x7ffu<<7))return 0;
    }
    FN(0xe12fc5d0,void(*)(up,up,up))(
        gain[0]|((up)gain[1]<<32),gain[2]|((up)gain[3]<<32),wb);
    return 1;
}
/* Only read the neutral Kaito descriptor. Its RC1.17 gain model
 * failed on camera. Existing Clarity/ALO settings retain RC1.16 WB.
 * For normal SDR, split only when both the real per-photo grid and
 * native gain block are usable. Commit one grid pass before Photo LUT. */
#include "shoulder.h"
static int shoulder_available(up k){
    return !W(k) && H(k+0x112)==512 && B(k+0x114)==4 &&
           H(k+0x128)==512 && B(k+0x12a)==4;
}
/* Stay on the existing YCbCr grid. Mix luma priority near neutral with
 * peak-based RGB scaling at high saturation. Same Q10 multiplier for
 * both signed chroma components. No per-channel shoulder on this path. */
static uint32_t hue_node(uint32_t v,const uint16_t *curve){
    int y=(v>>20)&1023,u=chroma(v>>10),z=chroma(v);
    int r=2872*z,g=-705*u-1462*z,b=3629*u;
    int top=r>g?r:g,bot=r<g?r:g;
    if(b>top)top=b;
    if(b<bot)bot=b;
    /* Absorb the one-code low-end uncertainty of the packed YCbCr node. */
    int peak=limit(y+nint(top),y,1023),low=limit(y+nint(bot)-1,0,y);
    int ty=y+delta(curve,3,y),scale=1024;
    if(peak>y){
        int excess=(delta(curve,3,peak)*1024+peak/2)/peak;
        int sat=(peak-low)*1024/peak;
        int w=(sat*sat+512)>>10;
        int base=1024+((excess*limit(512-peak,0,512))>>9);
        int room=(1023-ty)*1024/(peak-y);
        if(base>room)base=room;
        int ratio=1024+excess;
        int py=(y*ratio+512)>>10;
        scale=(base*(1024-w)+ratio*w+512)>>10;
        ty=(ty*(1024-w)+py*w+512)>>10;
    }
    /* RC2.1: for the largest lifts ease chroma toward neutral as a channel
     * approaches clipping. Common scale retains chroma direction. */
    if(curve==residual_sdr[5]||curve==residual_sdr[4]){
        int peak_out=ty+nint((top>>10)*scale);
        int amount=limit(peak_out-780,0,240);
        int vivid=limit(peak-low-80,0,160);
        if(vivid>amount)amount=vivid;
        scale-=(scale*amount+(curve==residual_sdr[5]?1024:2048))>>(curve==residual_sdr[5]?11:12);
    }
    /* Keep both chroma components on the same ray at the RGB boundary.
     * top and bot are Q11. 1023 << 21 is below INT32_MAX. */
    if(bot<0)scale=limit(scale,0,(ty<<21)/-bot);
    if(top>0)scale=limit(scale,0,((1023-ty)<<21)/top);
    u=limit(nint(2*scale*u),-512,511);
    z=limit(nint(2*scale*z),-512,511);
    return (v&0xc0000000u)|((uint32_t)ty<<20)|(((uint32_t)u&1023)<<10)|((uint32_t)z&1023);
}
/* DEGEEN -> RSHD -> Hilton. Native RSHD PreSetup/PostSetup use the
 * rounded original black mean. Keep the per-site -4*B correction but
 * carry the native pedestal across RSHD and remove it at Hilton.
 * We alter only the matched per-shot transfer block, never the lens
 * profile, shared mode settings, RAW, or white clipping limits. */
static __attribute__((noinline)) void shade_center(up s,DgoFrame *r){
    if(r->index>=6||r->shade_black<6000||r->shade_black>9600)return;
    uint32_t sensor_mean=((uint32_t)r->shade_black+2)>>2;
    uint32_t fused_sum=866+839+839+(r->index<4?890:891);
    if(W(s)!=1||W(s+0x68)!=0x3fff)return;
    for(unsigned k=0;k<4;k++){
        uint32_t b=k==0?866:k==3?(r->index<4?890:891):839;
        if(W(s+4+4*k)!=0u-4*b || W(s+0x44+4*k)!=fused_sum ||
           W(s+0x6c+4*k)!=0u-((fused_sum+2)>>2))return;
    }
    for(unsigned k=0;k<4;k++){
        W(s+0x44+4*k)=sensor_mean*4;
        W(s+0x6c+4*k)=0u-sensor_mean;
    }
}
void dgo_review(NativeFrame *f){
    DgoFrame *shot=developing(f->x[22]);
    if(!shot||!shot->fused||shot->reviewed)return;
    dgo.review_seen++;
    int pq=(shot->quality&FORMAT_PQ)!=0;
    int e=(shot->target_sv-shot->low_sv+128)/256;
    if(e<0||e>9){dgo.review_reason=3;return;}
    dgo.review_thirds=(uint32_t)e;
    up snapshot=f->x[25];
    if(f->x[0]!=20||f->x[3]!=0xe12ceb80||!snapshot||snapshot!=Q(0x2c1d38)+256){
        dgo.review_reason=4;return;
    }
    shade_center(snapshot,shot);
    if(!e){dgo.review_reason=3;return;}
    /* The SDR comparison has matched H/L evidence. Retain the existing
     * HDR PQ path (different capture and tone handling) for this trial. */
    up d=snapshot+22004;
    int grid=W(d)==1 && W(d+4)==PLUT_WORDS && W(d+8)==17;
    int split=!pq && e>3 && grid && shoulder_available(snapshot+0x3e94);
    const uint16_t *curve;
    uint32_t *words=(uint32_t *)(d+PLUT_HEADER);
    unsigned front=e>7?10u-(unsigned)e:3u;
    if(!pq && still_gain(snapshot,split?front:(unsigned)e)){
        if(!split){
            shot->reviewed=1;dgo.review_applied++;dgo.review_reason=6;
            return;
        }
        curve=residual_sdr[e-4]; /* total 4..9, residual 1,2,3,4,6,8 */
        for(unsigned i=0;i<PLUT_WORDS;i++) words[i]=hue_node(words[i],curve);
        shot->reviewed=1;dgo.review_applied++;dgo.review_reason=9;
        return;
    }
    /* No partial gain was applied. Retain the old full-grid route. */
    if(!grid){dgo.review_reason=5;return;}
    curve=pq?review_pq_curve[e-1]:review_curve[e-1];
    for(unsigned i=0;i<PLUT_WORDS;i++){
        uint32_t v=words[i];
        int y=(int)((v>>20)&1023),u=chroma(v>>10),z=chroma(v);
        int r=delta(curve,2,y+nint(2872*z));
        int g=delta(curve,2,y-nint(705*u+1462*z));
        int b=delta(curve,2,y+nint(3629*u));
        y=limit(y+nint(612*r+1202*g+234*b),0,1023);
        u=limit(u+nint(-346*r-678*g+1024*b),-512,511);
        z=limit(z+nint(1024*r-857*g-167*b),-512,511);
        words[i]=(v&0xc0000000u)|((uint32_t)y<<20)|(((uint32_t)u&1023)<<10)|((uint32_t)z&1023);
    }
    shot->reviewed=1;dgo.review_applied++;dgo.review_reason=1;
}

/* Retain only a copy of the 104-byte packet. H, L and Tw remain in
 * their native job's pool. The same two band buffers serve all frames. */
static up counter_now(void){
    up t;__asm__ volatile("mrs %0,cntpct_el0":"=r"(t));return t;
}
static void expose_result(DgoFrame *r){
    up job=r->packet[0];
    unsigned i=(unsigned)(r-frames);
    if(i<2){dgo.pair_index[i]=r->index;dgo.pair_result[i]=r->fused?1:2;}
    else{dgo.extra_index[i-2]=r->index;dgo.extra_result[i-2]=r->fused?1:2;}
    publish(&r->develop_job,job);
    publish(&r->encode_job,job);
}
/* The worker owns this packet until publication. After successful DMA the
 * fused H is the only full RAW in the encoder request. Hand L back to the
 * native pool now. On a different layout keep RC1.12's completion path.
 * Only the worker increments these counters. */
static volatile uint32_t early_pairs,late_pairs;
static void return_fused_low(DgoFrame *r){
    const up stride=0x2e7f800u;
    up img=0,h=r->h,l=r->l;
    if(!h||!l||h==l||r->packet[1]!=h||r->packet[2]||
       FN(0xe0635180,uint32_t(*)(up,up *,uint32_t))(r->packet[0],&img,1)||
       !job_obj(img,0x3a90)||Q(img+0x3a70)!=h||Q(img+0x3a78)!=l||
       Q(img+0x3a80)!=h+stride||Q(img+0x3a88)!=l+stride||
       h+stride==l||l+stride==h){
        late_pairs++;
        return;
    }
    /* Clear the two low handles before the first unit can be reused. H,
     * H's continuation and the reduced RAW remain owned through encoding. */
    Q(img+0x3a78)=0;
    Q(img+0x3a88)=0;
    r->l=0;
    FN(0xe0e4cec0,void(*)(up))(l);
    FN(0xe0e4cec0,void(*)(up))(l+stride);
    early_pairs++;
}
__attribute__((noinline)) static void service_codec(void){
    DgoFrame *r=0;
    for(unsigned i=0;i<RECORDS;i++){
        DgoFrame *next=frames+i;
        if(photo_atomic_load32(&next->queued)&&(!r||(int32_t)(next->seq-r->seq)<0))r=next;
    }
    if(!r)return;
    up hz;__asm__ volatile("mrs %0,cntfrq_el0":"=r"(hz));
    dgo.queue_ms=hz?(uint32_t)((counter_now()-r->queued_at)*1000/hz):0;
    r->shade_black=0;
    dgo.worker_runs++;dgo.fusion.received++;
    dgo.first16_ms=0;dgo.half_ms=0;
    photo_atomic_store32(&running,1);
    if(fusion_receive(r->packet[0],r->h,r->l,&dgo.fusion,&dgo.first16_ms,&dgo.half_ms,&dgo.timing,r->quality&FORMAT_APSC)){
        r->packet[1]=r->h;
        r->fused=1;
        r->target_sv=dgo.fusion.target_sv;r->low_sv=dgo.fusion.low_sv;
        r->index=dgo.fusion.table_index;
        return_fused_low(r);
    }
    photo_atomic_store32(&running,0);
    expose_result(r);
    /* Sender takes its own copy. No slot reuse until it returns AND
     * both matching completion callbacks have finished. */
    uint32_t rc=FN(0xe0e63600,uint32_t(*)(const up *))(r->packet);
    dgo.post_rc=rc;
    if(!(rc&1))dgo.post_ok++;
    photo_atomic_store32(&r->queued,0);
}
volatile struct {uint32_t calls,matched,unlocked,skipped;uint64_t h,x;} dgo_unlock;
static uint32_t encode_done(NativeFrame *f){
    up msg=f->x[1];dgo_unlock.calls++;
    if(!job_obj(msg,16))return 0;
    up job=Q(msg),pk=Q(msg+8);
    if(!job||!job_obj(pk,24)||Q(pk+8))return 0;
    DgoFrame *r=0;
    for(unsigned i=0;i<RECORDS;i++)if(owner(&frames[i].encode_job)==job){r=frames+i;break;}
    if(!r||Q(pk)!=r->packet[1])return 0;
    int fused=r->fused;
    up extra=fused?r->l:r->h;
    dgo_unlock.matched++;
    if(fused&&!r->l){
        dgo.encoded++;publish(&r->encode_job,0);
        return 0;
    }
    up img=0;
    if(FN(0xe0635180,uint32_t(*)(up,up *,uint32_t))(job,&img,1)||!job_obj(img,0x3A90)){dgo_unlock.skipped++;return 0;}
    up h=Q(img+(fused?0x3A78:0x3A70)),x=Q(img+0x3A88),a80=Q(img+0x3A80);
    dgo_unlock.h=h;dgo_unlock.x=x;
    if(h&&h==extra&&h!=Q(pk)&&h!=a80){FN(0xe0e4cec0,void(*)(up))(h);dgo_unlock.unlocked++;}
    if(x&&x!=Q(pk)&&x!=a80&&x!=h){FN(0xe0e4cec0,void(*)(up))(x);dgo_unlock.unlocked++;}
    dgo.encoded++;publish(&r->encode_job,0);
    return 0;
}

/* Two snapshots for the existing first-shot log only. Pack bytes in
 * order AE, PO request, PO effective, DCS. FF denotes a missing root. */
static uint32_t drive_snapshot(void){
    up a=Q(AE_ROOT),p=Q(PO_ROOT),d=Q(DCS_ROOT);
    uint32_t ae=obj(a,AE_BYTES)?B(a+12):255u;
    uint32_t po=obj(p,PO_BYTES)?(B(p+24)|((uint32_t)B(p+20)<<8)):65535u;
    uint32_t dc=obj(d,DCS_BYTES)?B(d+8):255u;
    return ae|(po<<8)|(dc<<24);
}

/* ---------- encoder hand-off (IMGCODEC_StartCodec E0E63600) ----------
 * packet: +0 job, +8 RAW (high-gain), +0x10 DR (low-gain), +0x18 reduced RAW. */
static uint32_t start_codec(NativeFrame *f){
    up pk=f->x[0];
    for(unsigned i=0;i<RECORDS;i++)if(pk==(up)frames[i].packet)return 0; /* worker resubmission: replay original prologue */
    if(!dgo.codec_calls){
        dgo.diag_mode=dgo.enabled;
        dgo.first_codec_drive=drive_snapshot();dgo.first_codec_guard=dgo.guard;
    }
    dgo.codec_calls++;
    uint32_t pending_jobs=W(0x22a74c);
    if(pending_jobs>dgo.peak_pending)dgo.peak_pending=pending_jobs;
    if(dgo.enabled!=1||dgo.installed!=1||!obj(pk,0x68)){dgo.codec_reason=1;return 0;}
    up job=Q(pk),h=Q(pk+8),l=Q(pk+16);
    if(!job||!h||!l){dgo.codec_reason=2;return 0;}
    up dcs=FN(0xe05b13e0,up(*)(up))(job);
    if(!job_obj(dcs,DCS_BYTES)||B(dcs+HDR_FUNC)!=2||B(dcs+HDR_SAVE)!=1||!output_job(dcs)){dgo.codec_reason=3;return 0;}
    /* Native GetDCS is JobBody+0xF00. Its separately stored class (+0x214)
     * is what Sub uses to select its stage list (E0336DF4/E0336BC2), even
     * when the DCS HDR byte and codec flags are already zero (C6). */
    up body=dcs-0xf00;
    dgo.class_before=W(body+0x214);
    if(dgo.class_before!=0x14){dgo.codec_reason=4;return 0;}
    unsigned n=in_flight();
    DgoFrame *r=0;
    for(unsigned j=0;j<RECORDS;j++)if(!live(frames+j)){r=frames+j;break;}
    if(!r){dgo.full++;dgo.codec_reason=5;return 0;}
    dgo.last_dgo_call=dgo.codec_calls;
    dgo.quality_slots=slots(dcs);
    dgo.review_reason=0;dgo.review_thirds=0;
    dgo.codec_dgo++;dgo.last_job=job;dgo.last_h=h;dgo.last_l=l;dgo.last_tw=Q(pk+24);
    Q(pk+8)=l;Q(pk+16)=0;
    /* Readout is over. From here this job is an ordinary single RAW for every
     * later consumer: the Main colour driver copies DCS+0x8D4 into the shooting
     * info for Sub (E12F85B4) and builds multi-shot info for DGO (E12F8D04);
     * with it Sub's ShtPreDev hit "Invalid IBUS Address" (MemifCommon.c:105,
     * C4). The Sub-facing codec parameters were cleared at E0E63550. The
     * C2 Radon/ImgSchePath records were fallout of an earlier assert. */
    B(dcs+HDR_FUNC)=0;B(dcs+HDR_SAVE)=0;clean_lines(dcs+HDR_FUNC,4);
    /* Match the ordinary class selected by native job construction. Transfer
     * copies only [JobBody,JobBody+0x3868); Sub rebuilds its own stage tail.
     * Main's four-stage table/count at +0x3868/+0x3870 and cursor stay intact,
     * so its already-completed DGO readout and normal final callback balance. */
    dgo.class_after=W(0x22a754);
    W(body+0x214)=dgo.class_after;clean_lines(body+0x214,4);
    dgo.codec_swapped++;dgo.codec_reason=0;
    for(unsigned i=0;i<13;i++)r->packet[i]=Q(pk+8*i);
    /* Freeze geometry in this slot before handing it to the worker. */
    r->h=h;r->l=l;r->seq=dgo.codec_swapped;
    r->quality=slots(dcs)|(W(dcs+PHOTO_PQ)==1?FORMAT_PQ:0)|(still_crop(dcs)?FORMAT_APSC:0);
    r->fused=r->reviewed=0;r->index=0xffffffffu;
    unsigned i=(unsigned)(r-frames);
    develop_body[i]=body;
    last_slot=i;
    if(i<2){dgo.pair_job[i]=job;dgo.pair_index[i]=0xffffffffu;dgo.pair_result[i]=0;}
    else{dgo.extra_job[i-2]=job;dgo.extra_index[i-2]=0xffffffffu;dgo.extra_result[i-2]=0;}
    if(n+1>dgo.peak_live)dgo.peak_live=n+1;
    if(dgo.map_task!=1||!dgo.fusion.ready){dgo.direct_pass++;expose_result(r);return 0;}
    if(n&&has_queue())dgo.overlap_queued++;
    if(photo_atomic_load32(&running))dgo.overlap_running++;
    dgo.queued++;r->queued_at=counter_now();
    photo_atomic_store32(&r->queued,1);
    f->result=0;return 1;
}

/* E05AFC24: inside native NotifyDevelopJob, after native develop accounting,
 * with its existing manager semaphore held. C5+ clear HDR_FUNC for Sub, so
 * native E05AFC34 no longer releases the DGO reservation at 22A938. Reuse the
 * same release at the same completion boundary for the converted group.
 * x19 is the JobBody resolved by E05AA250, x22 the last output header.
 * This site runs once after the complete output mask has arrived. */
/* Only touched inside the existing native manager critical section. An
 * ordinary job can be last when the drive or DGO switch changes. Carry
 * the verified group handle until count zero, never a retired JobBody. */
static up group_handle;
static void develop_cleanup(NativeFrame *f){
    dgo.cleanup_calls++;
    up body=f->x[19],handle=Q(0x22a938);
    DgoFrame *r=0;
    for(unsigned i=0;i<RECORDS;i++){
        if(owner(&frames[i].develop_job)&&develop_body[i]==body){
            r=frames+i;
            develop_body[i]=0;
            break;
        }
    }
    if(group_handle!=handle)group_handle=0;
    if(!r&&!group_handle){dgo.cleanup_reason=1;return;}
    if(r&&handle&&Q(body+0x36d8)==handle&&B(body+0x17d4)==0)group_handle=handle;
    if(W(0x22a73c))dgo.cleanup_reason=2;
    else if(B(body+0x17d4)==2)dgo.cleanup_reason=3; /* original DGO owns this branch */
    else if(!handle)dgo.cleanup_reason=Q(body+0x36d8)?4:0;
    else if(!group_handle)dgo.cleanup_reason=5;
    else{
        dgo.cleanup_handle=handle;dgo.cleanup_before=0;
        FN(0xe0ef20b0,void(*)(up,up,up))(handle,0,0);
        Q(0x22a938)=0;dgo.cleanup_released++;dgo.cleanup_reason=0;
    }
    if(!W(0x22a73c))group_handle=0;
    if(!r)return;
    /* A non-last frame is finished too. Retire its metadata independently. */
    dgo.developed++;
    publish(&r->develop_job,0);
}

/* Only native PO/AE entry callbacks change the live gate, never the
 * GUI or card task. No new overlays after Off. Keep the old gate for
 * quality, accounting and codec callbacks until the shot has drained.
 * map_change stays on DgoMap and the OEM owns the layout after Off. */
static int photo_busy(void){
    return W(0x22a74c)||Q(0x22a938)||in_flight();
}
static void apply_switch(void){
    uint32_t want=requested();
    if(want==dgo.enabled)return;
    if(want&&!prepared())return;
    if(photo_busy())return;
    if(want){
        dgo.live_on++;
    }else{
        disarm();
        dgo.live_off++;
    }
    dgo.enabled=want;
}
/* The native checker runs before each possible exposure. Its incoming
 * drive is the value before PO refresh. Never change Canon's shot limit. */
static void release_sample(NativeFrame *f){
    up old=f->x[2],p=Q(PO_ROOT);
    if(!dgo.enabled||!old||!obj(p,PO_BYTES))return;
    dgo.release_drive=W(old+8);
    dgo.release_shutter=W(p+1676);
    if(!dgo.release_checks++){
        dgo.first_release_drive=drive_snapshot();
        dgo.first_release_prev=dgo.release_drive;
        dgo.first_release_index=W(p+0x690);
    }
}

/* Canon's press-ready callback (slot 12) is consumed by PhotoOperator
 * before the battery check. Leave its other registrations in place:
 * release/abort still go through Canon's CheckReleaseCancel. A full
 * queue retains only the currently held request in the native SW2
 * callback slot. There is no list of button presses to play back. */
#define RELEASE_MGR 0x2916f8u
#define FIRST_READY 0xe0ea5ad0u
#define RECHECK_US 80000u
#define DRAIN_US 5000000u
/* Only PhotoOperator decides to enter a wait. A pre-existing native
 * group can release its handle before its file completions arrive.
 * Remember which recovery rule applies throughout that wait. */
static uint32_t drain_files;
static void note_pressure(void){
    drain_files=Q(0x22a938)!=0;
    if(pool_tight())dgo.raw_pressure++;else dgo.record_pressure++;
}
static int room_again(void){
    if(drain_files&&(photo_busy()||W(0x22a73c)))return 0;
    return !pressure();
}
static void retry_first(uint32_t slot,up start);
static void arm_first(up now,up start){
    up cb[26]={0};
    cb[22]=(up)retry_first;cb[23]=start;
    dgo.first_rechecks++;
    FN(0xe0ea27f8,void(*)(up,uint32_t))(now+RECHECK_US,0);
    FN(0xe0ea26d4,void(*)(const up *))(cb);
}
static void cancel_first(void){
    dgo.first_aborts++;
    FN(0xe0ea59c4,void(*)(void))();
}
static void retry_first(uint32_t slot,up start){
    up mgr=Q(RELEASE_MGR);
    if(slot!=11||!mgr||W(mgr)!=0||(shooting_guard(0,0)&~1024u)||
       !map_is_multishot()||(dgo.guard&2048u)){
        cancel_first();return;
    }
    up now=FN(0xe139d440,up(*)(void))();
    if(now-start>=DRAIN_US){
        dgo.first_timeouts++;cancel_first();return;
    }
    if(!room_again()){arm_first(now,start);return;}
    /* Re-register the original callback, including its ShootBlock
     * test. Never send PrepareRelease directly from a timer. */
    up cb[26]={0};cb[24]=FIRST_READY;
    dgo.first_retry_ready++;
    FN(0xe0ea26d4,void(*)(const up *))(cb);
}
static uint32_t first_release(NativeFrame *f){
    if(f->x[0]!=12||!dgo.enabled)return 0;
    up mgr=Q(RELEASE_MGR);
    if(!mgr||!prepared())return 0;
    uint32_t drive=0,g=shooting_guard(0,&drive);
    if((g&~1024u)||!map_is_multishot()||(dgo.guard&2048u))return 0;
    dgo.first_checks++;
    if(!(g&1024u)){
        if(!drive&&in_flight())dgo.overlap_single++;
        return 0;
    }
    note_pressure();
    if(W(mgr)!=0||Q(mgr+0x118)){cancel_first();}
    else{
        up now=FN(0xe139d440,up(*)(void))();
        dgo.first_pauses++;
        arm_first(now,now);
    }
    f->result=0;return 1;
}

/* Called only by PhotoOperator, for the final result of CheckNextRelease
 * (event 13 or its SW2 retry 14). Nonzero results, including release and
 * OEM resource waits, pass straight through. On a full DGO pipeline use
 * the same one-shot SW2 timer and event-14 registration as E0EA7FD4.
 * No sleep on this thread. No callback from the codec/develop tasks.
 * Timestamps from the existing SW2 clock are in microseconds. */
static up wait_start;
static uint32_t pace_next(NativeFrame *f){
    if((uint32_t)f->x[0]!=0||!dgo.enabled){
        if(wait_start){dgo.cancelled++;wait_start=0;}
        return 0;
    }
    uint32_t drive=0;
    uint32_t g=shooting_guard(0,&drive);
    if((g&~1024u)||!drive||!map_is_multishot()||!dcs_owner){
        if(wait_start){
            wait_start=0;dgo.cancelled++;
            f->x[0]=4; /* group changed during wait: native EndRelease */
        }
        return 0;
    }
    /* Native resource vetoes and the B024 event-13 deadline come first. */
    uint32_t ready=wait_start ? room_again() : !(g&1024u);
    if(ready){
        if(wait_start){
            dgo.wait_ms=(uint32_t)((FN(0xe139d440,up(*)(void))()-wait_start)/1000);
            dgo.resumed++;wait_start=0;
        }
        return 0;
    }
    up now=FN(0xe139d440,up(*)(void))();
    if(!wait_start){
        wait_start=now;dgo.pauses++;
        note_pressure();
    }
    if(now-wait_start>=DRAIN_US){
        dgo.wait_ms=(uint32_t)((now-wait_start)/1000);
        wait_start=0;dgo.timeouts++;
        f->x[0]=4;return 0;
    }
    up callbacks[26]={0};
    callbacks[22]=0xe0ea5fcc; /* slot 11, SW2 deadline -> event 14 */
    dgo.rechecks++;
    FN(0xe0ea2998,void(*)(void))();
    FN(0xe0ea27f8,void(*)(up,uint32_t))(now+RECHECK_US,0);
    FN(0xe0ea26d4,void(*)(const up *))(callbacks);
    f->result=0;return 1;
}

/* Both formats use the same conservative H release schedule. */
static int use_dgo_h(up p){
    return p&&p==saved_po&&!refocus(p)&&W(p+24)==4&&W(p+8480)==2;
}
uint32_t dgo_dispatch(up site,uint32_t phase,NativeFrame *f){
    if(!phase&&(site==0xe0e79030||site==0xe0e7ac60||site==0xe0f7c840))apply_switch();
    switch(site){
    /* Both shutter types use the normal release/scene pair. Preserve the
     * native H rate ceiling for the same shutter and selected power row.
     * Only the rate input changes. W0, timing records and deadlines stay OEM. */
    case 0xe0e7a0ac:{
        up lr=f->x[30];
        if(phase||(uint32_t)f->x[1]!=3000||
           (lr!=0xe0e98368&&lr!=0xe0ea53a0&&lr!=0xe0ea54c0))return 0;
        up p=Q(PO_ROOT);
        if(!dgo.enabled||!prepared()||!obj(p,8568)||!use_dgo_h(p)||W(p+8564)!=5)return 0;
        uint32_t sh=W(p+1676),actual=W(p+1668),r=W(p+8548),s=W(p+8552);
        if(!((sh==0&&actual==1)||(sh==2&&actual==0)))return 0;
        if(!((r==113&&s==3)||(r==369&&s==6)))return 0;
        /* FW1.3.2: the shared period routine saves the input at SP+0x10.
         * The two direct comparisons use the shot context at SP+0xe0. */
        up row=lr==0xe0e98368 ? Q(f->sp+0x10) : Q(Q(f->sp+0xe0)+0x90);
        up first=0xe1a80028ull+(up)s*392+(sh==2?108:0);
        if(row!=first&&row!=first+36&&row!=first+72)return 0;
        uint32_t maximum=W(row-392);
        if(maximum>=3000)f->x[1]=maximum<6000?maximum:6000;
        return 0;
    }
    /* FW1.3.2 release matrix. The caller builds a nine-word key on its
     * stack and uses it for release, sequence and timing. Select Canon's
     * normal sequence for EFCS or mechanical DGO H. 148/149 -> 150 and
     * 154/155 -> 156. No store to user drive, PO, AE or DCS properties. */
    case 0xe0e7b694:{
        if(phase||f->x[30]!=0xe0e7aa1c||f->x[0]!=f->sp+0x20||
           !dgo.enabled||!prepared())return 0;
        up p=Q(PO_ROOT);
        if(!use_dgo_h(p))return 0;
        uint32_t sh=W(p+1676),actual=(uint32_t)f->x[1];
        if(!((sh==0&&actual==1)||(sh==2&&actual==0)))return 0;
        volatile uint32_t *key=(volatile uint32_t *)f->x[0];
        if(key[8]==40&&(key[5]==4||key[5]==8)&&
           !key[0]&&!key[1]&&!key[3]&&key[4]<=1&&!key[6])
            key[5]=5;
        return 0;
    }
    /* Mechanical H: select one complete OEM sequence on first acquisition. Its owner
     * retains this descriptor for AFTER, CONTI and EXIT. Leave the H
     * release type, timing table and menu drive untouched. RC1.7 timed
     * out at step 8 of the ServoNoDelay continuation on the second shot. */
    case 0xe0eaa30c:{
        uint32_t s=(uint32_t)f->x[0];
        if(phase||(uint32_t)f->x[1]||!dgo.enabled||!prepared())return 0;
        if(s!=2&&s!=5&&s!=8&&s!=11)return 0;
        up p=Q(PO_ROOT);
        if(use_dgo_h(p)&&W(p+1676)==2)
            f->x[0]=s+1; /* FW1.3.2 companion LvNormal sequence */
        return 0;
    }
    case 0xe0ea5ad0:return phase?0:first_release(f);
    case 0xe0ea2e64:if(!phase)release_sample(f);return 0;
    case 0xe0ea81f4:return phase?0:pace_next(f);
    case 0xe0e79030:if(phase==0){if(eligible())po_overlay(1);else disarm();dgo.po_calls++;}return 0;
    case 0xe0e7ac60:
        if(phase==0){if(eligible()){po_overlay(1);ae_overlay(1);}else disarm();
            if(Q(PO_ROOT))FN(0xe0e79030,up(*)(up,up,up,up,up,up,up,up))(0,0,0,0,0,0,0,0);
            dgo.flow_calls++;}
        return 0;
    case 0xe0f7c840:
        if(phase==0)enter_ae();
        else if(phase==2)ae_after();
        return 0;
    case 0xe05a9120:return phase==0?keep_raw_quality(f):0;
    case 0xe0e63550:return phase==0?codec_params(f):0;
    case 0xe0e580e0:return phase==0?encode_done(f):0;
    case 0xe12f8740:if(phase==0)color_black(f);return 0;
    case 0xe0e63600:return phase==0?start_codec(f):0;
    case 0xe05afc24:if(phase==0)develop_cleanup(f);return 0;
    default:return 0;
    }
}

/* ---------- boot publication (inside V7.0's IRQ-excluded install call) ---------- */
typedef struct {uint64_t block,slot,old_desc,new_table;uint32_t old_hash,hashes[3];} Root;
static uint32_t fnv(const volatile uint32_t *p,uint32_t n){
    uint32_t h=2166136261u;for(uint32_t i=0;i<n/4;i++)h=(h^p[i])*16777619u;return h;
}
#define E04_SLOT 0xdffc7810ull
#define E04_BLOCK 0xe0400000ull
#define E04_DESC 0xe0400701ull
static void bbm_install(volatile uint64_t *slot,uint64_t desc){
    uint64_t daif;
    __asm__ volatile("mrs %0,daif\n msr daifset,#0xf":"=r"(daif)::"memory");
    *slot=0;
    __asm__ volatile("dc civac,%0\n dsb sy\n dsb ishst\n tlbi vmalle1is\n dsb ish\n isb"::"r"(slot):"memory");
    *slot=desc;
    __asm__ volatile("dc civac,%0\n dsb sy\n dsb ishst\n tlbi vmalle1is\n dsb ish\n isb\n ic ialluis\n dsb ish\n isb"::"r"(slot):"memory");
    __asm__ volatile("msr daif,%0"::"r"(daif):"memory");
}
void dgo_publish(uint32_t on){
    if(!on||dgo.publish_calls++)return;
    dgo.magic=DGO_MAGIC;dgo.abi=DGO_ABI;dgo.phase=1;
    Root *roots=(Root *)0x772ad0;
    uint32_t raw=(W(0x793008)>>1)&3;
    volatile uint64_t *slot=(volatile uint64_t *)E04_SLOT;
    uint64_t old=*slot;dgo.e04_desc_lo=(uint32_t)old;dgo.e04_desc_hi=(uint32_t)(old>>32);
    if(old!=E04_DESC){dgo.publish_rc=1;dgo.error=1;return;}
    volatile uint64_t *table=(volatile uint64_t *)DGO_E04_TABLE;
    for(uint32_t i=0;i<512;i++)table[i]=(E04_BLOCK+4096ull*i)|0x703;
    uint32_t touched=0,pages=0;
    for(uint32_t i=0;i<DGO_PAGE_COUNT;i++){
        const DgoPage *pg=&dgo_pages[i];
        volatile uint64_t *leaf;up src;
        if(pg->root==0xff){leaf=&table[(pg->va&0x1fffff)>>12];src=pg->va;}
        else{Root *r=&roots[pg->root];
            if(r->block!=(pg->va&~0x1fffffull)){dgo.publish_rc=2;dgo.error=2;return;}
            leaf=(volatile uint64_t *)(r->new_table+((pg->va&0x1fffff)>>12)*8);
            src=(up)(*leaf&0xfffffffff000ull);touched|=1u<<pg->root;}
        volatile uint64_t *dst=(volatile uint64_t *)pg->pa;
        for(uint32_t j=0;j<512;j++)dst[j]=((volatile uint64_t *)src)[j];
        for(uint32_t j=0;j<DGO_PATCH_COUNT;j++)if((dgo_patches[j].va&~4095ull)==pg->va){
            volatile uint32_t *p=(volatile uint32_t *)(pg->pa+(dgo_patches[j].va&4095));
            if(p[0]!=dgo_patches[j].expect){dgo.publish_rc=3;dgo.error=3;return;}
            p[0]=0x58000050;p[1]=0xd61f0200;*(volatile uint64_t *)(p+2)=dgo_patches[j].target;
        }
        *leaf=pg->pa|0x703;
        clean_lines(pg->pa,4096);clean_lines((up)leaf,8);pages++;
    }
    for(uint32_t i=0;i<12;i++)if(touched&(1u<<i))
        roots[i].hashes[raw]=fnv((const volatile uint32_t *)(up)roots[i].new_table,4096);
    clean_lines((up)table,4096);
    bbm_install(slot,(uint64_t)DGO_E04_TABLE|3);
    dgo.publish_pages=pages;dgo.publish_rc=0x900d;dgo.installed=1;dgo.phase=2;
}

/* ---------- MAP_MULTISHOT keeper: one task, 200 ms cadence, no capture waits ---------- */
static int idle_state(uint32_t s){return s==3||s==4||s==5||s==12||s==13||s==14;}
static int scheduler_idle(up owner,up object){
    return obj(owner,0x2b8)&&obj(object,56)&&Q(owner+8)==object&&
        Q(object)==0xe2d470f0&&Q(object+8)==0xe2d2ab38&&!Q(object+16)&&
        Q(object+24)==0xe054f970&&Q(object+32)==0xe1a49740&&
        W(object+40)==94&&W(object+44)==37&&idle_state(W(object+48));
}
static uint32_t map_guard(void){
    up po=Q(PO_ROOT),ae=Q(AE_ROOT),map=Q(MAP_ROOT),dcs=Q(DCS_ROOT);uint32_t g=0;
    /* Allow the first allocation while returning from MENU, even before
     * native AE has run. Only its normal callback can arm the exposure. */
    if(shooting_guard(1,0)||photo_busy())g|=512;
    if(W(0x27b3c0)!=1||!Q(0x27bce8)||!Q(0x255650))g|=2;
    if(!obj(po,PO_BYTES)||!obj(ae,AE_BYTES))g|=4;
    else if(W(po+1712)||W(ae+1828)||W(ae+4)>3||W(po+8)!=W(ae+4))g|=16;
    if(!scheduler_idle(Q(0x28f810),Q(0x28f818))||Q(0x22a938))g|=8;
    if(W(0x290790)!=4)g|=32;
    if(W(0x290794)||W(0x2f5c80))g|=64;
    if(!obj(map,32)||Q(map+24))g|=128;
    if(!obj(dcs,DCS_BYTES))g|=256;
    if(W(0xe7ff802c)!=0xffffffffu)g|=1024;
    return g;
}
static uint32_t map_change(uint32_t target){
    up sem=FN(0xe144dcfc,up(*)(const char *,uint32_t))("DgoMap",0);
    if(!sem||(sem&1))return 5;
    up pk=FN(0xe0ef5760,up(*)(uint32_t,up,uint32_t))(target,sem,0);
    if(!pk)return 6;
    uint32_t rc=FN(0xe0ef3820,uint32_t(*)(uint32_t,uint32_t,up,uint32_t))(2,11,pk,0);
    if(rc&1)return 9;
    rc=FN(0xe144dfe4,uint32_t(*)(up,uint32_t))(sem,2000);
    if(rc&1)return 7;      /* packet may still reference the semaphore: keep it */
    for(uint32_t i=0;i<100;i++){
        up m=Q(MAP_ROOT);
        if(obj(m,32)&&W(m)==target&&!Q(m+24)){FN(0xe144de6c,up(*)(up))(sem);return 0;}
        FN(0xe144ea38,void(*)(uint32_t))(10);
    }
    return 8;
}
/* RC2.1 retains the RAM receipt, with no automatic sampling or card dump. */
static void map_worker(void *unused){
    (void)unused;
    for(;;){
        service_codec();
        if(has_queue())continue; /* another frame is already ready */
        if(dgo.installed==1&&requested()&&prepared()){
            up m=Q(MAP_ROOT);dgo.map_cur=obj(m,32)?W(m):0xffffffffu;dgo.map_checks++;
            if(dgo.map_cur!=1){
                uint32_t g=map_guard();dgo.map_ready_guard=g;
                if(!g){dgo.map_requests++;dgo.map_last_rc=map_change(1);
                    if(dgo.map_last_rc)dgo.map_err++;else dgo.map_ok++;}
            }
        }
        FN(0xe144ea38,void(*)(uint32_t))(200);
    }
}

/* ---------- switch on the card ---------- */
#define DGO_CFG "A:/PHOTO_LUT/DGORAW.CFG"
typedef struct {char magic[8];uint32_t version,value,reserved,crc;} DgoCfg;
_Static_assert(sizeof(DgoCfg)==24,"DGO CFG format");
static const char cfg_magic[8]={'R','5','2','D','G','O','1',0};
static int cfg_valid(const DgoCfg *c){
    for(uint32_t i=0;i<8;i++)if(c->magic[i]!=cfg_magic[i])return 0;
    return c->version==1&&c->value<=1&&c->crc==photo_card_crc(c,sizeof(*c)-4);
}
/* Called only on the card service thread, never from a GUI or shooting
 * callback. A failed attempt is latched until the next explicit On. */
static void prepare_table(void){
    if(!requested()||prepared()||dgo.load_error)return;
    if(dgo.installed!=1||dgo.map_task!=1){dgo.load_error=4;return;}
    dgo.load_calls++;
    fusion_boot(&dgo.fusion);
    if(!dgo.fusion.ready){dgo.load_error=dgo.fusion.reason;return;}
    __atomic_store_n(&dgo.prepared,1,__ATOMIC_RELEASE);
}
void dgo_boot_files(void){
    DgoCfg c;
    uint32_t v=0;
    if(photo_card_load(DGO_CFG,&c,sizeof(c))&&cfg_valid(&c))v=c.value;
    dgo.saved=v;
    dgo.load_error=dgo.cfg_error=0;
    __atomic_store_n(&dgo.pending,v,__ATOMIC_RELEASE);
    dgo.codec_calls=dgo.last_dgo_call=dgo.mode_base=0;
    if(dgo.installed==1&&!dgo.map_task){
        up t=FN(0xe144eca0,up(*)(const char *,uint32_t,uint32_t,void *,up))("DgoMap",0x1e,0x2000,map_worker,0);
        dgo.map_task=(t&&!(t&1))?1:2;
    }
    prepare_table();
    dgo.enabled=v&&prepared();
}
void dgo_storage_tick(void){
    if(requested()&&!prepared()&&!dgo.load_error){
        if(photo_busy())return;
        prepare_table();
    }
    /* Re-read after I/O. Off during the first load retains the table, but
     * never writes a stale On or reactivates the shooting overlays. */
    uint32_t want=requested();
    if((want&&!prepared())||want==dgo.saved||dgo.cfg_error)return;
    DgoCfg c;
    for(uint32_t i=0;i<8;i++)c.magic[i]=cfg_magic[i];
    c.version=1;c.value=want;c.reserved=0;c.crc=photo_card_crc(&c,sizeof(c)-4);
    if(photo_card_save(DGO_CFG,&c,sizeof(c)))dgo.saved=c.value;
    else{dgo.saved=2;dgo.cfg_error=1;}
}

/* The menu reports the requested switch, preparation and last-shot outcome
 * separately. The status label is sampled at the normal option lookup. */
#define OPT(i,s) {i,0,s,0,0}
static const LutOption plain[]={OPT(0,"Off"),OPT(1,"On")};
static const LutOption mixed[]={OPT(0,"Off"),OPT(1,"On (fused)")};
static const LutOption bypass[]={OPT(0,"Off"),OPT(1,"On (bypass)")};
static const LutOption failed[]={OPT(0,"Off"),OPT(1,"Check DGO table")};
static const LutOption unavailable[]={OPT(0,"Off"),OPT(1,"DGO unavailable")};
static const LutOption loading[]={OPT(0,"Off"),OPT(1,"Loading...")};
static const LutOption waiting[]={OPT(0,"Off (wait)"),OPT(1,"On (wait)")};
static const LutOption unsaved[]={OPT(0,"Off (unsaved)"),OPT(1,"On (unsaved)")};
uint32_t dgo_menu_selected(void){return requested();}
int dgo_menu_change(uint32_t value){
    if(value>1)return 0;
    /* Include an early ordinary shot during first load in the status. */
    if(value&&!requested())dgo.mode_base=dgo.codec_calls;
    if(value)dgo.load_error=0;
    dgo.cfg_error=0;
    __atomic_store_n(&dgo.pending,value,__ATOMIC_RELEASE);
    return 1;
}
const LutOption *dgo_menu_options(uint32_t *count){
    *count=2;
    uint32_t want=requested();
    if(want&&dgo.load_error)return dgo.load_error==4?unavailable:failed;
    if(dgo.cfg_error)return unsaved;
    if(want&&!prepared())return loading;
    if(want!=dgo.enabled)return waiting;
    if(!want)return plain;
    if(dgo.guard&MODE_GUARD)return bypass;
    if(dgo.codec_calls!=dgo.mode_base&&!encoding()){
        const DgoFrame *last=&frames[last_slot];
        if(dgo.codec_calls!=dgo.last_dgo_call)return bypass;
        if(!!(last->quality&FORMAT_APSC)==live_crop())return last->fused?mixed:bypass;
    }
    if(!dcs_owner||!map_is_multishot())return waiting;
    return plain;
}
