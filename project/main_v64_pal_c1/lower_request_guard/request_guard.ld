ENTRY(s16_guard_prepare_entry)
SECTIONS {
 . = 0x7e0000;
 .text : { KEEP(*(.text.entries)) *(.text*) KEEP(*(.rodata*)) }
 __guard_code_end = .;
 ASSERT(__guard_code_end<=0x7e1000,"guard code exceeds 4KiB")
 . = 0x7e3000;
 .guard_state (NOLOAD) : { KEEP(*(.s16.guard.state)) }
 __guard_state_end = .;
 ASSERT(__guard_state_end<=0x7e3100,"guard state exceeds 256B")
 /DISCARD/ : { *(.comment*) *(.eh_frame*) *(.note*) }
}
