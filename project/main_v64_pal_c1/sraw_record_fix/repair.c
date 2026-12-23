#include <stdint.h>
#include <stddef.h>
extern const uint8_t sraw_tm_arg0_expected[144];
#include "sraw_preview_fork.h"

#define TM ((volatile uint32_t *)(uintptr_t)0x7d5048u)
#define DIAG ((volatile uint32_t *)(uintptr_t)0x7d5700u)
extern uint32_t fullheight_enabled(void);
extern void original_after_native(void);
static uint32_t rd(uintptr_t a){return *(volatile const uint32_t *)a;}
static uint64_t rq(uintptr_t a){return *(volatile const uint64_t *)a;}
static void fence(void){__asm__ volatile("dmb sy":::"memory");}

/* Finalize the S16 SRAW recording fork independently of ToneMap enablement.
 * No ToneMap argument/grid/length/active-state changes are made here.
 */
void sraw_record_after(uintptr_t sp){
 volatile uint32_t *d=DIAG;
 uint32_t pending=TM[4],generation=TM[2],active=TM[3];
 d[0]=0x53523632u;d[1]++;d[4]=1;d[5]=pending;d[6]=generation;
 d[7]=rd(0x22d3d4);d[8]=rd(0x102478);d[9]=rd(0x289550);
 d[10]=(uint32_t)rq(0x2ed6a0);d[11]=(uint32_t)rq(0x2ed630);
 d[14]=active;
 uint32_t armed=0;uint64_t base=0;uint32_t count=0,stride=0;
 if(pending!=3u)goto inherited;
 d[4]=2;
 uint32_t mask=rd(0x793008);
 if(rd(0x793000)!=0x4f474253u||rd(0x793004)!=4u||mask<4u||mask>5u||!fullheight_enabled())goto inherited;
 d[4]=3;
 if(d[7]!=54u||d[8]!=3u||d[9]!=16u||rq(0x2ed6a0)!=0xe2a8fbc8u||
    rq(0x2ed630)!=0x7c0d00u||rd(0x2eedd8+0x38)!=1u||rd(0x2eedd8+0x44)!=0u)goto inherited;
 d[4]=4;
 if((sp&15u)||sp>UINTPTR_MAX-0x220u)goto inherited;
 for(unsigned i=0;i<sizeof(sraw_tm_arg0_expected);i++)
  if(*(volatile const uint8_t *)(sp+0x190u+i)!=sraw_tm_arg0_expected[i])goto inherited;
 d[4]=5;
 /* Native disabled-ToneMap pack leaves its unused stack argument zero. */
 for(unsigned i=0;i<136u;i++)if(*(volatile const uint8_t *)(sp+0x108u+i))goto inherited;
 d[4]=6;
 /* Only the actual preview output pool is required. Disabled ToneMap's
  * six auxiliary slots must not become an artificial dependency. */
 base=rq(0x22f768);count=rd(0x22f770);stride=rd(0x22f774);
 if(!base||count!=3u||stride<4177920u)goto inherited;
 armed=1;d[2]++;
inherited:
 original_after_native();
 d[15]=TM[3];
 if(!armed)return;
 d[4]=7;fence();
 if(TM[2]!=generation||TM[4]!=0u||TM[3]!=active||!fullheight_enabled()||
    rd(0x22d3d4)!=54u||rd(0x102478)!=3u||rd(0x289550)!=16u||
    rq(0x2ed6a0)!=0xe2a8fbc8u||rq(0x2ed630)!=0x7c0d00u||rd(0x2eedd8+0x44)!=0u||
    rq(0x22f768)!=base||rd(0x22f770)!=count||rd(0x22f774)!=stride)return;
 uint32_t output[2]={0,0};sraw_preview_finalize(output);
 d[12]=output[0];d[13]=output[1];d[4]=8;
 if(output[0]!=4112u||output[1]!=2732u)return;
 d[3]++;d[4]=0;fence();
}
