/* FW132 stock Light badge. Build a session-local drawing list only once;
 * keep all original paths and the original canvas. Do not edit the shared
 * resource, global clip list, dialog table or any file. */
#include <stdint.h>
typedef uint32_t U;
typedef uintptr_t H;
typedef const unsigned char *Source;
#define PART __attribute__((section(".light_code")))
#define LIGHT 0x40000814u
#define RD(type,addr) (*(const volatile type *)(uintptr_t)(addr))
#define RESOLVE(id) (((Source (*)(U))(uintptr_t)0xe0b90650)(id))
struct Work { unsigned char ink[0x870]; Source origin; H widget; };
static struct Work cache __attribute__((section(".light_cache")));
_Static_assert(sizeof(cache)==0x880,"unexpected cache layout");

PART int narrow_prepare(Source src)
{
    if (!src) return 0;
    if (cache.origin) return src==cache.origin;
    if (src[0]!=0x99 || src[1]!=0x99 || src[2]!=12 || src[3] ||
        src[4]!=0x20 || src[5]!=10 || src[6] || src[7]) return 0;
    U check=2166136261u;
    for (U j=0;j<0xa20;j++) check=(check^src[j])*16777619u;
    if (check!=0xee9ecfe0u) return 0;
    /* Keep paint actions 25/26 in the first pass, 39..41 in the second.
     * Retain group headers, terminators, paints, widths and all path indices. */
    unsigned char *dst=cache.ink;
    for (U j=0;j<sizeof(cache.ink);j++)
        dst[j]=src[j+(j<0x818 ? 0 : j<0x844 ? 0x120 : 0x1b0)];
    /* All five sizes in this record are unsigned LE 32-bit, each is
     * smaller than 65536 before and after this operation. */
    dst[4]=dst[16]=0x70;
    dst[5]=dst[17]=8;
    dst[0x7f8]=0x40; dst[0x7f9]=0;
    dst[0x80c]=0x28; dst[0x80d]=0;
    dst[0x838]=0x34;
    __atomic_store_n(&cache.origin,src,__ATOMIC_RELEASE);
    return 1;
}

PART void narrow_enable(H widget)
{
    __atomic_store_n(&cache.widget,widget,__ATOMIC_RELEASE);
}

PART int narrow_ready(void)
{
    return narrow_prepare(RESOLVE(LIGHT));
}

/* Called only after normal resolution succeeded for icon 814. */
PART Source narrow_for(Source real,H widget)
{
    if (widget && widget==__atomic_load_n(&cache.widget,__ATOMIC_ACQUIRE) &&
        real==__atomic_load_n(&cache.origin,__ATOMIC_ACQUIRE) &&
        RD(H,widget+8)==RD(H,0x2745d0) && RD(U,widget)==1 &&
        RD(U,widget+0x7c)==LIGHT && RD(U,widget+0x60)==0 &&
        RD(U,widget+0x6c)==0 && RD(U,widget+0x74)==0 &&
        RD(U,widget+0x38))
        return cache.ink;
    return real;
}
