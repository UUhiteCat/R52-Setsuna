#ifndef OGBOOT_MENU_UI_H
#define OGBOOT_MENU_UI_H
#include <stdint.h>
#include <stddef.h>
#define OGBOOT_MENU_FUNC 0x48510001u
#define OGBOOT_OG_MENU_FUNC 0x48510002u
#define OGBOOT_HQ_BIT 1u
#define OGBOOT_RAW_FEATURE 2u
#define OGBOOT_RAW_MASK 6u
static inline int ogboot_state_valid(uint32_t state){
 return (state&7u)<=5u && (state>>3)<=6u;
}
enum { OGBOOT_RAW_NATIVE=0, OGBOOT_RAW_FULL=1, OGBOOT_RAW_VERTICAL=2 };
static inline uint32_t ogboot_raw_mode(uint32_t state){return (state&OGBOOT_RAW_MASK)>>1;}
#define OGBOOT_GUI_INDEX 238u
#define OGBOOT_OG_GUI_INDEX 239u
typedef struct {
 uint64_t x[31],sp;uint8_t q[32][16];uint64_t nzcv,fpcr,fpsr,result;
} OGBOOTFrame;
_Static_assert(sizeof(OGBOOTFrame)==800,"existing native gateway ABI");
enum {OGBOOT_ENTRY=0,OGBOOT_AFTER_BLOCK=1,OGBOOT_AFTER_RETURN=2};
enum {OGBOOT_CONTINUE=0,OGBOOT_RETURN=1};
typedef struct {uint32_t requested,revision,applied,applied_revision,applied_valid,sealed;} OGBOOTSelection;
typedef struct {uint32_t func;uint16_t widget,pad;} OGBOOTRow;
void ogboot_menu_init(uint32_t requested); /* Startup, before GUI publication. */
int ogboot_selection(OGBOOTSelection *out);
int ogboot_request(uint32_t value); /* GUI confirmation only; RAM work. */
/* Integration owner reports the value actually applied at its chosen boundary.
 * A newer GUI request may already exist; revision keeps that pending visible. */
int ogboot_mark_applied(uint32_t value,uint32_t request_revision);
int ogboot_pending(void); /* -1 snapshot unavailable, 0 applied, 1 pending. */
int ogboot_cancel_pending(void); /* Confirm a return to the known applied value. */
int ogboot_request_seal(uint32_t value,uint32_t revision); /* Final worker claim. */
void ogboot_request_unseal(void); /* Before reboot dispatch only. */
int ogboot_menu_after_rows(uint32_t page,volatile OGBOOTRow rows[7]);
uint32_t ogboot_menu_dispatch(uint64_t site,uint32_t phase,OGBOOTFrame *,const OGBOOTFrame *entry);

typedef struct {
 void *context;
 int32_t (*open_read)(void *,const char *);
 int32_t (*create)(void *,const char *);
 int64_t (*read)(void *,int32_t,void *,uint32_t);
 int64_t (*write)(void *,int32_t,const void *,uint32_t);
 int32_t (*close)(void *,int32_t);
 int32_t (*remove)(void *,const char *);
} OGBOOTIO;
typedef struct {
 uint32_t ready,seq,request,saved,seen,generation,slot,have,due,failures,error,saves;
 uint32_t durable,request_revision,durable_revision,inflight;
} OGBOOTStore;
extern OGBOOTStore ogboot_store;
extern const OGBOOTIO ogboot_native111_io;
/* One existing file-owning worker only; no GUI/image I/O, new task or shutdown hook.
 * Boot must finish before publishing menu/gate. Off on missing/invalid records. */
int ogboot_persistence_boot(const OGBOOTIO *);
int ogboot_persistence_tick(const OGBOOTIO *,uint32_t now_ms);
void ogboot_confirmed(uint32_t value,uint32_t revision);
#endif

int ogboot_request_feature(uint32_t feature,uint32_t value);
