#ifndef HQ60_MENU_UI_H
#define HQ60_MENU_UI_H
#include <stdint.h>
#include <stddef.h>
#define HQ60_MENU_FUNC 0x48510001u
#define HQ60_GUI_INDEX 238u
typedef struct {
 uint64_t x[31],sp;uint8_t q[32][16];uint64_t nzcv,fpcr,fpsr,result;
} HQ60Frame;
_Static_assert(sizeof(HQ60Frame)==800,"existing native gateway ABI");
enum {HQ60_ENTRY=0,HQ60_AFTER_BLOCK=1,HQ60_AFTER_RETURN=2};
enum {HQ60_CONTINUE=0,HQ60_RETURN=1};
typedef struct {uint32_t requested,revision,applied,applied_revision,applied_valid,sealed;} HQ60Selection;
typedef struct {uint32_t func;uint16_t widget,pad;} HQ60Row;
void hq60_menu_init(uint32_t requested); /* Startup, before GUI publication. */
int hq60_selection(HQ60Selection *out);
int hq60_request(uint32_t value); /* GUI confirmation only; RAM work. */
/* Integration owner reports the value actually applied at its chosen boundary.
 * A newer GUI request may already exist; revision keeps that pending visible. */
int hq60_mark_applied(uint32_t value,uint32_t request_revision);
int hq60_pending(void); /* -1 snapshot unavailable, 0 applied, 1 pending. */
int hq60_cancel_pending(void); /* Confirm a return to the known applied value. */
int hq60_request_seal(uint32_t value,uint32_t revision); /* Final worker claim. */
void hq60_request_unseal(void); /* Before reboot dispatch only. */
int hq60_menu_after_rows(uint32_t page,volatile HQ60Row rows[7]);
uint32_t hq60_menu_dispatch(uint64_t site,uint32_t phase,HQ60Frame *,const HQ60Frame *entry);

typedef struct {
 void *context;
 int32_t (*open_read)(void *,const char *);
 int32_t (*create)(void *,const char *);
 int64_t (*read)(void *,int32_t,void *,uint32_t);
 int64_t (*write)(void *,int32_t,const void *,uint32_t);
 int32_t (*close)(void *,int32_t);
 int32_t (*remove)(void *,const char *);
} HQ60IO;
typedef struct {
 uint32_t ready,seq,request,saved,seen,generation,slot,have,due,failures,error,saves;
 uint32_t durable,request_revision,durable_revision,inflight;
} HQ60Store;
extern HQ60Store hq60_store;
extern const HQ60IO hq60_native111_io;
/* One existing file-owning worker only; no GUI/image I/O, new task or shutdown hook.
 * Boot must finish before publishing menu/gate. Off on missing/invalid records. */
int hq60_persistence_boot(const HQ60IO *);
int hq60_persistence_tick(const HQ60IO *,uint32_t now_ms);
void hq60_confirmed(uint32_t value,uint32_t revision);
#endif
