ENTRY(install)
gallery = 0x213ab2d;
inherited = 0x2120141;
release = 0x213ab17;
SECTIONS {
 .xmp 0x213e120 : { *(.xml) *(.rodata.str*) }
 ASSERT(.<=0x213e400,"xmp limit")
 .entry 0x213ec00 : { *(.entry) *(.prepare) *(.accept) *(.reserve) *(.match) *(.text*) *(.rodata.pages) *(.rodata.sites) }
 ASSERT(.<=0x213f000,"entry limit")
 .tail 0x213f640 : { *(.finish) }
 ASSERT(.<=0x213f800,"tail limit")
 .datarec 0x213fb10 : { *(.rodata*) }
 ASSERT(.<=0x213fd00,"recipe limit")
 /DISCARD/ : { *(.ARM.exidx*) *(.comment*) *(.note*) }
}
