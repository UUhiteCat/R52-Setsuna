#include <stdint.h>
#include <stddef.h>
#include "initial_window.h"

/* Incremental FW132 ordinary/enhanced ring provenance. Code is placed at
 * current 0x418070 zero-prefix slot and state at 0x41E400.
 * No card image uses this component yet. */
typedef uint8_t u8;
typedef uint32_t u32;
typedef uint64_t u64;
typedef uintptr_t uptr;

#define STATE_ADDR ((volatile struct ring_state *)(uptr)0x41E400u)
#define SOURCE_ADDR ((volatile const u8 *)(uptr)0x416F00u)
#define RING_BASE_PTR ((volatile const u8 *)(uptr)0x2DB448u)
#define INDEX_BASE_PTR ((volatile const u8 *)(uptr)0x2DB450u)
#define HQ_POLICY_PTR ((volatile const u8 *)(uptr)0x443400u)
#define HQ_MODE_PTR ((volatile const u8 *)(uptr)0x443404u)
#define COPY_HOOK_PTR ((volatile const u8 *)(uptr)0xE1416AE8u)
#define MOP_PTR ((volatile const u8 *)(uptr)0x27ABDCu)
#define MAGIC 0x52494E47u
#define MARK 0x4F524947u
#define STRIDE 204u
#define RING_SLOTS 10u
#define INDEX_SLOTS 15u

struct origin_token {
    u64 sequence;
    u64 indexed_ptr;
    u64 owner;
    u64 book_identity;
    u64 source_epoch;
    u32 generation;
    u32 kind;
    u32 valid;
    u32 reserved;
};
struct ring_stamp {
    u64 sequence;
    u64 ring_ptr;
    u64 owner;
    u64 book_identity;
    u64 source_epoch;
    u32 generation;
    u32 tuple_signature;
    u32 kind;
    u32 valid;
};
struct ring_state {
    u32 magic;
    u32 sequence;
    u32 next_generation;
    u32 reserved;
    struct origin_token origin;
    struct ring_stamp stamp[RING_SLOTS];
};
struct pending_copy {
    u64 ring_ptr;
    u64 indexed_ptr;
    u64 owner;
    u64 book_identity;
    u64 source_epoch;
    u32 generation;
    u32 kind;
    u32 source_hash;
    u32 valid;
    u64 token_sequence;
    u64 slot_sequence;
};
_Static_assert(sizeof(struct origin_token) == 56, "origin ABI");
_Static_assert(sizeof(struct ring_stamp) == 56, "stamp ABI");
_Static_assert(sizeof(struct ring_state) == 632, "bounded zeroed state ABI");
_Static_assert(sizeof(struct pending_copy) == 72, "stack copy ABI");

static u32 begin_sequence(volatile u64 *sequence, u64 *prior) {
    for (u32 i = 0; i < 8; ++i) {
        u64 value = __atomic_load_n(sequence, __ATOMIC_ACQUIRE);
        if (value & 1) return 0;
        if (__atomic_compare_exchange_n(sequence, &value, value + 1, 0, __ATOMIC_ACQ_REL, __ATOMIC_ACQUIRE)) {
            *prior = value;
            return 1;
        }
    }
    return 0;
}

static u32 rd32(const volatile u8 *p) {
    return (u32)p[0] | (u32)p[1] << 8 | (u32)p[2] << 16 | (u32)p[3] << 24;
}
static u64 rd64(const volatile u8 *p) {
    return (u64)rd32(p) | (u64)rd32(p + 4) << 32;
}
/* Only the fields already required by the frozen Frame/FQ route are stamped.
 * Other native 204B context bytes may legitimately evolve in an in-flight
 * slot; a full-block hash would reject that native behavior. */
static u32 tuple_signature(const volatile u8 *p) {
    u32 h = 2166136261u;
    static const u8 offsets[9] = {4, 0xc, 0x1c, 0x28, 0x38, 0x48, 0x60, 0x64, 0x6c};
    for (u32 i = 0; i < 9; ++i) {
        u32 word = rd32(p + offsets[i]);
        h = (h ^ word) * 16777619u;
    }
    return h ? h : 1;
}
__attribute__((noinline)) static u32 tuple204(const volatile u8 *p, u32 kind) {
    u32 size=rd32(p+0xc);
    u32 selector=(kind >= 2 ? 17u : 16u);
    if (size==3 && kind<=3) selector=(kind>=2 ? 14u : 13u);
    else if (size!=5) return 0;
    return kind <= 3 && hq_context_rate(p) &&
           rd32(p + 0x1c) == selector &&
           rd32(p + 0x38) == (kind >= 2 ? 2u : 1u) &&
           rd32(p + 0x48) == 0 &&
           rd32(p + 0x64) == 0x37 && rd32(p + 0x6c) == 0;
}
static u32 pointer_slot(u64 ptr, u64 base, u32 capacity) {
    if (!base || ptr < base || ptr >= base + (u64)capacity * STRIDE) return 0xffffffffu;
    u64 off = ptr - base;
    if (off % STRIDE) return 0xffffffffu;
    return (u32)(off / STRIDE);
}
__attribute__((used, retain)) u32 ring_origin_ready(void) {
    return rd32(COPY_HOOK_PTR) == 0xD29CE010u && rd32(COPY_HOOK_PTR + 4) == 0xF2A00830u &&
           rd32(COPY_HOOK_PTR + 8) == 0xD61F0200u;
}

/* The caller reached an existing exact sampler acceptance; independently
 * cross-check Book/source/native indexed roots. kind0=CPoff ctrl1,
 * kind1=C2 CP1 ctrl1, kind2=CPoff ctrl2, kind3=C2 CP1 ctrl2.
 * A new Book source may replace this origin token,
 * but stamped old ring slots retain their own immutable identity. */
__attribute__((used, retain)) u32 ring_origin_mint(u64 gmt, const volatile u8 *book, u32 kind) {
    volatile struct ring_state *st = STATE_ADDR;
    volatile const u8 *source = SOURCE_ADDR;
    if (kind > 3 || !gmt || !book || ((uptr)book & 3) || rd32(HQ_POLICY_PTR) != 1 || rd32(HQ_MODE_PTR) != 0x37 || !ring_origin_ready()) return 0;
    u32 s0 = rd32(source + 8);
    if (!s0 || (s0 & 1) || rd32(source) || rd32(source + 4) || rd64(source + 0x10) != gmt ||
        rd32(source + 0x20) != (kind >= 2 ? 2u : 1u) || rd32(source + 0x24) != 0x45495332u ||
        (rd32(source + 0x28) != 1 && rd32(source + 0x28) != 2) || rd32(source + 0x40) != 1 ||
        rd32(source + 0x44) != (kind & 1u) || rd64(source + 0x48) != (u64)(uptr)book) return 0;
    u64 indexed = rd64(source + 0x30);
    u64 index_base = rd64(INDEX_BASE_PTR);
    if (pointer_slot(indexed, index_base, INDEX_SLOTS) != 2 ||
        rd32(book + 0x90) != (kind & 1u) ||
        ((kind >= 2) ? (rd32(book + 0xff0) != 2u && rd32(book + 0xff0) != 4u) :
                        (rd32(book + 0xff0) != 1u && rd32(book + 0xff0) != 3u && rd32(book + 0xff0) != 5u))) return 0;
    volatile const u8 *ctx = (volatile const u8 *)(uptr)indexed;
    if (!hq_context_movie_rate(ctx,book+0x24c)) return 0;
    if (rd32(ctx + 0x1c) != (kind >= 2 ? 17u : 16u) ||
        rd32(ctx + 0x38) != (kind >= 2 ? 2u : 1u)) return 0;
    /* The frozen colour exact payload helper validates all 68+136 bytes for
     * CP1; CP0 is validated by the original strict 422 sampler/Book route.
     * The mint call is only placed after that existing sampler succeeds. */
    if (kind & 1u) {
        int (*exact)(const volatile u8 *, u32, const volatile u8 *, u32, u32) =
            (void *)(uptr)0x4171C0u;
        if (!exact(book + 0x24c, 1, book + 0xf54,
                   kind >= 2 ? 4u : 3u, kind >= 2 ? 2u : 1u)) return 0;
    } else {
        /* Exact stock seven-row lookup, restricted here to the five 422/10
         * rows sharing the current native IMG/Ares layout. Codec/GOP/quality
         * still travel in the untouched Book Movie68 to native consumers. */
        u32 (*format)(const volatile u8 *, u32) = (void *)(uptr)0x444C00u;
        if (!format(book + 0x24c, 0x7fu)) {
            u32 (*hdr_ring_accept)(const volatile u8 *,const volatile u8 *,u64)=(void *)(uptr)0x408020u;
            if (!hdr_ring_accept(book,ctx,gmt)) return 0;
        }
    }
    if (s0 != rd32(source + 8) || rd64(source + 0x30) != indexed || rd32(source + 0x40) != 1) return 0;
    u32 old_magic = 0;
    if (st->magic != MAGIC && !__atomic_compare_exchange_n(&st->magic, &old_magic, MAGIC, 0, __ATOMIC_ACQ_REL, __ATOMIC_ACQUIRE)) return 0;
    u64 prior;
    if (!begin_sequence(&st->origin.sequence, &prior)) return 0;
    u32 gen = __atomic_add_fetch(&st->next_generation, 1, __ATOMIC_ACQ_REL);
    if (!gen) { __atomic_store_n(&st->origin.sequence, prior + 2, __ATOMIC_RELEASE); return 0; }
    st->origin.valid = 0;
    st->origin.indexed_ptr = indexed;
    st->origin.owner = gmt;
    st->origin.book_identity = (u64)(uptr)book;
    st->origin.source_epoch = s0;
    st->origin.generation = gen;
    st->origin.kind = kind;
    __atomic_store_n(&st->origin.valid, MARK, __ATOMIC_RELEASE);
    __atomic_store_n(&st->origin.sequence, prior + 2, __ATOMIC_RELEASE);
    return gen;
}

/* New DCI CPoff/CP1 mint after the native sampler success. Book was released;
 * only its copied identity in the source owner epoch is used, never deref. */
static u32 dci_ring_origin_mint_impl(u64 gmt, const volatile u8 *key,u32 initial,u64 caller) {
    volatile const u8 *source=SOURCE_ADDR;
    volatile struct ring_state *st=STATE_ADDR;
    if (!gmt || !key || key!=(const volatile u8 *)(uptr)(gmt+0x2a4u) ||
        rd32(HQ_POLICY_PTR)!=1 || rd32(HQ_MODE_PTR)!=0x37 ||
        !ring_origin_ready()) return 0;
    u32 phase=rd32(MOP_PTR);
    if (phase==0) {
        u32 (*fullres)(u64,const volatile u8 *)=(void *)(uptr)0x409ca0u;
        if (!fullres(gmt,source)) {
            u32 (*private_reuse)(u64,const volatile u8 *,u32)=(void *)(uptr)0x409cc0u;
            if (!private_reuse(gmt,source,rd32((const volatile u8 *)key+0x28))) return 0;
        }
    } else if (phase<1 || phase>3) return 0;
    u32 primary_size=rd32((const volatile u8 *)key+0x30);
    if (primary_size!=3 && primary_size!=5) return 0;
    u32 ctrl=rd32(source+0x20),cp=rd32(source+0x44);
    u32 kind=(ctrl==1?0u:2u)+cp;
    if (ctrl!=1 && ctrl!=2) return 0;
    if (cp>1) return 0;
    if (cp) {
        u32 gamma=rd32(source+0x50);
        if (!(gamma<=1 || gamma==3 || gamma==4 || gamma==8 || gamma==9) ||
            rd32(source+0x54) || rd32(source+0x5c)!=1) return 0;
        u32 family=(gamma<=1);
        if (rd32(source+0x58)!=(family?0x70u:0x1cu) ||
            rd32((const volatile u8 *)key+0x20)!=family ||
            rd32((const volatile u8 *)key+0x28)!=(family?0x70u:0x1cu)) return 0;
    } else if (rd32((const volatile u8 *)key+0x20)!=0 ||
               rd32((const volatile u8 *)key+0x28)!=0x1c) return 0;
    u64 epoch=rd64(source+8);
    if (!epoch || (epoch&1) || rd32(source) || rd32(source+4) ||
        rd64(source+0x10)!=gmt || rd64(source+0x18)!=~gmt ||
        rd32(source+0x24)!=0x45495332u ||
        (rd32(source+0x28)!=1 && rd32(source+0x28)!=2) ||
        rd32(source+0x40)!=1 || rd32(source+0x44)!=cp) return 0;
    u64 book_identity=rd64(source+0x48);
    if (!book_identity || book_identity&3) return 0;
    u64 indexed=rd64(source+0x30),index_base=rd64(INDEX_BASE_PTR);
    if (pointer_slot(indexed,index_base,INDEX_SLOTS)!=2) return 0;
    volatile const u8 *ctx=(volatile const u8 *)(uptr)indexed;
    if (rd32(ctx+0x1c)!=(primary_size==3?12u:15u)+ctrl || rd32(ctx+0x38)!=ctrl ||
        rd32(ctx+0x48) || !(hq_context_movie_rate(ctx,(const volatile u8 *)(uptr)(gmt+0x258u)) ||
         (initial && hq_initial_eis_window((const volatile u8 *)(uptr)gmt,ctx,(const volatile u8 *)(uptr)(gmt+0x258u),caller))) || rd32(ctx+0x6c)) return 0;
    const volatile u8 *movie=(const volatile u8 *)(uptr)(gmt+0x258u);
    if (!hq_key_movie_rate(key,movie) || rd32(key+0x2c)!=movie[0x3c]) return 0;
    u32 hdr_flags=rd32(movie+0x34);
    u32 hdr_flag_failure=hdr_flags&0xffffdffeu;
    if (!hq_movie_rate(movie) || movie[0x13]!=primary_size ||
        rd32(movie+0x38)!=5 || (hdr_flag_failure && !(hdr_flags&0x10u))) return 0;
    u8 normalized[68];
    for (u32 i=0;i<68;i++) normalized[i]=movie[i];
    normalized[0x13]=5;
    u32 (*format)(const u8 *,u32)=(void *)(uptr)0x444c00u;
    if (hdr_flag_failure || !format(normalized,0x7fu)) {
        u32 (*hdr_accept)(u64,const volatile u8 *)=(void *)(uptr)(primary_size==3?0x408010u:0x408050u);
        const volatile u8 *argument=primary_size==3?key:(const volatile u8 *)(uptr)book_identity;
        if (cp || !(hdr_flags&0x10u) || !hdr_accept(gmt,argument)) return 0;
    }
    if (rd64(source+8)!=epoch || rd32(source) || rd32(source+4) ||
        rd32(source+0x40)!=1 || rd32(source+0x44)!=cp) return 0;
    u32 old_magic=0;
    if (st->magic!=MAGIC && !__atomic_compare_exchange_n(&st->magic,&old_magic,MAGIC,0,__ATOMIC_ACQ_REL,__ATOMIC_ACQUIRE)) return 0;
    u64 prior;
    if (!begin_sequence(&st->origin.sequence,&prior)) return 0;
    if (st->origin.valid==MARK && st->origin.indexed_ptr==indexed &&
        st->origin.owner==gmt && st->origin.book_identity==book_identity &&
        st->origin.source_epoch==epoch && st->origin.kind==kind &&
        st->origin.generation) {
        u32 generation=st->origin.generation;
        __atomic_store_n(&st->origin.sequence,prior+2,__ATOMIC_RELEASE);
        return generation;
    }
    u32 generation=__atomic_add_fetch(&st->next_generation,1,__ATOMIC_ACQ_REL);
    if (!generation) {__atomic_store_n(&st->origin.sequence,prior+2,__ATOMIC_RELEASE);return 0;}
    st->origin.valid=0;
    st->origin.indexed_ptr=indexed;
    st->origin.owner=gmt;
    st->origin.book_identity=book_identity;
    st->origin.source_epoch=epoch;
    st->origin.generation=generation;
    st->origin.kind=kind;
    __atomic_store_n(&st->origin.valid,MARK,__ATOMIC_RELEASE);
    __atomic_store_n(&st->origin.sequence,prior+2,__ATOMIC_RELEASE);
    return generation;
}
__attribute__((used,retain)) u32 dci_ring_origin_mint(u64 gmt,const volatile u8 *key){
 return dci_ring_origin_mint_impl(gmt,key,0,0);
}
__attribute__((used,retain)) u32 hq_initial_ring_origin_mint(u64 gmt,const volatile u8 *key,u64 caller){
 if(!gmt||caller!=0xe0c48edcull||iw_fixed(0x2db458)!=2u)return 0;
 u64 base=iw64((const volatile u8 *)(uptr)0x2db450u);
 if(!base||(base&3u)||!hq_initial_eis_window((const volatile u8 *)(uptr)gmt,
       (const volatile u8 *)(uptr)(base+408u),(const volatile u8 *)(uptr)(gmt+0x258u),caller))return 0;
 return dci_ring_origin_mint_impl(gmt,key,1,caller);
}


/* Called before the original E1416AE8 memcpy. Invalidates this exact ring
 * destination before bytes change. pending lives only in the hook stack. */
__attribute__((used, retain)) u32 ring_origin_copy_begin(u64 destination, u64 source_ptr, struct pending_copy *pending) {
    volatile struct ring_state *st = STATE_ADDR;
    if (!pending) return 0;
    pending->valid = 0;
    u64 ring_base = rd64(RING_BASE_PTR);
    u32 slot = pointer_slot(destination, ring_base, RING_SLOTS);
    if (slot == 0xffffffffu || st->magic != MAGIC) return 0;
    volatile struct ring_stamp *slot_state = &st->stamp[slot];
    u64 slot_prior;
    if (!begin_sequence(&slot_state->sequence, &slot_prior)) return 0;
    __atomic_store_n(&slot_state->valid, 0, __ATOMIC_RELEASE);
    __atomic_store_n(&slot_state->sequence, slot_prior + 2, __ATOMIC_RELEASE);
    pending->slot_sequence = slot_prior + 2;
    u64 token_sequence = __atomic_load_n(&st->origin.sequence, __ATOMIC_ACQUIRE);
    if (!token_sequence || token_sequence & 1 || __atomic_load_n(&st->origin.valid, __ATOMIC_ACQUIRE) != MARK || source_ptr != st->origin.indexed_ptr) return 0;
    /* A stamped in-flight slot survives a source or policy transition, but
     * that transition must not create another slot from the stale token. */
    volatile const u8 *live = SOURCE_ADDR;
    u32 live_epoch = rd32(live + 8);
    if (rd32(HQ_POLICY_PTR) != 1 || rd32(HQ_MODE_PTR) != 0x37 ||
        rd32(live) || rd32(live + 4) || live_epoch != st->origin.source_epoch ||
        rd64(live + 0x10) != st->origin.owner ||
        rd32(live + 0x20) != (st->origin.kind >= 2 ? 2u : 1u) || rd32(live + 0x24) != 0x45495332u ||
        rd64(live + 0x30) != source_ptr ||
        rd64(live + 0x48) != st->origin.book_identity ||
        rd32(live + 0x40) != 1 || rd32(live + 0x44) != (st->origin.kind & 1u) ||
        rd32(live + 8) != live_epoch || (live_epoch & 1)) return 0;
    volatile const u8 *source = (volatile const u8 *)(uptr)source_ptr;
    if (!tuple204(source, st->origin.kind)) return 0;
    pending->ring_ptr = destination;
    pending->indexed_ptr = source_ptr;
    pending->owner = st->origin.owner;
    pending->book_identity = st->origin.book_identity;
    pending->source_epoch = st->origin.source_epoch;
    pending->generation = st->origin.generation;
    pending->kind = st->origin.kind;
    pending->source_hash = tuple_signature(source);
    pending->token_sequence = token_sequence;
    if (__atomic_load_n(&st->origin.sequence, __ATOMIC_ACQUIRE) != token_sequence) return 0;
    pending->valid = MARK;
    return 1;
}

/* Called immediately after the original memcpy and before native ring-index
 * publication. No current Book/source pointer is dereferenced here. */
__attribute__((used, retain)) u32 ring_origin_copy_end(u64 destination, u64 source_ptr, const struct pending_copy *pending) {
    volatile struct ring_state *st = STATE_ADDR;
    if (!pending || pending->valid != MARK || destination != pending->ring_ptr || source_ptr != pending->indexed_ptr) return 0;
    u64 ring_base = rd64(RING_BASE_PTR);
    u32 slot = pointer_slot(destination, ring_base, RING_SLOTS);
    if (slot == 0xffffffffu) return 0;
    volatile struct ring_stamp *s = &st->stamp[slot];
    u64 prior;
    if (__atomic_load_n(&s->sequence, __ATOMIC_ACQUIRE) != pending->slot_sequence || !begin_sequence(&s->sequence, &prior)) return 0;
    if (prior != pending->slot_sequence) {
        __atomic_store_n(&s->sequence, prior + 2, __ATOMIC_RELEASE);
        return 0;
    }
    volatile const u8 *dest = (volatile const u8 *)(uptr)destination;
    if (!tuple204(dest, pending->kind) || tuple_signature(dest) != pending->source_hash) {
        __atomic_store_n(&s->sequence, prior + 2, __ATOMIC_RELEASE);
        return 0;
    }
    s->valid = 0;
    s->ring_ptr = destination;
    s->owner = pending->owner;
    s->book_identity = pending->book_identity;
    s->source_epoch = pending->source_epoch;
    s->generation = pending->generation;
    s->tuple_signature = pending->source_hash;
    s->kind = pending->kind;
    __atomic_store_n(&s->valid, MARK, __ATOMIC_RELEASE);
    __atomic_store_n(&s->sequence, prior + 2, __ATOMIC_RELEASE);
    return 1;
}

/* A Frame descriptor may still hold an older but not-yet-overwritten slot.
 * No global current ring index, current Book pointer or current source epoch
 * is required here. The original native ring ownership must protect in-flight
 * slots from overwrite; this component does not expand that lifetime. */
__attribute__((used, retain)) u32 ring_origin_query(u64 descriptor_context, u32 kind) {
    volatile struct ring_state *st = STATE_ADDR;
    if (st->magic != MAGIC || kind > 3) return 0;
    u64 ring_base = rd64(RING_BASE_PTR);
    u32 slot = pointer_slot(descriptor_context, ring_base, RING_SLOTS);
    if (slot == 0xffffffffu) return 0;
    volatile const struct ring_stamp *s = &st->stamp[slot];
    u64 sequence = __atomic_load_n(&s->sequence, __ATOMIC_ACQUIRE);
    if (!sequence || sequence & 1 || __atomic_load_n(&s->valid, __ATOMIC_ACQUIRE) != MARK || s->ring_ptr != descriptor_context || s->kind != kind || !s->generation || !s->owner || !s->book_identity || !s->source_epoch || s->source_epoch & 1) return 0;
    volatile const u8 *ctx = (volatile const u8 *)(uptr)descriptor_context;
    u32 h = tuple_signature(ctx);
    return tuple204(ctx, kind) && h == s->tuple_signature &&
           __atomic_load_n(&s->valid, __ATOMIC_ACQUIRE) == MARK &&
           __atomic_load_n(&s->sequence, __ATOMIC_ACQUIRE) == sequence;
}

/* Legacy UHD callers pass a Book identity after its lease ended. Use only
 * the same-epoch scalar snapshot and persistent Gmt Movie, never Book bytes. */
__attribute__((used,retain)) u32 uhd_ring_origin_from_source(u64 gmt,
        const volatile u8 *book_identity,u32 kind) {
    const volatile u8 *source=SOURCE_ADDR;
    if (!gmt || !book_identity || kind>3 ||
        rd64(source+0x48)!=(u64)(uptr)book_identity) return 0;
    u32 ctrl=rd32(source+0x20),cp=rd32(source+0x44);
    if ((ctrl!=1 && ctrl!=2) || cp>1 || kind!=(ctrl-1u)*2u+cp) return 0;
    const volatile u8 *key=(const volatile u8 *)(uptr)(gmt+0x2a4u);
    if (rd32(key+0x30)!=5) return 0;
    return dci_ring_origin_mint(gmt,key);
}
