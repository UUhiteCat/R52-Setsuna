#include "qmenu.h"
#include "native_ui.h"
#include "image_worker.h"
#include "dgo.h"
/* Linker-defined trampolines replay the original V7.0 prologues. */
extern uint32_t original_menu(uint64_t,uint32_t,NativeFrame *,const NativeFrame *);
extern int original_storage_boot(const void *);
extern int original_service_tick(void *,uint32_t);
extern int photo_image_prepare(void);
extern void photo_publish(uint32_t);
uint32_t photo_gui_dispatch(uint64_t site,uint32_t phase,NativeFrame *f,const NativeFrame *entry){
    if(photo_menu(site,phase,f,entry))return 1;
    return original_menu(site,phase,f,entry);
}
int photo_boot_files(const void *io){
    int loaded=photo_storage_boot();
    photo_q_storage_boot();
    if(loaded){
        if(photo_image_prepare())photo.ready=1;
        else photo.error=11;
    }
    photo_image_request_changed();
    dgo_boot_files();
    /* Original persistence/startup publishes readiness after these writes. */
    return original_storage_boot(io);
}
int photo_service_tick(void *service,uint32_t now){
    int result=original_service_tick(service,now);
    photo_image_worker_tick(now);
    photo_storage_tick();photo_q_storage_tick();dgo_storage_tick();return result;
}
#include "simple_review.h"
uint32_t photo_dispatch(uint64_t site,uint32_t phase,NativeFrame *f,const NativeFrame *entry){
    if(site==0xe085d670&&phase==0)return photo_ui_native_factory(f);
    if(site==0xe08602e0&&phase==0&&f->x[0]==0x4c550001u){f->result=photo_ui_start_native()?0:1;return 1;}
    if(site==0x7776b4){if(phase==0){photo_publish((uint32_t)f->x[0]);dgo_publish((uint32_t)f->x[0]);}return 0;}
    if(site==0xe0e79030||site==0xe0e7ac60||site==0xe0f7c840||site==0xe05a9120||site==0xe0e63550||site==0xe0e580e0||site==0xe12f8740||site==0xe0e63600||site==0xe05afc24||site==0xe0ea2e64||site==0xe0ea81f4||site==0xe0ea5ad0||site==0xe0eaa30c||site==0xe0e7b694||site==0xe0e7a0ac)
        return dgo_dispatch(site,phase,f);
    if(site==0xe12cee78 && phase==0)dgo_review(f);
    if(site==0xe12a1348 && phase==0)quick_note_shadow(f->x[21]);
    if(site==0xe0628060){
        ReviewCopy *scratch=(ReviewCopy *)((uintptr_t)entry+QR_COPY);
        if(phase==0)quick_begin(f->x[0],scratch);
        if(phase==2)quick_end(entry->x[0],scratch);
    }
    if(photo_qmenu(site,phase,f,entry))return 1;
    uint32_t rc=photo_image(site,phase,f,entry);
    if(site==0xe0628060 && phase==0){
        ReviewCopy *scratch=(ReviewCopy *)((uintptr_t)entry+QR_COPY);
        if(scratch->tone)quick_tone(f->x[0],scratch);
    }
    return rc;
}
