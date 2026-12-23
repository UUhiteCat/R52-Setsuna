/* Isolated same-event reference-mode pre-reader; no native hook or retained state. */
typedef unsigned char u8;
typedef unsigned int u32;
/* Shared scalar policy for the two C components. OEM Look assets stay native. */
static int look_flags_valid(u8 registration, u8 enable) {
    return registration <= 1 && enable <= registration;
}

typedef u32 (*all7_leaf_t)(const u8 *,u32);
#define ALL7_LEAF ((all7_leaf_t)(unsigned long long)0x444c00ull)
static u32 rd32(const u8 *p){return *(const u32 *)p;}
static u32 exact_format(const u8 *movie){
    if(movie[0x13]==5)return ALL7_LEAF(movie,0x7fu);
    if(movie[0x13]!=3)return 0;
    /* The original Movie68 remains size3. Normalize only a local leaf input. */
    u8 normalized[68];
    for(u32 i=0;i<68;++i)normalized[i]=movie[i];
    normalized[0x13]=5;
    return ALL7_LEAF(normalized,0x7fu);
}
static u32 family(const u8 *cp){
    if(!look_flags_valid(cp[3],cp[4]))return 0;
    u8 g=cp[0];
    if(g<=1)return 0x72;
    if(g==3 || g==4 || g==8 || g==9)return 0x54;
    return 0;
}
u32 prequalify_event(const u8 *book,const u8 *lv){
    if(*(volatile const u32 *)(unsigned long long)0x443400ull!=1 ||
       *(volatile const u32 *)(unsigned long long)0x443404ull!=0x37)return 0;
    if(!book || !lv)return 0;
    const u8 *movie=book+0x24c;
    if(!exact_format(movie))return 0;
    if(!hq_movie_rate(movie) || rd32(movie+0x34)!=0 || rd32(movie+0x38)!=5)return 0;
    if(rd32(book+0x90)!=1 || rd32(lv+0x64)!=0x37 || rd32(lv+0xc)!=5 || rd32(lv+0x48)!=0 || !hq_context_movie_rate(lv,movie) || rd32(lv+0x6c)!=0)return 0;
    u32 raw=rd32(book+0xff0),selector=rd32(lv+0x1c),applied=rd32(lv+0x38);
    u32 base=(movie[0x13]==3)?12:15;
    if(!((raw==0 && selector==base && applied==0) ||
         ((raw==1 || raw==3 || raw==5) && selector==base+1 && applied==1) ||
         ((raw==2 || raw==4) && selector==base+2 && applied==2)))return 0;
    return family(book+0xf54);
}
