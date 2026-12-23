original_after_native = 0x7d1298;
fullheight_enabled = 0x7d0000;
sraw_hlayer_full = 0x7d1cf0;
sraw_roma_preview = 0x7d1d60;
sraw_tm_arg0_expected = 0x7d1de8;
ENTRY(sraw_record_after_entry)
SECTIONS { . = 0x7d5100; .text : { *(.entry) *(.text*) *(.rodata*) } ASSERT(. <= 0x7d5700,"SRAW adjunct overflow") /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) } }
