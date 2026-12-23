/* VM-only post-native DCI CPoff/EIS1/2 issue. No Book or ARG dereference. */
typedef unsigned char u8;
typedef unsigned int u32;
typedef unsigned long long u64;
typedef __UINTPTR_TYPE__ uptr;
static u32 rd32(const volatile u8 *p){return *(const volatile u32 *)p;}
static u64 rd64(const volatile u8 *p){return *(const volatile u64 *)p;}

__attribute__((used,retain)) u32 dci_eis_key_issue(u8 *gmt,u8 *key,
        const volatile u8 *native_sp,const u8 *native_key) {
    volatile const u8 *source=(volatile const u8 *)(uptr)0x416f00u;
    if (!gmt || !key || !native_sp || key!=native_key || key!=gmt+0x2a4 ||
        rd32((volatile const u8 *)(uptr)0x443400u)!=1 ||
        rd32((volatile const u8 *)(uptr)0x443404u)!=0x37 ||
        rd32(native_sp+0x20)!=0 || rd64(native_sp+8)!=0xe0c462b8ull) return 0;
    const u8 *movie=gmt+0x258;
    if (!hq_key_movie_rate(key,movie)) return 0;
    if (rd32(key+0x20)!=0 || rd32(key+0x28)!=0x1c ||
        rd32(key+0x2c)!=movie[0x3c] || rd32(key+0x30)!=3) return 0;
    const u32 expected[10]={0,0,3,0,0,0,0,0,0,5};
    for(u32 i=2;i<10;i++)if(rd32(key+4*i)!=expected[i])return 0;
    u32 phase=rd32((volatile const u8 *)(uptr)0x27abdcu);
    if (phase==0) {
        u32 (*fullres)(u64,const volatile u8 *)=(void *)(uptr)0x409ca0u;
        if (!fullres((u64)(uptr)gmt,source)) {
            u32 (*private_reuse)(u64,const volatile u8 *,u32)=(void *)(uptr)0x409cc0u;
            if (!private_reuse((u64)(uptr)gmt,source,rd32(key+0x28))) return 0;
        }
    } else if (phase<1 || phase>3) return 0;
    u64 caller=rd64(native_sp+0x48);

    if (caller==0xe0c48edcull) {
        if (rd64(native_sp+0x50)!=(uptr)movie) return 0;
    } else if (caller==0xe0c46440ull || caller==0xe0c58dbcull || caller==0xe0c58f98ull) {
        if (rd64(native_sp+0x50)!=(uptr)gmt || rd32(gmt+0x3a0)) return 0;
    } else return 0;
    if (rd32(source) || rd32(source+4)) return 0;
    u64 epoch=rd64(source+8);
    if (!epoch || (epoch&1) || rd64(source+0x10)!=(uptr)gmt ||
        rd64(source+0x18)!=~(u64)(uptr)gmt ||
        rd32(source+0x24)!=0x45495332u ||
        (rd32(source+0x28)!=1 && rd32(source+0x28)!=2) ||
        rd32(source+0x40)!=1 || rd32(source+0x44)!=0 ||
        !rd64(source+0x48)) return 0;
    u32 ctrl=rd32(source+0x20);
    if (ctrl!=1 && ctrl!=2) return 0;
    u64 indexed=rd64(source+0x30);
    u64 index_base=rd64((volatile const u8 *)(uptr)0x2db450u);
    if (!index_base || indexed!=index_base+408u) return 0;
    volatile const u8 *ctx=(volatile const u8 *)(uptr)indexed;
    if (rd32(ctx+0x1c)!=(ctrl==1?13u:14u) || rd32(ctx+0x38)!=ctrl ||
        rd32(ctx+0x48) || !hq_context_movie_rate(ctx,movie) || rd32(ctx+0x6c)) return 0;
    u32 hdr_flags=rd32(movie+0x34);
    u32 hdr_flag_failure=hdr_flags&0xffffdffeu;
    if (!hq_movie_rate(movie) || movie[0x13]!=3 ||
        rd32(movie+0x38)!=5 || (hdr_flag_failure && !(hdr_flags&0x10u))) return 0;
    u8 normalized[68];
    for(u32 i=0;i<68;i++)normalized[i]=movie[i];
    normalized[0x13]=5;
    u32 (*format)(const u8 *,u32)=(void *)(uptr)0x444c00u;
    if (hdr_flag_failure || !format(normalized,0x7fu)) {
        u32 (*hdr_key_accept)(u64,const volatile u8 *)=(void *)(uptr)0x408010u;
        if (!(hdr_flags&0x10u) || !hdr_key_accept((u64)(uptr)gmt,key)) return 0;
    }
    u32 (*mint)(u64,const volatile u8 *)=(void *)(uptr)0x40a000u;
    if (!mint((u64)(uptr)gmt,key))return 0;
    if (rd64(source+8)!=epoch || rd32(source) || rd32(source+4) ||
        rd64(source+0x10)!=(uptr)gmt || rd32(source+0x40)!=1 ||
        rd32(source+0x44)!=0) return 0;
    *(u32 *)(key+0x28)=0x37;
    return 1;
}
