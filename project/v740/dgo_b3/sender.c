/* FW132 Main, DgoMap worker. Source and destination are typed image addresses
 * except for the CPU scratch returned by fusion_boot. */
#include <stdint.h>
typedef uint64_t up;
typedef uint32_t u;
#define W(p) (*(volatile u *)(up)(p))
#define Q(p) (*(volatile up *)(up)(p))
#define SEC(x) __attribute__((section(x),noinline))
enum { FRAMES=0x3bfa70, RECORD=176, COUNT=6, STRIDE=0x2e7f800, FRAME=83846000,
       PITCH=4088, ROWS=1542, BAND=48, TWSIZE=PITCH*ROWS, OFFSET=0x5500000 };
_Static_assert(OFFSET>=FRAME && OFFSET+TWSIZE < 2*STRIDE && BAND*PITCH<=237440,"bounds");
typedef struct {up job,h,tw;u seq,idx;} Entry;
typedef struct {Entry e[COUNT];} State;
#define ST ((volatile State *)0x7a6f00)
#define FENCE() __asm__ volatile("dmb ish" ::: "memory")
_Static_assert(sizeof(State)<=256,"per-shot token area");
/* Four-argument Slim DMA helper. Its only scratch is the existing worker plane. */
extern int transfer(uint8_t*,up,u,u);
extern void rows(uint8_t*,u,u,u);
extern void publish_result(up);
typedef int (*Image)(up,up*,u);
typedef int (*Send)(u,const void*,u,up,up,up);

static SEC(".stage") int make(up r,u index){
    up h=Q(r+8),tw=Q(r+24),img=0;
    if(Q(r+16)||Q(r+120)||index>27||W(r+152)>>24||
       (tw>>32)!=3 || (h>>32)!=3 || (tw&15) || (h&63) ||
       ((h+2*STRIDE-1)>>32)!=3 || ((tw+TWSIZE-1)>>32)!=3 ||
       !(tw+TWSIZE<=h||h+2*STRIDE<=tw)) return 0;
    if(((Image)(up)0xe0635180)(Q(r),&img,1)||img<0x100000||img>0xffffc560||(img&3)||
       Q(img+0x3a70)!=h||Q(img+0x3a80)!=h+STRIDE||Q(img+0x3a90)!=tw||
       Q(img+0x3a78)||Q(img+0x3a88)) return 0;
    uint8_t *scratch=(uint8_t*)Q(0x3bff58);
    if(!scratch || ((up)scratch&63))return 0;
    for(u y=0; y<ROWS; y+=BAND){
        u n=ROWS-y<BAND?ROWS-y:BAND;
        if(!transfer(scratch,tw+y*PITCH,n*PITCH,0))return 0;
        rows(scratch,y,n,index);
        if(!transfer(scratch,h+OFFSET+y*PITCH,n*PITCH,1))return 0;
    }
    return 1;
}

/* Dispatch the existing per-shot Adobe notice for other modes. Only a
 * complete private copy can authorize the additional S1 recipe. */
static SEC(".announce") void notify(up r){
    u slot=0;
    while(slot<COUNT && r!=FRAMES+slot*RECORD)slot++;
    if(slot>=COUNT)return;
    volatile Entry *e=&ST->e[slot];
    e->job=0;FENCE();
    if(W(r+156)!=1||!Q(r)||Q(r+8)!=Q(r+112))return;
    u q=W(r+152),raw=0;
    for(u j=0;j<3;j++){
        uint8_t f=q>>(8*j);
        raw |= f==6||f==7||f==9;
    }
    if(!raw)return;
    int t=(int)W(r+164),l=(int)W(r+168);
    if(t<3808||t>10784||l<3713||l>10784)return;
    int i=(t-3840+128)/256;
    int want=i<=9?3840:i>=12&&i<=16?5632:3840+(i-9)*256;
    int n=(t-l+128)/256;
    if(i<1||i>27||W(r+160)!=(u)i||l<want-127||l>want+127||n<1||n>9)return;
    up body=Q(0x3bff08u+8u*slot);
    if(body<0x100000||body>0xffffc790u||(body&3))return;
    u id=W(body+0x218),sv=(u)t|((u)l<<16);
    if(!id||W(body+0x23c)!=sv)return;
    int ok=make(r,i);
    u m[6]={10,24,ok?0x424f4744u:0x584f4744u,id,sv,(u)n};
    (void)((Send)(up)0xe1435750)(0x11611034,m,sizeof m,0xe1005f50,0,0);
    if(ok){
        e->h=Q(r+8);e->tw=Q(r+24);e->seq=W(r+148);e->idx=i;
        FENCE();e->job=Q(r);FENCE();
    }
}
SEC(".entry") void send_and_publish(up r){
    notify(r);
    __atomic_store_n((u *)0x3bff38,0,__ATOMIC_RELEASE);
    publish_result(r);
}
/* Only the transient input of the Tw encoder, never the request that owns
 * the original handle. A release must see exactly the original tuple. */
SEC(".select") void choose(up *input,up high,up current){
    if(!high||!*input||W((up)input+12))return;
    for(u i=0;i<COUNT;i++){
        volatile Entry *e=&ST->e[i];up job=e->job;
        if(!job||job!=current)continue;
        FENCE();
        up r=FRAMES+i*RECORD;
        if(e->h!=high||e->tw!=*input||Q(r+128)!=job||Q(r)!=job||
           Q(r+8)!=high||Q(r+24)!=*input||W(r+148)!=e->seq||W(r+156)!=1)continue;
        FENCE();
        if(e->job!=job)return;
        *input=high+OFFSET;return;
    }
}
