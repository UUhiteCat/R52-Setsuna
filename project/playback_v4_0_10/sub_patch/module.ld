ENTRY(raw_ring_fix)
SECTIONS {
 . = 0x2120000; .raw : { *(.text.raw_ring_fix) } ASSERT(.<=0x2120200,"ring overflow")
 . = 0x2120200; .text : { *(.text.pb_scope_configure) *(.text.pb_overlay_init_hook) *(.text.pb_file_close_hook) *(.text.pb_display_stop_hook) *(.text.pb_display_empty_hook) *(.text.pb_display_tick_hook) *(.text.pb_admission_hook) *(.text) *(.text.*) *(.rodata*) }
 ASSERT(.<=0x2125000,"helper overflow")
 . = 0x2125eec; .trace_offsets : { *(.trace_offsets) }
 . = 0x2125f10; .pool_plan : { *(.pool_plan) } .trace_rodata : { *(.trace_rodata) }
 ASSERT(.<=0x2126000,"state constants overflow")
 . = 0x2126000; .drop : { *(.drop.entry) } ASSERT(.<=0x2126200,"drop overflow")
 . = 0x2127000; .installer : { *(.install.entry) }
 ASSERT(.<=0x2127800,"installer overlaps rate hook")
 . = 0x2127800; .rate : { *(.rate.entry) }
 ASSERT(.<=0x2128000,"installer overflow")
 /DISCARD/ : { *(.ARM.exidx*) *(.comment*) *(.note*) *(.eh_frame*) }
}
