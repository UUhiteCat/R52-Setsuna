ENTRY(_start)
SECTIONS { . = 0x800000; .text : { *(.text* .rodata*) } /DISCARD/ : { *(.comment*) *(.ARM.attributes*) *(.eh_frame*) } }
