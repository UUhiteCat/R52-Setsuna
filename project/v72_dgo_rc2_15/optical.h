/* RC2.6 optical black. R52LOW02 covers ISO 100 through 320. No card output.
 * Work is serialized by the existing DgoMap queue. Counters for estimating
 * black are per-frame. The row scratch is fully overwritten for every row. */
#define OB_FN __attribute__((noinline,section(".obcode")))
typedef struct {
    uint8_t magic[8];
    uint32_t table,iso;
    uint16_t green[2],red[2][2]; /* optical sample anchors in sixteenths */
    int16_t shift[2][4];
    int8_t node[4][2][13][24]; /* short/long focus for each green state */
    uint32_t crc;
} ObFile;
_Static_assert(sizeof(ObFile)==2544,"R52APS01 length");
/* R52LOW02 is independent of the RC2.5 opt-in file. Read at most once
 * when the table is prepared. Legacy files retain ISO 250 behavior. */
typedef struct {
    uint8_t magic[8];
    uint32_t table,mask;
    uint16_t green[3];
    int16_t red[3][2];
    int16_t shift[6][3][4],full[6][2][4];
    int8_t node[6][2][13][24];
    int8_t axis[2][53]; /* supplementary F1.2 R/B residual, 32 columns + 21 rows, Q6 */
    int8_t low_axis[2][53]; /* optional low-reference secondary field, Q6 */
    uint16_t low_ref;
    uint32_t reserved;
    uint32_t crc;
} LowFile;
_Static_assert(sizeof(LowFile)==4240,"R52LOW02 length");
enum { APS_GROUPS=(APS_RIGHT-APS_LEFT)/16 };
static struct {
    union { ObFile file; LowFile low; };
    uint32_t lane[APS_GROUPS];
    uint32_t ready;
} opt __attribute__((section(".obram"),aligned(64)));
_Static_assert(sizeof opt==5516,"reference bank");
extern uint32_t photo_card_crc(const void *,uint32_t);
extern void neon_adjusted(uint8_t *,const uint8_t *,const uint32_t *,const uint32_t *);
static OB_FN int low_load(void){
    LowFile *p=&opt.low;
    if(!photo_card_load("A:/PHOTO_LUT/DGOLOW.CFG",p,sizeof *p))return 0;
    for(unsigned j=0;j<8;j++)if(p->magic[j]!="R52LOW02"[j])return 0;
    if(p->table!=TABLE_HASH || p->mask!=63 || p->reserved ||
       p->crc!=photo_card_crc(p,sizeof *p-4))return 0;
    if(p->low_ref && (p->low_ref<=p->green[0] || p->low_ref>=p->green[1]))return 0;
    for(unsigned s=0;s<3;s++){
        if(s&&p->green[s]-p->green[s-1]<16)return 0;
        if(p->red[s][1]-p->red[s][0]<8)return 0;
        for(unsigned i=0;i<6;i++)for(unsigned c=0;c<4;c++){
            int a=p->shift[i][s][c],b=s?p->full[i][s-1][c]:0;
            if(a< -160||a>640||b< -160||b>640)return 0;
        }
    }
    return 1;
}
static OB_FN void opt_boot(void){
    ObFile *p=&opt.file;
    opt.ready=0;
    if(low_load()){opt.ready=2;return;}
    if(!photo_card_load("A:/PHOTO_LUT/DGOAPS.CFG",p,sizeof *p))return;
    for(unsigned j=0;j<8;j++)if(p->magic[j]!="R52APS01"[j])return;
    if(p->table!=TABLE_HASH || p->iso!=250 || p->crc!=photo_card_crc(p,sizeof *p-4))return;
    if(p->green[1]-p->green[0]<16)return;
    for(unsigned i=0;i<2;i++){
        if(p->red[i][1]-p->red[i][0]<8)return;
        for(unsigned c=0;c<4;c++)if(p->shift[i][c]<-160||p->shift[i][c]>320)return;
    }
    opt.ready=1;
}
static inline int fraction(int x,int lo,int hi){
    if(x<=lo)return 0;
    if(x>=hi)return 256;
    return (int)(((int64_t)(x-lo)*256+(hi-lo)/2)/(hi-lo));
}
/* All inputs come from this job's unmixed L margin. G estimates the
 * common pedestal. The R gradient picks near/far independently of the
 * lens model, aperture enumeration, focus encoder and file metadata. */
static OB_FN void low_select(DarkMix *m,int g,int red,unsigned crop,unsigned iso){
    const LowFile *p=&opt.low;
    unsigned zone=g>p->green[1];
    int w=fraction(g,p->green[zone],p->green[zone+1]);
    for(unsigned c=0;c<4;c++){
        int a=crop?p->shift[iso][zone][c]:(zone?p->full[iso][0][c]:0);
        int b=crop?p->shift[iso][zone+1][c]:p->full[iso][zone][c];
        m->shift[c]=(int16_t)(a+((w*(b-a)+128)>>8));
    }
    if(crop){
        unsigned side=zone+(g-p->green[zone]>p->green[zone+1]-g);
        m->anchor=side*2;
        m->weight=fraction(red,636*p->red[side][0],636*p->red[side][1]);
    }else{
        /* Same observed optical state across both ends of the tested
         * EF zoom. No lens ID, property, or zoom encoder dependency. */
        m->weight=zone?(unsigned)w:0;
        int mid=p->low_ref;
        m->anchor=!mid||zone?0:g<=mid?fraction(g,p->green[0],mid):
                                256-fraction(g,mid,p->green[1]);
    }
}
/* Full-frame: keep the measured DGOBLK interpolation, then add the
 * small separable residual only above the middle optical reference.
 * No extra per-pixel loads and no new frame storage. */
static OB_FN void low_full_line(int col[2][32],unsigned c,unsigned v,const DarkMix *mix){
    if(opt.ready!=2)return;
    int w=(int)mix->weight;
    unsigned k=v>>8,b=k+(k<20);
    int r=(int)(v&255),channel=c?1:0;
    const int8_t *p=opt.low.axis[channel];
    if(!w){
        w=((int)mix->anchor*mix->v[0]+128)>>8;
        if(!w)return;
        p=opt.low.low_axis[channel];
    }
    int delta=p[32+k]*(256-r)+p[32+b]*r;
    for(unsigned x=0;x<32;x++)
        col[channel][x]+=((p[x]*256+delta)*w+512)>>10;
}
/* One Gr and one R per 4 sites on each even L row. Gr total fits in
 * 32 bits even at the maximum 14-bit value. The RAW14 bytes are still
 * in the original L input, so left-column rebasing cannot affect them. */
static OB_FN void opt_observe(DarkMix *m,const uint8_t *l,unsigned y,unsigned crop,unsigned iso){
    unsigned pitch=crop?APS_PITCH:DGO_PITCH;
    unsigned samples=crop?1272:2048;
    int green=y==64?0:m->green,red=y==64?0:m->red;
    for(unsigned r=0;r<16;r+=2){
        const uint8_t *p=l+r*pitch+272*7/4;
        for(unsigned i=0;i<samples;i++,p+=7){
            green+=(p[1]>>6)+(p[2]<<2)+((p[3]&15)<<10);
            if(crop){
                int a=(p[0]+256*p[1])&16383;
                if(i<159||i>=1113)red+=a;
                else if(i>=477&&i<795)red-=a;
            }
        }
    }
    m->green=green;m->red=red;
    if(y!=112)return;
    const ObFile *p=&opt.file;
    int g=(green+(int)samples)/(int)(2*samples);
    if(opt.ready==2){low_select(m,g,red,crop,iso);return;}
    int w=fraction(g,p->green[0],p->green[1]);
    for(unsigned c=0;c<4;c++){
        int a=p->shift[0][c],d=p->shift[1][c]-a;
        /* Full-frame DGOBLK already fixes its own baseline. Only add
         * the measured increase to avoid transplanting crop offsets. */
        m->shift[c]=(int16_t)((crop?a:0)+((w*d+128)>>8));
    }
    if(crop){
        unsigned side=(g-p->green[0]>p->green[1]-g);
        m->anchor=side*2;
        m->weight=fraction(red,636*p->red[side][0],636*p->red[side][1]);
    }
}
/* G uses the per-frame shift only. R or B additionally uses a 24 by
 * 13 field. First cell centre is (152,160) relative to active top left.
 * Horizontal centres 208 sites apart (13 packed groups), vertical 256. */
static OB_FN void opt_row(const DarkMix *m,int row){
    int blue=row&1,t=row-APS_TOP-160;
    t=t<0?0:t>3072?3072:t;
    int k=t>>8,b=k+(k<12),r=t&255,w=(int)m->weight;
    const int8_t (*node)[2][13][24]=opt.ready==2?opt.low.node:opt.file.node;
    const int8_t (*lo)[24]=node[m->anchor][blue];
    const int8_t (*hi)[24]=node[m->anchor+1][blue];
    int col[24];
    for(int i=0;i<24;i++){
        int a=lo[k][i]*(256-w)+hi[k][i]*w;
        int d=lo[b][i]*(256-w)+hi[b][i]*w;
        col[i]=(a*(256-r)+d*r+128)>>8;
    }
    for(unsigned i=0;i<APS_GROUPS;i++){
        unsigned pos=i<=9?0:i>=308?299:i-9;
        unsigned a=pos/13,h=a+(a<23);
        int f=(int)(pos%13);
        int val=col[a]*(13-f)+col[h]*f;
        int offset=val<0?-((-val+1664)/3328):(val+1664)/3328;
        unsigned rb=(uint16_t)(m->shift[3*blue]+offset);
        unsigned g=(uint16_t)m->shift[1+blue];
        opt.lane[i]=blue?(g|(rb<<16)):(rb|(g<<16));
    }
}
static OB_FN unsigned opt_crop(uint8_t *dst,const uint8_t *src,unsigned y,unsigned n,
                               const uint32_t *tab,const DarkMix *m){
    enum { LEFT=APS_LEFT*14/32, RIGHT=APS_RIGHT*14/32, WORDS=APS_PITCH/4 };
    unsigned active=0;
    for(unsigned i=0;i<n;i++){
        uint32_t *h=(uint32_t*)(dst+i*APS_PITCH);
        const uint32_t *l=(const uint32_t*)(src+i*APS_PITCH);
        unsigned row=y+i;
        if(row<APS_TOP||row>=APS_BOTTOM){copy_words(h,l,WORDS);continue;}
        opt_row(m,(int)row);
        copy_words(h,l,LEFT);
        neon_adjusted((uint8_t*)(h+LEFT),(const uint8_t*)(l+LEFT),
                      tab+(row&1)*2*DGO_LEVELS,opt.lane);
        copy_words(h+RIGHT,l+RIGHT,WORDS-RIGHT);
        active++;
    }
    return active;
}
