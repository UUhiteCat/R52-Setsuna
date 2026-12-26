/* Per-image CPU-side metadata only, FW 1.3.2. No saved property or file API.
 * One ticket is published after the DGO worker completes. All steps revalidate
 * the same task ID and Sv pair; no global "next shot" assumptions. */
#include <stdint.h>
typedef uint32_t u;
typedef uint8_t byte;
typedef volatile u *Words;
#define CALL(a,t) ((t)(uintptr_t)(a))
#define W(x) (*(volatile u *)(uintptr_t)(x))
#define DMB() __asm__ volatile("dmb ish" ::: "memory")
#define SEC(x) __attribute__((section(x),noinline))
enum { DATA=122538, ADD=680, TOTAL=DATA+ADD, FULL=0x424f4744, BASE=0x584f4744 };
typedef struct {u id,sv,n,kind,suite,chunk,done,check;} Ticket;
typedef struct { Ticket item[32]; } State;
#define S ((volatile State *)0x212c800u)
_Static_assert(sizeof(State)<=0x800,"S1 L2 tail");
extern void meta_entry(void),xmp_entry(void),finish_entry(void);
typedef struct {u rom,ram,slot;} Page;
static const Page pages[]={{0xe0424000,0x2123000,0x2131890},{0xe0436000,0x2124000,0x21318d8}};
static const struct {u addr,first,second;void (*fn)(void);} sites[]={
    {0xe042471c,0x46383a98,0xf00a602e,meta_entry},
    {0xe04363d0,0xf8d09900,0xf7f7057c,xmp_entry},
    {0xe043669c,0x4620463b,0xf6fd4629,finish_entry}
};
SEC(".prepare") void prepare(void){
    for(u j=0;j<sizeof(State);j+=4)W((u)S+j)=0;
    for(u i=0;i<2;i++){
        const Page *p=pages+i;
        if(W(p->slot)!=(p->rom|0x756))return;
        for(u j=0;j<4096;j+=4)W(p->ram+j)=W(p->rom+j);
    }
    for(u i=0;i<3;i++){
        u a=sites[i].addr;
        if(W(a)!=sites[i].first||W(a+4)!=sites[i].second)return;
        u d=pages[i!=0].ram+(a&4095);
        W(d)=0xf000f8df;W(d+4)=(u)sites[i].fn;
    }
    for(u i=0;i<2;i++){
        const Page *p=pages+i;
        for(u j=0;j<4096;j+=32)__asm__ volatile("mcr p15,0,%0,c7,c10,1"::"r"(p->ram+j):"memory");
        W(p->slot)=p->ram|0x716;
    }
    DMB();
}
SEC(".accept") void accept(const u *m){
    u id=m[3],sv=m[4],n=m[5],kind=m[2];
    if(!id || (kind!=FULL&&kind!=BASE) || n<1 || n>9)return;
    int t=sv&65535,l=sv>>16;
    if(t<3808||t>10784||l<3713||l>=t||((t-l+128)>>8)!=(int)n)return;
    volatile Ticket *r=&S->item[id&31];
    r->id=0;DMB();
    r->sv=sv;r->n=n;r->kind=kind;r->suite=r->chunk=r->done=0;
    r->check=~(id^sv^n^kind);DMB();r->id=id;
}
static SEC(".match") volatile Ticket *match(u dcs){
    if(dcs<0xf00||(dcs&3))return 0;
    u id=W(dcs-0xf00+0x218),sv=W(dcs-0xf00+0x23c);
    volatile Ticket *t=&S->item[id&31];
    if(!id||id!=t->id)return 0;
    DMB();
    u n=t->n;
    if(t->sv!=sv||n<1||n>9||t->check!=~(id^sv^n^t->kind))return 0;
    DMB();return t->id==id?t:0;
}
static inline Words single(Words suite){
    if(!suite||suite[2]!=1||!suite[4])return 0;
    return (Words)(suite[4]-4);
}
SEC(".reserve") u acquire(u n,u *ret,u op,u dcs){
    volatile Ticket *t=match(dcs);
    /* Actual file type was checked in meta_entry. 0x48 and 0x4c are
     * per-slot preferences. Normal lossless RAW can have selector 4. */
    int extra=t && t->kind==FULL && n==DATA && W(dcs+0x1fc0)==0;
    u rc=CALL(0xe042eb0f,u(*)(u,u*,u))(n+(extra?ADD:0),ret,op);
    if((rc&1)||!extra||!*ret)return rc;
    Words s=(Words)*ret;

    if(s[1]!=TOTAL)return rc;
    /* Report the original sample length through header creation. Only
     * publish the suffix after both header and XML have been completed. */
    s[1]=DATA;
    Words c=single(s);
    if(!c||c[4]!=TOTAL||c[3]<TOTAL)return rc;
    c[4]=DATA;
    if(t!=match(dcs))return rc;
    t->suite=(u)s;t->chunk=(u)c;DMB();
    return rc;
}
static const char base[]=" xmlns:c=\"http://ns.adobe.com/camera-raw-settings/1.0/\" c:CameraProfile=\"Camera Standard\"";
static const char look[]="<c:Look><rdf:Description c:Name=\"DGO RAW\" c:SupportsAmount=\"False\"><c:Parameters c:Exposure2012=\"+0.00\"/></rdf:Description></c:Look>";
SEC(".xml") void edit_xmp(Words suite,u dcs){
    volatile Ticket *t=match(dcs);
    Words c=single(suite);
    if(!t||!c||suite[1]!=512||c[4]<512)return;
    volatile byte *b=CALL(0xe03dbc4b,byte*(*)(Words))(c);
    if(!b)return;
    u h=2166136261u;
    for(u i=0;i<291;i++)h=(h^b[i])*16777619u;
    if(h!=0xc9436b4fu)return;
    for(u i=291;i<512;i++)if(b[i]!=' ')return;
    u n=t->n;
    if(n<1||n>9)return;
    static const char ev[]="0.330.671.001.331.672.002.332.673.00";
    for(u i=251;i<291;i++)b[i+221]=b[i];
    for(u i=224;i<251;i++)b[i+89]=b[i];
    for(u i=0;i<89;i++)b[224+i]=base[i];
    for(u i=0;i<sizeof(look)-1;i++)b[340+i]=look[i];
    for(u i=0;i<4;i++)b[438+i]=ev[(n-1)*4+i];
    DMB();t->done=n;
}
#include "recipe.h"
SEC(".finish") void finalize(Words s,u dcs){
    volatile Ticket *t=match(dcs);
    if(!t||t->kind!=FULL||!s||t->suite!=(u)s||t->n!=t->done||s[1]!=DATA)return;
    Words c=single(s);
    if(!c||(u)c!=t->chunk||c[3]<TOTAL||c[4]!=DATA)return;
    volatile byte *p=CALL(0xe03dbc4b,byte*(*)(Words))(c);
    if(!p||p[0]!=24||p[4]!=1)return;
    u n=t->n;
    if(n<1||n>9||match(dcs)!=t)return;
    volatile byte *tail=p+DATA;
    for(u j=0;j<ADD;j++)tail[j]=0;
    for(u j=0;j<sizeof(fixed)/sizeof(fixed[0]);j++)
        for(u i=0;i<4;i++)tail[where[j]*4+i]=(byte)(fixed[j]>>(8*i));
    for(u j=0;j<16;j++)tail[180+j]=tail[580+j]=gain[n-1][j];
    DMB();c[4]=TOTAL;s[1]=TOTAL;DMB();
    t->done=0;
}
