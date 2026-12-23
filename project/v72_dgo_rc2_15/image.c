/* FW1.3.2 photo17 producers and the four existing ImgSchePath consumers.
 * Consumer tables belong to their serialized native routes. The original
 * submit/wait/return sequence is retained; there are no private waits/leases.
 * The first eligible photo17 input is the base picture style for this boot. */
#include "lut.h"
#include "image_worker.h"
typedef struct {uintptr_t a;uint64_t old[10],token;uint32_t bound,route,upload,waited;} Call;
_Static_assert(sizeof(Call)<=128,"preserve SimpleReview workspace at entry +384");
ConsumerTable tables[4];
static uint64_t observed_token,hardware_token[2];
static uint32_t baseline_requested;
static Call *inflight[4];
struct {uint32_t uploads[3],upload_skips[3],waits[3],wait_skips[3],not_ready;} photo_transfer_diag;
/* A native 17-grid upload can be followed by a separate 25-grid upload.
 * Remember that local upload only; never leave OEM descriptor words changed
 * or invoke a whole image/geometry prepare to undo our colour binding. */
static uintptr_t uploaded17[2];
static const uint16_t fields[4][10]={
 {1280,1288,1296,1304,1312,1408,1416,1420,1472,1480},
 {1948,1952,1960,1968,1944,1976,1984,1988,1992,1988},
 {3808,3816,3824,3832,3840,3792,3800,3804,3888,3896},
 {5452,5456,5464,5472,5448,5480,5488,5492,0,0}};
static const uint8_t widths[10]={4,8,8,8,4,8,4,4,8,4};
static uint32_t u32(uintptr_t p){return *(const uint32_t *)p;}
static uintptr_t ptr(uintptr_t p){return *(const uintptr_t *)p;}
static void copy(void *d,const void *s,uint32_t n){uint8_t *a=d;const uint8_t *b=s;for(uint32_t i=0;i<n;i++)a[i]=b[i];}
static uint64_t readn(uintptr_t p,uint32_t n){uint64_t x=0;for(uint32_t i=0;i<n;i++)x|=(uint64_t)((const uint8_t *)p)[i]<<(i*8);return x;}
static void writen(uintptr_t p,uint32_t n,uint64_t x){for(uint32_t i=0;i<n;i++)((uint8_t *)p)[i]=(uint8_t)(x>>(8*i));}
static int still(void){
    uintptr_t gui=*(volatile const uintptr_t *)0x232ec0;
    return gui&&*(volatile const uint32_t *)(gui+0x960)==1;
}
int photo_available(void){
    /* Reuse the existing V7 settings publication. Its ready state is set
     * after the file bootstrap and all photo allocations have returned. */
    uint32_t selection[6];
    return ((int(*)(uint32_t *))0x7801b4)(selection)&&photo.ready;
}
int photo_image_prepare(void){
    uint8_t *p=((void *(*)(uint64_t))0xe144ba00)(4u*19904u);
    if(!p)return 0;
    if(!photo_worker_prepare()){((void(*)(void *))0xe144ba20)(p);return 0;}
    for(uint32_t i=0;i<4;i++)tables[i].image=p+i*19904u;
    return 1;
}
static int compose_current(uint32_t *input,uint32_t *output,uint32_t packed,const LutAsset *asset){
    LutSelection s=photo_unpack(packed);
    return photo_transform(input,output,PLUT_WORDS,asset,photo.curves,&s);
}
static void producer(uint64_t site,NativeFrame *f){
    if(!photo_available()||photo.fault||!still())return;
    uint64_t token=photo_prepared_token();
    uint32_t packed=(token&PHOTO_PREPARED_VALID)?(uint32_t)(token&PHOTO_PREPARED_PACKED):0;
    if(site==0xe1239990){
        /* If file loading finished after the initial native calculation,
         * ask once for a pristine baseline through this normal producer
         * entry. Do not bind/compose on the frame task while it is absent. */
        if(!photo.have_baseline&&(photo.request&63u)&&!baseline_requested){
            baseline_requested=1;
            ((void(*)(uintptr_t))0xe1237c60)((uintptr_t)f->x[0]);return;
        }
        if(token!=observed_token){
            if((packed|(uint32_t)observed_token)&63u)
                ((void(*)(uintptr_t))0xe1237c60)((uintptr_t)f->x[0]);
            observed_token=token;
        }
        return;
    }
    uintptr_t d=0,shadow=0;
    unsigned route=site==0xe12a1348?0:1;photo.calls[route]++;
    if(!route){
        uintptr_t ctx=f->x[24],pack=f->x[21];
        if(!ctx||!pack)return;
        uint32_t mode=u32(ctx+52);
        if((mode!=0&&mode!=2&&mode!=3)||u32(ctx+640)||u32(ctx+824))return;
        d=ptr(pack+136);
        uintptr_t base=ptr(pack+152);shadow=ptr(pack+80);
        if(shadow!=base+66576)shadow=0;
    }else{
        if(f->x[0]!=20||f->x[3]!=0xe12ceb80||!f->x[25])return;
        d=f->x[25]+22004;
    }
    if(!d||u32(d)!=1||u32(d+4)!=PLUT_WORDS||u32(d+8)!=17)return;
    uint32_t *words=(uint32_t *)(d+PLUT_HEADER);
    if(!route&&!photo.have_baseline){
        copy(photo.header,(const void *)d,PLUT_HEADER);
        copy(photo.baseline,words,PLUT_WORDS*4);
        photo_atomic_store32(&photo.have_baseline,1);
    }
    if(!(packed&63u))return;
    const LutAsset *asset=&photo.assets[(packed&63u)-1];
    compose_current(words,words,packed,asset);
    if(shadow)compose_current((uint32_t *)shadow,(uint32_t *)shadow,packed,asset);
    photo.applied[route]++;
}
static void restore(Call *c){
    const uint16_t *f=fields[c->route];uint32_t n=c->route==3?8:10;
    for(uint32_t i=0;i<n;i++)writen(c->a+f[i],widths[i],c->old[i]);
    if(c->route==0||c->route==2)uploaded17[c->route/2]=c->a;
}
uint32_t photo_image(uint64_t site,uint32_t phase,NativeFrame *f,const NativeFrame *entry){
    if(site==0xe0621510||site==0xe0625900||site==0xe0622290){
        if(phase==0){
            hardware_token[site==0xe0622290]=0;
            if(site!=0xe0622290)uploaded17[site==0xe0625900]=0;
        }
        return 0; /* Canon owns the real prepare timing. */
    }
    if(site==0xe062180c||site==0xe0625b0c){
        /* Hooked at the upload block, after Canon's own control==1/grid==25
         * checks. The function entries E06217F0/E0625AF0 must stay native:
         * E0621808/E0625B08 branch back to their +0xC RET (V7.1 magnify UDF). */
        uint32_t route=site==0xe0625b0c;
        if(phase==0&&uploaded17[route]&&uploaded17[route]==f->x[0]){
            f->result=0;return 1; /* This descriptor's LUT was already uploaded. */
        }
        return 0;
    }
    if(site==0xe1239990||site==0xe12a1348||site==0xe12cee78){
        if(phase==0)producer(site,f);return 0;
    }
    if(site==0xe0621748||site==0xe0622480||site==0xe0625a8c||
       site==0xe0621768||site==0xe06224a0||site==0xe0625aac){
        uint32_t route=(site==0xe0622480||site==0xe06224a0)?1:
            (site==0xe0625a8c||site==0xe0625aac)?2:0;
        uint32_t wait=site==0xe0621768||site==0xe06224a0||site==0xe0625aac;
        Call *c=inflight[route];
        if(phase==0&&c&&c->bound){
            if(!c->upload){
                if(wait)photo_transfer_diag.wait_skips[route]++;else photo_transfer_diag.upload_skips[route]++;
                f->result=0;return 1;
            }
            if(wait)photo_transfer_diag.waits[route]++;else photo_transfer_diag.uploads[route]++;
            if(!wait)photo_lut_log(3,route,(uint32_t)(c->token>>32));
        }
        if(phase==1&&wait){
            if(c&&c->bound)photo_lut_log(4,route,(uint32_t)f->x[0]);
            if(f->x[0]&1u)photo.fault=1;
            else if(c&&c->bound)c->waited=1;
        }
        return 0;
    }
    uint32_t route;
    switch(site){
    case 0xe0621660:route=0;break;case 0xe06223b0:route=1;break;
    case 0xe06259d0:route=2;break;case 0xe0628060:route=3;break;
    default:return 0;
    }
    Call *c=(Call *)((uintptr_t)entry+256);
    if(phase==2){
        if(c->bound){
            restore(c);
            if(route<3&&c->upload&&c->waited&&!photo.fault)hardware_token[route==1]=c->token;
        }else hardware_token[route==1]=0;
        if(route==3)hardware_token[0]=0;
        inflight[route]=0;return 0;
    }
    if(phase!=0)return 0;
    c->bound=0;c->route=route;c->a=f->x[0];c->waited=0;inflight[route]=c;
    if(route==0||route==2)uploaded17[route/2]=0;
    photo.calls[route+2]++;
    if(!photo_available()||photo.fault||!photo.have_baseline||!still())return 0;
    uint64_t token=photo_prepared_token();
    if(!(token&PHOTO_PREPARED_VALID)||!(token&63u)){photo_transfer_diag.not_ready++;return 0;}
    ConsumerTable *t=&tables[route];
    if(!t->valid||t->token!=token){
        if(!photo_prepared_copy(token,t->image)){photo_transfer_diag.not_ready++;return 0;}
        uint64_t mapped=0;
        if(((int(*)(uint64_t *,const void *,uint64_t,uint32_t,uint32_t))0xe14871a4)
             (&mapped,t->image+192,PLUT_WORDS*4,0,1))return 0;
        t->mapped=mapped;t->selection=(uint32_t)(token&PHOTO_PREPARED_PACKED);
        t->revision=(uint32_t)(token>>32);t->token=token;t->valid=1;
    }
    c->token=token;c->upload=route==3||hardware_token[route==1]!=token;
    const uint16_t *p=fields[route];uint32_t n=route==3?8:10;
    for(uint32_t i=0;i<n;i++)c->old[i]=readn(c->a+p[i],widths[i]);
    uintptr_t h=(uintptr_t)t->image;
    writen(c->a+p[0],4,u32(h+56));writen(c->a+p[1],8,h+12);
    writen(c->a+p[2],8,h+60);writen(c->a+p[3],8,h+88);
    writen(c->a+p[5],8,h+192);writen(c->a+p[6],4,PLUT_WORDS);writen(c->a+p[7],4,17);
    if(route!=3){writen(c->a+p[8],8,t->mapped);writen(c->a+p[9],4,17);}
    writen(c->a+p[4],4,1);c->bound=1;photo.applied[route+2]++;
    return 0;
}
