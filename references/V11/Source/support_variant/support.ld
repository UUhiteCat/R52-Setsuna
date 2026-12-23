ENTRY(s16_eva_observer_install)
SECTIONS {
 . = 0x7eb000; .text : { *(.text*) *(.rodata*) }
 __base_support_end = .;
 ASSERT(.<=0x7ec400,"base support exceeds relocated C7 boundary")
 . = 0x7ec400; .c7helper : { KEEP(*(.c7helper)) }
 ASSERT(.<=0x7ec700,"C7 helper exceeds chase gateway")
 . = 0x7ec700; .chase : { KEEP(*(.chase.entry)) *(.chase.text) }
 __support_code_end = .;
 ASSERT(.<=0x7ecf00,"chase helper exceeds support state")
 . = 0x7ecf00; .state (NOLOAD) : { KEEP(*(.eva_support.state)) }
 ASSERT(SIZEOF(.state)==128,"support state ABI retained")
 ASSERT(.<=0x7ed000,"support state overflow")
 /DISCARD/ : { *(.comment*) *(.eh_frame*) *(.note*) }
}
