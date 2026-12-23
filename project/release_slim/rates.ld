focused_field = 0x7a4558;
frequency = 0x7a44a8;
high_flags = 0x26e770;
draw_rates = 0x7a2e4c;
show_summary = 0x7779a4;
paint = 0x7a3444;
SECTIONS {
  .rates 0x7a4f98 : { *(.text*) }
  ASSERT(. <= 0x7a5000, "overlap with playback records")
  /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) }
}
