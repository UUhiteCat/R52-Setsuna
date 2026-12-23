lens = 0x793018;
slot_cpu_address = 0xe1411050;
send_continue = 0xe1642474;
SECTIONS {
  .monitor 0x7a4d40 : { *(.text*) }
  ASSERT(. <= 0x7a5000, "gallery extension exceeds monitor bank")
  .sender 0xe16424c4 : { *(.sender) }
  ASSERT(. <= 0xe16424e0, "sender crosses end of native function")
}
