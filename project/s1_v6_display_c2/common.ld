pb_port_install = 0x2127001;
ENTRY(playback_before_kernel)
SECTIONS {
    . = 0x02139000;
    .text : { *(.text.startup) *(.text*) }
    .rodata : { *(.rodata*) }
    ASSERT(. <= 0x0213abc0, "playback code overlaps status")
    /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) *(.ARM.exidx*) }
}
