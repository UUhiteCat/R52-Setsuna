install_continue = 0x213a0cc;
SECTIONS {
  .monitor 0x213aaf0 : { *(.text*) }
  ASSERT(. <= 0x213abc0, "MVP extension overlaps common state")
  /DISCARD/ : { *(.ARM.exidx*) *(.comment*) *(.note*) *(.eh_frame*) }
}
