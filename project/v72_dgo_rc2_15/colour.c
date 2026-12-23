/* Integer implementation of the research photo17 colour transform.
 * Each output depends on one native node; the OEM-owned table may be updated
 * in place. No FP/SIMD context, heap, task, lock or cache barrier is used here. */
#include "lut.h"
static int32_t clip(int64_t x){return x<0?0:x>PLUT_Q?PLUT_Q:(int32_t)x;}
static int32_t mul(int32_t a,int32_t b){return (int32_t)(((int64_t)a*b)/PLUT_Q);}
static int32_t curve(const uint32_t *t,int32_t x){
    uint32_t i=(uint32_t)x>>8,f=(uint32_t)x&255u;
    if(i>=4096)return (int32_t)t[4096];
    return (int32_t)t[i]+(int32_t)(((int64_t)((int32_t)t[i+1]-(int32_t)t[i])*f)/256);
}
static int32_t signed10(uint32_t x){return x&512?(int32_t)x-1024:(int32_t)x;}
static int32_t rounded(int64_t x,int32_t d){return x>=0?(int32_t)((x+d/2)/d):-(int32_t)((-x+d/2)/d);}
static int32_t bound(int32_t x,int32_t a,int32_t b){return x<a?a:x>b?b:x;}
static void sample(const LutAsset *a,const int32_t rgb[3],int32_t result[3]){
    uint32_t n=a->grid,lo[3],f[3],axis[3]={0,1,2},v[4];
    for(uint32_t j=0;j<3;j++){
        uint32_t x=(uint32_t)rgb[j]*(n-1),k=x>>20;
        lo[j]=k>=n-1?n-2:k;f[j]=x-(lo[j]<<20);
    }
    for(uint32_t i=0;i<2;i++)for(uint32_t j=i+1;j<3;j++)
        if(f[axis[j]]>f[axis[i]]){uint32_t k=axis[i];axis[i]=axis[j];axis[j]=k;}
    uint32_t p[3]={lo[0],lo[1],lo[2]};
    v[0]=3*(p[0]+n*(p[1]+n*p[2]));
    for(uint32_t j=0;j<3;j++){p[axis[j]]++;v[j+1]=3*(p[0]+n*(p[1]+n*p[2]));}
    uint32_t w[3]={f[axis[0]]-f[axis[1]],f[axis[1]]-f[axis[2]],f[axis[2]]};
    for(uint32_t c=0;c<3;c++){
        int32_t b=(int32_t)a->rgb[v[0]+c];int64_t s=(int64_t)b*PLUT_Q;
        for(uint32_t j=0;j<3;j++)s+=(int64_t)((int32_t)a->rgb[v[j+1]+c]-b)*w[j];
        result[c]=clip(s/PLUT_Q);
    }
}
static const uint32_t ev_gain[19]={
131072,165140,208064,262144,330281,416128,524288,660561,832255,
1048576,1321123,1664511,2097152,2642246,3329021,4194304,5284492,6658043,8388608};
int photo_transform(const uint32_t *in,uint32_t *out,uint32_t count,
                    const LutAsset *asset,const uint32_t *curves,const LutSelection *s){
    if(!s->look)return 0;
    for(uint32_t i=0;i<count;i++){
        uint32_t w=in[i];int32_t y=(int32_t)(w>>20),cb=signed10((w>>10)&1023),cr=signed10(w&1023);
        int32_t rgb[3]={clip(((int64_t)y<<10)+(int64_t)5743*cr/4),
            clip(((int64_t)y<<10)-((int64_t)1410*cb+2925*cr)/4),
            clip(((int64_t)y<<10)+(int64_t)7258*cb/4)};
        int32_t point[3]={rgb[0],rgb[1],rgb[2]},target[3];
        if(s->ev)for(uint32_t j=0;j<3;j++)
            point[j]=curve(curves+4097,clip(((int64_t)curve(curves,rgb[j])*ev_gain[s->ev+9])/PLUT_Q));
        sample(asset,point,target);
        if(s->contrast)for(uint32_t j=0;j<3;j++){
            int32_t x=target[j],delta=mul(mul(x,PLUT_Q-x),2*x-PLUT_Q);
            target[j]=clip(x+(int64_t)delta*s->contrast/5);
        }
        int32_t r=target[0]-rgb[0],g=target[1]-rgb[1],b=target[2]-rgb[2];
        y=bound(y+rounded((int64_t)612*r+1202*g+233*b,2097152),0,1023);
        cb=bound(cb+rounded(-(int64_t)346*r-678*g+1024*b,2097152),-512,511);
        cr=bound(cr+rounded((int64_t)1024*r-857*g-167*b,2097152),-512,511);
        if(s->saturation){cb=bound(rounded((int64_t)cb*(4+s->saturation),4),-512,511);
            cr=bound(rounded((int64_t)cr*(4+s->saturation),4),-512,511);}
        out[i]=((uint32_t)y<<20)|(((uint32_t)cb&1023)<<10)|((uint32_t)cr&1023);
    }
    return 1;
}
uint32_t photo_pack(uint32_t i,int32_t ev,int32_t sat,int32_t con){
    return i|((uint32_t)(ev+9)<<6)|((uint32_t)(sat+4)<<11)|((uint32_t)(con+4)<<15);
}
LutSelection photo_unpack(uint32_t p){
    LutSelection s={p&63,(int32_t)((p>>6)&31)-9,(int32_t)((p>>11)&15)-4,(int32_t)((p>>15)&15)-4};
    return s;
}
