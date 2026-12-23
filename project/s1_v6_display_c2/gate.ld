ENTRY(combined_s1_entry)
SECTIONS {
    . = 0x800a00;
    .text : { *(.entry) *(.text*) *(.rodata*) }
    ASSERT(. <= 0x800fe0, "combined gate overflow")
    /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) *(.ARM.exidx*) }
}
beta_vertical_start = 0x02139089;
