/* Same queue policy, native mode bypass, deadlines and timer ownership as CFG2.
 * No retained histogram or per-call trace. */
#include <stdint.h>
typedef uint32_t u32;
typedef uint64_t u64;
extern volatile struct {
    u64 last,base,delay;
    u32 calls,extended,skipped,armed,hook,mode,memory,previous_memory;
} pacing;
extern u64 paced_native_check(void *,u64,u64);
extern void pacing_update(u32,u64,u32,u32);
static u64 now_ticks(void){return ((u64(*)(void))0xe139d440)();}
u64 paced_check(void *object,u64 a1,u64 a2){
    u64 now=now_ticks();
    u32 memory=*(volatile u32 *)0x1786b4;
    pacing_update(memory,now,*(volatile u32 *)0x22a74c,*(volatile u32 *)0x290898);
    return paced_native_check(object,a1,a2);
}
void paced_arm(u64 deadline,u32 option){
    volatile uint8_t *manager=*(volatile uint8_t *volatile *)0x2916f8;
    u32 mode=manager?*(volatile u32 *)manager:0xffffffffu;
    if(mode!=2 && !(mode==1&&!option) && manager && pacing.delay){
        u64 now=now_ticks(),next=now+pacing.delay;
        if(next>=now&&next>deadline)deadline=next;
    }
    ((void (*)(u64,u32))0xe0ea27f8)(deadline,option);
}
