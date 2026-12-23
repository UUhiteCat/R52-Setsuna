#include <stdint.h>
extern void temperature_phase(void);
/* Fixed reserved RAM, copied and cache-published before the native task runs.
 * No heap resizing, no storage callback, no settings persistence. */
volatile struct {
    uint32_t magic, calls, installed, reject;
    uint64_t previous, replacement;
} v6_burst_boot = { .magic = 0x36425253 };

void v6_burst_install(void) {
    volatile uint64_t *slot = (volatile uint64_t *)0x001000d8;
    uint64_t current = *slot;
    v6_burst_boot.calls++;
    v6_burst_boot.previous = current;
    v6_burst_boot.replacement = (uint64_t)temperature_phase;
    if (current == (uint64_t)temperature_phase) return;
    if (current != 0xe051beb0) {
        v6_burst_boot.reject = 1;
        return; /* Keep an unexpected owner intact; native boot continues. */
    }
    __asm__ volatile("stlr %0,[%1]\ndsb ish" :: "r"((uint64_t)temperature_phase), "r"(slot) : "memory");
    v6_burst_boot.installed = 1;
}
