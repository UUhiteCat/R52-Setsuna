ENTRY(fine_alo)
SECTIONS {
    .text 0x4130d0 : { *(.text*) }
    ASSERT(ADDR(.text) + SIZEOF(.text) <= 0x413800, "Overlaps FE ledger")
}
