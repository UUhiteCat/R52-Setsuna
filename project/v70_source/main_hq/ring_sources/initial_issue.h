#include "initial_window.h"
#include "ring_exports.h"
#define IDIAG ((volatile u32 *)(uptr)0x406f80u)
static u32 initial_eis_issue(u8 *g,u8 *key,const volatile u8 *sp,const u8 *native_key){
 volatile u32 *d=IDIAG;d[0]=0x48514957u;d[1]=1;d[2]++;d[4]=1;
 if(!g||!key||!sp||key!=native_key||key!=g+0x2a4)return 0;
 const u8 *movie=g+0x258;u32 size=movie[0x13];
 d[5]=size;d[6]=iw32(movie);d[7]=iw_fixed(0x27abdc);d[13]=movie[0x3c];d[14]=iw32(movie+4);
 if((size!=3u&&size!=5u)||!hq_movie_rate(movie)||
    iw32(sp+0x20)||iw64(sp+8)!=0xe0c462b8ull||iw64(sp+0x48)!=0xe0c48edcull||
    iw64(sp+0x50)!=(uptr)movie)return 0;
 d[4]=2;
 if(iw32(key+8)!=size||iw32(key+0x30)!=size||iw32(key+0x24)!=5u||(iw32(movie+0x34)&~1u))return 0;
 for(u32 i=3;i<8;i++)if(iw32(key+4*i))return 0;
 const volatile u8 *src=(const volatile u8 *)(uptr)0x416f00u;
 u64 epoch=iw64(src+8);
 /* The dedicated pending entry checks the measured initial interval and all
  * existing source/format/CP/EIS/epoch ownership predicates. Normal entry is
  * still strict. Do not duplicate those predicates with a diverging copy. */
 u32 (*mint)(u64,const volatile u8 *,u64)=(void *)(uptr)HQ_INITIAL_RING_ENTRY;
 d[4]=3;if(!mint((uptr)g,key,iw64(sp+0x48)))return 0;
 d[4]=4;if(iw64(src+8)!=epoch||iw32(src)||iw32(src+4))return 0;
 *(u32 *)(key+0x28)=55u;d[3]++;d[4]=0;d[11]=iw32(src+0x20);d[12]=iw32(src+0x44);
 return 1;
}
