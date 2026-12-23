ENTRY(_start)
SECTIONS { . = 0x17fa00; .text : { *(.text* .rodata*) } /DISCARD/ : { *(.comment*) *(.ARM.attributes*) *(.eh_frame*) } }
