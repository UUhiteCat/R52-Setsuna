#ifndef S16_PRIVATE_EVA_FIX_H
#define S16_PRIVATE_EVA_FIX_H
#include <stdint.h>
#include <stddef.h>
enum { EVA_FIX_BYPASS=0, EVA_FIX_PRIVATE_READY=1, EVA_FIX_REJECT=2 };
enum { EVA_FIX_MAGIC=0x45564658u, EVA_FIX_RECIPE=0x53313602u };
typedef struct {
 uint32_t magic,recipe,calls,init_calls,reparam_calls,applied,bypassed,rejected;
 uint32_t last_kind,last_status,last_reason,last_cap,last_pprch,reserved;
 uint64_t last_frame,last_job;
 uint16_t original[8],private_geometry[8];
} EvaFixStatus;
extern volatile EvaFixStatus s16_eva_fix_status;
/* Called only inside the existing all-register observer frame.
 * Original geometry is never modified. The private output must be a distinct,
 * 16-byte aligned 16B slot that stays live across the complete native call.
 * READY -> replace native x1 with private_output. REJECT -> record an explicit
 * rejected fix decision and retain the original native parameter/continuation;
 * this does not claim compatibility or suppress any original native assertion.
 */
uint32_t s16_eva_geometry_prepare(uint32_t kind,uintptr_t frame,
 const uint16_t *original,uint16_t *private_output);
/* Exact local result: low32 decision, high32 reason. No shared-state read is
 * needed by the observer's decision packet. Same four argument registers. */
uint64_t s16_eva_geometry_prepare_ex(uint32_t kind,uintptr_t frame,
 const uint16_t *original,uint16_t *private_output);
#endif
