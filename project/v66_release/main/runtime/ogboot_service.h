#ifndef OGBOOT_WORKER_SERVICE_H
#define OGBOOT_WORKER_SERVICE_H
#include "ogboot_restart.h"
typedef struct {
 OGBOOTRestartOps restart;
 const OGBOOTIO *cfg_io;const OGBOOTImageIO *image_io;
 OGBOOTImageRegion region;OGBOOTImageControl loaded_boot;uint32_t loaded_boot_valid;
 /* Explicit native/media readiness provider. Absent/0 means wait, no file IO.
  * E1442AF0 return or an elapsed sleep alone does not establish this. */
 int (*fs_ready)(void *);void *fs_context;
} OGBOOTServiceConfig;
typedef struct {
 OGBOOTServiceConfig config;OGBOOTRestart restart;
 uint32_t prepared,start_claim,running,stop,exited,storage_booted,clock_ms,ticks,error;
 uint64_t task;
} OGBOOTService;
int ogboot_service_prepare(OGBOOTService *,const OGBOOTServiceConfig *);
/* Same native task ABI as photoLUT's offline-verified Create. Call from the
 * exercised late boot callback AFTER original E1442AF0 returns, with prepared
 * service published first. This task start is not physically verified here. */
int ogboot_service_start_once(OGBOOTService *);
void ogboot_service_entry(void *);
/* Exported for an existing owner instead of starting another task. */
int ogboot_service_tick(OGBOOTService *,uint32_t now_ms);
void ogboot_service_stop(OGBOOTService *);
#endif
