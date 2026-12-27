ENTRY(sound_tick)
photo_menu = 0x3dd1f0;
photo_card_load = 0x3d064c;
photo_card_save = 0x3d0758;
photo_service_tick = 0x3df2a0;
volume_receipt = 0x3df7e0;
sound_state = 0x3df600;
SECTIONS {
    /* Reuse the two original sound sections, including the entry at 3af800. */
    .sound 0x3af800 : {
        *(.sound_tick) *(.sound_pcm) *(.sound_api)
        battery.o(.text.cached_report .rodata.diagnose.codes)
    }
    ASSERT(. <= 0x3b0000, "DGO table overlap")
    .sound_open 0x3dcb00 : { *(.sound_open) }
    ASSERT(. <= 0x3dce00, "CFG path overlap")

    /* Slim removed the timing trace, the timed_pixels routine and the
       release-observation page. All three reservations are checked at link. */
    .ui 0x7b3a80 : {
        sound.o(.text* .rodata*) menu.o(.text* .rodata*)
        battery.o(.text.battery_tick .text.scalar .text.diagnose .text.percentage .text.clock_caption)
    }
    ASSERT(. <= 0x7b49d0, "burst state overlap")
    .menu_state 0x3bdc60 (NOLOAD) : { menu.o(.bss*) battery.o(.bss*) }
    ASSERT(. <= 0x3bdfc0, "DGO code overlap")
    /* The three 256-byte V7.2 trampolines end at 0x3dfb00.
       link.py also verifies the complete unused tail before writing. */
    .battery_controls 0x3dfb00 : {
        battery.o(.text.prepare .text.position .text.literal .text.caption_source .text.parts .rodata.prepare.*)
    }
    ASSERT(. <= 0x3e0000, "photo shadow page overlap")
    .battery 0x3c6000 : { battery.o(.text* .rodata* .data* .bss*) }
    ASSERT(. <= 0x3c7000, "DGO continuous page overlap")
    /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) }
}
