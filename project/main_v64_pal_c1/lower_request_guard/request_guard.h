#ifndef S16_REQUEST_GUARD_H
#define S16_REQUEST_GUARD_H
#include <stdint.h>
#include <stddef.h>
#define S16_GUARD_MAGIC 0x47363153u
#define S16_GUARD_VERSION 4u
enum { S16_ENTRY_PREPARE=1, S16_ENTRY_RESET=2 };
enum {
 S16_REASON_NONE=0,
 S16_REASON_NULL_REQUEST=1,
 S16_REASON_CAP54_KIND=2,
 S16_REASON_CAP54_RATE=3,
 S16_REASON_OTHER_RAW_CAP=4
};
enum { S16_STATUS_CHECK=0x4348454bu, S16_STATUS_PASS=0x50415353u,
       S16_STATUS_STOP=0x53544f50u };
struct s16_guard_state {
 uint32_t magic,version,bytes,status;
 uint32_t prepare_seen,reset_seen,prepare_pass,reset_pass;
 uint32_t failures,reason,entry,kind;
 uint32_t cap,rate,reserved0,reserved1;
 uint64_t request,original_sp,caller_lr,original_nzcv;
};
_Static_assert(sizeof(struct s16_guard_state)==96,"fixed diagnostic layout");
_Static_assert(sizeof(struct s16_guard_state)<=256,"state exceeds reserved page prefix");
extern volatile struct s16_guard_state s16_guard_state;
void s16_request_guard(const void *request,uint32_t entry,
                      uint64_t original_sp,uint64_t caller_lr,uint64_t nzcv);
__attribute__((noreturn)) void s16_guard_fail_stop(void);
#endif
