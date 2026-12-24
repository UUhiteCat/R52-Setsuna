// R5 Mark II FW 1.3.2. Only the successful live FINE request falls through.
// w19 = accepted mask, w20 = revision. Same NZ result, route and STLR as C1.
// The live ratio worker already uses the selection revision at 0x7a4cf4.
// Both kinds use the SAME serial revision stream and only the newest can save.
.text
.global live_fine
live_fine:
    ands w8, w19, #1
    mov w9, #28
    mov w10, #55
    csel w9, w10, w9, ne
    orr x8, x8, x9, lsl #32
    adr x9, wanted_pair
    str w20, [x9, #0xbc]          // live_revision, before publishing the pair
// C1 continues with STLR x8,[x9] and mark_applied. Worker, GUI and lock
// ownership checks are unchanged. No write to a pending or saved image here.
