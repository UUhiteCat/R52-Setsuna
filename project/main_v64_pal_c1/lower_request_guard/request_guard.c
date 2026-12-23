#include "request_guard.h"
volatile struct s16_guard_state s16_guard_state
 __attribute__((section(".s16.guard.state"),used));

/* Bytewise access adds no alignment/range restriction to the native request.
 * Beyond null, pointer accessibility remains a native ABI precondition.
 */
static uint32_t le32(const unsigned char *p) {
 return (uint32_t)p[0]|((uint32_t)p[1]<<8)|
        ((uint32_t)p[2]<<16)|((uint32_t)p[3]<<24);
}
void s16_request_guard(const void *request,uint32_t entry,
                      uint64_t original_sp,uint64_t caller_lr,uint64_t nzcv) {
 volatile struct s16_guard_state *s=&s16_guard_state;
 s->magic=S16_GUARD_MAGIC;s->version=S16_GUARD_VERSION;
 s->bytes=sizeof(*s);s->status=S16_STATUS_CHECK;
 s->request=(uintptr_t)request;s->original_sp=original_sp;
 s->caller_lr=caller_lr;s->original_nzcv=nzcv;s->entry=entry;
 if (entry==S16_ENTRY_PREPARE) s->prepare_seen++;
 else s->reset_seen++;
 uint32_t reason=S16_REASON_NONE;
 uint32_t kind=0xffffffffu,cap=0xffffffffu,rate=0xffffffffu;
 if (!request) reason=S16_REASON_NULL_REQUEST;
 else {
  const unsigned char *p=(const unsigned char *)request;
  kind=le32(p);cap=le32(p+0xe0);rate=le32(p+0xe4);
  if (cap==54u) {
   if (kind!=0u) reason=S16_REASON_CAP54_KIND;
   else if (rate >= 32u || !(0x21fu & (1u << rate))) reason=S16_REASON_CAP54_RATE;
  }
  /* Only cap54 belongs to this vertical-RAW timing adaptation. Capture55
   * is also the native HQ oversampling mode; cap55/56 and other native
   * requests must retain native Prepare/Reset, including old requests
   * still completing during a main-format change. No global UI state. */
 }
 s->kind=kind;s->cap=cap;s->rate=rate;s->reason=reason;
 s->reserved0=0x21fu; /* Native rate indices0,1,2,4,9. */
 if (reason) {
  s->failures++;s->status=S16_STATUS_STOP;
  s16_guard_fail_stop();
 }
 /* The fixed helper is checked before each added-rate
  * native Prepare/Reset to synchronize the selected timing columns. */
 if (cap==54u && rate!=2u) ((void (*)(void))(uintptr_t)0x7d7900u)();
 if (entry==S16_ENTRY_PREPARE) s->prepare_pass++;
 else s->reset_pass++;
 s->status=S16_STATUS_PASS;
}

/* Export offsets in the actual target ELF; no host struct-layout assumption. */
const uint32_t s16_guard_layout[] __attribute__((used))={
 sizeof(struct s16_guard_state),
 offsetof(struct s16_guard_state,status),offsetof(struct s16_guard_state,reason),
 offsetof(struct s16_guard_state,entry),offsetof(struct s16_guard_state,kind),
 offsetof(struct s16_guard_state,cap),offsetof(struct s16_guard_state,rate),
 offsetof(struct s16_guard_state,request),offsetof(struct s16_guard_state,original_sp),
 offsetof(struct s16_guard_state,caller_lr),offsetof(struct s16_guard_state,original_nzcv)
};
