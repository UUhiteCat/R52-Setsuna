#include <stdint.h>
extern void raw_ring_fix(void),pb_file_close_hook(void),pb_drop_hook(void);
extern void pb_admission_hook(void),pb_overlay_init_hook(void);
extern void pb_orca_entry(void);
extern void pb_aspect_entry(void),sraw_half_rate_entry(void),pb_head_file_scope(void);
typedef struct {uint32_t va,pa;} Page;
typedef struct {uint32_t site;uint8_t bytes,kind;uint8_t original[10];void (*target)(void);} Hook;
/* kind0: Thumb LDR-PC at 2mod4; kind1: aligned Thumb LDR-PC; kind2: pointer. */
static const Page pages[]={{0xe0315000,0x2128000},{0xe031c000,0x2129000},
                           {0xe037f000,0x212a000},{0xe05eb000,0x212b000},
                           {0xe0317000,0x212d000},{0xe0318000,0x212e000}};
static const Hook hooks[]={
 {0xe031838e,10,0,{0x05,0x2a,0x03,0xd1,0xb1,0xf5,0xf0,0x5f,0x00,0xd3},sraw_half_rate_entry},
 {0xe031565e,10,0,{0x05,0x20,0x4f,0xf0,0x01,0x0c,0x57,0x46,0x59,0x46},raw_ring_fix},
 {0xe03158d6,10,0,{0x70,0xb5,0x04,0x46,0xd0,0xf8,0xf0,0x06,0x00,0x28},pb_file_close_hook},
 {0xe031c04e,10,0,{0xd4,0xf8,0x5c,0x06,0x4f,0xf0,0x00,0x09,0x02,0x28},pb_drop_hook},
 {0xe031c110,8,1,{0x04,0xeb,0x00,0x16,0x06,0xf5,0x29,0x66},pb_admission_hook},
 {0xe037fbac,4,2,{0x85,0x4a,0x00,0x04},pb_overlay_init_hook},
 {0xe0317400,8,1,{0x2d,0xe9,0xff,0x4f,0x00,0x27,0x83,0xb0},pb_aspect_entry},
};
#define STATE ((volatile uint32_t *)0x2125f00)
static void clean(uint32_t a,uint32_t n){
 for(uint32_t p=a&~31u;p<a+n;p+=32)__asm__ volatile("mcr p15,0,%0,c7,c10,1"::"r"(p):"memory");
 __asm__ volatile("dsb sy":::"memory");
}
static void flush(void){uint32_t z=0;__asm__ volatile("dsb sy\nmcr p15,0,%0,c8,c3,0\ndsb sy\nmcr p15,0,%0,c7,c1,0\ndsb sy\nisb sy"::"r"(z):"memory");}
static int fail(uint32_t n){STATE[2]=n;STATE[1]=2;clean((uintptr_t)STATE,16);return 0;}
static int table(uint32_t root,uint32_t block,uint32_t destination){
 volatile uint32_t *d=(volatile uint32_t *)(uintptr_t)destination;
 if((root&3)==1){
  const volatile uint32_t *s=(const volatile uint32_t *)(uintptr_t)(root&~1023u);
  for(unsigned i=0;i<256;i++)d[i]=s[i];
 }else if(root==(block|0x1d406u)){
  for(unsigned i=0;i<256;i++)d[i]=(block+i*4096)|0x756u;
 }else return 0;
 return 1;
}
__attribute__((section(".install.entry"))) int pb_port_install(void){
 if(STATE[0])return STATE[0]==0x50423353&&STATE[1]==4&&STATE[2]==0;
 STATE[0]=0x50423353;STATE[1]=1;
 volatile uint32_t *r3=(volatile uint32_t *)0xdffc380c,*r5=(volatile uint32_t *)0xdffc3814;
 uint32_t old3=*r3,old5=*r5;
 uint32_t mask=*(volatile uint32_t *)0x213abc8;
 volatile uint32_t *head_slot=(volatile uint32_t *)(uintptr_t)(mask>=4?0x1801a8:0x04018ac8);
 uint32_t next=*head_slot;
 uint32_t expected=mask&1?(*(volatile uint32_t *)0x213bf80+0x81):0xe0566b01;
 if(mask>5||next!=expected)return fail(3);
 volatile uint32_t *orca=(volatile uint32_t *)0x04009820;
 if(orca[0]!=0xf000f8dfu||orca[2]!=0x8000f3afu||!(orca[1]&1))return fail(2);
 if(!table(old3,0xe0300000,0x212c000)||!table(old5,0xe0500000,0x212c400))return fail(1);
 for(unsigned i=0;i<sizeof(hooks)/sizeof(hooks[0]);i++)for(unsigned j=0;j<hooks[i].bytes;j++)
  if(*(volatile uint8_t *)(uintptr_t)(hooks[i].site+j)!=hooks[i].original[j])return fail(10+i);
 for(unsigned i=0;i<6;i++){
  volatile uint32_t *dst=(volatile uint32_t *)(uintptr_t)pages[i].pa;
  volatile uint32_t *l2=(volatile uint32_t *)(uintptr_t)(i==3?0x212c400:0x212c000);
  /* Preserve the already-installed Beta/V11 page from its physical leaf. */
  uint32_t source_pa=l2[(pages[i].va>>12)&255]&~4095u;
  const volatile uint32_t *src=(const volatile uint32_t *)(uintptr_t)source_pa;
  for(unsigned j=0;j<1024;j++)dst[j]=src[j];
  for(unsigned k=0;k<sizeof(hooks)/sizeof(hooks[0]);k++)if((hooks[k].site&~4095u)==pages[i].va){
   volatile uint16_t *p=(volatile uint16_t *)(uintptr_t)(pages[i].pa+(hooks[k].site&4095));
   if(hooks[k].kind==2)*(volatile uint32_t *)p=(uintptr_t)hooks[k].target;
   else{
    p[0]=0xf8df;p[1]=hooks[k].kind==0?0xf004:0xf000;
    if(hooks[k].kind==0){p[2]=0xbf00;p+=3;}else p+=2;
    *(volatile uint32_t *)p=(uintptr_t)hooks[k].target;
   }
  }
  l2[(pages[i].va>>12)&255]=pages[i].pa|0x716;
  clean(pages[i].pa,4096);
 }
 clean(0x212c000,2048);
 uint32_t cpsr;__asm__ volatile("mrs %0,cpsr\ncpsid if":"=r"(cpsr)::"memory");
 if(*r3!=old3||*r5!=old5){__asm__ volatile("msr cpsr_c,%0"::"r"(cpsr):"memory");return fail(20);}
 *r3=0;*r5=0;clean(0xdffc3800,32);flush();
 *r3=0x212c001;*r5=0x212c401;clean(0xdffc3800,32);flush();
 orca[1]=(uintptr_t)pb_orca_entry;clean(0x04009820,12);flush();
 *(volatile uint32_t *)0x2125eac=next;
 *(volatile uint32_t *)0x2125eb0=*(volatile uint32_t *)0x23fec;
 clean(0x2125ea0,32);*head_slot=(uintptr_t)pb_head_file_scope;clean((uintptr_t)head_slot,4);flush();
 STATE[3]=6;STATE[1]=4;clean((uintptr_t)STATE,16);
 __asm__ volatile("msr cpsr_c,%0"::"r"(cpsr):"memory");return 1;
}
