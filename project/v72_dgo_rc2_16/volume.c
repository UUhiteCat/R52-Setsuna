/* RC2.16, FW 1.3.2. One owner: OGSettings. Never called by the shutter or GUI.
 * Main and S1 records describe the same generation but different file lengths.
 * Only private copies of plugin strings in RAM are changed. */
#include <stdint.h>
#include "paths.h"
typedef struct {
    void *context;
    int (*open_read)(void *,const char *);
    int (*open_update)(void *,const char *);
    int64_t (*seek)(void *,int,int64_t,uint32_t);
    int64_t (*read)(void *,int,void *,uint32_t);
    int64_t (*write)(void *,int,const void *,uint32_t);
    int (*close)(void *,int);
} IO;
typedef struct {
    uint32_t magic, state, probes, a, b, drive, ticks, reserved;
} Volume;
extern volatile Volume volume_receipt;
extern const uint32_t volume_stamp[4];
extern const IO og_image_io;
extern const uint32_t loaded_control[8];
extern const volatile uint32_t fio_init_complete;
extern uint32_t photo_card_crc(const void *,uint32_t);
extern int original_service_tick(void *,uint32_t);
extern int photo_service_tick(void *,uint32_t);
enum { WAITING=0, BOUND=1, AMBIGUOUS=2, TIMEOUT=3, INVALID_BOOT=4 };
enum { MISSING=0, MATCH=1, OTHER_MAIN=2, OTHER_BUILD=3, NO_PEER=4, OTHER_PEER=5, IO_ERROR=6 };
#define EXPECTED(p,off) (*(const uint32_t *)((const uint8_t *)(p)+(off)))

static int read_at(int fd,uint32_t pos,void *dst,uint32_t bytes){
    const IO *io=&og_image_io;
    if(io->seek(io->context,fd,pos,0)!=pos)return 0;
    uint8_t *p=dst;
    while(bytes){
        int64_t n=io->read(io->context,fd,p,bytes);
        if(n<=0 || n>bytes)return 0;
        bytes-=(uint32_t)n;p+=n;
    }
    return 1;
}
static int check_image(char *name,uint32_t size,uint32_t offset,int peer){
    const IO *io=&og_image_io;
    int fd=io->open_read(io->context,name);
    if(fd<0)return peer?NO_PEER:MISSING;
    uint32_t rec[8];
    int result=peer?OTHER_PEER:OTHER_MAIN;
    if(io->seek(io->context,fd,0,2)!=size)goto done;
    if(!read_at(fd,offset,rec,32)){result=IO_ERROR;goto done;}
    for(unsigned i=0;i<6;i++)if(rec[i]!=loaded_control[i])goto done;
    if(rec[6]!=size||rec[7]!=photo_card_crc(rec,28))goto done;
    if(!peer){
        if(rec[7]!=loaded_control[7])goto done;
        if(!read_at(fd,STAMP_OFFSET,rec,16)){result=IO_ERROR;goto done;}
        result=OTHER_BUILD;
        for(unsigned i=0;i<4;i++)if(rec[i]!=volume_stamp[i])goto done;
    }
    result=MATCH;
done:
    return io->close(io->context,fd)?IO_ERROR:result;
}
static int probe(char drive){
    /* Construct on the stack, never mutate a path before both probes finish. */
    char path[20];
    const uint8_t *main=(const uint8_t *)MAIN_PATH;
    const uint8_t *s1=(const uint8_t *)S1_PATH;
    path[0]=drive;
    for(unsigned i=1;i<sizeof("A:/AUTOEXEC.BIN");i++)path[i]=main[i];
    int result=check_image(path,MAIN_BYTES,0x1fc0,0);
    if(result!=MATCH)return result;
    for(unsigned i=1;i<sizeof("A:/S1_AUTOEXEC.BIN");i++)path[i]=s1[i];
    return check_image(path,0xc800,0xfe0,1);
}
/* Native task period is 100 ms. Before binding: no worker writes, no sleep
 * or spin. Allow a late filesystem up to 32 probes spaced three ticks apart. */
int volume_tick(void *service,uint32_t now){
    volatile Volume *v=&volume_receipt;
    if(v->state==BOUND)return photo_service_tick(service,now);
    if(v->state!=WAITING || !service || !fio_init_complete)return 0;
    v->magic=0x36315652;
    if(!EXPECTED(service,0x68)){v->state=INVALID_BOOT;return 0;}
    if(v->ticks++%3u)return 0;
    v->probes++;
    int a=probe('A'),b=probe('B');
    v->a=a;v->b=b;
    if(a==MATCH && b==MATCH){v->state=AMBIGUOUS;return 0;}
    if(a==MATCH || b==MATCH){
        uint8_t drive=a==MATCH?'A':'B';
        /* Only the storage task uses these paths. The original gate checks
         * the bound image again before any settings or photo worker can run. */
        for(unsigned i=0;i<sizeof(paths)/sizeof(paths[0]);i++)
            *(volatile uint8_t *)(uintptr_t)paths[i]=drive;
        int rc=original_service_tick(service,now);
        if(EXPECTED(service,0x134)){
            v->drive=drive;v->state=BOUND;
            return rc;
        }
    }
    if(v->probes>=32)v->state=TIMEOUT;
    return 0;
}
