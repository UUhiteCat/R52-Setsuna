#ifndef R52_PAL_RATE_CONTRACT_H
#define R52_PAL_RATE_CONTRACT_H
/* Same-object rate contracts. 0 rejects; 1=NTSC59.94; 2=PAL50.
 * Never rewrite live Movie/context bytes to impersonate another rate.
 */
static inline unsigned hq_rate_rd32(const volatile unsigned char *p) {
    return (unsigned)p[0] | (unsigned)p[1]<<8 |
           (unsigned)p[2]<<16 | (unsigned)p[3]<<24;
}
static inline unsigned hq_rate_values(unsigned capture,unsigned file,unsigned system) {
    if (capture==6000 && file==5994 && system==0) return 1;
    if (capture==5000 && file==5000 && system==1) return 2;
    return 0;
}
static inline unsigned hq_movie_rate(const volatile unsigned char *movie) {
    if (!movie) return 0;
    return hq_rate_values(hq_rate_rd32(movie),hq_rate_rd32(movie+4),movie[0x3c]);
}
static inline unsigned hq_context_rate(const volatile unsigned char *ctx) {
    if (!ctx) return 0;
    unsigned rate_code=hq_rate_rd32(ctx+4),timing=hq_rate_rd32(ctx+0x28);
    unsigned capture=hq_rate_rd32(ctx+0x60);
    if (capture==6000 && rate_code==0 && timing==0) return 1;
    if (capture==5000 && rate_code==1 && timing==1) return 2;
    return 0;
}
static inline unsigned hq_context_movie_rate(const volatile unsigned char *ctx,
                                            const volatile unsigned char *movie) {
    unsigned rate=hq_movie_rate(movie);
    return rate && rate==hq_context_rate(ctx);
}
static inline unsigned hq_key_movie_rate(const volatile unsigned char *key,
                                        const volatile unsigned char *movie) {
    return key && hq_movie_rate(movie) &&
           hq_rate_rd32(key)==hq_rate_rd32(movie) &&
           hq_rate_rd32(key+4)==movie[0x3c];
}
#endif
