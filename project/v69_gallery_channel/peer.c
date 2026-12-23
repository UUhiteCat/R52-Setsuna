#include <stdint.h>

extern void monitor_mvp_dispatch(void);

// Called inside the existing display-page installer, before its page-table
// clean and TLB publication. No new task, lock, allocation or acknowledgement.
void install_mvp(void)
{
    volatile uint32_t *page = (volatile uint32_t *)0x2137000;
    const volatile uint32_t *original = (const volatile uint32_t *)0xe04c5000;
    for (unsigned i=0; i<1024; ++i) page[i] = original[i];
    page[0xf0/4] = 0xf000f8df; // Thumb LDR PC, [PC]
    page[0xf4/4] = (uint32_t)monitor_mvp_dispatch;
    *(volatile uint32_t *)(0x2131800 + 4*0xc5) = 0x2137716;
    for (uint32_t p=0x2137000; p<0x2138000; p+=32)
        __asm__ volatile("mcr p15,0,%0,c7,c10,1"::"r"(p):"memory");
}
