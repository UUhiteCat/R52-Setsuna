#ifndef HQ60_WORKER_SERVICE_H
#define HQ60_WORKER_SERVICE_H
#include "hq60_restart.h"
typedef struct {
 HQ60RestartOps restart;
 const HQ60IO *cfg_io;const HQ60ImageIO *image_io;
 HQ60ImageRegion region;HQ60ImageControl loaded_boot;uint32_t loaded_boot_valid;
 /* Explicit native/media readiness provider. Absent/0 means wait, no file IO.
  * E1442AF0 return or an elapsed sleep alone does not establish this. */
 int (*fs_ready)(void *);void *fs_context;
} HQ60ServiceConfig;
typedef struct {
 HQ60ServiceConfig config;HQ60Restart restart;
 uint32_t prepared,start_claim,running,stop,exited,storage_booted,clock_ms,ticks,error;
 uint64_t task;
} HQ60Service;
int hq60_service_prepare(HQ60Service *,const HQ60ServiceConfig *);
/* Same native task ABI as photoLUT's offline-verified Create. Call from the
 * exercised late boot callback AFTER original E1442AF0 returns, with prepared
 * service published first. This task start is not physically verified here. */
int hq60_service_start_once(HQ60Service *);
void hq60_service_entry(void *);
/* Exported for an existing owner instead of starting another task. */
int hq60_service_tick(HQ60Service *,uint32_t now_ms);
void hq60_service_stop(HQ60Service *);
#endif
