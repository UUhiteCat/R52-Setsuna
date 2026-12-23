#ifndef OG60_TIMING_PUBLISHER_H
#define OG60_TIMING_PUBLISHER_H
#include <stdint.h>

#define OG60_TIMING_STATE_ADDRESS 0x7d5900ull
#define OG60_TIMING_STATE_BYTES 512u
#define OG60_TIMING_A_SHADOW 0x7d6000ull
#define OG60_RADON_TIMING_ENTRY 0x7d7900ull
#define OG60_RADON_TIMING_CODE_LIMIT 0x700u
#define OG60_TIMING_MAGIC 0x36544d47u

/* RAM status only. Parent must initialize all512B to zero before either call.
 * main_status/radon_status:0 unused,1 busy,2 done,3 rejected,4 rolled back,
 * 5 rollback incomplete. A successful Radon repeat returns without RAM writes.
 * main_reason:1 core,2 translation tree,3 source,4 verify,5 prior/ownership.
 * radon_reason:1 Main,2 K1,3 mapping,4 sensor-map,5 rate0,6 rate2,7 readback.
 */
typedef struct {
    uint32_t magic, version, main_status, main_reason;
    uint32_t radon_status, radon_reason, main_writes, radon_writes;
    uint64_t leaf_before, leaf_after, par_read, par_write;
    uint32_t main_before[8], main_after[8], radon_before[8], radon_after[8];
    uint32_t rollback_mask, bad_index, bad_before, bad_expected;
    uint8_t reserved[304];
} Og60TimingState;
_Static_assert(sizeof(Og60TimingState)==512,"timing diagnostic allocation");

/* Boot call after frozen successful S16core. Return1 only on complete success.
 * Parent MUST fail-stop when this returns0; no rate0 path may continue then. */
uint32_t og60_timing_publish(void);
/* Fixed AAPCS64 entry7D7800. Call only AFTER rawog_radon_sync_once from the
 * existing runtime cap54 hook. Any rejection enters a named WFE fail-stop. */
void og60_radon_timing_sync_once(void);
__attribute__((noreturn)) void og60_timing_failstop(void);
#endif
