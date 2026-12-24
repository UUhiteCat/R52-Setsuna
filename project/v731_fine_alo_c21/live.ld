wanted_pair = 0x7a4c38;
live_revision = 0x7a4cf4;
SECTIONS {
  .text 0x7a4a7c : { *(.text*) }
  ASSERT(. == 0x7a4a98, "must end immediately before STLR")
  ASSERT(live_revision - wanted_pair == 0xbc, "live revision offset")
  /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) }
}
