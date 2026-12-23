#ifndef R52_PHOTO_LUT_H
#define R52_PHOTO_LUT_H
#include <stdint.h>
#include <stddef.h>
#define PLUT_MAX 32u
#define PLUT_CAPACITY 16u
#define PLUT_SLOT_BYTES (32u+33u*33u*33u*12u)
#define PLUT_DIR "A:/PHOTO_LUT/"
#define PLUT_CACHE PLUT_DIR "Cache/"
#define PLUT_LIBRARY PLUT_DIR "Library/"
#define PLUT_WORDS 4913u
#define PLUT_HEADER 140u
#define PLUT_Q 1048576
#define PLUT_FILENAME 64u
typedef struct { uint32_t grid,bytes; const uint32_t *rgb; char filename[PLUT_FILENAME],name[PLUT_FILENAME]; } LutAsset;
typedef struct { uint32_t value,resource; const char *text; uint32_t icon,pad; } LutOption;
typedef struct { uint64_t x[31],sp,q[64],nzcv,fpcr,fpsr,result; } NativeFrame;
_Static_assert(sizeof(NativeFrame)==800,"V7 native gateway frame");
typedef struct { uint32_t look; int32_t ev,saturation,contrast; } LutSelection;
typedef struct {
    uint32_t ready,count,request,revision,saved_revision,generation,slot;
    int32_t error;
    LutAsset assets[PLUT_MAX];
    LutOption options[PLUT_MAX+1];
    uint32_t profiles[PLUT_MAX];
    uint32_t *curves;
    uint32_t *baseline;
    uint8_t header[PLUT_HEADER];
    uint32_t have_baseline;
    uint32_t calls[8],applied[8];
    uint32_t fault;
    uint32_t present,order[PLUT_CAPACITY+1];
    uint8_t *pool;
} LutState;
extern LutState photo;
uint32_t photo_pack(uint32_t index,int32_t ev,int32_t saturation,int32_t contrast);
LutSelection photo_unpack(uint32_t packed);
int photo_transform(const uint32_t *,uint32_t *,uint32_t,
                    const LutAsset *,const uint32_t *,const LutSelection *);
int photo_storage_boot(void);
void photo_storage_tick(void);
uint32_t photo_selected_index(void);
uint32_t photo_slot(uint32_t);
int photo_manage_start(uint32_t,uint32_t);
const LutOption *photo_manage_options(uint32_t *);
const char *photo_manage_status(void);
uint32_t photo_menu(uint64_t,uint32_t,NativeFrame *,const NativeFrame *);
uint32_t photo_image(uint64_t,uint32_t,NativeFrame *,const NativeFrame *);
uint32_t photo_dispatch(uint64_t,uint32_t,NativeFrame *,const NativeFrame *);
#endif
