/* Small card record for the OEM twelve-byte photo Q layout. Same file worker
 * and alternating-record format as the existing LUT parameter persistence. */
#include "qmenu.h"
PhotoQLayout photo_q_layout;
typedef struct {uint32_t magic,version,generation,present;uint8_t slots[12];uint32_t crc;} Record;
_Static_assert(sizeof(Record)==32,"Q layout card record");
static int valid(const Record *r){return r->magic==0x314c5150u&&r->version==1&&r->present<=1&&r->crc==photo_card_crc(r,28);}
void photo_q_storage_boot(void){
    Record a,b,*r=0;
    int av=photo_card_load(PLUT_DIR "PLQ0.CFG",&a,32)&&valid(&a);
    int bv=photo_card_load(PLUT_DIR "PLQ1.CFG",&b,32)&&valid(&b);
    if(av&&(!bv||(int32_t)(a.generation-b.generation)>0)){r=&a;photo_q_layout.slot=0;}
    else if(bv){r=&b;photo_q_layout.slot=1;}
    if(!r)return;
    photo_q_layout.present=r->present;photo_q_layout.generation=r->generation;
    for(uint32_t i=0;i<12;i++)photo_q_layout.slots[i]=r->slots[i];
}
void photo_q_storage_tick(void){
    uint32_t revision=photo_q_layout.revision;
    if(revision==photo_q_layout.saved)return;
    Record r;r.magic=0x314c5150u;r.version=1;r.generation=photo_q_layout.generation+1;r.present=1;
    for(uint32_t i=0;i<12;i++)r.slots[i]=photo_q_layout.slots[i];
    r.crc=photo_card_crc(&r,28);
    uint32_t slot=photo_q_layout.slot^1u;
    if(photo_card_save(slot?PLUT_DIR "PLQ1.CFG":PLUT_DIR "PLQ0.CFG",&r,32)){
        photo_q_layout.slot=slot;photo_q_layout.generation=r.generation;
    }
    photo_q_layout.saved=revision;
}
