ENTRY(rate_entry)
source_rate = 0x09148870;
copy_preview = 0x090b05d0;
SECTIONS {
    .light_cache 0x3a5000 : { *(.light_cache) }
    ASSERT(. <= 0x3a5900, "Light private data overlaps code")
    .narrow 0x3a5900 : { *(.light_entry) *(.light_code) }
    ASSERT(. <= 0x3a5d80, "Light code exceeds relocated table")
    .code 0x3a7000 : {
        *(.text.rate_entry) *(.text*) *(.rodata*) *(.data*)
    }
    ASSERT(. <= 0x3a8d20, "RAW rate bank is full")
    .badge_state 0x3a8d20 : { *(.badge_state) }
    ASSERT(. <= 0x3a8d80, "badge styles exceed descriptor boundary")
    .rate_state 0x3a8f80 : { *(.rate_state) *(.bss*) }
    .quality_state : { *(.quality_state) }
    ASSERT(. <= 0x3a8fc0, "RAW rate state is full")
    .load_rate 0x914a830 : { *(.load_rate) }
    ASSERT(. <= 0x914a870, "early loader is full")
    /DISCARD/ : { *(.note*) *(.comment*) *(.eh_frame*) }
}
