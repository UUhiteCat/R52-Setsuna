#include <stdint.h>
typedef unsigned char u8;typedef unsigned u32;typedef unsigned long long u64;typedef __UINTPTR_TYPE__ uptr;
#include "initial_issue.h"
__attribute__((used,retain)) u32 initial_record_wrapper(u8 *g,u8 *key,const volatile u8 *sp,const u8 *native_key){
 if(iw_fixed(0x443400)==1u&&iw_fixed(0x443404)==55u&&initial_eis_issue(g,key,sp,native_key))return 1;
 u32 (*old)(u8 *,u8 *,const volatile u8 *,const u8 *)=(void *)(uptr)0x4055c4u;
 return old(g,key,sp,native_key);
}
