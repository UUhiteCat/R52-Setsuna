#include <stdint.h>
#include <stddef.h>

extern void playback_profile_entry(void),playback_header_copy_entry(void);
extern void playback_decode_trace_entry(void),playback_pool_entry(void);
extern void playback_check_trace_entry(void),playback_assert_trace_entry(void);
typedef struct {uint64_t va,pa;} Page;
typedef struct {uint64_t site;uint32_t original[4];void (*entry)(void);} Hook;
static const Page pages[]={{0xe0631000,0x796000},{0xe1007000,0x797000},
                           {0xe061b000,0x798000},{0xe13be000,0x799000}};
static const Hook hooks[]={
 {0xe0631f94,{0x943ba567,0xd2800001,0x90000000,0x91378000},playback_profile_entry},
 {0xe1007260,{0xa94153f3,0x29018864,0x2a0203e2,0xa8c27bfd},playback_header_copy_entry},
 {0xe1007280,{0xd10143ff,0xa9027bfd,0x910083fd,0xa90353f3},playback_decode_trace_entry},
 {0xe061bef0,{0xa9b57bfd,0x900130a2,0x9103c042,0x910003fd},playback_pool_entry},
 {0xe13be2c0,{0xa9bf7bfd,0x5ac00400,0x121b7800,0x910003fd},playback_check_trace_entry},
 {0xe13be31c,{0x528038a2,0x9000d1c1,0xb000c600,0x912be021},playback_assert_trace_entry},
};
typedef struct {uint32_t magic,stage,error,pages;} State;
#define S ((volatile State *)0x7a6000)
static uint64_t readq(uint64_t a){return *(volatile const uint64_t *)(uintptr_t)a;}
static void clean(uint64_t a,uint32_t n){
 for(uint64_t p=a&~63ull;p<a+n;p+=64)__asm__ volatile("dc civac,%0"::"r"(p):"memory");
 __asm__ volatile("dsb sy":::"memory");
}
static void flush(void){__asm__ volatile("dsb ishst\ntlbi vmalle1is\ndsb ish\nisb\nic ialluis\ndsb ish\nisb":::"memory");}
static int fail(uint32_t n){S->error=n;S->stage=2;clean((uintptr_t)S,sizeof(*S));return 0;}

/* Called once after the current Beta union publisher, before camera tasks.
 * Copy current aliases so the V11/AF/HQ hooks on mixed pages are preserved.
 * No native object persistence, file operation or ROM store is involved.
 */
int playback_port_install(void){
 if(S->magic)return 0;
 S->magic=0x50423331;S->stage=1;
 if(readq(0xdffc8218)!=0xdffc7003)return fail(1);
 uint64_t leaf[4],previous[4];
 for(unsigned i=0;i<4;i++){
  uint64_t root=readq(0xdffc7800+((pages[i].va-0xe0000000)>>21)*8);
  if((root&3)!=3||(root&~4095ull)<0x740000||(root&~4095ull)>=0x74b000)return fail(2+i);
  leaf[i]=(root&~4095ull)+((pages[i].va&0x1fffff)>>12)*8;
  previous[i]=readq(leaf[i]);
 }
 for(unsigned i=0;i<sizeof(hooks)/sizeof(hooks[0]);i++)for(unsigned j=0;j<4;j++)
  if(*(volatile uint32_t *)(uintptr_t)(hooks[i].site+4*j)!=hooks[i].original[j])return fail(10+i);
 for(unsigned i=0;i<4;i++){
  for(unsigned j=0;j<512;j++)((volatile uint64_t *)(uintptr_t)pages[i].pa)[j]=readq(pages[i].va+8*j);
  for(unsigned k=0;k<sizeof(hooks)/sizeof(hooks[0]);k++)if((hooks[k].site&~4095ull)==pages[i].va){
   volatile uint32_t *p=(volatile uint32_t *)(uintptr_t)(pages[i].pa+(hooks[k].site&4095));
   p[0]=0x58000050;p[1]=0xd61f0200;
   *(volatile uint64_t *)(p+2)=(uintptr_t)hooks[k].entry;
  }
  clean(pages[i].pa,4096);
 }
 uint64_t daif;__asm__ volatile("mrs %0,daif\nmsr daifset,#15":"=r"(daif)::"memory");
 for(unsigned i=0;i<4;i++)if(readq(leaf[i])!=previous[i]){
  __asm__ volatile("msr daif,%0"::"r"(daif):"memory");return fail(20+i);
 }
 for(unsigned i=0;i<4;i++){*(volatile uint64_t *)(uintptr_t)leaf[i]=0;clean(leaf[i],8);}flush();
 for(unsigned i=0;i<4;i++){*(volatile uint64_t *)(uintptr_t)leaf[i]=pages[i].pa|0x703;clean(leaf[i],8);}flush();
 S->pages=4;S->stage=4;clean((uintptr_t)S,sizeof(*S));
 __asm__ volatile("msr daif,%0"::"r"(daif):"memory");return 1;
}
