#ifndef HQ_INITIAL_EIS_WINDOW_H
#define HQ_INITIAL_EIS_WINDOW_H
/* Exact PAL50/NTSC59.94 initial lowres->record interval only.
 * No writes to native Movie/context and no retained borrowed Book pointer. */
static inline unsigned iw32(const volatile unsigned char *p){return (unsigned)p[0]|(unsigned)p[1]<<8|(unsigned)p[2]<<16|(unsigned)p[3]<<24;}
static inline unsigned long long iw64(const volatile unsigned char *p){return (unsigned long long)iw32(p)|(unsigned long long)iw32(p+4)<<32;}
static inline unsigned iw_fixed(unsigned long a){return iw32((const volatile unsigned char *)a);}
static inline unsigned hq_initial_eis_window(const volatile unsigned char *g,const volatile unsigned char *c,
 const volatile unsigned char *m,unsigned long long caller){
 if(!g||!c||!m||caller!=0xe0c48edcull)return 0;
 unsigned cap=iw32(m),file=iw32(m+4),system=m[0x3c];
 if(!((cap==5000u&&file==5000u&&system==1u)||(cap==6000u&&file==5994u&&system==0u)))return 0;
 return
  iw_fixed(0x27abdc)==1u&&iw_fixed(0x27abe4)==1u&&(iw_fixed(0x280050)&2u)&&
  iw32(g+0x2e0)==1u&&!iw32(g+0x2e4)&&iw32(g+0x154)==64u&&
  iw32(c+0x64)==64u&&iw32(c+4)==system+2u&&iw32(c+0x28)==system&&iw32(c+0x60)==cap;
}
#endif
