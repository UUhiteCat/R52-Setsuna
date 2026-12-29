/* EOS R5 Mark II FW1.3.2. The existing RAW quality editor keeps Standard
 * and Light as Canon's two native quality keys. Only the Light multiplier
 * needs a draft that survives moving between the three editor columns. */
#include <stdint.h>

typedef uint32_t U;
typedef int (*Card)(const char *, void *, U);
typedef U (*Tick)(void *,U);
typedef U (*SetMain)(U);
typedef const uint8_t *(*Lookup)(U);
typedef U (*Discard)(void *,void *,U,void *);
typedef U (*Finish)(void *,void *,U);

static struct { volatile U level; U attempted, preview; } state
    __attribute__((section(".rate_state")));
U raw_rate_level(void) { return state.level; }
U rate_preview_level(void) { return state.preview; }
void rate_preview_set(U level) { state.preview=level; }

/* movie_text_main_end: teardown/new editor, not a column change. */
void rate_preview_end(void) { state.preview=raw_rate_level(); }

/* Preserve the last Light level when Standard is accepted. The explicit
 * Light action passes zero, including when the native size ID is unchanged. */
static void apply(U id,U draft)
{
    const uint8_t *row=((Lookup)0x7a1a80)(id);
    if (row && (row[3]&32u)) state.level=draft;
    rate_preview_end();
}

/* The original main-size setter is still called once. Both commit routes
 * follow the approved native ID. Proxy auto-selection still runs after us. */
U rate_main_set(U id)
{
    U draft=rate_preview_level();
    U ok=((SetMain)0xe0b337c0)(id);
    if (ok==1) apply(id,draft);
    return ok;
}

/* The Apply submitter uses a separate call. Do not publish a rate when
 * the setter merely queues a mode change. The existing readback decides. */
U rate_finish_apply(void *picker,void *dialog,U observed)
{
    U draft=rate_preview_level();
    U result=((Finish)0x7a26c8)(picker,dialog,observed);
    if (result==3 || result==4) apply(observed,draft);
    return result;
}

U rate_discard(void *picker,void *dialog,U token,void *request)
{
    U result=((Discard)0x7a28b0)(picker,dialog,token,request);
    if (result==2) rate_preview_end();
    return result;
}

void rate_option_boot(void)
{
    ((void (*)(void))0x3bae14)();
    char path[]="?:/CFG/RAWRATE.CFG";
    path[0]=*(volatile char *)0x3dce33;
    U value;
    if (!((Card)0x3d064c)(path,&value,sizeof(value)) || value>3) value=0;
    state.level=state.attempted=state.preview=value;
}

/* Already bound by OGSettings. Save before this tick's restart worker.
 * The same selected volume supplies the DGO path. No GUI file access. */
U rate_option_tick(void *service,U now)
{
    U value=raw_rate_level();
    if (value!=state.attempted) {
        char path[]="?:/CFG/RAWRATE.CFG";
        path[0]=*(volatile char *)0x3dce33;
        state.attempted=value;
        ((Card)0x3d0758)(path,&value,sizeof(value));
    }
    return ((Tick)0x3dfa00)(service,now);
}
