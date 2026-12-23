/* One existing OGSettings writer, one serialized ImgSchePath copy reader.
 * No waits: a busy back bank or changing publication defers to the next
 * existing callback. GPU reads only the consumer-owned resident copies. */
#include "image_worker.h"
__attribute__((noinline)) uint32_t photo_atomic_load32(const uint32_t *p){return __atomic_load_n(p,__ATOMIC_SEQ_CST);}
__attribute__((noinline)) void photo_atomic_store32(uint32_t *p,uint32_t v){__atomic_store_n(p,v,__ATOMIC_SEQ_CST);}
__attribute__((noinline)) uint64_t photo_atomic_load64(const uint64_t *p){return __atomic_load_n(p,__ATOMIC_SEQ_CST);}
__attribute__((noinline)) void photo_atomic_store64(uint64_t *p,uint64_t v){__atomic_store_n(p,v,__ATOMIC_SEQ_CST);}
static uint8_t *banks;
static uint64_t published,deferred,requested;
static uint32_t reader_bank,clock_ms;
typedef struct {uint32_t compositions,discarded,bank_busy,copies,copy_changed;} WorkerDiag;
WorkerDiag photo_worker_diag;
void photo_lut_log(uint32_t event,uint32_t first,uint32_t second){
    /* Existing RAM log only: change/upload boundaries, never every frame.
     * 1=compose begin, 2=published, 3=upload begin, 4=actual wait return. */
    ((void(*)(int,uint32_t,const char *,...))0xe053b650)(-0x39,6,"PL10 %u %u %u",event,first,second);
}
typedef uint32_t Word __attribute__((may_alias));
static void copy_words(void *d,const void *s,uint32_t n){
    Word *out=d;const Word *in=s;for(uint32_t i=0;i<n/4;i++)out[i]=in[i];
}
int photo_worker_prepare(void){
    banks=((void *(*)(uint64_t))0xe144ba00)(2u*PHOTO_TABLE_BYTES);
    return banks!=0;
}
uint64_t photo_prepared_token(void){return photo_atomic_load64(&published);}
void photo_image_request_changed(void){
    photo_atomic_store64(&requested,((uint64_t)photo.revision<<32)|photo.request|PHOTO_PREPARED_VALID);
}
void photo_defer_revision(uint32_t revision){
    uint32_t due=photo_atomic_load32(&clock_ms)+200;
    photo_atomic_store64(&deferred,((uint64_t)revision<<32)|due);
}
int photo_selection_settled(void){
    uint64_t wanted=photo_atomic_load64(&requested);
    if(!(wanted&PHOTO_PREPARED_VALID)||(uint32_t)(wanted>>32)!=photo.revision||
       (wanted&PHOTO_PREPARED_PACKED)!=photo.request)return 0;
    uint64_t d=photo_atomic_load64(&deferred);
    return !d||(uint32_t)(d>>32)!=(uint32_t)(wanted>>32)||
        (int32_t)(photo_atomic_load32(&clock_ms)-(uint32_t)d)>=0;
}
void photo_image_worker_tick(uint32_t now){
    photo_atomic_store32(&clock_ms,now);
    if(!photo.ready||photo.fault||!photo_selection_settled())return;
    uint64_t wanted=photo_atomic_load64(&requested);
    uint32_t revision=(uint32_t)(wanted>>32),packed=(uint32_t)(wanted&PHOTO_PREPARED_PACKED);
    uint64_t current=photo_prepared_token();
    if((current&PHOTO_PREPARED_VALID)&&(uint32_t)(current>>32)==revision&&
       (current&PHOTO_PREPARED_PACKED)==packed)return;
    uint32_t bank=(current&PHOTO_PREPARED_BANK)?0:1;
    uint64_t token=((uint64_t)revision<<32)|packed|PHOTO_PREPARED_VALID|
        (bank?PHOTO_PREPARED_BANK:0);
    if(!(packed&63u)){photo_atomic_store64(&published,token);return;}
    if(!banks||!photo_atomic_load32(&photo.have_baseline))return;
    if(photo_atomic_load32(&reader_bank)==bank+1){photo_worker_diag.bank_busy++;return;}
    uint8_t *out=banks+bank*PHOTO_TABLE_BYTES;
    LutSelection selection=photo_unpack(packed);
    photo_lut_log(1,revision,selection.look);
    copy_words(out,photo.header,PLUT_HEADER);
    photo_transform(photo.baseline,(uint32_t *)(out+192),PLUT_WORDS,
        &photo.assets[selection.look-1],photo.curves,&selection);
    photo_worker_diag.compositions++;
    if(photo_atomic_load64(&requested)!=wanted){photo_worker_diag.discarded++;return;}
    photo_atomic_store64(&published,token);
    photo_lut_log(2,revision,selection.look);
}
int photo_prepared_copy(uint64_t token,uint8_t *destination){
    if(!(token&PHOTO_PREPARED_VALID)||!(token&63u))return 0;
    uint32_t bank=(token&PHOTO_PREPARED_BANK)?1:0;
    photo_atomic_store32(&reader_bank,bank+1);
    if(photo_prepared_token()!=token){
        photo_atomic_store32(&reader_bank,0);photo_worker_diag.copy_changed++;return 0;
    }
    const uint8_t *input=banks+bank*PHOTO_TABLE_BYTES;
    copy_words(destination,input,PLUT_HEADER);
    copy_words(destination+192,input+192,PLUT_WORDS*4);
    photo_atomic_store32(&reader_bank,0);photo_worker_diag.copies++;return 1;
}
