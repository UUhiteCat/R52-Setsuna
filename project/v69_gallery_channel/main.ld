mark_applied = 0x780448;
lens = 0x793018;
SECTIONS {
  .monitor 0x7a4d90 : { *(.text*) }
  ASSERT(. <= 0x7a5000, "gallery sender overlaps playback records")
}
