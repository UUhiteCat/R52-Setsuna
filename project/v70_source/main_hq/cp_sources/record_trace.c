/* Diagnostic only: bounded RAM records, no IO/tasks/decision changes. */
typedef unsigned char u8;
typedef unsigned int u32;
typedef unsigned long long u64;
typedef __UINTPTR_TYPE__ uptr;
#define BASE 0x406900u
#define MAGIC 0x36545243u
#define WORDS 33u
typedef struct { volatile u32 h[16]; volatile u32 r[12][WORDS]; } trace_store;
static volatile trace_store *const t=(volatile trace_store *)(uptr)BASE;
static u32 rd(const volatile void *p){return *(const volatile u32 *)p;}
static u64 rq(const volatile void *p){return *(const volatile u64 *)p;}
static u32 ram(uptr p,u32 n){return !(p&3) && p>=0x100000u && p+n<=0x6000000u;}
static u32 take(void){u32 zero=0;return __atomic_compare_exchange_n(&t->h[2],&zero,1,1,__ATOMIC_ACQUIRE,__ATOMIC_RELAXED);}
static void release(void){__atomic_store_n(&t->h[2],0,__ATOMIC_RELEASE);}

__attribute__((used,retain,noinline)) u64 record_trace_begin(const u8 *g,const u8 *key,
        const u8 *native_sp,u32 event,u32 caller) {
    if(!ram((uptr)g,0x3a4) || key!=g+0x2a4 ||
       rd((void *)(uptr)0x443400u)!=1 || g[0x26b]!=3)return 0;
    u32 cap=rd(g+0x258);
    if(cap!=5000 && cap!=6000)return 0;
    u32 a[WORDS];for(u32 i=0;i<WORDS;i++)a[i]=0xffffffffu;
    a[1]=event;
    if(ram((uptr)native_sp,0x50)) {
        a[2]=rd(native_sp+0x20);a[3]=rd(native_sp+8);a[4]=rd(native_sp+0x48);
    } else a[4]=caller;
    a[5]=rd((void *)(uptr)0x27abdcu);a[6]=rd((void *)(uptr)0x27abe4u);
    a[7]=rd((void *)(uptr)0x27ac08u);a[8]=rd(g+0x2e0);a[9]=rd(g+0x2e4);
    a[10]=rd(g+0x154);a[11]=rd(g+0x3a0);a[12]=rd(key+0x28);
    a[13]=rd(key);a[14]=rd(key+4);a[15]=rd(key+0x30);
    u64 indexed=rq((void *)(uptr)0x2db450u);
    if(ram((uptr)indexed,408+204)) {
        const u8 *c=(const u8 *)(uptr)(indexed+408);
        a[16]=rd(c+4);a[17]=rd(c+0x28);a[18]=rd(c+0x60);a[19]=rd(c+0x64);
    }
    a[20]=rd((void *)(uptr)0x2db458u);a[21]=rd(g+0x2e8);a[22]=rd(g+0x2f8);
    a[23]=rd((void *)(uptr)0x416f04u); /* observation only, not qualification */
    a[24]=rd((void *)(uptr)0x27ffd4u);a[25]=rd((void *)(uptr)0x280050u);
    a[26]=rd((void *)(uptr)0x102460u);a[28]=rd(g+0x25c);a[29]=rd(g+0x28c);
    a[30]=rd(g+0x260);a[31]=rd(g+0x264);a[32]=rd(g+0x268);
    if(!take())return 0;
    if(t->h[0]==0) {
        t->h[0]=MAGIC;t->h[1]=1;t->h[3]=0;t->h[4]=0;t->h[5]=0;
        t->h[6]=0;t->h[7]=0;t->h[8]=0;t->h[9]=WORDS;t->h[10]=12;t->h[12]=0;
    }
    if(t->h[0]!=MAGIC){release();return 0;}
    u32 trigger=(a[5]>=1 && a[5]<=3) || a[6] || a[7] ||
        (event==2 && a[8]==1 && a[9]==1) || (a[8]==1 && !a[9] && (a[25]&1));
    if(trigger && !t->h[6])t->h[6]=event;
    u32 slot;
    if(t->h[6]) {
        if(t->h[5]>=8){release();return 0;}
        slot=4+t->h[5]++;
    } else {slot=t->h[4]%4;t->h[4]++;}
    u32 seq=t->h[3]+1;t->h[3]=seq;a[0]=seq;
    t->h[12]++;
    for(u32 i=0;i<WORDS;i++)t->r[slot][i]=a[i];
    t->h[12]++;
    release();return ((u64)seq<<32)|(slot+1u);
}

__attribute__((used,retain,noinline)) void record_trace_result(u64 token,u32 result) {
    u32 slot=(u32)token;if(!slot || slot>12 || !take())return;
    slot--;
    if(t->h[0]==MAGIC && t->r[slot][0]==(u32)(token>>32)) {
        t->h[12]++;t->r[slot][27]=result;t->h[12]++;
    }
    release();
}

__attribute__((used,retain,noinline)) u64 record_trace_power_end(u8 *gmt) {
    u32 caller=(u32)(uptr)__builtin_return_address(0);
    u64 token=record_trace_begin(gmt,gmt+0x2a4,(const u8 *)0,2,caller);
    u64 (*native)(u8 *)=(void *)(uptr)0xe0c43060u;
    u64 result=native(gmt);
    record_trace_result(token,(u32)result);
    token=record_trace_begin(gmt,gmt+0x2a4,(const u8 *)0,3,caller);
    record_trace_result(token,(u32)result);
    return result;
}
