ENTRY(install_clip)
release_packet = 0x213ab17;
apply_lens = 0x213ab11;
stock_dispatch = 0x213ab1b;
gallery_install = 0x213ab2d;
clip_state = 0x2136100;
SECTIONS {
 .receive 0x2120140 : { *(.receive) }
 ASSERT(. <= 0x2120200, "receiver exceeds raw tail")
 .stage 0x2121f30 : { *(.stage) }
 ASSERT(. <= 0x2122000, "stage exceeds playback text")
 .emit 0x21260e0 : { *(.emit) }
 ASSERT(. <= 0x2126200, "metadata exceeds drop tail")
 /DISCARD/ : { *(.ARM.exidx*) *(.note*) *(.comment*) }
}
