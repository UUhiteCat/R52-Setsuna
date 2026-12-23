#include "dgo.h"
/* RC1.19: queue headroom plus a five-step DGO capacity limit. */
/* Top-row burst-count slot, calibrated from retained IMG_1407 and its B002
 * text grid. The old boot-time677,476 sample is a different displayed layout.
 * Keep the confirmed fixed placement and queued redraw flow. */
/* Display type1 is EVF (E064E020, explicit EVF log at E07EAFB0).
 * B019 incorrectly equated window coordinate layout1 with drawing layer1.
 * Both owned drawing layers follow the active display; move both together.
 * EVF logical inner x2,y36..51 sits above its first icon slot at1,60.
 * E0676ECC registers layout1 origin152,0; E0677314 applies render offset
 * -152,0. Raw regions must include that layout origin, as native windows do
 * through E0B830B0/E0B851A0. B020 omitted it and drew off the left edge.
 * Rear placement stays at the confirmed B015 location. */
enum { BAR_REGION_X=334, BAR_REGION_Y=46, BAR_EVF_REGION_X=0, BAR_EVF_REGION_Y=28,
       BAR_REGION_W=44, BAR_REGION_H=32,
       BAR_X=2, BAR_Y=8, BAR_W=40, BAR_H=16, BAR_INSIDE=32,
       BAR_UNKNOWN=0xffffffffu };
static volatile struct {
 u32 magic,version,events,valid,value,reference,pixels,redraws;
 u32 invalid,changes,idle_samples,partial_paints;
} buffer_bar={.magic=0x34324142,.version=1,.pixels=BAR_UNKNOWN};

/* Actual DGO transfers use two capture units and retain one H/L pair
 * per pending shot (four pool units). The live-view UI reads counters only,
 * never the job pointers. An ordinary/bypassed capture uses the old meter. */
enum { DGO_POOL=22, DGO_INPUT=2, DGO_KEEP=4, DGO_SHOTS=5, DGO_SLOTS=6 };
_Static_assert((DGO_POOL-DGO_INPUT)/DGO_KEEP==DGO_SHOTS,"FW132 pool");

__attribute__((noinline,section(".meter")))
u32 buffer_bar_update(u32 value,u32 memory,u32 jobs,u32 condition){
 (void)condition;
 u32 before=buffer_bar.pixels, pressure=queue_pressure();
 u32 pixels=jobs>=pressure?0:((pressure-jobs)*BAR_INSIDE+pressure/2)/pressure;
 if(jobs && memory<=DGO_POOL && read32(0x2908c8)==1 &&
    dgo.magic==DGO_MAGIC && dgo.abi==DGO_ABI && dgo.installed==1 &&
    dgo.enabled==1 && dgo.last_dgo_call==dgo.codec_calls){
  u32 live=dgo.codec_swapped-dgo.developed;
  if(live && live<=DGO_SLOTS){
   u32 available=memory>=DGO_INPUT?(memory-DGO_INPUT)/DGO_KEEP:0;
   if(available>DGO_SLOTS-live)available=DGO_SLOTS-live;
   u32 raw=(available*BAR_INSIDE+DGO_SHOTS/2)/DGO_SHOTS;
   if(raw<pixels)pixels=raw;
   pressure=DGO_SHOTS;  /* queue_pressure() has a disjoint range of 16..149 */
  }
 }
 buffer_bar.events++;buffer_bar.value=value;buffer_bar.valid=1;
 buffer_bar.reference=pressure;buffer_bar.pixels=pixels;
 if(before==pixels)return 0;
 buffer_bar.changes++;return 1;
}

static u32 bar_slow(u32 jobs){
 return jobs && (pacing.delay!=0 ||
                 (buffer_bar.reference==DGO_SHOTS && !buffer_bar.pixels));
}
/* This client is invoked by native CtrlSrv dispatch, AFTER GuiMain queued the
 * event. No GuiMain worker replacement and no cross-task direct redraw. */
static volatile struct {
 u64 client,last_tick;
 u32 callbacks,hidden,painted_pixels,coalesced,menu_hides,menu_shows;
 u32 slow,painted_slow,counter_hides,counter_status,red_palette,red_token;
 u32 evf,position_changes;
} bar_ui={.hidden=1,.painted_pixels=BAR_UNKNOWN,.painted_slow=BAR_UNKNOWN,.red_palette=BAR_UNKNOWN};
/* 10FD70 is a historical app identifier and survives menu destruction.
 * Native menu teardown clears these actual live handles. */
static u32 bar_menu_open(void){
 u64 main=*(volatile u64 *)0x26a530,my=*(volatile u64 *)0x26a600;
 return (main>3&&!(main&1))||(my>3&&!(my&1))||speed_menu_open();
}
/* Live-preview HUD is resource2F, owner1054D8 (constructorE077B790).
 * Its remaining-card number is item3D (E0789800, clamps9999 atE0789A2C),
 * and its burst number is item3F (E0796AC0). The older OLC globals belong
 * to the settings-only screen; they must not drive live-preview visibility. */
static u64 liveview_hud(void){
 u64 window=*(volatile u64 *)0x1054d8;
 if(window<=3||(window&1))return 0; /* Native destroyed sentinel is17. */
 if(*(volatile u64 *)window!=0xe2cc5b50)return 0;
 return window;
}
/* FW132 GetProperty writes an 8-byte property ADDRESS and a 16-bit size.
 * The pointed 4-byte visibility belongs to the live native widget.
 * Receiving that address in u32 overwrites the adjacent saved LR. */
static u32 bar_item_visible(u64 window,u32 id){
 if(!window)return 0;
 u64 property=0;unsigned short size=0;
 u32 status=CALL(0xe0b85b30,u32 (*)(void *,u32,void *,void *,u32))
  ((void *)window,1,&property,&size,id);
 return !status&&size==4&&property>3&&!(property&3u)&&*(volatile const u32 *)property;
}
/* Only from queued CtrlSrv, never a paint/button callback. Hide before moving
 * so native region movement cannot repaint while still at the previous origin.
 * Existing visibility handling reactivates at the new position when allowed. */
static void bar_sync_position(void){
 u32 evf=CALL(0xe064e020,u32 (*)(void))()==1;
 if(evf==bar_ui.evf)return;
 int x=BAR_REGION_X,y=BAR_REGION_Y;
 if(evf){
  CALL(0xe0b830b0,void (*)(u32,int *,int *))(1,&x,&y);
  x+=BAR_EVF_REGION_X;y+=BAR_EVF_REGION_Y;
 }
 for(unsigned i=0;i<2;i++){
  u64 r=display_state.regions[i];
  if(r<=3)continue;
  if(!bar_ui.hidden)CALL(0xe0b940b0,void (*)(void *))((void *)r);
  CALL(0xe0b93c90,u32 (*)(void *,int,int))((void *)r,x,y);
 }
 bar_ui.hidden=1;bar_ui.evf=evf;bar_ui.position_changes++;
}
static u32 bar_card_count_visible(u64 window){
 if(!window)return 0;
 /* Current source slot183 is the drive value used for the native live-view
  * icon (E079875C -> E0799698 -> E07B1850). E0779E80 supplies this camera's
  * seven-mode menu:0,18,4,5,16,17,7. Only18(H+),4(H),5(L) are continuous;
  * single and every self-timer selection hide the bar. Read current source
  * through the same lock-free getter used by the INFO visibility rule. */
 volatile u32 *drive=CALL(0xe07b7cd0,volatile u32 *(*)(u32))(0x183);
 if(!drive)return 0;
 u32 mode=*drive;
 if(mode!=18&&mode!=4&&mode!=5)return 0;
 /* An item can retain visible1 while its whole HUD is hidden by INFO.
  * Native window show/hide acts on window+8 -> region active word+8. */
 u64 region=*(volatile u64 *)(window+8);
 if(region<=3||(region&1)||*(volatile u64 *)region!=0xe2cf69e8)return 0;
 if(!*(volatile u32 *)(region+8))return 0;
 /* Native count/bracket producers E06F1644/E06F16C8 share this gate:
  * INFO group1 allowed OR temporary shooting-overlay property9. Group1 is
  * resolved by E070CD30 for both inputs59/58. Query the CURRENT source bank
  * (E07B7CD0), not the renderer snapshot or cached item flag: the item can
  * remain set when the clean INFO layout removes the ordinary overlay.
  * No guessed shutter bit, alternate timer, or native visibility writes. */
 if(!CALL(0xe06f5c60,u32 (*)(u32))(1)){
  volatile u32 *temporary=CALL(0xe07b7cd0,volatile u32 *(*)(u32))(9);
  if(!temporary||!*temporary)return 0;
 }
 return bar_item_visible(window,0x3d);
}
static void hide_liveview_burst_count(u64 window){
 if(bar_item_visible(window,0x3f)){
  CALL(0xe064de10,void (*)(void *,u32,u32))((void *)window,0x3f,0);
  bar_ui.counter_hides++;
 }
}
/* OLC BurstCount owns this dialog/item descriptor. Query only its visibility,
 * then invoke Canon's dedicated hide routine if needed. No property80030006,
 * card-space count, capture resource, or native callback is modified. This
 * runs in CtrlSrv after the ordinary native property clients, never capture. */
static void hide_canon_burst_count(void){
 u64 window=*(volatile u64 *)0x263b68,descriptor=*(volatile u64 *)0x263b70;
 if(window<=3||(window&1)||descriptor<=3)return;
 u64 property=0;unsigned short size=0;
 u32 id=*(volatile unsigned short *)descriptor;
 u32 status=CALL(0xe0b85b30,u32 (*)(void *,u32,void *,void *,u32))
  ((void *)window,1,&property,&size,id);
 bar_ui.counter_status=status;
 if(!status&&size==4&&property>3&&!(property&3u)&&*(volatile const u32 *)property){
  CALL(0xe080ac60,void (*)(void))();bar_ui.counter_hides++;
 }
}
/* The active palette is native ARGB. Choose its strongest opaque red from
 * the small standard-color set once per palette change; actual palette23 has
 * pure red at12. The mapping is read through the native palette API. */
static u32 bar_red(u32 palette){
 if(bar_ui.red_palette!=palette){
  u32 best=0,token=0x4000000c;
  for(u32 i=4;i<32;i++){
   u32 c=CALL(0xe0b8d3f0,u32 (*)(u32))(i);
   u32 a=c>>24,r=(c>>16)&255,g=(c>>8)&255,b=c&255;
   if(a==255&&r>g&&r>b){
    u32 score=2*r-g-b;
    if(score>best){best=score;token=0x40000000|i;}
   }
  }
  bar_ui.red_token=token;bar_ui.red_palette=palette;
 }
 return bar_ui.red_token;
}

u64 bar_render_event(void *context,u32 event,u32 argument,void *data,void *auxiliary){
 (void)context;(void)argument;(void)auxiliary;
 /* Constructor/activation deliver800/801/802 synchronously on their caller.
  * Accept ONLY the source-qualified property queue event. Ignore all lifecycle
  * and control events: they are not proof of the rendering task context. */
 if(settings_queued_event(event,data))return 0;
 if(event!=0x10400001)return 1;
 bar_ui.callbacks++;
 install_pacing();
 settings_poll();
 u32 menu=bar_menu_open();
 u64 live=0;
 if(!menu){
  hide_canon_burst_count();
  live=liveview_hud();hide_liveview_burst_count(live);
  bar_sync_position();
 }
 if(menu||!bar_card_count_visible(live)){
  if(!bar_ui.hidden){
   bar_ui.hidden=1;bar_ui.menu_hides++;
   for(unsigned i=0;i<2;i++){
    u64 r=display_state.regions[i];
    if(r>3)CALL(0xe0b940b0,void (*)(void *))((void *)r);
   }
  }
  return 1;
 }
 u32 value=buffer_bar.value;
 if(event==0x10400001&&data&&*(volatile u32 *)data==0x80030006u){
  volatile u32 *p=*(volatile u32 * volatile *)((volatile u8 *)data+8);
  if(p)value=*p;
 }
 u32 jobs=read32(0x22a74c);
 u32 was_dgo=buffer_bar.reference==DGO_SHOTS;
 buffer_bar_update(value,read32(0x1786b4),jobs,read32(0x290898));
 bar_ui.slow=bar_slow(jobs);
 if(bar_ui.hidden){
  bar_ui.hidden=0;bar_ui.menu_shows++;
  for(unsigned i=0;i<2;i++){
   u64 r=display_state.regions[i];
   if(r>3)CALL(0xe0b93f40,activate_fn)((void *)r);
  }
  bar_ui.painted_pixels=buffer_bar.pixels;bar_ui.painted_slow=bar_ui.slow;bar_ui.last_tick=0;return 1;
 }
 u32 mode_change=bar_ui.slow!=bar_ui.painted_slow;
 if(buffer_bar.pixels==bar_ui.painted_pixels&&!mode_change)return 1;
 u64 now=CALL(0xe139d440,u64 (*)(void))();
 u64 interval=pacing.base?4*pacing.base:133000;
 /* Coalesce work between native events. Keep painted state separate from
  * sampled state so a skipped update is not silently lost. Empty queue gets
  * its final full bar immediately, even if no later event arrives. */
 /* Publish every changed DGO capacity step on the existing property
  * events. Applying the ordinary four-period delay can hide a whole burst. */
 if(!was_dgo&&buffer_bar.reference!=DGO_SHOTS&&!mode_change&&jobs&&bar_ui.last_tick&&now>=bar_ui.last_tick&&now-bar_ui.last_tick<interval){
  bar_ui.coalesced++;return 1;
 }
 for(unsigned i=0;i<2;i++){
  u64 r=display_state.regions[i];
  if(r>3){
   buffer_bar.redraws++;
   CALL(0xe0b94180,void (*)(void *,int,int,int,int))((void *)r,BAR_X,BAR_Y,BAR_W,BAR_H);
  }
 }
 bar_ui.painted_pixels=buffer_bar.pixels;bar_ui.painted_slow=bar_ui.slow;bar_ui.last_tick=now;
 return 1; /* Native unhandled/continue result: never consume a camera input. */
}
static void install_bar_client(void){
 if(!bar_ui.client)
  bar_ui.client=CALL(0xe0b81050,u64 (*)(void *,void *))((void *)bar_render_event,0);
}

static void bar_rectangle(void *region,int x,int y,int w,int h,u32 color){
 display_state.fill_status|=CALL(0xe0b94850,fill_fn)(region,x,y,w,h,color);
 display_state.fill_calls++;
}
/* Native E0B8EF10 only rejects nonintersecting rectangles: accepted fills
 * retain their original extents in the render command. Clip EVERY fill to the
 * callback's local dirty rectangle, including clears, or a partial redraw can
 * erase a border which that redraw then skips. Menu drawing keeps its own path. */
struct bar_clip { int left,top,right,bottom; };
static void bar_clipped_rectangle(void *region,int x,int y,int w,int h,u32 color,const struct bar_clip *clip){
 int right=x+w,bottom=y+h;
 if(x<clip->left)x=clip->left;
 if(y<clip->top)y=clip->top;
 if(right>clip->right)right=clip->right;
 if(bottom>clip->bottom)bottom=clip->bottom;
 if(right<=x||bottom<=y)return;
 /* Canon's normal fill applies current RENDERER RGB gain (EVF62%, rear100%,
  * or the current color mode). Raw E0B94850 bypasses that adjustment. Keep
  * raw replacement only for transparent clearing; colors use E0B94810, the
  * native widget fill. Both operate within the already intersected dirty area.
  * Canon requests a full redraw when its gain changes; no extra polling. */
 if(color==0x40000000)bar_rectangle(region,x,y,right-x,bottom-y,color);
 else{
  display_state.fill_status|=CALL(0xe0b94810,fill_fn)(region,x,y,right-x,bottom-y,color);
  display_state.fill_calls++;
 }
}
static void buffer_bar_draw(void *region,u32 background,u32 color,const struct bar_clip *clip){
 bar_clipped_rectangle(region,BAR_X,BAR_Y,BAR_W,BAR_H,background,clip);
 bar_clipped_rectangle(region,BAR_X,BAR_Y,BAR_W,2,color,clip);
 bar_clipped_rectangle(region,BAR_X,BAR_Y+BAR_H-2,BAR_W,2,color,clip);
 bar_clipped_rectangle(region,BAR_X,BAR_Y+2,2,BAR_H-4,color,clip);
 bar_clipped_rectangle(region,BAR_X+BAR_W-2,BAR_Y+2,2,BAR_H-4,color,clip);
 u32 pixels=buffer_bar.pixels;
 if(pixels==BAR_UNKNOWN){
  /* Dashes distinguish an unavailable estimate from a genuinely empty bar. */
  for(int x=BAR_X+12;x<BAR_X+BAR_W-12;x+=24)
   bar_clipped_rectangle(region,x,BAR_Y+12,12,4,color,clip);
 }else if(pixels&&pixels<=BAR_INSIDE){
  bar_clipped_rectangle(region,BAR_X+4,BAR_Y+4,(int)pixels,BAR_H-8,color,clip);
 }
}

__attribute__((section(".meter")))
void temperature_draw(void *region,void *user,int x,int y,int width,int height){
 (void)user;
 if(width<=0||height<=0)return;
 struct bar_clip clip={x,y,x+width,y+height};
 if(clip.left<0)clip.left=0;
 if(clip.top<0)clip.top=0;
 if(clip.right>BAR_REGION_W)clip.right=BAR_REGION_W;
 if(clip.bottom>BAR_REGION_H)clip.bottom=BAR_REGION_H;
 if(clip.right<=clip.left||clip.bottom<=clip.top)return;
 display_state.paints++;
 u32 palette=CALL(0xe0b8d3d0,palette_fn)();
 display_state.palette=palette;if(palette>25)return;
 /* Native palette index0 is transparent; clear both outer padding and
  * the unfilled interior so the live image shows through. */
 u32 background=0x40000000;
 u32 jobs=read32(0x22a74c);
 u32 partial=x>=BAR_X&&y>=BAR_Y&&width<=BAR_X+BAR_W-x&&height<=BAR_Y+BAR_H-y;
 if(!partial){
  install_pacing();
  buffer_bar_update(buffer_bar.value,read32(0x1786b4),jobs,read32(0x290898));
 }
 bar_ui.slow=bar_slow(jobs);
 u32 color=bar_ui.slow?bar_red(palette):0x40000001;
 /* The native dispatcher supplies LOCAL clipped coordinates. Routine burst
  * updates touch this rectangle only: no font, locking getter or pacing work. */
 if(partial){
  buffer_bar.partial_paints++;buffer_bar_draw(region,background,color,&clip);return;
 }
 bar_clipped_rectangle(region,0,0,BAR_REGION_W,BAR_REGION_H,background,&clip);
 buffer_bar_draw(region,background,color,&clip);
}
