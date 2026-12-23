/* Native frame order: 16 contiguous little-endian 14-bit samples = 7 words.
 * Row stride, crop left and crop width are 4-byte aligned. No speculative
 * loads across row boundaries or reads after overwriting the H group. */
#include <stdint.h>
#include "fusion.h"
/* LibRaw on both layouts uses rows [162,raw_height),
 * columns [130,254). Rebase that reference only in the output copy.
 * Keep variations around the measured level. The first and last two
 * pixels in each enclosing set of four are outside the decoder window. */
static inline int level(unsigned index,unsigned c){
    return c==0?866:c==3?(index<4?890:891):839;
}
void rebase_mask(uint8_t *dst,unsigned row,unsigned rows,const int32_t *bias,unsigned pitch){
    for(unsigned y=0;y<rows;y++){
        if(row+y<162)continue;
        const int32_t *pair=bias+(((row+y)&1)*2);
        uint8_t *p=dst+y*pitch+224; /* 128*14/8 */
        for(unsigned x=128;x<256;x+=4,p+=7){
            uint64_t pack=0;
            for(unsigned b=0;b<7;b++)pack|=(uint64_t)p[b]<<(8*b);
            uint64_t changed=0;
            for(unsigned j=0;j<4;j++){
                int v=(int)((pack>>(14*j))&16383);
                if(x+j>=130&&x+j<254)v+=pair[j&1];
                changed|=(uint64_t)(v<0?0:v>16383?16383:v)<<(14*j);
            }
            for(unsigned b=0;b<7;b++)p[b]=(uint8_t)(changed>>(8*b));
        }
    }
}
static inline uint32_t fusion_pixel(uint32_t h,uint32_t l,const uint32_t *tab,int offset,int corrected){
    uint32_t entry=tab[h];
    int32_t d=(int32_t)(entry&65535)-(int32_t)(l<<3);
    int32_t w=(int32_t)(entry>>16);
    /* Bound for the six pinned tables: |d|<=131064, w<=10063.
     * Fade with H confidence. Pure L is bit-identical even at saturation. */
    /* On this pinned table the extrema L={0,16383}, q={-256,256}
     * bound all outputs inside RAW14. verify_fast checks every H entry.
     * Fold the rounding bias into one multiply-subtract. */
    int32_t bias=corrected?65536-offset*(w<8192?w:8192):65536;
    return l+((d*w+bias)>>17);
}
#define GET14(a,i) (((i)*14%32<=18? (a)[(i)*14/32]>>((i)*14%32): \
   ((a)[(i)*14/32]>>((i)*14%32))|((a)[(i)*14/32+1]<<((32-(i)*14%32)&31)))&16383u)
/* Every low-ISO H entry below 8192 has a constant per-channel weight
 * above 1/2. Keep the original mapping A[H] and exact signed rounding. */
static inline uint32_t plateau_pixel(uint32_t h,uint32_t l,const uint32_t *tab,int32_t w,int32_t bias){
    int32_t d=(int32_t)(tab[h]&65535)-(int32_t)(l<<3);
    return l+((d*w+bias)>>17);
}
static inline int has_bit13(const uint32_t *p){
    /* Align the 16 RAW14 top bits to positions 1, 15 and 29. In
     * words 0,1,2,4,5 only the latter two positions are occupied. */
    uint32_t lanes=p[3]|(p[6]>>2)|(p[0]<<2)|(p[1]<<6)|(p[2]<<10)|(p[4]<<4)|(p[5]<<8);
    return (lanes&0x20008002u)!=0;
}
#define PIX(i) (corrected==2?plateau_pixel(GET14(h,i),GET14(l,i),((i)&1)?odd:even, \
    ((i)&1)?ow:ew,((i)&1)?ob:eb):fusion_pixel(GET14(h,i),GET14(l,i),((i)&1)?odd:even,((i)&1)?ob:eb,corrected))
static inline __attribute__((always_inline)) void group_offset(uint32_t *restrict h,const uint32_t *restrict l,
                           const uint32_t *even,const uint32_t *odd,int eb,int ob,int corrected,int ew,int ow){
    uint32_t a=PIX(0),b=PIX(1),c=PIX(2),d=PIX(3),e=PIX(4),f=PIX(5),g=PIX(6),i7=PIX(7);
    h[0]=a|(b<<14)|(c<<28);
    h[1]=(c>>4)|(d<<10)|(e<<24);
    h[2]=(e>>8)|(f<<6)|(g<<20);
    uint32_t first=(g>>12)|(i7<<2);
    a=PIX(8);b=PIX(9);c=PIX(10);d=PIX(11);e=PIX(12);f=PIX(13);g=PIX(14);i7=PIX(15);
    h[3]=first|(a<<16)|(b<<30);
    h[4]=(b>>2)|(c<<12)|(d<<26);
    h[5]=(d>>6)|(e<<8)|(f<<22);
    h[6]=(f>>10)|(g<<4)|(i7<<18);
}
#undef GET14
#undef PIX
static inline void copy_words(uint32_t *to,const uint32_t *from,unsigned count){
    for(unsigned i=0;i<count;i++)to[i]=from[i];
}
void fusion_band(uint8_t *dst,const uint8_t *src,uint32_t row,uint32_t n,const uint32_t *tab){
    enum { LEFT=272*14/32, RIGHT=8464*14/32, WORDS=DGO_PITCH/4 };
    for(unsigned i=0;i<n;i++){
        uint32_t *h=(uint32_t*)(dst+i*DGO_PITCH);
        const uint32_t *l=(const uint32_t*)(src+i*DGO_PITCH);
        if(row+i<176||row+i>=5640){copy_words(h,l,WORDS);continue;}
        const uint32_t *p=tab+((row+i)&1)*2*DGO_LEVELS;
        copy_words(h,l,LEFT);
        for(unsigned j=LEFT;j<RIGHT;j+=7)group_offset(h+j,l+j,p,p+DGO_LEVELS,0,0,0,0,0);
        copy_words(h+RIGHT,l+RIGHT,WORDS-RIGHT);
    }
}
