ENTRY(s16_image_boot)
EXTERN(s16_image_boot proxy3_boot_start proxy3_prepare proxy3_pair proxy3_status proxy3_patch_regular proxy3_patch_cached)
PHDRS {code PT_LOAD FLAGS(5);pair PT_LOAD FLAGS(4);state PT_LOAD FLAGS(6);}
SECTIONS {
 . = 0x7d0000;
 .text : { *(.text* .rodata*) } :code
 __proxy3_code_end = .;
 . = 0x7d4000;
 .pair : { KEEP(*(.proxy3.pair)) } :pair
 . = 0x7d5000;
 .state (NOLOAD) : { KEEP(*(.proxy3.state)) } :state
 __proxy3_state_end = .;
 /DISCARD/ : { *(.comment*) *(.eh_frame*) *(.note*) }
}
