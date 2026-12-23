/* Same-Book leased source gate for DCI CP1 only; never retain Book/ARG. */
typedef unsigned char u8;
typedef unsigned int u32;
typedef __UINTPTR_TYPE__ uptr;
static u32 rd32(const u8 *p){return *(const u32 *)p;}

__attribute__((used,retain)) u32 dci_cp1_book_qualify(const u8 *book,const u8 *ctx){
    if (!book || !ctx || ((uptr)ctx&3) || rd32(book+0x90)!=1) return 0;
    u32 raw=rd32(book+0xff0),ctrl,selector,state;
    if (raw==0) {ctrl=0;selector=12;state=2;}
    else if ((raw==1 || raw==3 || raw==5)) {ctrl=1;selector=13;state=1;}
    else if ((raw==2 || raw==4)) {ctrl=2;selector=14;state=1;}
    else return 0;
    if (rd32(ctx+0x1c)!=selector || rd32(ctx+0x38)!=ctrl ||
        rd32(ctx+0x48) || rd32(ctx+0x6c)) return 0;
    const u8 *cp=book+0xf54;
    u32 gamma=cp[0];
    if (gamma!=cp[68] || !(gamma<=1 || gamma==3 || gamma==4 ||
                           gamma==8 || gamma==9)) return 0;
    u32 registration=cp[3],enable=cp[4];
    if (registration>1 || enable>registration) return 0;
    const u8 *movie=book+0x24c;
    if (!hq_movie_rate(movie) || movie[0x13]!=3 ||
        rd32(movie+0x38)!=5 || (rd32(movie+0x34)&0xffffdffeu)) return 0;
    u8 normalized[68];
    for (u32 i=0;i<68;i++) normalized[i]=movie[i];
    normalized[0x13]=5;
    u32 (*format)(const u8 *,u32)=(void *)(uptr)0x444c00u;
    return format(normalized,0x7fu)?state:0;
}
