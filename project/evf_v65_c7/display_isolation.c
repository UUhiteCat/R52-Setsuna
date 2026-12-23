#include <stdint.h>
#include "layout.h"

#define DISPLAY_SHADOW 0x02130000u
#define DISPLAY_L2 0x02131000u
#define DISPLAY_STATE 0x02131400u
#define DISPLAY_MAGIC 0x4c434432u
#define LOOKUP_SHADOW 0x02132000u
#define LOOKUP_L2 0x02131800u
#define SITE 0xe013f16au

/* Separate current-call observations from the last applied correction. */
typedef struct {
 uint32_t magic,installed,error,calls,matched,restored,reject,mask;
 uint32_t controller,record,source_w,source_h,before_h,after_h,flags,original_root;
 uint32_t applied_w,applied_h,applied_controller,applied_record,applied_flags;
 uint32_t reserved[3];
 uint32_t lookup_calls,lookup_redirected,lookup_reject,lookup_caller;
 uint32_t lookup_controller,lookup_original,lookup_w,lookup_h;
 uint32_t caller_counts[5],caller_redirects[5];
 uint32_t lookup_applied_caller,lookup_applied_controller,lookup_applied_w,lookup_applied_h;
} DisplayState;
_Static_assert(sizeof(DisplayState)==184,"diagnostic layout");
#define D ((volatile DisplayState *)DISPLAY_STATE)
extern void display_record_entry(void);
extern void display_lookup_entry(void);
static uint32_t rd(uint32_t p){return *(volatile const uint32_t *)(uintptr_t)p;}

static const uint32_t native_lcd[12]={1024,682,1024,682,1024,540,1024,540,0,0,0,71};
/* Native table 3A, row 5 for the regular and compact viewfinder. Row 0
 * has the same bytes as the OG copy, so always identify the source row by
 * its address before considering its contents. Native UHD row 4 is intact. */
static const uint32_t native_evf[2][12]={
 {1600,1200,1600,1066,1600,844,1600,844,0,0,0,111},
 {1600,1200,1408,940,1408,742,1408,742,0,0,96,229}
};

static int matches_aspect(uint32_t w,uint32_t h,uint32_t height_at_1024){
 uint32_t a=w*height_at_1024,b=h*1024u;
 return (a>b?a-b:b-a)<=2u*w;
}

/* Three independent resize/cached-descriptor builders have a native controller
 * in r6 or r7. The generic getter must not infer it from other callers' registers.
 * The frame-copy caller receives its verified controller in argument r7.
 * In particular, E017AA0C mode!=4 ignores the per-frame record fixed by C1.
 */
uint32_t display_choose_record(uint32_t original,uint32_t r6,uint32_t r7,uint32_t caller){
 volatile DisplayState *s=D;
 s->lookup_calls++;s->lookup_caller=caller;s->lookup_original=original;s->lookup_reject=1;
 unsigned i=caller==0xe017a919u?0:caller==0xe017a9a5u?1:caller==0xe017aa2fu?2:caller==0xe0176089u?3:4;
 s->caller_counts[i]++;
 int evf=original==0x25f34u||original==0x26144u;
 uint32_t mask=PLAYBACK_STATE->mask;
 if(i>=4u||(i==3u&&!evf)||s->installed!=1u||mask<2u||mask>5u)return original;
 /* The live HQ correction must not take ownership of a playing file. */
 if(evf&&(!(mask&1u)||PLAYBACK_STATE->playback_active||rd(0x2125ee0u)))return original;
 uint32_t controller=i==1u?r6:r7;s->lookup_controller=controller;s->lookup_reject=2;
 if(!controller||(controller&3u)||(!evf&&original!=0x25d24u))return original;
 const uint32_t *native=evf?native_evf[original==0x26144u]:native_lcd;
 uint32_t expanded_height=evf?native[3]:680u;
 uint32_t expanded_y=evf?(original==0x26144u?130u:0u):1u;
 for(unsigned j=0;j<12;j++){
  uint32_t expected=j==5u||j==7u?expanded_height:j==11u?expanded_y:native[j];
  if(rd(original+4u*j)!=expected)return original;
 }
 uint32_t w=rd(controller+0xe4u),h=rd(controller+0xe8u);
 s->lookup_w=w;s->lookup_h=h;s->lookup_reject=3;
 if(w<1024u||w>16384u||h<540u||h>16384u)return original;
 if(!matches_aspect(w,h,540)){
  if(!evf||!matches_aspect(w,h,576))return original;
  /* A confirmed 16:9 source reaching the expanded row uses the factory
   * 16:9 window for this same EVF. Both tables are adjacent 48-byte rows. */
  const uint32_t *uhd=(const uint32_t *)(uintptr_t)(original-48u);
  for(unsigned j=0;j<12;j++){
   uint32_t expected=j==5u||j==7u?(original==0x26144u?792u:900u):
                     j==11u?(original==0x26144u?204u:83u):native[j];
   if(rd(original-48u+4*j)!=expected)return original;
  }
  native=uhd;
 }
 __asm__ volatile("dmb sy":::"memory");
 s->lookup_reject=4;
 if(rd(controller+0xe4u)!=w||rd(controller+0xe8u)!=h||
    (i==3u&&rd(0x9bc0u)!=controller))return original;
 s->lookup_redirected++;s->caller_redirects[i]++;s->lookup_reject=0;
 s->lookup_applied_caller=caller;s->lookup_applied_controller=controller;
 s->lookup_applied_w=w;s->lookup_applied_h=h;
 return (uint32_t)(uintptr_t)native;
}

/* The native call has just copied one 48-byte display record into its own
 * frame descriptor (r4+40). r10 still owns the same native controller cell.
 * E013E818 initializes controller+E4/E8 from the actual source W/H.
 * No menu state, image-buffer pointer, shared LCD table or encoder is changed.
 */
void display_isolate_record(uint32_t record,uint32_t controller,uint32_t flags)
{
 volatile DisplayState *s=D;
 s->calls++;s->reject=1;s->record=record;s->controller=controller;s->flags=flags;
 if(!s->installed||!record||!controller||((record|controller)&3u))return;
 uint32_t mask=PLAYBACK_STATE->mask;s->mask=mask;
 if(PLAYBACK_STATE->magic!=PLAYBACK_MAGIC||mask<2u||mask>5u)return;
 s->reject=2;
 static const uint32_t expanded[12]={1024,682,1024,682,1024,680,1024,680,0,0,0,1};
 for(unsigned i=0;i<12;i++)if(rd(record+4*i)!=expanded[i])return;
 s->matched++;s->before_h=680;s->after_h=680;
 uint32_t w=rd(controller+0xe4u),h=rd(controller+0xe8u);
 s->source_w=w;s->source_h=h;s->reject=3;
 if(w<1024u||w>16384u||h<540u||h>16384u)return;
 /* DCI source geometry, including native border/rounding (1152x608 and
 * 6112x3224). Two source lines tolerate integer alignment, not a 3:2 frame.
 * True OG producers 2048x1360 / 4096x2720 remain full height.
 */
 uint32_t a=w*540u,b=h*1024u,delta=a>b?a-b:b-a;
 if(delta>2u*w)return;
 s->reject=4;__asm__ volatile("dmb sy":::"memory");
 if(rd(controller+0xe4u)!=w||rd(controller+0xe8u)!=h)return;
 for(unsigned i=0;i<12;i++)if(rd(record+4*i)!=expanded[i])return;
 *(volatile uint32_t *)(uintptr_t)(record+0x14u)=540u;
 *(volatile uint32_t *)(uintptr_t)(record+0x1cu)=540u;
 *(volatile uint32_t *)(uintptr_t)(record+0x2cu)=71u;
 s->after_h=540;s->restored++;s->reject=0;
 s->applied_w=w;s->applied_h=h;s->applied_controller=controller;
 s->applied_record=record;s->applied_flags=flags;
 __asm__ volatile("dmb sy":::"memory");
}

static void invalidate(void){
 uint32_t z=0;
 __asm__ volatile("dsb sy\nmcr p15,0,%0,c8,c3,0\ndsb sy\nmcr p15,0,%0,c7,c1,0\ndsb sy\nisb sy"::"r"(z):"memory");
}
void display_isolation_install(void){
 volatile uint32_t *s=(volatile uint32_t *)D;
 for(unsigned i=0;i<sizeof(DisplayState)/4;i++)s[i]=0;
 D->magic=DISPLAY_MAGIC;D->mask=PLAYBACK_STATE->mask;
 if(PLAYBACK_STATE->mask<2u){D->installed=2;return;}
 volatile uint32_t *root=(volatile uint32_t *)0xdffc3804u;
 uint32_t old=*root;D->original_root=old;
 /* This new E01 leaf is independent of existing E03/E05/E06 mappings. */
 if(old!=0xe011d406u){D->error=1;return;}
 const volatile uint16_t *site=(volatile uint16_t *)SITE;
 /* Exact halfwords generated from the FW132 ROM and checked at build time. */
 static const uint16_t before[5]={0xf8da,0x0000,0x6ac0,0x2801,0xd00d};
 for(unsigned i=0;i<5;i++)if(site[i]!=before[i]){D->error=2;return;}
 volatile uint32_t *root4=(volatile uint32_t *)0xdffc3810u;
 if(*root4!=0xe041d406u){D->error=3;return;}
 const volatile uint16_t *getter=(volatile uint16_t *)0xe04bda80u;
 static const uint16_t getter_before[5]={0xb538,0x9c04,0x9400,0xf0cd,0xfbd1};
 for(unsigned i=0;i<5;i++)if(getter[i]!=getter_before[i]){D->error=4;return;}
 volatile uint32_t *page=(volatile uint32_t *)DISPLAY_SHADOW;
 for(unsigned i=0;i<1024;i++)page[i]=rd(0xe013f000u+4*i);
 volatile uint16_t *p=(volatile uint16_t *)(DISPLAY_SHADOW+0x16au);
 p[0]=0xf8dfu;p[1]=0xf004u;p[2]=0xbf00u;
 *(volatile uint32_t *)(DISPLAY_SHADOW+0x170u)=(uint32_t)(uintptr_t)display_record_entry;
 volatile uint32_t *l2=(volatile uint32_t *)DISPLAY_L2;
 for(unsigned i=0;i<256;i++)l2[i]=(0xe0100000u+(i<<12))|0x756u;
 l2[0x3f]=DISPLAY_SHADOW|0x716u;
 volatile uint32_t *page4=(volatile uint32_t *)LOOKUP_SHADOW;
 for(unsigned i=0;i<1024;i++)page4[i]=rd(0xe04bd000u+4*i);
 page4[0xa80/4]=0xf000f8dfu;
 page4[0xa84/4]=(uint32_t)(uintptr_t)display_lookup_entry;
 volatile uint32_t *l24=(volatile uint32_t *)LOOKUP_L2;
 for(unsigned i=0;i<256;i++)l24[i]=(0xe0400000u+(i<<12))|0x756u;
 l24[0xbd]=LOOKUP_SHADOW|0x716u;
 playback_clean_range(DISPLAY_SHADOW,4096);playback_clean_range(DISPLAY_L2,1024);
 playback_clean_range(LOOKUP_SHADOW,4096);playback_clean_range(LOOKUP_L2,1024);
 uint32_t saved;__asm__ volatile("mrs %0,cpsr\ncpsid if":"=r"(saved)::"memory");
 *root=0;playback_clean_range(0xdffc3804u,4);invalidate();
 *root=DISPLAY_L2|1u;playback_clean_range(0xdffc3804u,4);invalidate();
 *root4=0;playback_clean_range(0xdffc3810u,4);invalidate();
 *root4=LOOKUP_L2|1u;playback_clean_range(0xdffc3810u,4);invalidate();
 __asm__ volatile("msr cpsr_c,%0"::"r"(saved):"memory");
 D->installed=1;playback_clean_range(DISPLAY_STATE,sizeof(DisplayState));
}
