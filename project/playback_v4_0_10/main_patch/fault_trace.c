#include <stdint.h>
/* Observation only. No file I/O, USB, queue, wait, allocation, header repair,
 * IRQ emulation, or changes to the original CRaw assertion/return path. */
#define U(a) (*(volatile uint32_t *)(uintptr_t)(a))
#define Q(a) (*(volatile uint64_t *)(uintptr_t)(a))
struct entry {
    uint32_t sequence, frame, context, header, size, marker, copy_marker, flags;
    uint64_t input, output;
    uint8_t prefix[32];
};
struct state {
    uint32_t magic,version,count,headers;
    uint32_t copied_header,copied_size,copied_marker,assert_seen;
    uint8_t copied_prefix[64];
    struct entry entries[16];
};
#define S ((volatile struct state *)0x7a5000u)
#define TAG ((volatile char *)0x7a5e80u)
#define TAG_READY U(0x7a5e98u)
_Static_assert(sizeof(struct state)<0xe80,"trace state overlaps tag");
static int span(uintptr_t p, uint32_t n) {
    return p>=0x100000u && n<=194 && p<=0xd0000000u-n;
}
static int active(void) {
    return U(0x7a5f00)==0x50424733 && U(0x7a5f04)==8224 && U(0x7a5f08)==5464
        && U(0x245ecc)==5 && U(0x245ed4)==8192 && U(0x245ed8)==5440;
}
static uint32_t marker(uintptr_t p) {
    const volatile uint8_t *b=(const volatile uint8_t *)p;
    return ((uint32_t)b[0]<<8)|b[1];
}
void playback_trace2_header(void) {
    if(!active())return;
    TAG_READY=0;
    uintptr_t d=Q(0x2b28b8);
    if(!span(d,28)||(d&3))return;
    uintptr_t h=U(d+12);uint32_t n=U(d+16);
    if(n<28||!span(h,n))return;
    S->version=2;++S->headers;S->copied_header=h;S->copied_size=n;
    S->copied_marker=marker(h);
    for(uint32_t i=0;i<64;++i)S->copied_prefix[i]=i<n?((volatile uint8_t *)h)[i]:0;
    __asm__ volatile("dmb sy":::"memory");S->magic=0x50425432;
}
void playback_trace2_decode(const volatile uint8_t *request) {
    if(!active())return;
    uintptr_t d=Q(0x2b28b8);
    if(!span(d,28)||(d&3))return;
    uint32_t seq=S->count+1;
    volatile struct entry *e=&S->entries[(seq-1)&15];e->sequence=0;
    e->frame=*(const volatile uint32_t *)(request+28);e->context=d;
    e->header=U(d+12);e->size=U(d+16);e->marker=0xffff;
    e->copy_marker=S->copied_marker;e->flags=0;
    e->input=*(const volatile uint64_t *)request;
    e->output=*(const volatile uint64_t *)(request+16);
    for(uint32_t i=0;i<32;++i)e->prefix[i]=0;
    if(e->size>=28&&span(e->header,e->size)) {
        e->marker=marker(e->header);e->flags=1;
        for(uint32_t i=0;i<32&&i<e->size;++i)e->prefix[i]=((volatile uint8_t *)(uintptr_t)e->header)[i];
    }
    __asm__ volatile("dmb sy":::"memory");e->sequence=seq;S->count=seq;
    S->version=2;S->magic=0x50425432;
}
/* The native persistence field holds 16 characters. P2 + 14 base64url chars
 * encode exactly ten bytes: LE header pointer, BE observed marker,
 * BE current source marker, LE frame ID. .c is stripped by native formatter.
 * Frame FFFF / source FFFF denote an unavailable or out-of-range observation.
 * The original assertion still uses source line453 and its original message. */
void playback_trace2_check(uint32_t raw) {
    uint32_t checked=((raw&255)<<8)|((raw>>8)&255);
    if(!active())return;
    TAG_READY=0;
    if((checked&0xffef)==0xff00)return;
    uintptr_t d=Q(0x2b28b8);uint32_t h=0,src=0xffff,frame=0xffff;
    if(span(d,28)&&!(d&3)) {
        h=U(d+12);uint32_t n=U(d+16),f=U(d+24);
        if(f<0xffff)frame=f;
        if(n>=28&&span(h,n))src=marker(h);
    }
    uint8_t bytes[10]={(uint8_t)h,(uint8_t)(h>>8),(uint8_t)(h>>16),(uint8_t)(h>>24),
        (uint8_t)(checked>>8),(uint8_t)checked,(uint8_t)(src>>8),(uint8_t)src,
        (uint8_t)frame,(uint8_t)(frame>>8)};
    static const char alphabet[]="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_";
    TAG[0]='P';TAG[1]='2';uint32_t bits=0,acc=0,j=2;
    for(uint32_t i=0;i<10;++i) {
        acc=(acc<<8)|bytes[i];bits+=8;
        while(bits>=6){bits-=6;TAG[j++]=alphabet[(acc>>bits)&63];}
    }
    if(bits)TAG[j++]=alphabet[(acc<<(6-bits))&63];
    TAG[j++]='.';TAG[j++]='c';TAG[j]=0;
    ++S->assert_seen;
    __asm__ volatile("dmb sy":::"memory");TAG_READY=0x50423241;
}
const char *playback_trace2_assert_source(void) {
    return TAG_READY==0x50423241 && active() ? (const char *)TAG
        : (const char *)0xe2df6af8u;
}
