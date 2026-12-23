/* RC2.1. V2: one signed Q4 map in int16. V3: two signed Q4 maps
 * in int8, with reference strengths R and -B in eighths of a DN.
 * Same 5400-byte envelope. Table bytes never change during capture. */
typedef struct {
    uint8_t magic[8];
    uint32_t table,mask;
    union { uint32_t bytes; uint8_t anchor[2][2]; };
    union { int16_t fixed[4][21][32]; int8_t profile[2][4][21][32]; };
    uint32_t crc;
} DarkProfile;
typedef struct {
    int32_t v[2]; /* existing full-frame R/B interpolation */
    int16_t shift[4]; /* signed Q4, zero when optional calibration is absent */
    int32_t green,red;
    unsigned anchor,weight;
} DarkMix;
_Static_assert(sizeof(DarkProfile)==5400,"R52BLK02/03");
static DarkProfile dark __attribute__((section(".blackmap"),aligned(64)));
static uint32_t dark_mask;
#define BLACK_FN __attribute__((noinline,section(".fieldcode")))
static BLACK_FN void dark_boot(void){
    dark_mask=0;
    if(!photo_card_load("A:/PHOTO_LUT/DGOBLK.CFG",&dark,sizeof dark))return;
    const uint8_t *p=(const uint8_t*)&dark;
    for(unsigned i=0;i<7;i++)if(p[i]!="R52BLK0"[i])return;
    if(dark.table!=TABLE_HASH||!dark.mask||dark.mask>63)return;
    uint32_t crc=~0u;
    for(unsigned i=0;i<sizeof dark-4;i++){
        crc^=p[i];
        for(unsigned j=0;j<8;j++)crc=(crc>>1)^(0xedb88320u&-(crc&1u));
    }
    if(~crc!=dark.crc)return;
    if(p[7]=='2'){
        if(dark.bytes!=sizeof dark)return;
        for(unsigned c=0;c<4;c++)for(unsigned y=0;y<21;y++)for(unsigned x=0;x<32;x++){
            int d=dark.fixed[c][y][x];
            if(d>256||d< -256)return;
        }
    }else if(p[7]=='3'){
        for(unsigned c=0;c<2;c++){
            int d=(int)dark.anchor[1][c]-dark.anchor[0][c];
            if(d<8&&d> -8)return;
        }
    }else return;
    dark_mask=dark.mask;
}
/* Only the original L margin in four existing bands, rows 64..127.
 * Average two outer eighths minus the middle quarter for each color.
 * 32 rows x 512 RAW14 packets per region = 16384 samples. */
static BLACK_FN void dark_read(DarkMix *mix,const uint8_t *src,unsigned y){
    for(unsigned c=0;c<2;c++){
        int sum=mix->v[c];
        unsigned sh=c?2:0;
        for(unsigned row=c;row<16;row+=2){
            const uint8_t *p=src+row*DGO_PITCH+272*7/4+5*c;
            for(unsigned i=0;i<512;i++,p+=7){
                const uint8_t *e=p+(i<256?0:6144*7/4);
                const uint8_t *m=p+3072*7/4;
                int a=((e[0]+256*e[1])>>sh)&16383;
                int b=((m[0]+256*m[1])>>sh)&16383;
                sum+=a-b;
            }
        }
        if(y==112){
            int base=dark.anchor[0][c],span=(int)dark.anchor[1][c]-base;
            /* Q8 blend from full-precision sum, clamped to measured endpoints. */
            int w=((c?-sum:sum)-base*2048)/(span*8);
            sum=w<0?0:w>256?256:w;
        }
        mix->v[c]=sum;
    }
}
static void low_full_line(int [2][32],unsigned,unsigned,const DarkMix *);
static BLACK_FN void dark_line(int col[2][32],unsigned c,unsigned v,const DarkMix *mix){
    unsigned k=v>>8,r=v&255,b=k+(k<20);
    for(unsigned j=0;j<2;j++){
        unsigned color=c+j;
        int weight=mix->v[color==3];
        for(unsigned t=0;t<32;t++){
            int a,d;
            if(dark.magic[7]=='3'){
                const int8_t (*lo)[32]=dark.profile[0][color];
                const int8_t (*hi)[32]=dark.profile[1][color];
                a=lo[k][t]*(256-weight)+hi[k][t]*weight;
                d=lo[b][t]*(256-weight)+hi[b][t]*weight;
                col[j][t]=(a*(256-(int)r)+d*(int)r+128)>>8;
            }else{
                const int16_t (*q)[32]=dark.fixed[color];
                col[j][t]=q[k][t]*(256-(int)r)+q[b][t]*(int)r;
            }
        }
    }
    low_full_line(col,c,v,mix);
}
/* The map is sampled at the centre of each 16-site packet. Clamp the
 * outer half-cell and the 44 top/bottom lines excluded from calibration. */
static void dark_band(uint8_t *dst,const uint8_t *src,unsigned row,unsigned n,const uint32_t *tab,const DarkMix *mix){
    enum { LEFT=272*14/32, RIGHT=8464*14/32, WORDS=DGO_PITCH/4 };
    for(unsigned i=0;i<n;i++){
        uint32_t *h=(uint32_t*)(dst+i*DGO_PITCH);
        const uint32_t *l=(const uint32_t*)(src+i*DGO_PITCH);
        unsigned y=row+i;
        if(y<176||y>=5640){copy_words(h,l,WORDS);continue;}
        unsigned c=(y&1)*2;
        const uint32_t *p=tab+c*DGO_LEVELS;
        unsigned v=y<=348?0:y>=5468?5120:y-348;
        int col[2][32];
        dark_line(col,c,v,mix);
        int ew=(int)(p[0]>>16),ow=(int)(p[DGO_LEVELS]>>16);
        copy_words(h,l,LEFT);
        for(unsigned j=LEFT,x=8;j<RIGHT;j+=7,x+=16){
            unsigned pos=x<=128?0:x>=8064?7936:x-128;
            unsigned a=pos>>8,b=a+(a<31);
            int f=pos&255;
            int e=((col[0][a]*(256-f)+col[0][b]*f+32768)>>16)+mix->shift[c];
            int o=((col[1][a]*(256-f)+col[1][b]*f+32768)>>16)+mix->shift[c+1];
            if(!has_bit13(h+j)){
                group_offset(h+j,l+j,p,p+DGO_LEVELS,65536-8192*e,65536-8192*o,2,ew,ow);
            }else{
                group_offset(h+j,l+j,p,p+DGO_LEVELS,e,o,1,0,0);
            }
        }
        copy_words(h+RIGHT,l+RIGHT,WORDS-RIGHT);
    }
}
