#ifndef OGBOOT_NATIVE_GUARD_111_H
#define OGBOOT_NATIVE_GUARD_111_H
#include "ogboot_service.h"
enum {OGBOOT_NGUI_IDLE=0,OGBOOT_NGUI_REQUESTED=1,OGBOOT_NGUI_HELD=2,OGBOOT_NGUI_RELEASE=3,OGBOOT_NGUI_ISSUED=4,OGBOOT_NGUI_CONFLICT=5};
typedef struct {uintptr_t address;uint64_t expected;} OGBOOTNativeCheck;
/* Final paired-build descriptor checks: the previouseight plus the new
 * E1000000 FIO shadow root, optionally further explicitowned mappings. */
typedef struct {const OGBOOTNativeCheck *checks;uint32_t count;} OGBOOTNativeStartupSpec;
typedef struct {
 uint32_t late_entered,want,value,revision,phase,issued,errors,fs_probes,fs_valid;
 OGBOOTImageRegion region;OGBOOTImageControl loaded;uint32_t loaded_valid;
 OGBOOTNativeCheck startup_checks[16];uint32_t startup_check_count;uint8_t loaded_bytes[32];
 uint32_t rate_target,rate_wait;
 uint32_t standby_requested,standby_wait;
} OGBOOTNative111;
/* FW111 and the paired Main boot-control publisher addresses only.
 * Called in the exercised late callback AFTER original E1442AF0 returns.
 * Prepares actual native FIO owner + GUI guard provider; does not start task.
 * Pass9..12 final descriptor checks. A second prepare is rejected. */
int ogboot_native111_prepare(OGBOOTNative111 *,OGBOOTService *,const OGBOOTImageRegion *,const uint8_t loaded_record[32],const OGBOOTNativeStartupSpec *);
/* Hook E06AC1E8 at nonempty GuiMainTask message boundary, always CONTINUE.
 * Also called directly from own GUI confirmation. No file IO/sleep/reset here. */
void ogboot_native111_gui_pump(void);
/* New prerequisite hook: original StorageFrontChip FIO init AFTER_RETURN.
 * Publishes only after all init registrations returned and four objects exist. */
void ogboot_native111_fio_init_done(void);
uint32_t ogboot_native111_fio_ready(void);
int ogboot_native111_not_recording(void);
uintptr_t ogboot_native111_idle_acquire(void *,uint32_t,uint32_t);
int ogboot_native111_idle_validate(void *,uintptr_t);
void ogboot_native111_idle_release(void *,uintptr_t);
int ogboot_native111_reboot(void *,uint32_t);
#endif
