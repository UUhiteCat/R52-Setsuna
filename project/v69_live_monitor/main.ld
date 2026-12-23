applied = 0x784b24;
valid = 0x784b2c;
forget_geometry = 0x780fd8;
camera_video_cache = 0x784b34;
lens = 0x793018;
mark_applied = 0x780448;
journal = 0x7816a4;
saved_receipt = 0x7a4b7c;
ordinary_save = 0x7a4bc0;
prepare_rows = 0x781084;
display_continue = 0x777144;
send_continue = 0xe1642474;
SECTIONS {
  .monitor 0x7a4c40 : { *(.text*) }
  ASSERT(. <= 0x7a5000, "monitor overlaps playback records")
  .sender 0xe16424c4 : { *(.sender) }
  ASSERT(. <= 0xe16424e0, "sender crosses end of native function")
}
