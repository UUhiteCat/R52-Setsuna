/* EOS R5 Mark II FW 1.3.2. Read only consumer RAM. No property calls.
 * Both an entering and a departing H+ can have (AE, PO, effective, DCS)
 * = (18,4,8,4). Never infer the direction from that tuple alone. */
#include <stdint.h>
#define WORD(x) (*(const volatile uint32_t *)(uintptr_t)(x))
#define PTR(x) (*(const volatile uintptr_t *)(uintptr_t)(x))
#define HPLUS 18u
#define REJECT (8ull<<32)
enum { NORMAL, HPLUS_SEEN, NO_HISTORY, SOURCE_UNAVAILABLE, REQUEST_UNSUPPORTED,
       DISPLAY_DISAGREES, EFFECTIVE_DISAGREES, RECORD_DISAGREES, RECOVERED };
typedef struct {
    uint32_t history,decision,drives,source;
} DriveTrace;
extern DriveTrace drive_trace;
static uint32_t get(const uint32_t *p){return __atomic_load_n(p,__ATOMIC_RELAXED);}
static void set(uint32_t *p,uint32_t v){__atomic_store_n(p,v,__ATOMIC_RELAXED);}
static int supported(uint32_t d){return d==0||d==4||d==5;}
/* Same source as the live drive icon: E07B7CD0(0x183) -> E07B5740,
 * E07B673C returns the current base + 0x6a8. Do not use a frozen panel. */
static uint32_t icon(void){
    return WORD(0x25f760)&&WORD(0x260708) ? WORD(0x25fe10) : UINT32_MAX;
}
static int effective_ok(uint32_t po,uint32_t eff){
    return po==eff||(po==4&&eff==8);
}
/* Low word = drive_out, upper word = extra rejection bits in shooting_guard.
 * PO & AE are range-checked before this block. The inherited DCS/HDR, mode,
 * shutter, busy, dual-pixel, ISO and photo-quality checks still follow it. */
uint64_t resolve_drive(uintptr_t p,uintptr_t a){
    const uint32_t ae=WORD(a+12),po=WORD(p+24);
    const uint32_t drive=po?po:ae;
    DriveTrace *v=&drive_trace;
    uint32_t seen=get(&v->history);
    if(ae!=HPLUS){
        if(seen)set(&v->history,0);
        if(get(&v->decision)!=NORMAL)set(&v->decision,NORMAL);
        if(!supported(ae)||!supported(po))return REJECT|drive;
        /* A real H+ selection must veto rearming even when the consumers
           still contain the previous H/L/single request. */
        const uint32_t ui=icon(),eff=WORD(p+20);
        if((ui!=UINT32_MAX&&!supported(ui))||eff==HPLUS||eff==1u)return REJECT|drive;
        return drive;
    }
    uint32_t ui=icon(),eff=WORD(p+20);
    uintptr_t d=PTR(0x22a1f0);
    uint32_t dc=(d>=0x100000u && d<=0x44000000u-10088u && !(d&3))?WORD(d+8):UINT32_MAX;
    uint32_t reason;
    if(po==HPLUS){
        /* Seeing AE and the actual request agree on H+ establishes direction.
           The history ends at the first non-H+ AE sample, not after a delay. */
        if(!seen)set(&v->history,1);
        reason=HPLUS_SEEN;
    }else if(!seen)reason=NO_HISTORY;
    else if(ui==UINT32_MAX)reason=SOURCE_UNAVAILABLE;
    else if(!supported(po))reason=REQUEST_UNSUPPORTED;
    else if(ui!=po)reason=DISPLAY_DISAGREES;
    else if(!effective_ok(po,eff))reason=EFFECTIVE_DISAGREES;
    else if(dc!=po)reason=RECORD_DISAGREES;
    else reason=RECOVERED;
    /* A diagnostic sample of the last AE=18 decision, never a live setting. */
    set(&v->drives,(ae&255)|((po&255)<<8)|((eff&255)<<16)|(dc<<24));
    set(&v->source,ui);
    set(&v->decision,reason);
    /* In particular single is zero. The old po ? po : ae would misclassify
       a recovered single as a burst and arm the continuation timer. */
    return reason==RECOVERED ? po : REJECT|drive;
}
