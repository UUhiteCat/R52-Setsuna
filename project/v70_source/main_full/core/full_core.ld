fullheight_boot = 0x7f4000;
ENTRY(rawog_boot)
EXTERN(rawog_start)
SECTIONS {
 . = 0x7c0000;
 .entry : { *rawog_boot.S.full.o(.entry) }
 .text : { *rawog_b5464_main.c.full.o(.text* .rodata*) }
 __code_end = .;
 ASSERT(__code_end <= 0x7c0d00, "core overlaps SRAW profiles")
 . = 0x7c0d00; .sraw_profiles (NOLOAD) : { . += 0x300; }
 . = 0x7c1000; .sraw_eva (NOLOAD) : { . += 0x800; }
 . = 0x7c1800; .trap : { KEEP(*(.text.hook)) }
 __trap_end = .;
 . = 0x7c2000; .l3 (NOLOAD) : { . += 0x1000; }
 . = 0x7c3000; .pagecopy (NOLOAD) : { . += 0x1000; }
 . = 0x7c4000; .status (NOLOAD) : { . += 0x100; }
 . = 0x7c5000; .l3t (NOLOAD) : { . += 0x1000; }
 . = 0x7c6000; .copyt (NOLOAD) : { . += 0x1000; }
 . = 0x7c7000; .l3b (NOLOAD) : { . += 0x1000; }
 . = 0x7c8000; .copyb1 (NOLOAD) : { . += 0x1000; }
 . = 0x7c9000; .copyb2 (NOLOAD) : { . += 0x1000; }
 . = 0x7ca000; .l3c (NOLOAD) : { . += 0x1000; }
 . = 0x7cb000; .copyc (NOLOAD) : { . += 0x1000; }
 __bss_end = .;
 /DISCARD/ : { *(.comment*) *(.eh_frame*) *(.note*) }
}
