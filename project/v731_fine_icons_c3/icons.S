// FW 1.3.2. All entries run in Main RAM. Native crop and secondary paths stay intact.
.text
.balign 4
// Evaluate the applied HQ bit, not a cursor or an outstanding request.
// The existing publisher uses an even sequence number when stable.
// Uses w8-w12 and x16. Output w8, invalid or unstable -> zero.
.macro active
    mov w9, #0x4b10
    movk w9, #0x78, lsl #16
    mov w8, wzr
    ldar w10, [x9]
    cbz w10, 8f
    add x9, x9, #16
    ldar w10, [x9]
    tbnz w10,#0,8f
    ldr w11, [x9,#4]
    ldr w12, [x9,#12]
    cbz w12,8f
    dmb ishld
    ldar w12, [x9]
    cmp w10,w12
    b.ne 8f
    and w8,w11,#1
8:
.endm
// Seven codec/quality combinations use four distinct row IDs per family.
// Return zero, or the original resolution glyph id (DCI/UHD).
.macro matching reg
    active
    cbz w8,9f
    mov w8,wzr
    cmp \reg,#283
    mov w9,#167
    mov w10,#283
    csel w9,w10,w9,hs
    sub w10,\reg,w9
    cmp w10,#23
    b.hi 9f
    mov w11,#0x249
    movk w11,#0x92,lsl #16
    // Valid deltas: 0,3,6,9 and 14,17,20,23.
    orr w11,w11,#0x4000
    lsr w10,w11,w10
    tbz w10,#0,9f
    mov w10,#0x867
    mov w11,#0x87b
    cmp w9,#167
    csel w8,w10,w11,eq
    orr w8,w8,#0x40000000
9:
.endm

.global live_items
live_items:
    // Original stock icon decision receives crop in w0 and Fine in w25.
    cbnz w0,1f
    cbnz w25,1f
    cbz w24,1f
    matching w23
    cbz w8,1f
    mov w25,#1
1:  mov w2,#0xcf40
    movk w2,#0xe175,lsl #16
    mov x26,x2
    mov w4,#10
    ldr x16,=0xe0816b80
    br x16

.global detail
detail:
    cbz w1,1f
    matching w0
    cbz w8,1f
    mov w0,w8
    ret
1:  stp x29,x30,[sp,#-48]!
    mov x29,sp
    stp x19,x20,[sp,#16]
    mov w20,w0
    ldr x16,=0xe0709930
    br x16

.global qc_items
qc_items:
    cbnz w0,1f
    cbnz w23,1f
    matching w21
    cbz w8,1f
    mov w0,#1
1:  add x3,x19,#24
    mov w4,#10
    mov x1,#0
    ldr x16,=0xe073170c
    br x16

.global refresh
refresh:
    // Same size ID, different glyph: use one normal forced redraw on the
    // next UI update. State belongs only to this GUI callback.
    active
    adr x9,last_hq
    ldr w10,[x9]
    cmp w10,w8
    b.eq 1f
    str w8,[x9]
    mov w0,#1
1:  stp x29,x30,[sp,#-112]!
    mov x29,sp
    stp x19,x20,[sp,#16]
    mov w19,#0x4000
    movk w19,#0x26,lsl #16
    ldr x16,=0xe08170c0
    br x16
.ltorg
.section .data,"aw"
.balign 4
.global last_hq
last_hq: .word 0
