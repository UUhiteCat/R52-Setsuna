/* B024: native Drive-page buffer settings; retain the confirmed B023 bar. */
typedef unsigned int u32;
typedef unsigned long long u64;
typedef unsigned char u8;
#define CALL(address,type) ((type)(u64)(address))
typedef u32 (*fill_fn)(void *,int,int,int,int,u32);
typedef u32 (*palette_fn)(void);
typedef u32 (*activate_fn)(void *);
typedef u64 (*complete_fn)(u64,u64,u64);
extern void *sqr_region_create(int,int,int,int,void *,void *,int);
static volatile struct {
    u32 magic,version,phase_entries,completions,attempted,paints,palette;
    int raw;
    u32 fill_status,fill_calls;
    u64 regions[2];
    u32 activation[2];
} display_state={.magic=0x34323042,.version=1};
static const u8 font[][5] = {
 {0x3e,0x51,0x49,0x45,0x3e},{0,0x42,0x7f,0x40,0},
 {0x42,0x61,0x51,0x49,0x46},{0x21,0x41,0x45,0x4b,0x31},
 {0x18,0x14,0x12,0x7f,0x10},{0x27,0x45,0x45,0x45,0x39},
 {0x3c,0x4a,0x49,0x49,0x30},{1,0x71,9,5,3},
 {0x36,0x49,0x49,0x49,0x36},{6,0x49,0x49,0x29,0x1e},
 {0x7e,0x11,0x11,0x11,0x7e},{0x7f,0x49,0x49,0x49,0x36},
 {0x3e,0x41,0x41,0x41,0x22},{0x7f,0x41,0x41,0x22,0x1c},
 {0x7f,0x49,0x49,0x49,0x41},{0x7f,9,9,9,1},
 {0x3e,0x41,0x49,0x49,0x7a},{0x7f,8,8,8,0x7f},
 {0,0x41,0x7f,0x41,0},{0x20,0x40,0x41,0x3f,1},
 {0x7f,8,0x14,0x22,0x41},{0x7f,0x40,0x40,0x40,0x40},
 {0x7f,2,0x0c,2,0x7f},{0x7f,4,8,0x10,0x7f},
 {0x3e,0x41,0x41,0x41,0x3e},{0x7f,9,9,9,6},
 {0x3e,0x41,0x51,0x21,0x5e},{0x7f,9,0x19,0x29,0x46},
 {0x46,0x49,0x49,0x49,0x31},{1,1,0x7f,1,1},
 {0x3f,0x40,0x40,0x40,0x3f},{0x1f,0x20,0x40,0x20,0x1f},
 {0x3f,0x40,0x38,0x40,0x3f},{0x63,0x14,8,0x14,0x63},
 {7,8,0x70,8,7},{0x61,0x51,0x49,0x45,0x43},
 {2,1,0x51,9,6},{8,8,8,8,8}
};

static void text(void *region,int x,int y,const char *s,u32 color) {
    fill_fn fill=CALL(0xe0b94850,fill_fn);
    for (unsigned n=0;s[n] && n<23;n++,x+=18) {
        unsigned k;
        char c=s[n];
        if(c==' ')continue;
        if(c>='0' && c<='9')k=c-'0';
        else if(c>='A' && c<='Z')k=c-'A'+10;
        else k=(c=='-')?37:36;
        /* Merge vertical adjacent pixels; no raw framebuffer writes. */
        for(int column=0;column<5;column++) {
            unsigned bits=font[k][column];
            for(int row=0;row<7;) {
                if(!(bits&(1u<<row))){row++;continue;}
                int first=row;
                do {row++;} while(row<7 && (bits&(1u<<row)));
                display_state.fill_status |= fill(region,x+3*column,y+3*first,3,3*(row-first),color);
                display_state.fill_calls++;
            }
        }
    }
}

static char *decimal(char *p,int value) {
    char b[10];unsigned n=0;
    if(value<0){*p++='-';value=-value;}
    do {b[n++]=(char)('0'+value%10);value/=10;}while(value);
    while(n)*p++=b[--n];return p;
}

/* B005 adds only an absolute deadline extension on the native timer route.
 * Native stop/action shortcuts, timer ownership/cancellation and memory gates
 * remain unchanged. Time arithmetic uses native ticks, not assumed seconds. */
extern __attribute__((visibility("hidden"))) u64 paced_native_check(void *,u64,u64);
volatile struct {
 u64 last,base,delay;
 u32 calls,extended,skipped,armed,hook,mode,memory,previous_memory;
} pacing;
/* B005 observes B003's unmodified controller. It never adds a task, waits,
 * I/O, or calls the locking ShootBlock getter from the capture task. */
typedef struct {u64 tick,period,delay;long long native_wait,chosen_wait;u32 memory,jobs,condition,flags;} TraceRow;
volatile struct {
 u32 magic,version,rows_written,recoveries,max_memory_delayed,min_memory;
 u32 zero_delay_long_native,stock_later_with_delay,in_check,active_row,last_flags,reserved;
 u64 check_tick;
 u32 memory_histogram[23][3]; /* all calls, delayed calls, stock-later calls */
 TraceRow rows[64];
} timing_trace={.magic=0x35435254,.version=1,.min_memory=22};
static void trace_begin(u32 memory,u64 tick,u64 period,u64 old_delay){
 timing_trace.check_tick=tick;timing_trace.in_check=1;
 if(memory<=22){
  timing_trace.memory_histogram[memory][0]++;
  if(pacing.delay)timing_trace.memory_histogram[memory][1]++;
  if(memory<timing_trace.min_memory)timing_trace.min_memory=memory;
  if(pacing.delay&&memory>timing_trace.max_memory_delayed)timing_trace.max_memory_delayed=memory;
 }
 if(old_delay&&!pacing.delay)timing_trace.recoveries++;
 u32 flags=(pacing.delay?1u:0u)|(memory>=11?2u:0u)|(memory<=6?4u:0u);
 timing_trace.active_row=0xffffffffu;
 if(pacing.calls==1||!(pacing.calls&3)||flags!=timing_trace.last_flags){
  u32 i=timing_trace.rows_written++&63;timing_trace.active_row=i;
  volatile TraceRow *row=&timing_trace.rows[i];
  row->tick=tick;row->period=period;row->delay=pacing.delay;
  row->native_wait=0;row->chosen_wait=0;row->memory=memory;
  row->jobs=*(volatile u32 *)0x22a74c;row->condition=*(volatile u32 *)0x290898;row->flags=flags;
 }
 timing_trace.last_flags=flags;
}
static void trace_arm(u64 native_deadline,u64 chosen,u32 bypass){
 if(!timing_trace.in_check)return;
 u64 tick=timing_trace.check_tick;
 long long native_wait=(long long)(native_deadline-tick);
 u32 stock_later=pacing.delay&&native_deadline>=tick+pacing.delay&&!bypass;
 if(stock_later){timing_trace.stock_later_with_delay++;if(pacing.memory<=22)timing_trace.memory_histogram[pacing.memory][2]++;}
 if(!bypass&&!pacing.delay&&pacing.base&&native_wait>(long long)(2*pacing.base))timing_trace.zero_delay_long_native++;
 u32 i=timing_trace.active_row;
 if(i<64){volatile TraceRow *row=&timing_trace.rows[i];row->native_wait=native_wait;
  row->chosen_wait=(long long)(chosen-tick);row->flags|=8u|(bypass?16u:0u)|(stock_later?32u:0u);
 }
}
static u64 paced_table[480]; /* Preserve all rows the native <=29 guard accepts. */
#include "queue_controller.inc"
u64 paced_check(void *object,u64 a1,u64 a2){
 u64 now=CALL(0xe139d440,u64 (*)(void))();
 u64 period=pacing.last&&now>=pacing.last?now-pacing.last:0;
 u64 old_delay=pacing.delay;u32 memory=*(volatile u32 *)0x1786b4;
 pacing_update(memory,now,*(volatile u32 *)0x22a74c,*(volatile u32 *)0x290898);trace_begin(memory,now,period,old_delay);
 u64 result=paced_native_check(object,a1,a2);
 timing_trace.in_check=0;return result;
}
void paced_arm(u64 native_deadline,u32 option){
 pacing.armed++;u64 original_deadline=native_deadline;
 volatile u8 *manager=*(volatile u8 * volatile *)0x2916f8;
 u32 mode=manager?*(volatile u32 *)manager:0xffffffffu;pacing.mode=mode;
 /* Exact stock bypass: mode2 always, mode1 with option0. No force-timer path. */
 if(mode==2||(mode==1&&!option)){pacing.skipped++;}
 else if(manager&&pacing.delay){
  u64 now=CALL(0xe139d440,u64 (*)(void))();
  u64 desired=now+pacing.delay;
  if(desired>=now&&desired>native_deadline){native_deadline=desired;pacing.extended++;}
 }
 trace_arm(original_deadline,native_deadline,mode==2||(mode==1&&!option));
 CALL(0xe0ea27f8,void (*)(u64,u32))(native_deadline,option);
}
static void install_pacing(void){
 if(pacing.hook)return;
 volatile u64 *owner=*(volatile u64 * volatile *)0x291708;
 if(!owner)return;
 volatile u64 *machine=(volatile u64 *)owner[0];if(!machine)return;
 if(machine[0]!=(u64)machine||machine[4]!=0xe1a7aa10||
    *(volatile u32 *)((u8 *)machine+0x28)!=29||*(volatile u32 *)((u8 *)machine+0x2c)!=8){pacing.hook=2;return;}
 const u64 *src=(const u64 *)0xe1a7aa10;
 /* Event13/state5 is the sole CheckNextRelease entry. */
 if(src[(13*8+5)*2+1]!=0xe0ea7fd4){pacing.hook=2;return;}
 for(unsigned i=0;i<480;i++)paced_table[i]=src[i];
 paced_table[(13*8+5)*2+1]=(u64) paced_check;
 __asm__ volatile("dmb sy":::"memory");machine[4]=(u64)paced_table;
 __asm__ volatile("dmb sy":::"memory");pacing.hook=1;
}

/* Raw quantities retain their native units; JOBS is weighted accounting.
 * Snapshot fields can change between loads. No atomic frame-count claim.
 * Sampling follows GUI redraw, so short transient reasons may be missed. */
static volatile struct {
 u32 magic,version,samples,active_samples,valid,reason,jobs,demand,memory,front,condition;
 u32 seen,peak_jobs,min_memory,busy_samples,at_reason,at_jobs,at_memory,at_condition;
} burst={.magic=0x42505231,.version=1,.min_memory=0xffffffff};
static u32 read32(u64 a){return *(volatile u32 *)a;}
static void sample(void){
 burst.samples++;
 /* These two words are the initialized native ShootBlock semaphore/object. */
 if(!*(volatile u64 *)0x2dc260||!*(volatile u64 *)0x2dc268)return;
 burst.valid=1;
 burst.reason=CALL(0xe1445940,u32 (*)(void))();
 burst.jobs=read32(0x22a74c);burst.demand=read32(0x100d00);
 burst.memory=read32(0x1786b4);burst.front=read32(0x17a5a8);
 burst.condition=read32(0x290898);
 if(burst.jobs||burst.memory<22){
  burst.active_samples++;
  if(burst.jobs>burst.peak_jobs)burst.peak_jobs=burst.jobs;
  if(burst.memory<burst.min_memory)burst.min_memory=burst.memory;
  burst.seen|=burst.reason;
  if(burst.reason){
   burst.busy_samples++;
   /* Retain the first busy observation and any newly observed reason. */
   if(burst.busy_samples==1||(burst.reason&~burst.at_reason)){
    burst.at_reason|=burst.reason;burst.at_jobs=burst.jobs;
    burst.at_memory=burst.memory;burst.at_condition=burst.condition;
   }
  }
 }
}
static char *hex(char *p,u32 v){for(int n=7;n>=0;n--){unsigned x=(v>>(n*4))&15;*p++=x<10?'0'+x:'A'+x-10;}return p;}
static char *count(char *p,u32 v){
 if(v>99999){for(unsigned i=0;i<5;i++)*p++='?';return p;}
 return decimal(p,(int)v);
}
static char *label(char *p,const char *s){while(*s)*p++=*s++;return p;}
static void line(void *r,int row,char *start,char *end){*end=0;text(r,8,8+30*row,start,0x40000001);}
static void settings_poll(void);
static u32 settings_queued_event(u32 event,void *data);
static u32 speed_menu_open(void);
#include "buffer_bar.inc"
#include "menu_settings.inc"
void temp_gui_complete(u64 a0,u64 a1,u64 a2) {
    CALL(0xe05195a0,complete_fn)(a0,a1,a2);
    display_state.completions++;
    if(display_state.attempted)return;
    display_state.attempted=1;
    for(int layer=0;layer<2;layer++) {
        void *region=sqr_region_create(BAR_REGION_X,BAR_REGION_Y,BAR_REGION_W,BAR_REGION_H,(void *)temperature_draw,0,layer);
        display_state.regions[layer]=(u64)region;
        /* Start inactive. Queued native OLC visibility decides when to show. */
    }
    settings_create();
    install_bar_client();
}
