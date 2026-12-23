/* Post-native DCI CP1 issue. Only copied source scalars; no Book/ARG read. */
typedef unsigned char u8;
typedef unsigned int u32;
typedef unsigned long long u64;
typedef __UINTPTR_TYPE__ uptr;
static u32 rd32(const volatile u8 *p){return *(const volatile u32 *)p;}
static u64 rd64(const volatile u8 *p){return *(const volatile u64 *)p;}


/* Called only after original native status/caller/key identity checks below.
 * Read current Gmt Movie and the original indexed2 context; no Source416F00
 * field, old Book, borrowed ARG, CP pointer, or generation is consumed here.
 * Native key family1/result70 is the current Log-family selection evidence. */

/* E0C48EDC is the real initial-Book caller. Native E0C48EF4 publishes
 * key+2C into indexed2+4 only AFTER this call returns. Do not allow this
 * pending state on helper/outer reselection callers. No context is edited. */
static u32 initial_record_window(const u8 *gmt,const volatile u8 *ctx,
                                const u8 *movie,u64 caller) {
    return caller==0xe0c48edcull &&
        rd32((volatile const u8 *)(uptr)0x27abdcu)==1 &&
        rd32((volatile const u8 *)(uptr)0x27abe4u)==1 &&
        (rd32((volatile const u8 *)(uptr)0x280050u)&2u) &&
        rd32(gmt+0x2e0)==1 && !rd32(gmt+0x2e4) &&
        rd32(gmt+0x154)==0x40 && rd32(ctx+0x64)==0x40 &&
        rd32(ctx+4)==(u32)movie[0x3c]+2u &&
        rd32(ctx+0x28)==movie[0x3c] && rd32(ctx+0x60)==rd32(movie);
}

static u32 current_native_record(u8 *gmt,const u8 *key,u64 caller) {
    u32 phase=rd32((volatile const u8 *)(uptr)0x27abdcu);
    if (phase<1 || phase>3 || rd32(key+0x20)!=1 || rd32(key+0x28)!=0x70 ||
        rd32(gmt+0x2e0)>1 || rd32(gmt+0x2e4) || rd32(gmt+0x3a0)!=1) return 0;
    u32 mode=rd32(gmt+0x154);
    /* Mode may still be40 only in the measured initial-record window. */
    if (rd32((volatile const u8 *)(uptr)0x2db458u)!=2) return 0;
    const u8 *movie=gmt+0x258;
    if (!hq_key_movie_rate(key,movie) || movie[0x13]!=3 ||
        rd32(movie+0x38)!=5 || (rd32(movie+0x34)&~1u)) return 0;
    u64 base=rd64((volatile const u8 *)(uptr)0x2db450u);
    if (!base || (base&3)) return 0;
    const volatile u8 *ctx=(const volatile u8 *)(uptr)(base+408u);
    if (rd32(ctx+0x1c)!=12 || rd32(ctx+0x38) || rd32(ctx+0x48) ||
        rd32(ctx+0x6c) || rd32(ctx+0x20)) return 0;
    u32 initial=initial_record_window(gmt,ctx,movie,caller);
    u32 restored=(mode==0x70 || mode==0x37) && hq_context_movie_rate(ctx,movie);
    if (!initial && !restored) return 0;
    u32 key_copy[13];
    for(u32 i=0;i<13;i++)key_copy[i]=rd32(key+4*i);
    u8 normalized[68];
    for(u32 i=0;i<68;i++)normalized[i]=movie[i];
    normalized[0x13]=5;
    u32 (*format)(const u8 *,u32)=(void *)(uptr)0x444c00u;
    if (!format(normalized,0x3fu)) return 0;
    for(u32 i=0;i<13;i++)if(rd32(key+4*i)!=key_copy[i])return 0;
    for(u32 i=0;i<68;i++)if(movie[i]!=(i==0x13?3u:normalized[i]))return 0;
    u32 after=rd32((volatile const u8 *)(uptr)0x27abdcu);
    return after>=1 && after<=3 && !rd32(gmt+0x2e4) && rd32(gmt+0x3a0)==1 &&
           rd64((volatile const u8 *)(uptr)0x2db450u)==base &&
           (initial ? initial_record_window(gmt,ctx,movie,caller) :
            ((rd32(gmt+0x154)==0x70 || rd32(gmt+0x154)==0x37) &&
             hq_context_movie_rate(ctx,movie)));
}

u64 record_trace_begin(const u8 *,const u8 *,const u8 *,u32,u32);
void record_trace_result(u64,u32);
__attribute__((used,retain)) u32 dci_cp1_key_issue(u8 *gmt,u8 *key,
        const volatile u8 *native_sp,const u8 *native_key){
    volatile const u8 *source=(volatile const u8 *)(uptr)0x416f00u;
    if (!gmt || !key || !native_sp || key!=native_key || key!=gmt+0x2a4 ||
        rd32((volatile const u8 *)(uptr)0x443400u)!=1 ||
        rd32((volatile const u8 *)(uptr)0x443404u)!=0x37) return 0;
    u64 trace_token=record_trace_begin(gmt,key,(const u8 *)native_sp,1,0);
    if (rd32(native_sp+0x20)!=0 || rd64(native_sp+8)!=0xe0c462b8ull) {
        record_trace_result(trace_token,0x80000000u|rd32(native_sp+0x20));
        return 0;
    }
    const u8 *movie=gmt+0x258;
    if (!hq_key_movie_rate(key,movie)) return 0;
    if (rd32(key+0x2c)!=movie[0x3c] || rd32(key+0x30)!=3) return 0;
    const u32 expected[10]={0,0,3,0,0,0,0,0,0,5};
    for(u32 i=2;i<10;i++)if(i!=8 && rd32(key+4*i)!=expected[i])return 0;
    u64 caller=rd64(native_sp+0x48);

    if (caller==0xe0c48edcull) {
        if (rd64(native_sp+0x50)!=(uptr)movie) return 0;
    } else if (caller==0xe0c46440ull || caller==0xe0c58dbcull || caller==0xe0c58f98ull) {
        if (rd64(native_sp+0x50)!=(uptr)gmt) return 0;
    } else return 0;
    u32 current_record_result=current_native_record(gmt,key,caller);
    record_trace_result(trace_token,current_record_result);
    if (current_record_result) {
        *(u32 *)(key+0x28)=0x37;
        return 1;
    }
    if (rd32(source) || rd32(source+4)) return 0;
    u64 epoch=rd64(source+8);
    if (!epoch || (epoch&1) || rd64(source+0x10)!=(uptr)gmt ||
        rd64(source+0x18)!=~(u64)(uptr)gmt ||
        rd32(source+0x24)!=0x45495332u ||
        (rd32(source+0x28)!=1 && rd32(source+0x28)!=2) ||
        rd32(source+0x44)!=1 || !rd64(source+0x48)) return 0;
    u32 ctrl=rd32(source+0x20),state=rd32(source+0x40);
    if (ctrl>2 || state!=(ctrl?1u:2u) || rd32(source+0x5c)!=state ||
        rd32(source+0x54)) return 0;
    u32 gamma=rd32(source+0x50);
    if (!(gamma<=1 || gamma==3 || gamma==4 || gamma==8 || gamma==9)) return 0;
    u32 family=(gamma<=1),native=family?0x70u:0x1cu;
    if (rd32(source+0x58)!=native || rd32(key+0x20)!=family ||
        rd32(key+0x28)!=native) return 0;
    u32 phase=rd32((volatile const u8 *)(uptr)0x27abdcu);
    if (!ctrl) {
        u32 (*ready)(u8 *,const volatile u8 *,u32)=(void *)(uptr)0x407d00u;
        if (!ready(gmt,source,native)) return 0;
    }
    if (ctrl) {
        if (phase==0) {
            u32 (*fullres)(u64,const volatile u8 *)=(void *)(uptr)0x409ca0u;
            if (!fullres((u64)(uptr)gmt,source)) {
                u32 (*private_reuse)(u64,const volatile u8 *,u32)=(void *)(uptr)0x409cc0u;
                if (!private_reuse((u64)(uptr)gmt,source,rd32(key+0x28))) return 0;
            }
        } else if (phase<1 || phase>3) return 0;
    }
    u64 indexed=rd64(source+0x30);
    u64 index_base=rd64((volatile const u8 *)(uptr)0x2db450u);
    if (!index_base || indexed!=index_base+408u) return 0;
    volatile const u8 *ctx=(volatile const u8 *)(uptr)indexed;
    if (rd32(ctx+0x1c)!=12u+ctrl || rd32(ctx+0x38)!=ctrl ||
        rd32(ctx+0x48) || !hq_context_movie_rate(ctx,movie) || rd32(ctx+0x6c)) return 0;
    if (!hq_movie_rate(movie) || movie[0x13]!=3 ||
        rd32(movie+0x38)!=5 || (rd32(movie+0x34)&0xffffdffeu)) return 0;
    u8 normalized[68];
    for(u32 i=0;i<68;i++)normalized[i]=movie[i];
    normalized[0x13]=5;
    u32 (*format)(const u8 *,u32)=(void *)(uptr)0x444c00u;
    if (!format(normalized,0x7fu)) return 0;
    if (ctrl){
        u32 (*mint)(u64,const volatile u8 *)=(void *)(uptr)0x40a000u;
        if (!mint((u64)(uptr)gmt,key)) return 0;
    }
    if (rd64(source+8)!=epoch || rd32(source) || rd32(source+4) ||
        rd64(source+0x10)!=(uptr)gmt || rd32(source+0x40)!=state ||
        rd32(source+0x44)!=1 || rd32(source+0x5c)!=state) return 0;
    *(u32 *)(key+0x28)=0x37;
    record_trace_result(trace_token,2);
    return 1;
}
