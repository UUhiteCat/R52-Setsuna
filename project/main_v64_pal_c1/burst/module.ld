ENTRY(v6_initial_task)
EXTERN(pacing_update queue_pressure queue_resume valid_drain_fps)
SECTIONS {
 . = 0x7b0000;
 .text : { *(.text.burst) *(.text*) }
 .rodata : { *(.rodata*) }
 .data : { *(.data*) }
 .bss (NOLOAD) : { *(.bss*) *(COMMON) }
 ASSERT(.<=0x7b8000, "V6 burst reserved bank overflow")
 /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) }
}
