ENTRY(proxy_install)
previous_display_install = 0x02139f01;
SECTIONS {
 . = 0x00801098;
 .boot : { *(.boot*) }
 ASSERT(. <= 0x008010e0,"bootstrap exceeds unused HQ header tail")
 . = 0x02127838;
 .text : { *(.text*) *(.rodata*) }
 ASSERT(. <= 0x02127c00,"resident proxy code exceeds copied range")
 . = 0x02127c00;
 .install : { *(.install*) }
 ASSERT(. <= 0x02127f90,"installer exceeds reserved copy")
 /DISCARD/ : { *(.ARM.exidx*) *(.comment*) *(.note*) }
}
