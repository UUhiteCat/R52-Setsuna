/* FW132 RC1: standalone integer AdvSIMD leaf, called in DgoMap only.
 * No changes to OS FP/SIMD state management. Inputs point at complete
 * groups of 16 samples (28 bytes). No load or store outside that span. */
#include <arm_neon.h>
#include "fusion.h"
typedef uint16x8_t Eight;
typedef uint8x16_t Bytes;
typedef uint32x4_t Four;
typedef uint16x4_t Half;
static inline Eight unpack(Bytes v){
    const Bytes pairs={0,1,1,2,3,4,5,6, 7,8,8,9,10,11,12,13};
    const Bytes tops={255,255,3,255,5,255,255,255, 255,255,10,255,12,255,255,255};
    const int16x8_t shift={0,-6,-4,-2,0,-6,-4,-2};
    const int16x8_t high={0,10,12,0,0,10,12,0};
    Eight a=vshlq_u16(vreinterpretq_u16_u8(vqtbl1q_u8(v,pairs)),shift);
    Eight b=vshlq_u16(vreinterpretq_u16_u8(vqtbl1q_u8(v,tops)),high);
    return vandq_u16(vorrq_u16(a,b),vdupq_n_u16(16383));
}
static inline __attribute__((always_inline)) Half mix(Half h,Half low,const uint32_t *even,const uint32_t *odd,int32x4_t offset){
    Four e=vdupq_n_u32(0);
    e=vsetq_lane_u32(even[vget_lane_u16(h,0)],e,0);
    e=vsetq_lane_u32( odd[vget_lane_u16(h,1)],e,1);
    e=vsetq_lane_u32(even[vget_lane_u16(h,2)],e,2);
    e=vsetq_lane_u32( odd[vget_lane_u16(h,3)],e,3);
    int32x4_t diff=vreinterpretq_s32_u32(vsubq_u32(vandq_u32(e,vdupq_n_u32(65535)),vshll_n_u16(low,3)));
    int32x4_t weight=vreinterpretq_s32_u32(vshrq_n_u32(e,16));
    int32x4_t mul=vmlsq_s32(vmulq_s32(diff,weight),offset,vminq_s32(weight,vdupq_n_s32(8192)));
    /* Signed rounding shift keeps the C10 tie rule, also for negative residuals. */
    return vadd_u16(low,vreinterpret_u16_s16(vmovn_s32(vrshrq_n_s32(mul,17))));
}
static inline Bytes pack(Eight a){
    const int16x8_t left={0,6,4,2,0,6,4,2},right={0,-10,-12,0,0,-10,-12,0};
    const Bytes base={0,1,3,4,5,6,7,8,9,11,12,13,14,15,14,15};
    const Bytes insert={255,2,255,18,255,20,255,255,10,255,26,255,28,255,28,255};
    uint8x16x2_t parts;
    parts.val[0]=vreinterpretq_u8_u16(vshlq_u16(a,left));
    parts.val[1]=vreinterpretq_u8_u16(vshlq_u16(a,right));
    /* Last two bytes duplicate 12..13 so a pair can use overlapping stores. */
    return vorrq_u8(vqtbl1q_u8(parts.val[0],base),vqtbl2q_u8(parts,insert));
}
static inline __attribute__((always_inline)) Bytes eight(Bytes h,Bytes l,const uint32_t *a,const uint32_t *b,int32x4_t offset){
    Eight x=unpack(h),y=unpack(l);
    Half v=mix(vget_low_u16(x),vget_low_u16(y),a,b,offset);
    Half w=mix(vget_high_u16(x),vget_high_u16(y),a,b,offset);
    return pack(vcombine_u16(v,w));
}
void neon_row(uint8_t *restrict h,const uint8_t *restrict l,const uint32_t *even,uint32_t groups){
    const uint32_t *odd=even+DGO_LEVELS;
    while(groups--){
        Bytes ah=vld1q_u8(h),al=vld1q_u8(l);
        Bytes bh=vld1q_u8(h+12),bl=vld1q_u8(l+12);
        Bytes first=eight(ah,al,even,odd,vdupq_n_s32(0));
        Bytes second=eight(vextq_u8(bh,bh,2),vextq_u8(bl,bl,2),even,odd,vdupq_n_s32(0));
        vst1q_u8(h,first);
        vst1q_u8(h+12,vextq_u8(first,second,14));
        h+=28;l+=28;
    }
}

/* Each input is one complete active crop line. Signed Q4 corrections
 * share the original rounding step. A pure L highlight stays intact. */
__attribute__((section(".obneon"),noinline))
void neon_adjusted(uint8_t *restrict h,const uint8_t *restrict l,const uint32_t *even,
                   const uint32_t *restrict lane){
    const uint32_t *odd=even+DGO_LEVELS;
    for(unsigned i=0;i<(APS_RIGHT-APS_LEFT)/16;i++){
        int32x4_t q=vmovl_s16(vreinterpret_s16_u32(vld1_dup_u32(lane+i)));
        Bytes ah=vld1q_u8(h),al=vld1q_u8(l);
        Bytes bh=vld1q_u8(h+12),bl=vld1q_u8(l+12);
        Bytes first=eight(ah,al,even,odd,q);
        Bytes second=eight(vextq_u8(bh,bh,2),vextq_u8(bl,bl,2),even,odd,q);
        vst1q_u8(h,first);
        vst1q_u8(h+12,vextq_u8(first,second,14));
        h+=28;l+=28;
    }
}
