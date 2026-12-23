ENTRY(hq_stage_gateway)
hq_stage_complete = 0x410400;
SECTIONS {
    .hq_stage_gateway 0x410c00 : { *(.hq_stage_gateway) }
    .hq_generic_view 0x419000 : { *(.hq_generic_view) }
    .hq_inline_view 0x419300 : { *(.hq_inline_view) }
    .hq_scheduler 0x443100 : { *(.hq_scheduler) }
    .early 0x090b0000 : { *(.early) }
    /DISCARD/ : { *(.note*) *(.comment*) }
}
ASSERT(SIZEOF(.hq_stage_gateway) == 0x200, "stage slot size")
ASSERT(SIZEOF(.hq_generic_view) == 0x10c, "generic view size")
ASSERT(SIZEOF(.hq_inline_view) == 0x10c, "inline view size")
ASSERT(SIZEOF(.hq_scheduler) == 0x4c, "scheduler size")
ASSERT(SIZEOF(.early) == 0x2000, "early Main bank size")
