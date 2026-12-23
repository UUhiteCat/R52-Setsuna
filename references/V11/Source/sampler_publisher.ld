ENTRY(og60_sampler_publish)
SECTIONS { . = 0x7d74c0; .text : { KEEP(*(.sampler.publisher.entry)) *(.text* .rodata*) } /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) } }
