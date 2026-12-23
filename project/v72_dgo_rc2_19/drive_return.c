/* FW 1.3.2. Only PhotoOperator may ask for the stock drive calculation.
 * The live guard, including its H+ and output checks, stays authoritative. */
#include <stdint.h>
typedef uintptr_t up;
#define WORD(a) (*(const volatile uint32_t *)(up)(a))
#define PTR(a) (*(const volatile up *)(up)(a))
enum { PLUS=18, DRIVE=8, PRESSURE=1024, HOLD=0x80000000u };
typedef struct {
    uint32_t witnessed;
    uint32_t checks, refreshes, reconciled, late_record, unchanged;
    uint32_t before, source, guard_in, after, guard_out, reason;
} DriveReturn;
extern DriveReturn return_state;
extern const volatile uint32_t drive_trace[], dgo[];
extern volatile uint32_t drain_files;
extern uint64_t resolve_drive(up,up);
extern uint32_t shooting_guard(int,uint32_t *);
static int supported(uint32_t d){return d==0 || d==4 || d==5;}
static uint32_t source(void){
    return WORD(0x25f760)&&WORD(0x260708) ? WORD(0x25fe10) : UINT32_MAX;
}
static int valid(up p,uint32_t size){
    return p>=0x100000 && p<=0x44000000u-size && !(p&3);
}
static uint32_t seen(void){return __atomic_load_n(&return_state.witnessed,__ATOMIC_RELAXED);}
/* AE may already be back at H on the first press. Remember the confirmed
 * H+ selection independently of the AE=18 witness in RC2.17. No timer. */
__attribute__((section(".observe"))) uint64_t observe_drive(up p,up a){
    uint32_t request=WORD(p+24),active=WORD(p+20);
    if(request==PLUS && active==PLUS){
        if(!seen() && source()==PLUS)__atomic_store_n(&return_state.witnessed,1,__ATOMIC_RELAXED);
    }else if(active!=PLUS && seen()){
        up d=PTR(0x22a1f0);
        if(valid(d,10088) && WORD(d+8)==request)
            __atomic_store_n(&return_state.witnessed,0,__ATOMIC_RELAXED);
    }
    return resolve_drive(p,a);
}
static uint32_t packed(up a,up p,up d){
    return (WORD(a+12)&255)|((WORD(p+24)&255)<<8)|((WORD(p+20)&255)<<16)|(WORD(d+8)<<24);
}
uint32_t return_guard(int for_map,uint32_t *out){
    uint32_t g=shooting_guard(for_map,out);
    /* out is non-null at initial slot 12. The existing slot 11 retry passes
     * null. A pending DCS may borrow only one iteration of the native timer. */
    if((g&~PRESSURE)!=DRIVE || !seen())return g;
    up p=PTR(0x291618),a=PTR(0x2af220),d=PTR(0x22a1f0);
    if(!valid(p,8576)||!valid(a,1876)||!valid(d,10088))return g;
    uint32_t po=WORD(p+24),ae=WORD(a+12),dc=WORD(d+8),ui=source();
    if(!supported(po)||po!=ui || (!supported(ae)&&ae!=PLUS))return g;
    if(ae==PLUS&&!drive_trace[0])return g;
    /* The native special-sequence branch can choose a self timer. It
       must never be entered by this helper. Keep the normal ISO veto. */
    if(WORD(p+0x7c)==12 || (dgo[10]&2048))return g;
    volatile DriveReturn *s=&return_state;
    s->checks++;s->before=packed(a,p,d);s->source=ui;s->guard_in=g;
    s->after=s->before;s->guard_out=g;
    if(dc!=po){
        s->reason=1;
        up map=PTR(0x292fa0);
        if(out && (dc==PLUS||supported(dc)) && valid(map,32) && WORD(map)==1 && !PTR(map+24)){
            s->late_record++;
            if(!(g&PRESSURE))drain_files=0;
            return HOLD|g;
        }
        return g;
    }
    if(WORD(p+20)!=PLUS){s->reason=2;return g;}
    /* The same PhotoOperator routine that publishes +20 and picks the
       timing table. No drive or DCS stores and no synthetic AE results. */
    s->refreshes++;
    ((void(*)(void))(up)0xe0e7a3d0)();
    uint32_t next=shooting_guard(for_map,out);
    s->guard_out=next;
    if(PTR(0x291618)!=p||PTR(0x2af220)!=a||PTR(0x22a1f0)!=d){
        s->unchanged++;s->reason=3;return next|DRIVE;
    }
    s->after=packed(a,p,d);
    uint32_t actual=WORD(p+20);
    if((next&~PRESSURE)||WORD(p+24)!=po||WORD(d+8)!=po||source()!=po||
       !(actual==po||(po==4&&actual==8))){
        s->unchanged++;s->reason=4;return next|DRIVE;
    }
    s->reconciled++;s->reason=5;
    return next;
}
