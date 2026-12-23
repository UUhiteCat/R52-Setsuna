#include <stdint.h>
/* Diagnostic receipts only. No event injection, buffer-count or timing change. */
struct trace {
    uint32_t magic,version,headers,profiles,enters,returns,start,end,result,stage;
    uint32_t gui_busy,gui_visible,gui_mode,codec,width,height,group;
};
#define T ((volatile struct trace *)0x7a5f20u)
#define U(a) (*(volatile uint32_t *)(uintptr_t)(a))
static int geometry(void) {
    uint32_t w=U(0x7a5f04),h=U(0x7a5f08);
    return U(0x7a5f00)==0x50424733 &&
        ((w==8224&&(h==5464||h==2744))||(w==4112&&h==2732));
}
static void publish(uint32_t stage) {
    T->version=1;T->stage=stage;
    __asm__ volatile("dmb sy" ::: "memory");
    T->magic=0x50425431;
    __asm__ volatile("dmb sy" ::: "memory");
}
void playback_trace_header(void) {
    if(!geometry())return;
    ++T->headers;publish(1);
}
void playback_trace_profile(void) {
    if(!geometry())return;
    ++T->profiles;T->group=U(0x1e90f8);publish(2);
}
uint32_t playback_trace_enter(uint32_t start,uint32_t end) {
    if(!geometry()||U(0x245ecc)!=5||U(0x245ed4)!=8192||U(0x245ed8)!=5440)return 0;
    ++T->enters;T->start=start;T->end=end;T->result=0xffffffff;
    T->gui_busy=U(0x274b34);T->gui_visible=U(0x274b68);
    T->gui_mode=U(0x1f7e0c);T->codec=U(0x245ecc);
    T->width=U(0x245ed4);T->height=U(0x245ed8);
    publish(3);return 1;
}
void playback_trace_return(uint64_t result,uint32_t active) {
    if(!active)return;
    T->result=(uint32_t)result;++T->returns;publish(4);
}
