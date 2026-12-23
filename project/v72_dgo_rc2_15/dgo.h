#ifndef R52_DGO_H
#define R52_DGO_H
#include <stdint.h>
#include "lut.h"
#include "fusion.h"
/* V7.2 photo DGO RAW, mechanical/EFCS single or continuous, RC1.19: existing single-file handoff, with
 * calibrated fusion on the existing DgoMap worker. Volatile RAM state only; the user switch
 * is stored on the card (A:/PHOTO_LUT/DGORAW.CFG) and applies during this boot. */
#define DGO_MAGIC 0x32474452u   /* "RDG2" */
#define DGO_ABI 18u
typedef struct {
    uint32_t magic,abi,enabled,pending,saved,installed,error,phase;
    /* eligibility and overlays */
    uint32_t eligible_calls,eligible_ok,guard,po_on,ae_on,ae_after,flow_calls,po_calls;
    int32_t hi_sv,width,lo_sv;uint32_t dcs_set;
    uint32_t dcs_restore,quality_seen,quality_kept,quality_slots;
    /* job accounting */
    uint32_t units_calls,units_adjusted,units_reason,units_native;
    /* encoder hand-off */
    uint32_t codec_calls,codec_dgo,codec_reason,codec_swapped;
    uint64_t last_job,last_h,last_l,last_tw;
    /* memory map */
    uint32_t map_task,map_requests,map_ok,map_err,map_cur,map_ready_guard,map_checks,map_last_rc;
    /* boot publication */
    uint32_t publish_calls,publish_rc,publish_pages,e04_desc_lo,e04_desc_hi,quality_refused,param_calls,param_cleared;
    uint32_t class_before,class_after; /* Sub stage selector, Main tail unchanged. */
    uint32_t cleanup_calls,cleanup_released,cleanup_reason,cleanup_before;
    uint64_t cleanup_handle;
    FusionState fusion;
    uint32_t color_seen,black_applied,input_gr,output_gr;
    uint32_t queued,worker_runs,post_ok,post_rc,queue_ms,direct_pass,first16_ms,half_ms;
    FusionTiming timing;
    uint32_t review_seen,review_applied,review_thirds,review_reason;
    uint32_t disarms,last_dgo_call;
    /* First 504 bytes use RC1 layout. prepared publishes the immutable table. */
    uint32_t prepared,load_calls,load_error,cfg_error;
    uint32_t live_on,live_off,mode_base,diag_mode;
    /* ABI15: cumulative release/overlap evidence, then latest per-slot
     * submitted jobs in slot order. Outcome 0 pending, 1 H, 2 L. */
    uint32_t limited,limit_last,peak_live,overlap_queued;
    uint32_t full,encoded,developed,overlap_running;
    uint64_t pair_job[2];
    uint32_t pair_result[2],pair_index[2];
    /* ABI16. First camera requests, not the later menu/USB state. */
    uint32_t first_codec_drive,first_codec_guard;
    uint32_t first_release_drive,first_release_prev,first_release_index,release_checks;
    /* ABI17. ABI15 limited/limit_last are retained, always zero. */
    uint32_t pauses,rechecks,resumed,cancelled;
    uint32_t timeouts,wait_ms,release_drive,release_shutter;
    /* ABI18. A first release can be a new single or a fresh burst. */
    uint32_t first_checks,first_pauses,first_rechecks,first_retry_ready;
    uint32_t first_aborts,first_timeouts,overlap_single,peak_pending;
    uint32_t raw_only,hdr_native,raw_pressure,record_pressure;
    uint64_t extra_job[4];
    uint32_t extra_result[4],extra_index[4];

} DgoState;
_Static_assert(sizeof(DgoState)==768,"DGO receipt ABI");
extern volatile DgoState dgo;
uint32_t dgo_dispatch(uint64_t site,uint32_t phase,NativeFrame *f);
void dgo_review(NativeFrame *);
void dgo_publish(uint32_t on);
void dgo_boot_files(void);
void dgo_storage_tick(void);
uint32_t dgo_choose_units(uint64_t work,uint32_t logical,uint64_t manager,uint32_t native_units);
/* menu */
uint32_t dgo_menu_selected(void);
int dgo_menu_change(uint32_t value);
const LutOption *dgo_menu_options(uint32_t *count);
#endif
