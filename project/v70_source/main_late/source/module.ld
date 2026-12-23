v6_initial_task = 0x7b0acc;
playback_port_install = 0x7a0fb8;
ENTRY(combined_main_entry)
ogboot_image_boot_value = 0x781844;
ogboot_start_service = 0x782fc4;
ogboot_native111_fio_init_done = 0x7821a0;
SECTIONS {
 . = 0x770000; .text : { *(.entry) *(.text*) *(.rodata*) }
 ASSERT(.<=0x774000,"late code overflow")
 . = 0x777000; .sampler_dispatch : { *(.sampler_dispatch) }
 ASSERT(.<=0x777100,"sampler dispatch overflow")
 . = 0x775800; .lowres : { *(.lowres.text) *(.lowres.rodata) }
 ASSERT(.<=0x777000,"lowres overflow")
 . = 0x777100; .frame_display : { *(.frame_display.text) *(.frame_display.rodata) }
 ASSERT(.<=0x777400,"frame display overflow")
 . = 0x777400; .length_dispatch : { *(.length_dispatch) }
 ASSERT(.<=0x777600,"length dispatch overflow")
 . = 0x777600; .recognition_boot : { *(.recognition_boot) }
 ASSERT(.<=0x777800,"recognition layout overflow")
 . = 0x74b000; .status (NOLOAD) : { *(.status) }
 . = 0x74b010; .adopt (NOLOAD) : { *(.adopt) }
 . = 0x74b020; .bss (NOLOAD) : { *(.bss*) *(COMMON) }
 ASSERT(.<=0x74c000,"late state overflow")
 . = 0x74b100; .lowres_state (NOLOAD) : { *(.lowres.state) }
 ASSERT(.<=0x74b200,"lowres state overflow")
 . = 0x74b200; .frame_display_state (NOLOAD) : { *(.frame_display.state) }
 ASSERT(.<=0x74b300,"frame display state overflow")
 . = 0x74b300; .standby_state (NOLOAD) : { *(.standby.state) }
 ASSERT(.<=0x74b380,"standby state overflow")
 . = 0x74b380; .postdev_state (NOLOAD) : { *(.postdev.state) }
 ASSERT(.<=0x74b400,"postdev state overflow")
 . = 0x74b400; .frame_crop_state (NOLOAD) : { *(.frame_crop.state) }
 ASSERT(.<=0x74b500,"frame crop state overflow")
 /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) }
}
