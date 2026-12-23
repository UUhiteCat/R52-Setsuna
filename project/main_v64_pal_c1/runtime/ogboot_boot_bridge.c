#include "ogboot_native_guard.h"
static OGBOOTNative111 native_state;
static OGBOOTService service;
static const OGBOOTImageRegion region={"A:/AUTOEXEC.BIN",0x1fc0,0x148000,0x52474801u};
/* Publisher writes15 actual root/leaf bindings before preparing the worker. */
static const OGBOOTNativeStartupSpec startup={(const OGBOOTNativeCheck *)0x793200,15};
uint32_t ogboot_start_service(void){
 if(!ogboot_native111_prepare(&native_state,&service,&region,(const uint8_t *)0x793100,&startup))return 0;
 return ogboot_service_start_once(&service)==1;
}
