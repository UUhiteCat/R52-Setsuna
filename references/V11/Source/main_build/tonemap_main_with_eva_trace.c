#include <stdint.h>
#include <stddef.h>
#include "main_tonemap_contract.h"
#include "tm_arg0.h"
#include "sraw_tm_contract.h"
#include "sraw_preview_fork.h"
extern uint32_t fullheight_enabled(void);
typedef struct {
 uint32_t magic,recipe,generation,active,pending,init_calls,init_applied,length_calls;
 uint32_t reason,cap,lv_pprch_diag,selector,pending_generation,invalidations,configured_generation,pending_selector;
 uint64_t last_record,last_primary;uint32_t local_mode,paired_mode;
 uint32_t last_length_reason,pools_validated;
 uint32_t last_init_cap,last_init_selector,last_init_local_mode,last_init_paired_mode;
 uint64_t last_init_record,last_init_primary;
} TmState;
__attribute__((section(".proxy3.state"),used)) volatile TmState fullheight_tm_state;
#define T fullheight_tm_state
static uint32_t rd(uintptr_t a){return *(volatile const uint32_t *)a;}
static uint64_t rq(uintptr_t a){return *(volatile const uint64_t *)a;}
static void fence(void){__asm__ volatile("dmb sy":::"memory");}
static int bytes_equal(const volatile uint8_t *a,const uint8_t *b,size_t n){for(size_t i=0;i<n;i++)if(a[i]!=b[i])return 0;return 1;}
static uint32_t fail(uint32_t reason){T.last_length_reason=reason;return 0;}
/* E063F164/F168 and E063F234/F238 publish these actual allocation rows.
 * E063EAC0 consumes their base/count/stride without consulting mode fields.
 * Mode zero can therefore never stand in for missing allocation capacity. */
typedef struct { uint64_t base; uint32_t count,stride; } PoolSnapshot;
static int pools(PoolSnapshot *out,int compare,uint32_t selector){
 static const uint32_t raw_strides[7]={175446,44204,204,175446,44204,204,4177920};
 static const uint32_t sraw_strides[7]={175446,44204,204,175446,44204,204,4177920};
 const uint32_t *strides=selector==3u?sraw_strides:raw_strides;
 for(unsigned i=0;i<7;i++){
  uintptr_t p=(i<3?0x22f588u:0x22f750u)+24u*(i==6?1u:5u+i%3u);
  uint64_t base=rq(p);uint32_t count=rd(p+8),stride=rd(p+12);
  if(!base||count!=(i==6?3u:2u)||stride<strides[i])return 0;
  if(compare){if(out[i].base!=base||out[i].count!=count||out[i].stride!=stride)return 0;}
  else {out[i].base=base;out[i].count=count;out[i].stride=stride;}
 }
 return 1;
}
static void s16_tm_prepare_inherited(const uint8_t *a0,const uint8_t *a1,const uint8_t *a2,uint8_t *a3,uintptr_t sp){
 T.magic=0x4d544846;T.recipe=0x53313601;T.init_calls++;
 /* Failed attempts need their own snapshots; completed-configuration fields
  * above remain unchanged until a matching configuration is accepted. */
 T.last_init_cap=rd(0x22d3d4);T.last_init_selector=rd(0x102478);
 T.last_init_local_mode=rd(0x22f560);T.last_init_paired_mode=rd(0x22f564);
 T.last_init_record=rq(0x2ed6a0);T.last_init_primary=rq(0x2ed630);
 /* Never downgrade lengths while the previous hardware configuration is
  * still active. Pending2 means the original native init will configure its
  * unmodified grid; pending3 means ToneMap configuration is skipped. */
 T.pending=(rd(0x2eedd8+0x44)==1u)?2u:3u;
 if(T.generation==0xffffffffu){T.invalidations++;T.reason=1;return;}T.generation++;
 if(T.pending==3u){T.reason=15;return;}
 if(!fullheight_enabled()){T.reason=2;return;}
 PoolSnapshot allocation[7];T.pools_validated=0;
 if(!pools(allocation,0,rd(0x102478))){T.reason=14;return;}
 if((sp&15u)||sp>UINTPTR_MAX-0x220u||(uintptr_t)a0!=sp+0x190u||
    (uintptr_t)a1!=sp+0x48u||(uintptr_t)a2!=sp+0xa0u||(uintptr_t)a3!=sp+0x108u){T.reason=3;return;}
 uint64_t record=rq(0x2ed6a0),primary=rq(0x2ed630);
 uint32_t sraw=rd(0x102478)==3u;
 const uint8_t *expected_arg0=sraw?sraw_tm_arg0_expected:tm_arg0_expected;
 const uint8_t *expected_arg3=sraw?sraw_tm_arg3_expected:og_tm_arg3_expected;
 if(!bytes_equal(a0,expected_arg0,sizeof(tm_arg0_expected))||!bytes_equal(a3,expected_arg3,OG_TM_ARG3_BYTES)){T.reason=5;return;}
 uint32_t cap=rd(0x22d3d4),selector=rd(0x102478);
 if(cap!=54u||(selector!=1u&&selector!=3u)){T.reason=6;return;}
 fence();
 if(!fullheight_enabled()||!pools(allocation,1,selector)||
    rd(0x22d3d4)!=cap||rd(0x102478)!=selector||rq(0x2ed6a0)!=record||rq(0x2ed630)!=primary){T.reason=7;return;}
 /* Native-chain cap cache and RawDS selector are assigned before this init.
  * CC/LV publication is a different domain and cannot veto it. */
 T.cap=cap;T.lv_pprch_diag=rd(0x2ee880);T.pending_selector=selector;
 T.last_record=rq(0x2ed6a0);T.last_primary=rq(0x2ed630);
 T.local_mode=rd(0x22f560);T.paired_mode=rd(0x22f564);
 T.pools_validated=1;
 for(unsigned j=0;j<4;j++){
  const OgTmField *p=&og_tm_fields[j];
  for(unsigned i=0;i<p->bytes;i++)((volatile uint8_t *)a3)[p->offset+i]=(uint8_t)(p->replacement>>(8*i));
 }
 T.pending_generation=T.generation;T.pending=1;T.reason=0;
}
void fullheight_tm_after_native(void){
 if(T.pending==1&&T.pending_generation==T.generation&&fullheight_enabled()){
  if(T.pending_selector==3u)sraw_preview_finalize();
  T.selector=T.pending_selector;fence();T.configured_generation=T.generation;T.active=1;T.init_applied++;
 }else if(T.pending==2){fence();T.configured_generation=T.generation;T.active=0;T.invalidations++;}
 T.pending=0;
}
uint32_t fullheight_tm_length(uint32_t selector,uint32_t plane){
 T.length_calls++;
 /* This helper family is RawDS. UI/queue advancement cannot shrink an
  * already-programmed producer. A subsequent native init owns deactivation.
  * No native per-frame token or asynchronous cross-config coverage claimed. */
 if(!fullheight_enabled()||T.active!=1||plane>2||(selector!=1u&&selector!=3u)||selector!=T.selector)return fail(10);
 static const uint32_t raw_length[3]={175446,44204,204};
 static const uint32_t sraw_length[3]={175446,44204,204};
 T.last_length_reason=0;return selector==3u?sraw_length[plane]:raw_length[plane];
}

#include <stdint.h>
#include <stddef.h>

extern uint32_t fullheight_enabled(void);

typedef struct {
    uint32_t magic;
    uint32_t calls;
    uint32_t applied;
    uint32_t reason;
    uint32_t before[3];
    uint32_t after[3];
    uint32_t source_height[2];
    uint32_t cap;
    uint32_t sensor;
    uint32_t logged;
    uint32_t reserved;
} YuvGeometryState;

#define YUV_STATE (*(volatile YuvGeometryState *)(uintptr_t)0x7ef500u)
_Static_assert(sizeof(YuvGeometryState) == 64, "reserved diagnostic RAM size");

static const uint32_t expected_yuv[26] = {
    8, 6, 4096, 2160, 1, 1, 1, 1,
    0, 0, 2048, 1080, 1, 1, 1, 1,
    0, 0, 1024, 540, 1, 1, 1, 1, 0, 0
};

static uint32_t yuv_read32(uintptr_t address) {
    return *(volatile const uint32_t *)address;
}

static void yuv_log_state(void) {
    volatile YuvGeometryState *state = &YUV_STATE;
    if (state->logged >= 3 || yuv_read32(0x7ef07cu) != 3)
        return;
    state->logged++;
    typedef void (*NativeLog)(int32_t, uint32_t, const char *, ...);
    NativeLog log = (NativeLog)(uintptr_t)0xe053b650u;
    log(-57, 1, "Y4G %x %x %x %x %x %x", state->calls, state->applied,
        state->reason, state->after[0], state->after[1], state->after[2]);
}

/* Called in the existing E1513AF8 argument wrapper before native RawPostDS
 * configuration. The three writes address this invocation's stack array. */
void s16_yuv_geometry_prepare(const uint8_t *argument0, const uint8_t *argument1,
                             const uint8_t *argument2, uintptr_t native_sp) {
    uint32_t cap = yuv_read32(0x22d3d4u);
    uint32_t sensor = yuv_read32(0x289550u);
    if (cap != 54 || sensor != 16 || !fullheight_enabled())
        return;

    volatile YuvGeometryState *state = &YUV_STATE;
    state->magic = 0x59555634u;
    state->calls++;
    state->cap = cap;
    state->sensor = sensor;
    state->reason = 1;
    if ((native_sp & 15u) || native_sp > UINTPTR_MAX - 0x220u ||
        (uintptr_t)argument0 != native_sp + 0x190u ||
        (uintptr_t)argument1 != native_sp + 0x48u ||
        (uintptr_t)argument2 != native_sp + 0xa0u) {
        yuv_log_state();
        return;
    }

    volatile const uint32_t *source0 = (volatile const uint32_t *)argument0;
    volatile const uint32_t *source1 = (volatile const uint32_t *)argument1;
    volatile uint32_t *yuv = (volatile uint32_t *)(uintptr_t)argument2;
    state->source_height[0] = source1[7];
    state->source_height[1] = source1[17];
    for (unsigned index = 0; index < 3; ++index) {
        state->before[index] = yuv[3 + 8 * index];
        state->after[index] = state->before[index];
    }
    state->reason = 2;
    if (source0[1] != 8224 || source0[2] != 2744 ||
        source1[6] != 4112 || source1[7] != 1368 ||
        source1[16] != 2056 || source1[17] != 684) {
        yuv_log_state();
        return;
    }
    state->reason = 3;
    for (unsigned index = 0; index < 26; ++index) {
        if (yuv[index] != expected_yuv[index]) {
            yuv_log_state();
            return;
        }
    }

    yuv[3] = 1360;
    yuv[11] = 680;
    yuv[19] = 340;
    for (unsigned index = 0; index < 3; ++index)
        state->after[index] = yuv[3 + 8 * index];
    state->applied++;
    state->reason = 0;
    yuv_log_state();
}

/* S16 stack-local YUV geometry correction and bounded diagnostic capture.
 * Copy only the known native caller-stack objects, after its guard result,
 * before the original RawPostDS init consumes them. No embedded pointers.
 * The target assembly helper preserves complete machine caller state.
 */
void fullheight_tm_prepare(const uint8_t *a0,const uint8_t *a1,const uint8_t *a2,uint8_t *a3,uintptr_t sp){
 s16_tm_prepare_inherited(a0,a1,a2,a3,sp);
 if(rd(0x102478)==1u)s16_yuv_geometry_prepare(a0,a1,a2,sp);
 if((sp&15u)||sp>UINTPTR_MAX-0x220u||(uintptr_t)a0!=sp+0x190u||
    (uintptr_t)a1!=sp+0x48u||(uintptr_t)a2!=sp+0xa0u||(uintptr_t)a3!=sp+0x108u)return;
 typedef void (*Capture)(const void *,const void *,const void *,const void *,uint32_t,uint32_t);
 ((Capture)(uintptr_t)0x7e868cull)(a0,a1,a2,a3,T.pending,T.reason);
}
