ENTRY(playback_profile_entry)
SECTIONS { . = 0x7a0000; .text : { *(.entry) *(.text*) *(.rodata*) } ASSERT(.<=0x7a4000,"code overflow") /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) } }
