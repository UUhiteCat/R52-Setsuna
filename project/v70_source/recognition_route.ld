ENTRY(recognition_route_entry)
SECTIONS {
    . = 0x73e600;
    .text : { KEEP(*(.route_entry)) *(.text*) *(.rodata*) }
    ASSERT(. <= 0x73eff0, "recognition page overflow")
    /DISCARD/ : { *(.eh_frame*) *(.note*) }
}
