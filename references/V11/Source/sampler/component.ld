ENTRY(sampler_entry)
SECTIONS {
 . = 0x7d7000;
 .text : ALIGN(16) { KEEP(*(.sampler.entry)) *(.text*) }
 .rodata : ALIGN(16) { *(.rodata*) }
 ASSERT(. <= 0x7d7800,"sampler must leave 7D7800..7D8000 for timing sync")
 /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) }
}
