/* Canon R5 Mark II FW 1.3.2, scoped OG RAW playback resources.
 * Native bytes and consumers: analysis/sub_geometry/evidence.json.
 * Called by the decoded-ring hook before MVP_RszInitialize allocates resource
 * 266. Only the current clip's strict 8192x5440 match enables these values.
 * No resource capacity, IRQ, completion, or ownership event is synthesized.
 */
typedef unsigned int u32;
typedef unsigned short u16;

#define SCOPE_FLAG ((volatile u32 *)0x2125ee0u)
#define TABLE_PA 0x212b000u
#define TABLE_VA 0xe05eb000u
#define PREPARED_PA 0x2129106u
#define PREPARED_VA 0xe031c106u

struct patch32 { u32 address, native, og; };
struct patch16 { u32 address; u16 native, og; };

/* FIX10 restores every type to its native bank and the exact TRACE4 pool.
 * Three type0 surfaces cover three normal prepared handles; VR retains two.
 * Two type15/Ohy surfaces remain protected by a maximum of two upstream
 * handles in states2/3. The third handle overlaps only real state4/5 work.
 * No Main window or DRAM arbiter registration is changed. */
#include "sub_playback_pool_words.h"

/* E05864E4 / E058651C select these boot-initialized Mars descriptors. Only
 * RAW-8K entries 0 and 16 are redirected; the rest of the table is untouched.
 */
static const u32 mars_og[12] =
    {8224,5464,8,6,3,0,4,8224,5456,0,5456,2};
static const u32 mars_vertical[12] =
    {8224,2744,8,6,3,0,4,8224,2736,0,2736,2};
#define ENGINE_KIND ((volatile u32 *)0x2125edcu)
#define HEAD_PRIOR ((volatile u32 *)0x2125ed8u)
#define FILE_TRACE ((volatile u32 *)0x2125e80u)
const u32 pb_file_sraw_head[12]={4128,2732,8,6,3,0,2,4112,2728,0,2728,2};

__attribute__((noreturn)) static void reject(u32 line)
{
    static const char label[] __attribute__((section(".trace_rodata")))="OG";
    u32 status = ((u32 (*)(u32))0xe03e0035u)(line);
    ((void (*)(u32,u32,const char *,u32))0xdffcea48u)
        (status, 0, label, line);
    for (;;) __asm__ volatile ("nop");
}

static void clean_line(u32 address)
{
    __asm__ volatile ("mcr p15,0,%0,c7,c10,1" :: "r"(address) : "memory");
}

static void invalidate_data(u32 address)
{
    __asm__ volatile ("mcr p15,0,%0,c7,c6,1" :: "r"(address) : "memory");
}

static void barriers(void)
{
    __asm__ volatile ("dsb sy" ::: "memory");
}

static void sync_instructions(void)
{
    u32 zero = 0;
    barriers();
    __asm__ volatile (
        "mcr p15,0,%0,c7,c1,6\n"
        "mcr p15,0,%0,c7,c1,0\n"
        "dsb sy\n"
        "isb sy" :: "r"(zero) : "memory");
}

static void validate(const struct patch32 *p, u32 count, u32 line)
{
    for (u32 i=0; i<count; ++i) {
        u32 current = *(volatile u32 *)p[i].address;
        if (current != p[i].native && current != p[i].og)
            reject(line+i);
    }
}

static void assign(const struct patch32 *p, u32 count, u32 active)
{
    for (u32 i=0; i<count; ++i) {
        *(volatile u32 *)p[i].address = active ? p[i].og : p[i].native;
        clean_line(p[i].address);
    }
}

/* Native getter indirections, NOT a recording mode or a global 8K switch.
 * Each descriptor stays alive until native file/RSZ teardown has completed.
 * Four private copies total 5448 bytes in Canon's normal heap. No native pool
 * capacity or code page is changed by this addition. */
#define ENGINE_HEAP ((volatile u32 *)0x2125ee4u)
#include "sub_playback_engine_words.h"
#include "vertical_engine_words.h"
static const u32 engine_ram[4] __attribute__((section(".trace_rodata")))={0x241c4,0x24204,0x243d8,0x2437c};
static const u32 engine_rom[4] __attribute__((section(".trace_rodata")))={0xe08c0724,0xe08c247c,0xe08c8334,0xe08c702c};
static const u16 engine_off[5]={0,2504,5008,5220,5448};

__attribute__((noinline)) static void engine_scope(u32 active)
{
    u32 heap=*ENGINE_HEAP;
    if(active==2)active=0; /* Existing file-scoped SRAW profile owns its path. */
    if(!active&&!heap)return;
    for (u32 i=0;i<4;++i) {
        u32 expected=heap ? heap+engine_off[i] : engine_rom[i];
        if (*(volatile u32 *)engine_ram[i]!=expected) reject(0x52a0+i);
    }
    if (active) {
        if (heap) {if(*ENGINE_KIND!=active)reject(0x52a5);return;}
        /* E0380340 is an ARM veneer; it switches to Thumb 03004C01 itself. */
        heap=((u32 (*)(u32))0xe0380340u)(5448);
        if (!heap || (heap&3)) reject(0x52a4);
        for (u32 i=0;i<4;++i) {
            u32 *dst=(u32 *)(heap+engine_off[i]);
            const u32 *src=(const u32 *)engine_rom[i];
            for (u32 j=0;j<(u32)(engine_off[i+1]-engine_off[i])/4;++j)
                dst[j]=src[j];
        }
        const u32 *deltas=active==3?vertical_engine_delta:engine_delta;
        for (u32 mode=0;mode<2;++mode) {
            u32 base=heap+engine_off[mode];
            for (u32 i=0;i<sizeof(pre_edits)/sizeof(pre_edits[0]);++i)
                ((u32 *)base)[pre_edits[i]&1023u]+=deltas[pre_edits[i]>>10];
        }
        for (u32 i=0;i<sizeof(extra_edits)/sizeof(extra_edits[0]);++i) {
            u32 addr=heap+extra_edits[i].offset;
            if (extra_edits[i].kind&0x80)
                *(u16 *)addr+=(u16)deltas[extra_edits[i].kind&0x7f];
            else *(u32 *)addr+=deltas[extra_edits[i].kind];
        }
        for (u32 a=heap&~31u;a<heap+5448;a+=32) clean_line(a);
        barriers();
        for (u32 i=0;i<4;++i) {
            *(volatile u32 *)engine_ram[i]=heap+engine_off[i];
            clean_line(engine_ram[i]);
        }
        *ENGINE_HEAP=heap;
        *ENGINE_KIND=active;
    } else if (heap) {
        for (u32 i=0;i<4;++i) {
            *(volatile u32 *)engine_ram[i]=engine_rom[i];
            clean_line(engine_ram[i]);
        }
        barriers();
        ((void (*)(u32))0xdffcea20u)(heap);
        *ENGINE_HEAP=0;
        *ENGINE_KIND=0;
    }
    clean_line((u32)ENGINE_HEAP);
    barriers();
}

#include "display_trace_scope.inc"

/* Check every complete triplet before touching any pool. Packed metadata
 * stores the page offset, old/new types and old/new counts. */
static void pool_scope(u32 active, u32 write)
{
    for (u32 i=0;i<sizeof(pool_edits)/sizeof(pool_edits[0]);++i) {
        const struct pool_edit *p=&pool_edits[i];
        u32 meta=p->low,off=0xb38u+4*(meta&255u);
        volatile u32 *dst=(volatile u32 *)(TABLE_PA+off);
        u32 nc=(meta>>12)&7u,oc=(meta>>19)&3u;
        u32 ns=((meta>>21)|((p->high&1023u)<<11))<<6;
        u32 os=(p->high>>10)<<6;
        if (dst[0]!=((meta>>8)&15u)) reject(0x5220+i);
        if (write) {
            dst[1]=active?oc:nc; dst[2]=active?os:ns;
            clean_line((u32)dst);clean_line((u32)(dst+2));barriers();
            invalidate_data(TABLE_VA+off);invalidate_data(TABLE_VA+off+8);
        } else if ((dst[1]!=nc && dst[1]!=oc) || (dst[2]!=ns && dst[2]!=os))
            reject(0x5220+i);
    }
}

void pb_scope_configure(u32 active,u32 context)
{
    if(active>3)reject(0x5209);
    /* Verify the installed aliases before writing their physical shadows. */
    if (*(volatile u32 *)0xdffc3814u != 0x212c401u ||
        *(volatile u32 *)0x212c7acu != 0x212b716u ||
        *(volatile u32 *)0xdffc380cu != 0x212c001u ||
        *(volatile u32 *)0x212c070u != 0x2129716u)
        reject(0x5208);
    pool_scope(active==1,0);
    for (u32 i=0; i<12; ++i) {
        u32 expected=mars_og[i];
        if ((0x502u>>i)&1u) expected-=1120;
        if (((volatile u32 *)0xe08bd1a4u)[i] != expected)
            reject(0x5270+i);
    }
    for (u32 i=0; i<2; ++i) {
        u32 pointer = ((volatile u32 *)0x23fe0u)[16*i];
        if (pointer != 0xe08bd1a4u && pointer != (u32)mars_og && pointer!=(u32)mars_vertical)
            reject(0x5280+i);
    }
    u16 bound = *(volatile u16 *)PREPARED_PA;
    if (bound < 0x2802 || bound > 0x2804) reject(0x5230);

    engine_scope(active);
    if(active==2){
        if(*SCOPE_FLAG!=2)*HEAD_PRIOR=*(volatile u32 *)0x23fecu;
        *(volatile u32 *)0x23fecu=(u32)pb_file_sraw_head;
        clean_line(0x23fecu);clean_line((u32)HEAD_PRIOR);barriers();
    }
    prefill_scope(active==1);
    pool_scope(active==1,1);
    *(volatile u16 *)PREPARED_PA = active==1 ?
        (*(volatile unsigned char *)(context+4052) ? 0x2802 : 0x2803) : 0x2804;
    clean_line(PREPARED_PA);
    barriers();
    invalidate_data(PREPARED_VA);
    *SCOPE_FLAG = active;
    clean_line((u32)SCOPE_FLAG);
    for (u32 i=0; i<2; ++i) {
        ((volatile u32 *)0x23fe0u)[16*i] = active==1 ? (u32)mars_og : active==3 ? (u32)mars_vertical : 0xe08bd1a4u;
        clean_line(0x23fe0u+64*i);
    }
    sync_instructions();
}

/* Instruction halfwords are generated by the local assembler, then checked
 * against canonical source-2 bytes. Some Thumb instructions are 2 mod 4.
 */
#include "sub_playback_overlay_words.h"
#include "vertical_overlay_words.h"

void pb_overlay_prepare(u32 raw_size)
{
    u32 scope = *SCOPE_FLAG;
    if (scope > 3) reject(0x5240);
    if(scope==2)return;
    u32 active = scope && raw_size == 0;
    const struct patch32 *data=scope==3?overlay_vertical_data:overlay_data;
    const struct patch16 *code=scope==3?overlay_vertical_code:overlay_code;
    const u32 count = sizeof(overlay_data)/sizeof(overlay_data[0]);
    const u32 code_count = sizeof(overlay_code)/sizeof(overlay_code[0]);
    validate(data,count,0x5250);
    for (u32 i=0; i<code_count; ++i) {
        u16 current = *(volatile u16 *)code[i].address;
        if (current != code[i].native && current != code[i].og)
            reject(0x5260+i);
    }
    assign(data,count,active);
    for (u32 i=0; i<code_count; ++i) {
        *(volatile u16 *)code[i].address = active ? code[i].og : code[i].native;
        clean_line(code[i].address);
    }
    sync_instructions();
}

/* Run only after Canon's file-buffer cleanup has returned. A stop/replay of
 * the same open file does not call this hook, so its pool scope is retained.
 */
void pb_file_closed(u32 context)
{
    if(FILE_TRACE[0]==0x50423344u){FILE_TRACE[7]=1;clean_line((u32)FILE_TRACE);barriers();}
    if (*SCOPE_FLAG == 0) return;
    if (*SCOPE_FLAG > 3) reject(0x5290);
    if (*(volatile u32 *)(context+1712) & 2u) reject(0x5291);
    if (*SCOPE_FLAG == 2){
        *(volatile u32 *)0x23fecu=*HEAD_PRIOR;*HEAD_PRIOR=0;*SCOPE_FLAG=0;
        clean_line(0x23fecu);clean_line((u32)HEAD_PRIOR);clean_line((u32)SCOPE_FLAG);barriers();return;
    }
    const struct patch32 *data=*SCOPE_FLAG==3?overlay_vertical_data:overlay_data;
    const struct patch16 *code=*SCOPE_FLAG==3?overlay_vertical_code:overlay_code;
    u32 recognized=1;
    for (u32 i=0; i<sizeof(overlay_data)/sizeof(overlay_data[0]); ++i) {
        u32 value=*(volatile u32 *)data[i].address;
        if (value!=data[i].native && value!=data[i].og)
            recognized=0;
    }
    for (u32 i=0; i<sizeof(overlay_code)/sizeof(overlay_code[0]); ++i) {
        u16 value=*(volatile u16 *)code[i].address;
        if (value!=code[i].native && value!=code[i].og)
            recognized=0;
    }
    /* An unloaded/replaced overlay belongs to another native module. */
    if (recognized) pb_overlay_prepare(1);
    pb_scope_configure(0,context);
}

u32 pb_file_kind(u32 context){
 u32 codec=*(volatile unsigned char *)(context+3227),kind=0;
 u32 width=*(volatile u32 *)(context+3272),height=*(volatile u32 *)(context+3276);
 if(codec==5){
  if(width==8192&&height==5440)kind=1;
  if(width==4096&&height==2720)kind=2;
  if(width==8192&&height==2720)kind=3;
 }
 FILE_TRACE[0]=0;FILE_TRACE[1]++;FILE_TRACE[2]=kind;FILE_TRACE[3]=width;
 FILE_TRACE[4]=height;FILE_TRACE[5]=codec;FILE_TRACE[6]=context;FILE_TRACE[7]=0;
 FILE_TRACE[8]=0;FILE_TRACE[9]=0;barriers();FILE_TRACE[0]=0x50423344u;
 clean_line((u32)FILE_TRACE);clean_line((u32)FILE_TRACE+32);barriers();return kind;
}

u32 pb_orca_dimensions(void){
 u32 kind=*SCOPE_FLAG,width=4096,height=2160;
 if(kind==1)height=2720;
 if(kind==3)height=1360;
 if(kind==2){
  width=*(volatile u32 *)0x040389b8;height=*(volatile u32 *)0x040389bc;
  if(!((width==4096&&height==2720)||(width==2048&&height==1360)))reject(0x5292);
 }
 FILE_TRACE[8]=width;FILE_TRACE[9]=height;clean_line((u32)FILE_TRACE+32);barriers();
 return width|(height<<16);
}
