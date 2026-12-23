#ifndef HQ60_NATIVE_GUARD_111_H
#define HQ60_NATIVE_GUARD_111_H
#include "hq60_service.h"
enum {HQ60_NGUI_IDLE=0,HQ60_NGUI_REQUESTED=1,HQ60_NGUI_HELD=2,HQ60_NGUI_RELEASE=3,HQ60_NGUI_ISSUED=4,HQ60_NGUI_CONFLICT=5};
typedef struct {uintptr_t address;uint64_t expected;} HQ60NativeCheck;
/* Final paired-build descriptor checks: the previouseight plus the new
 * E1000000 FIO shadow root, optionally further explicitowned mappings. */
typedef struct {const HQ60NativeCheck *checks;uint32_t count;} HQ60NativeStartupSpec;
typedef struct {
 uint32_t late_entered,want,value,revision,phase,issued,errors,fs_probes,fs_valid;
 HQ60ImageRegion region;HQ60ImageControl loaded;uint32_t loaded_valid;
 HQ60NativeCheck startup_checks[22];uint32_t startup_check_count;uint8_t loaded_bytes[32];
} HQ60Native111;
/* FW111 and the paired Main boot-control publisher addresses only.
 * Called in the exercised late callback AFTER original E1442AF0 returns.
 * Prepares actual native FIO owner + GUI guard provider; does not start task.
 * Pass9..12 final descriptor checks. A second prepare is rejected. */
int hq60_native111_prepare(HQ60Native111 *,HQ60Service *,const HQ60ImageRegion *,const uint8_t loaded_record[32],const HQ60NativeStartupSpec *);
/* Hook E06AC1E8 at nonempty GuiMainTask message boundary, always CONTINUE.
 * Also called directly from own GUI confirmation. No file IO/sleep/reset here. */
void hq60_native111_gui_pump(void);
/* New prerequisite hook: original StorageFrontChip FIO init AFTER_RETURN.
 * Publishes only after all init registrations returned and four objects exist. */
void hq60_native111_fio_init_done(void);
uint32_t hq60_native111_fio_ready(void);
int hq60_native111_not_recording(void);
uintptr_t hq60_native111_idle_acquire(void *,uint32_t,uint32_t);
int hq60_native111_idle_validate(void *,uintptr_t);
void hq60_native111_idle_release(void *,uintptr_t);
int hq60_native111_reboot(void *,uint32_t);
#endif
