inherited_lookup = 0x2139aa7;
waveform_lookup = 0x2127481;
SECTIONS {
 .monitor 0x21277b8 : { *(.text*) }
 ASSERT(.<=0x2127800,"frame format filter overlaps rate callback")
 /DISCARD/ : { *(.ARM.exidx*) }
}
