ENTRY(pending)
reject = 0x407b3c;
accepted = 0x40f194;
format = 0x444c00;
SECTIONS {
   .pending 0x407b40 : { *(.pending) }
   ASSERT(. <= 0x407c00, "rate window overrun")
   .check 0x407c50 : { *(.check) }
   ASSERT(. <= 0x407d00, "rate check overrun")
   /DISCARD/ : { *(.eh_frame*) *(.comment*) *(.note*) }
}
