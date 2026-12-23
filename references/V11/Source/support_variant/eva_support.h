#ifndef S16_EVA_SUPPORT_H
#define S16_EVA_SUPPORT_H
#include <stdint.h>
typedef uint32_t (*EvaFeatureEnabled)(void);
typedef struct {
 uint32_t magic,recipe,stage,reason,published_mask,rollback_mask,install_calls,reserved;
 uint64_t feature,parent,old_leaf[3],after_leaf[3];
 uint32_t log_attempts,log_calls,log_rejects,log_last_reason;
 uint64_t log_config,log_ring;
} EvaSupportState;
extern volatile EvaSupportState eva_support_state;
/* Standard AAPCS64 C functions. Caller must preserve live caller-save GPR/SIMD.
 * No logger level/configuration changes. 1 means native logger was called;
 * it does not mean persistent error-save has already run. */
uint32_t eva_log_u32(uint32_t event,uint32_t group,uint32_t a,uint32_t b,uint32_t c,uint32_t d);
uint32_t eva_log_u64(uint32_t event,uint32_t group,uint64_t a,uint64_t b,uint64_t c,uint64_t d);
uint32_t eva_log_begin(uint32_t seq,uint32_t kind,uint32_t words);
uint32_t eva_log_end(uint32_t seq,uint32_t words,uint32_t fnv32);
/* Parent calls once after lowres install and before its own stage4.
 * Zero success; nonzero requires the parent's existing fail-stop. */
uint32_t s16_eva_observer_install(EvaFeatureEnabled enabled);
#endif
