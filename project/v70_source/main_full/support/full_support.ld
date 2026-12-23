L_007d20b4 = 0x7d20b4;
L_007d5000 = 0x7d5000;
L_007d5048 = 0x7d5048;
L_007e8ae0 = 0x7e8ae0;
L_007e8b10 = 0x7e8b10;
L_007e8b40 = 0x7e8b40;
L_007f24a8 = 0x7f24a8;
L_007f6000 = 0x7f6000;
L_007f9370 = 0x7f9370;
ENTRY(fullheight_boot)
SECTIONS { . = 0x7c0000; .text : { KEEP(*(.text.full_support)) } /DISCARD/ : { *(.comment*) *(.note*) } }
