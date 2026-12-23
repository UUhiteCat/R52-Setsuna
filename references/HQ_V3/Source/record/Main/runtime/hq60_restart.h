#ifndef HQ60_RESTART_COORDINATOR_H
#define HQ60_RESTART_COORDINATOR_H
#include "hq60_menu.h"
#include "hq60_image_control.h"
typedef struct {
 void *context;
 /* 1 only after integration confirms this boot's publisher used this policy
  * and its Main/S1 routing contract is consistent; 0 deferred, negative mismatch.
  * S1 need not read a private flag/CFG or invent a new commit protocol. Do not
  * infer success from a reboot request or on-disk contents alone. */
 int (*startup_consistent)(void *,uint32_t boot_value,uint32_t generation,uint32_t have_record);
 /* A nonzero token must hold a provider-owned native-idle/quiescence guard,
  * not merely sample a transient bool. It must exclude recording/start/close
  * and unsafe file activity until release. No invented native readiness here. */
 uintptr_t (*idle_acquire)(void *,uint32_t value,uint32_t revision);
 int (*idle_validate)(void *,uintptr_t token);
 void (*idle_release)(void *,uintptr_t token);
 /* Async normal request. The coordinator invokes once per boot, reason0 only.
  * Return does not acknowledge shutdown, reset, card reload or application. */
 int (*request_reboot)(void *,uint32_t reason); /*1=actual call made,0=not sent*/
} HQ60RestartOps;
enum {HQ60_RESTART_WAIT_STARTUP=1,HQ60_RESTART_IDLE=2,HQ60_RESTART_WAIT_SAVE=3,
 HQ60_RESTART_WAIT_IDLE=4,HQ60_RESTART_CHANGED=5,HQ60_RESTART_ISSUED=6,
 HQ60_RESTART_SAVE_FAILED=7,HQ60_RESTART_NO_BACKEND=8,HQ60_RESTART_STARTUP_MISMATCH=9};
typedef struct {
 HQ60RestartOps ops;
 uint32_t initialized,state,startup_confirmed,boot_value,boot_generation,boot_have;
 uint32_t emitted,emitted_value,emitted_revision,blocked,requests;
 const HQ60ImageIO *image_io;HQ60ImageRegion region;HQ60ImageReceipt image;
} HQ60Restart;
typedef struct {
 HQ60Selection selection;
 uint32_t durable_valid,durable,durable_revision,durable_generation;
 uint32_t cfg_valid,cfg_value,cfg_revision,state,reboot_issued,last_image_error,last_cfg_error;
} HQ60ControlStatus;
/* loaded_boot is decoded from this boot's own embedded image data, never CFG.
 * NULL/invalid loaded data means boot policy Off; provider must confirm actual
 * application independently. Region/tag/size come from final frozen manifest. */
void hq60_restart_init(HQ60Restart *,const HQ60RestartOps *,const HQ60ImageControl *loaded_boot,
 const HQ60ImageIO *,const HQ60ImageRegion *);
/* Same file-owning worker calls after successful persistence_boot, every tick.
 * Saves/close/readback first, then current revision checks, then native guard,
 * final request CAS seal, validation, and one request. Never call from GUI. */
int hq60_restart_step(HQ60Restart *,const HQ60IO *,uint32_t now_ms);
/* Worker-context status: requested/applied snapshot plus its owned durable
 * receipts. GUI must use hq60_selection only or a separately published copy. */
int hq60_restart_status(const HQ60Restart *,HQ60ControlStatus *);
int hq60_native111_request_reboot(void *,uint32_t reason);
#endif
