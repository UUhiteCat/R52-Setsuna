/* RC2.18, FW1.3.2 Main. Local task-owned receipts only.
 * The executed EVF path has its own request and event machinery.
 * Only drop a redundant transition back to state 1 in the second pass. */
#include <stdint.h>
typedef uintptr_t up;
typedef struct {
    uint32_t repeats, preserved, other, last_kind;
    uint32_t first_defers, retries, ready, expired;
    uint32_t last_missing, before_copy, after_copy, last_class;
} Incident;
extern volatile Incident incident;
#define W(a) (*(const volatile uint32_t *)(up)(a))
#define B(a) (*(const volatile uint8_t *)(up)(a))
#define Q(a) (*(const volatile up *)(up)(a))
extern const volatile up dcs_owner,ap_owner,saved_ae,saved_po;
extern const volatile uint32_t dgo[];
/* Caller has checked IMG+14=0, context+E8=2 and IMG+84=1.
 * Use the exact job that the scheduler just resolved to this IMG.
 * No inference from drive/menu, and no delayed reference to the job. */
int preserve_request(up job){
    if(dgo[5]!=1 || !dgo[2] || !job)return 0;
    incident.repeats++;
    up c=((up(*)(up))(up)0xe05b13e0)(job);
    if(c<0x101000 || c>0xffffffffull-10088 || (c&3) || c==Q(0x22a1f0)){
        incident.other++;incident.last_kind=0xffffffff;return 0;
    }
    unsigned type=B(c+0x8d4),save=B(c+0x8d7);
    incident.last_kind=type|(save<<8);
    if(type!=2 || save!=1 || W(c-0xf00+0x238+0x44)==1){
        incident.other++;return 0;
    }
    incident.preserved++;return 1;
}
/* Only reached after the normal RC2.17 shooting, map and ISO gates.
 * Read the real AE publication. No synthetic AE callback or gain. */
static unsigned missing(void){
    up d=Q(0x22a1f0),a=Q(0x2af220),p=Q(0x291618),ap=Q(0x2b0ca8);
    unsigned bad=0;
    if(!d || d!=dcs_owner || B(d+0x8d4)!=2)bad|=1;
    if(!a || a!=saved_ae)bad|=2;
    if(!p || p!=saved_po)bad|=4;
    if(!ap || ap!=ap_owner)bad|=8;
    incident.last_missing=bad;
    return bad;
}
extern volatile uint32_t drain_files;
int first_needs_ae(void){
    if(!missing())return 0;
    /* Initial capacity was OK. The timer still rechecks the native pool. */
    drain_files=0;
    incident.first_defers++;
    return 1;
}
/* Existing slot 11, original pressure wait and cancellation take priority.
 * Elapsed value is relative to this press. No timer of our own. */
int ae_retry(uint64_t elapsed){
    incident.retries++;
    if(!missing()){incident.ready++;return 1;}
    if(elapsed>=240000u){incident.expired++;return -1;}
    return 0;
}
