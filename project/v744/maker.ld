ENTRY(maker_entry)
SECTIONS {
 .clock  0x21201b4 : { *(.clock) }
 ASSERT(. <= 0x2120200, "clock exceeds RX tail")
 .check  0x2121674 : { *(.check) }
 ASSERT(. <= 0x2121700, "check exceeds installer table tail")
 .gate   0x2121fb0 : { *(.gate) }
 ASSERT(. <= 0x2122000, "entry exceeds stage tail")
 .family 0x2125f6c : { *(.family) }
 ASSERT(. <= 0x2126000, "rates exceed constant tail")
 .calc   0x213e32c : { *(.calc) }
 ASSERT(. <= 0x213e400, "estimator exceeds XMP tail")
 .select 0x213f780 : { *(.select) }
 ASSERT(. <= 0x213f800, "selection exceeds recipe tail")
 /DISCARD/ : { *(.ARM.exidx*) *(.comment*) *(.note*) *(.eh_frame*) }
}
