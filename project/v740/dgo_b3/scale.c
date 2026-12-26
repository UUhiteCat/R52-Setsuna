#include "../../v72_dgo_rc2_15/neon_rows.c"
/* Scratch has already been populated from the input. No boundary copy is needed. */
__attribute__((section(".rows")))
void rows(uint8_t *scratch,unsigned y,unsigned count,unsigned index) {
    unsigned r=index<6?866:index==27?2047:2048;
    unsigned g=index<6?839:2048;
    unsigned b=index<6?(index<4?890:891):index<24?2048:index==27?2046:2047;
    uint32_t bias[2]={7*r | ((7*g)<<16),7*g | ((7*b)<<16)};
    for(unsigned line=y;line<y+count;line++,scratch+=4088) {
        if(line<3||line>=1539)continue;
        Eight base=vreinterpretq_u16_u32(vdupq_n_u32(bias[(line-3)&1]));
        for(unsigned x=49;x<4081;x+=28){
            Bytes a=vld1q_u8(scratch+x),v=vld1q_u8(scratch+x+12);
            Bytes p=pack(vrshrq_n_u16(vaddq_u16(unpack(a),base),3));
            Bytes q=pack(vrshrq_n_u16(vaddq_u16(unpack(vextq_u8(v,v,2)),base),3));
            vst1q_u8(scratch+x,p);
            vst1q_u8(scratch+x+12,vextq_u8(p,q,14));
        }
    }
}
