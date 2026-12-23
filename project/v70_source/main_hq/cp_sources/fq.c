/* DCI size3 Frame query extension; size5 runs the displaced native FQ. */
typedef unsigned char u8;
typedef unsigned int u32;
typedef unsigned long long u64;
typedef __UINTPTR_TYPE__ uptr;
static u32 rd32(const volatile u8 *p){return *(const volatile u32 *)p;}
static u32 dci_tuple(u64 address,u32 ctrl){
    if (!address || address&3) return 0;
    const volatile u8 *p=(const volatile u8 *)(uptr)address;
    return hq_context_rate(p) && rd32(p+0xc)==3 &&
        rd32(p+0x1c)==(ctrl==1?13u:14u) && rd32(p+0x38)==ctrl &&
        rd32(p+0x48)==0 &&
        rd32(p+0x64)==0x37 && rd32(p+0x6c)==0;
}
__attribute__((used,retain)) u32 dci_fq_ctrl1(u64 address){
    if (!address) return 0;
    if (dci_tuple(address,1)) {
        u32 (*query)(u64,u32)=(void *)(uptr)0x40b348u;
        if (query(address,0) || query(address,1)) return 1;
    }
    u32 (*old)(u64)=(void *)(uptr)0x416004u;
    return old(address);
}
__attribute__((used,retain)) u32 dci_fq_ctrl2(u64 address){
    if (!address) return 0;
    if (dci_tuple(address,2)) {
        u32 (*query)(u64,u32)=(void *)(uptr)0x40b348u;
        if (query(address,2) || query(address,3)) return 1;
    }
    u32 (*old)(u64)=(void *)(uptr)0x445204u;
    return old(address);
}
