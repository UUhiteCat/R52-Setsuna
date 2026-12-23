SECTIONS {
 .monitor 0x780fd8 : { *(.text*) }
 ASSERT(.<=0x781084,"geometry reset overlaps row preparation")
 /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) }
}
