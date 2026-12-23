/* FW132 candidate. Parent table bindings compiled for this exact target composition.
 * Source internal native111 symbol names are compatibility labels only. */
#include "hq60_native_guard.h"
static HQ60Native111 native_state;
static HQ60Service service;
static const HQ60ImageRegion region={"A:/AUTOEXEC.BIN",0x1fe0,0x48000,0x3b30e903u};
/* Exact target descriptors bound by the complete-image builder. */
static const HQ60NativeCheck checks[22]={{0xdffc7850,0x436003},{0xdffc7818,0x43b003},{0xdffc7858,0x43a003},{0xdffc7830,0x43d003},{0xdffc7838,0x43f003},{0xdffc7820,0x435003},{0xdffc78a8,0xe2a00701},{0x43a790,0xe16f2703},{0xdffc7840,0x434003},{0x43d248,0x439703},{0x43d250,0x43e703},{0x43d228,0x425703},{0xdffc7848,0x424003},{0x43d240,0x423703},{0x424270,0x41f703},{0x424298,0x420703},{0x4242a0,0x421703},{0x4242a8,0x422703},{0x4360b0,0x41d703},{0x43a208,0x41c703},{0x43a210,0x411703},{0x4241d8,0x40e703}};
static const HQ60NativeStartupSpec startup={checks,22};
static volatile uint32_t boot_stage,task_start_result;
uint64_t hq60_boot_entry(void){
 uint64_t result=((uint64_t(*)(void))(uintptr_t)0xe145a8b0)();
 boot_stage=1;
 if(hq60_native111_prepare(&native_state,&service,&region,(const uint8_t *)(uintptr_t)0x443e00,&startup)){
  boot_stage=2;task_start_result=(uint32_t)hq60_service_start_once(&service);boot_stage=3;
 }
 return result;
}
