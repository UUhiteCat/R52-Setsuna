editor = 0x7a4588;
policy_continue = 0x78409c;
boot_mode = 0x7841a0;
fine_alias = 0x7a4e10;
stock_proxy = 0x7a4e1c;
proxy_reject = 0x7a4e40;
lens_revision = 0x7a4cf4;
worker_continue = 0x781c98;
worker_release_failed = 0x781c1c;
worker_failed = 0x781c30;
SECTIONS {
  .edit 0x7a4e70 : { *(.text*) }
  ASSERT(. <= 0x7a5000, "overlap with playback state")
  /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) }
}
