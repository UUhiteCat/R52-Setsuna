ENTRY(apply_and_send)
mark_applied = 0x780448;
applied = 0x784b24;
lens = 0x793018;
SECTIONS {
  .text 0x7a6a00 : { *(.text*) }
  ASSERT(.<=0x7a6b00,"sender overflow")
  /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) }
}
