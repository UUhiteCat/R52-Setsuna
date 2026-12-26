ENTRY(send_and_publish)
publish_result = 0x3bc01c;
transfer = 0x3bcfd8;
SECTIONS {
 .stage 0x3ccc00 : { *(.stage) }
 ASSERT(.<=0x3cd000,"descriptor tail")
 .rows 0x3ced40 : { *(.rows) *(.rodata*) }
 ASSERT(.<=0x3cf000,"field tail")
 .entry 0x7a6b00 : { *(.entry) *(.announce) KEEP(*(.gateway)) *(.select) }
 ASSERT(.<=0x7a6f00,"sender area")
 /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) }
}
