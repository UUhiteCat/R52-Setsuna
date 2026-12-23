ENTRY(s16_eva_geometry_prepare_ex)
SECTIONS {
 . = 0x7c1000; .text : { KEEP(*(.text.entry)) *(.text*) *(.rodata*) }
 ASSERT(. <= 0x7c1800, "EVA correction exceeds existing reserved space")
 . = 0x7ef200; .state (NOLOAD) : { *(.eva.fix.state) }
 /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) }
}
