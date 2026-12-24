ENTRY(publish_icons)
photo_publish = 0x3d4194;
SECTIONS {
 .text 0x7a6400 : { *(.text*) *(.rodata*) }
 .data : { *(.data*) }
 .bss : { *(.bss*) *(COMMON) }
 ASSERT(.<=0x7a8000,"icon component exceeds playback bank")
 ASSERT(SIZEOF(.bss)==0,"no implicit state")
 /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) }
}
