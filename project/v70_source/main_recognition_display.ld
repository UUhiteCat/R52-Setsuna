ENTRY(recognition_draw_entry)
ogboot_monitor_camera_video = 0x780ce8;
recognition_route_entry = 0x73e600;
SECTIONS {
    .rec_draw 0x73e000 : { *(.rec_draw) }
    .rec_projection 0x73e800 : { *(.rec_projection) }
}
