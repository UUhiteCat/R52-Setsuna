// V7.0 Binned OG. Recovered from the accepted publisher layout.
.section .text.og60_timing_publish, "ax"
.global og60_timing_publish
.type og60_timing_publish, %function
og60_timing_publish:
    mov      w8, #0x5908
    mov      w9, #0x4d47
    movk     w8, #0x7d, lsl #16
    movk     w9, #0x3654, lsl #16
    ldur     w10, [x8, #-8]
    cmp      w10, w9
    b.ne     .Log60_timing_publish_1b4
    ldr      w10, [x8]
    cmp      w10, #2
    b.ne     .Log60_timing_publish_1b4
    ldur     w10, [x8, #-8]
    cmp      w10, w9
    b.ne     .Log60_timing_publish_5dc
    ldur     w9, [x8, #-4]
    cmp      w9, #4
    b.ne     .Log60_timing_publish_5dc
    ldr      w9, [x8]
    cmp      w9, #2
    b.ne     .Log60_timing_publish_5dc
    mov      w9, #0x3d10
    mov      w11, #0x4152
    movk     w9, #0x7c, lsl #16
    movk     w11, #0x474f, lsl #16
    ldr      w10, [x9, #0x2f0]
    cmp      w10, w11
    b.ne     .Log60_timing_publish_5dc
    ldr      w10, [x9, #0x2f8]
    cmp      w10, #4
    b.ne     .Log60_timing_publish_5dc
    mov      w10, #0x7860
    mov      w12, #0x7003
    movk     w10, #0xdffc, lsl #16
    movk     w12, #0xdffc, lsl #16
    ldr      x11, [x10, #0x9b8]
    cmp      x11, x12
    b.ne     .Log60_timing_publish_5dc
    ldr      x10, [x10]
    sub      x10, x10, #0x7c2, lsl #12
    cmp      x10, #3
    b.ne     .Log60_timing_publish_5dc
    mov      w10, #0x29d0
    movk     w10, #0x7c, lsl #16
    ldr      x11, [x10, #8]
    add      x12, x10, #0xd33
    cmp      x11, x12
    b.ne     .Log60_timing_publish_5dc
    mov      w11, #0xbd10
    movk     w11, #0xe193, lsl #16
    ldr      w11, [x11]
    cmp      w11, #0x10
    b.ne     .Log60_timing_publish_5dc
    ldr      w9, [x9]
    cmp      w9, #0x10
    b.ne     .Log60_timing_publish_5dc
    ldr      x9, [x10]
    add      x8, x8, #0xdfb
    cmp      x9, x8
    b.ne     .Log60_timing_publish_5dc
    mov      w8, #0xa000
    mov      x9, xzr
    adrp     x10, timing_rows
    add      x10, x10, #0xb9a
    movk     w8, #0xe193, lsl #16
    mov      w11, #0xcd
    nop
    adr      x12, timing_rows
    mov      w13, #6
    adrp     x14, timing_rows
    add      x14, x14, #0xb94
.Log60_timing_publish_114:
    and      w15, w9, #0xff
    cmp      x9, #5
    mul      w15, w15, w11
    lsr      w16, w15, #0xa
    lsl      w17, w16, #2
    umaddl   x16, w16, w13, x12
    add      w15, w17, w15, lsr #10
    ldrh     w17, [x16], #4
    sub      w15, w9, w15
    csel     x16, x10, x16, lo
    and      x15, x15, #0xff
    add      x17, x17, x8
    ldrb     w15, [x14, x15]
    ldrh     w15, [x17, x15, lsl #1]
    ldrh     w16, [x16]
    cmp      w15, w16
    b.ne     .Log60_timing_publish_5dc
    add      x9, x9, #1
    add      x10, x10, #2
    cmp      x9, #0x28
    b.ne     .Log60_timing_publish_114
    ldrh     w9, [x8, #0x8d4]
    cmp      w9, #0xe2c
    b.ne     .Log60_timing_publish_5dc
    mov      x11, xzr
    adrp     x9, timing_rows
    add      x9, x9, #0xb6e
.Log60_timing_publish_180:
    mov      x10, x11
    cmp      x11, #7
    b.eq     .Log60_timing_publish_1a8
    ldurh    w11, [x9, #-4]
    add      x11, x8, x11
    ldrh     w11, [x11, #4]
    ldrh     w12, [x9], #6
    cmp      w11, w12
    add      x11, x10, #1
    b.eq     .Log60_timing_publish_180
.Log60_timing_publish_1a8:
    cmp      x10, #6
    cset     w0, hi
    ret
.Log60_timing_publish_1b4:
    stur     w9, [x8, #-8]
    mov      w9, #4
    mov      w11, #1
    mov      w10, #0x3d10
    stur     w9, [x8, #-4]
    str      w11, [x8]
    movk     w10, #0x7c, lsl #16
    str      w11, [x8, #4]
    mov      w11, #0x4152
    ldr      w9, [x10, #0x2f0]
    movk     w11, #0x474f, lsl #16
    cmp      w9, w11
    b.ne     .Log60_timing_publish_5b4
    ldr      w9, [x10, #0x2f8]
    cmp      w9, #4
    b.ne     .Log60_timing_publish_5b4
    mov      w9, #0x7860
    mov      w12, #0x7003
    movk     w9, #0xdffc, lsl #16
    movk     w12, #0xdffc, lsl #16
    ldr      x11, [x9, #0x9b8]
    cmp      x11, x12
    b.ne     .Log60_timing_publish_5b4
    ldr      x9, [x9]
    sub      x9, x9, #0x7c2, lsl #12
    cmp      x9, #3
    b.ne     .Log60_timing_publish_5b4
    mov      w9, #0x29d0
    movk     w9, #0x7c, lsl #16
    ldr      x11, [x9, #8]
    add      x12, x9, #0xd33
    cmp      x11, x12
    b.ne     .Log60_timing_publish_5b4
    mov      w11, #0xbd10
    movk     w11, #0xe193, lsl #16
    ldr      w11, [x11]
    cmp      w11, #0x10
    b.ne     .Log60_timing_publish_5b4
    ldr      w11, [x10]
    cmp      w11, #0x10
    b.ne     .Log60_timing_publish_5b4
    mov      w11, #2
    mov      w13, #0x703
    str      w11, [x8, #4]
    ldr      x11, [x9]
    str      x11, [x8, #0x18]
    mov      w11, #0xa000
    movk     w11, #0xe193, lsl #16
    ldr      x12, [x8, #0x18]
    orr      x13, x11, x13
    cmp      x12, x13
    b.ne     .Log60_timing_publish_5b4
    mov      w13, #3
    mov      x12, xzr
    str      w13, [x8, #4]
    adrp     x13, timing_rows
    add      x13, x13, #0xb68
.Log60_timing_publish_298:
    ldurh    w14, [x13, #-4]
    add      x16, x8, x12
    add      x14, x14, x11
    ldrh     w15, [x14]
    str      w15, [x16, #0x38]
    ldrh     w14, [x14, #4]
    ldrh     w15, [x13]
    cmp      w14, w15
    b.ne     .Log60_timing_publish_5b4
    add      x12, x12, #4
    add      x13, x13, #6
    cmp      x12, #0x20
    b.ne     .Log60_timing_publish_298
    mov      w14, wzr
    mov      w15, #0xcd
    nop
    adr      x12, timing_rows
    mov      w16, #6
    adrp     x13, timing_rows
    add      x13, x13, #0xb94
.Log60_timing_publish_2e8:
    and      w17, w14, #0xff
    str      w14, [x8, #0xbc]
    mul      w17, w17, w15
    lsr      w18, w17, #0xa
    lsl      w0, w18, #2
    umull    x18, w18, w16
    add      w17, w0, w17, lsr #10
    sub      w0, w14, w17
    ldrh     w17, [x12, x18]
    and      x18, x0, #0xff
    ldrb     w18, [x13, x18]
    add      x0, x17, x11
    ldrh     w0, [x0, x18, lsl #1]
    cbnz     w0, .Log60_timing_publish_5b4
    cmp      w14, #0xf
    b.lo     .Log60_timing_publish_34c
    add      w17, w17, w18, lsl #1
    add      x18, x9, #0x630
    add      x0, x8, #0x6f8
    cmp      w17, #1, lsl #12
    and      w17, w17, #0xfff
    csel     x18, x0, x18, lo
    orr      x17, x18, x17
    ldrh     w17, [x17]
    cbnz     w17, .Log60_timing_publish_5b4
.Log60_timing_publish_34c:
    add      w14, w14, #1
    cmp      w14, #0x28
    b.ne     .Log60_timing_publish_2e8
    mov      x14, xzr
.Log60_timing_publish_35c:
    ldr      x15, [x14, x11]
    add      x16, x8, x14
    add      x14, x14, #8
    cmp      x14, #1, lsl #12
    str      x15, [x16, #0x6f8]
    b.ne     .Log60_timing_publish_35c
    mov      x14, xzr
    adrp     x15, timing_rows
    add      x15, x15, #0xb9a
    mov      w16, #0xcd
    mov      w17, #6
.Log60_timing_publish_388:
    and      w18, w14, #0xff
    add      x2, x8, #0x6f8
    mul      w18, w18, w16
    lsr      w0, w18, #0xa
    lsl      w1, w0, #2
    umaddl   x0, w0, w17, x12
    add      w18, w1, w18, lsr #10
    ldrh     w1, [x0], #4
    sub      w18, w14, w18
    and      x18, x18, #0xff
    ldrb     w18, [x13, x18]
    add      w18, w1, w18, lsl #1
    add      x1, x9, #0x630
    cmp      w18, #1, lsl #12
    and      w18, w18, #0xfff
    csel     x1, x2, x1, lo
    cmp      x14, #5
    add      x14, x14, #1
    csel     x0, x15, x0, lo
    orr      x18, x1, x18
    cmp      x14, #0xf
    ldrh     w0, [x0]
    add      x15, x15, #2
    strh     w0, [x18]
    b.ne     .Log60_timing_publish_388
    mov      w15, #0x6fc0
    add      x14, x8, #0x6b8
    movk     w15, #0x7d, lsl #16
.Log60_timing_publish_3f8:
    add      x14, x14, #0x40
    dc       civac, x14
    cmp      x14, x15
    b.lo     .Log60_timing_publish_3f8
    dsb      sy
    mov      w15, #0xf
    mov      w16, #0xcd
    mrs      x14, daif
    msr      daifset, #0xf
    mov      w17, #6
.Log60_timing_publish_420:
    and      w18, w15, #0xff
    add      x2, x8, #0x6f8
    mul      w18, w18, w16
    lsr      w0, w18, #0xa
    lsl      w1, w0, #2
    umaddl   x0, w0, w17, x12
    add      w18, w1, w18, lsr #10
    ldrh     w1, [x0]
    ldrh     w0, [x0, #4]
    sub      w18, w15, w18
    add      x15, x15, #1
    and      x18, x18, #0xff
    ldrb     w18, [x13, x18]
    add      w18, w1, w18, lsl #1
    add      x1, x9, #0x630
    cmp      w18, #1, lsl #12
    and      w18, w18, #0xfff
    csel     x1, x2, x1, lo
    cmp      x15, #0x28
    orr      x18, x1, x18
    strh     w0, [x18]
    b.ne     .Log60_timing_publish_420
    str      w15, [x8, #0x10]
    add      x15, x9, #0x5f0
.Log60_timing_publish_480:
    add      x15, x15, #0x40
    dc       civac, x15
    add      x16, x10, #0x2b0
    cmp      x15, x16
    b.lo     .Log60_timing_publish_480
    dsb      sy
    str      xzr, [x9]
    mov      w15, #0x29d0
    movk     w15, #0x7c, lsl #16
    dc       civac, x15
    add      x16, x8, #0xdfb
    dsb      sy
    tlbi     vmalle1is
    dsb      ish
    isb
    str      x16, [x9]
    dc       civac, x15
    mov      w15, #4
    dsb      sy
    tlbi     vmalle1is
    dsb      ish
    isb
    str      w15, [x8, #4]
    ldr      x15, [x9]
    cmp      x15, x16
    b.ne     .Log60_timing_publish_5e4
    ldr      x15, [x9, #8]
    add      x16, x9, #0xd33
    cmp      x15, x16
    b.ne     .Log60_timing_publish_5e4
    mov      x16, xzr
    adrp     x17, timing_rows
    add      x17, x17, #0xb9a
    mov      w15, #1
    mov      w18, #0xcd
    mov      w0, #6
.Log60_timing_publish_510:
    and      w1, w16, #0xff
    cmp      x16, #5
    mul      w1, w1, w18
    lsr      w2, w1, #0xa
    lsl      w3, w2, #2
    umaddl   x2, w2, w0, x12
    add      w1, w3, w1, lsr #10
    ldrh     w3, [x2], #4
    sub      w1, w16, w1
    csel     x2, x17, x2, lo
    add      x16, x16, #1
    and      x1, x1, #0xff
    add      x3, x3, x11
    add      x17, x17, #2
    ldrb     w1, [x13, x1]
    ldrh     w1, [x3, x1, lsl #1]
    ldrh     w2, [x2]
    cmp      w1, w2
    csel     w15, w15, wzr, eq
    cmp      x16, #0x28
    b.ne     .Log60_timing_publish_510
    mov      x16, xzr
    adrp     x17, timing_rows
    add      x17, x17, #0xb68
.Log60_timing_publish_570:
    ldurh    w18, [x17, #-4]
    add      x1, x8, x16
    add      x16, x16, #4
    add      x18, x18, x11
    ldrh     w0, [x18]
    str      w0, [x1, #0x58]
    ldrh     w18, [x18, #4]
    ldrh     w0, [x17], #6
    cmp      w18, w0
    csel     w15, w15, wzr, eq
    cmp      x16, #0x20
    b.ne     .Log60_timing_publish_570
    cbz      w15, .Log60_timing_publish_5e4
    mov      w10, #2
    str      w10, [x8]
    str      wzr, [x8, #4]
    b        .Log60_timing_publish_788
.Log60_timing_publish_5b4:
    mov      w9, #0x5908
    mov      w10, #3
    movk     w9, #0x7d, lsl #16
    str      w10, [x9], #0xffffffffffffffb8
.Log60_timing_publish_5c4:
    add      x9, x9, #0x40
    dc       civac, x9
    add      x10, x8, #0x1b8
    cmp      x9, x10
    b.lo     .Log60_timing_publish_5c4
    dsb      sy
.Log60_timing_publish_5dc:
    mov      w0, wzr
    ret
.Log60_timing_publish_5e4:
    ldr      x15, [x9]
    mov      w16, #0xa703
    movk     w16, #0xe193, lsl #16
    cmp      x15, x16
    b.eq     .Log60_timing_publish_644
    mov      w16, #0x6703
    movk     w16, #0x7d, lsl #16
    cmp      x15, x16
    b.ne     .Log60_timing_publish_64c
    str      xzr, [x9]
    mov      w15, #0x29d0
    add      x16, x11, #0x703
    movk     w15, #0x7c, lsl #16
    dc       civac, x15
    dsb      sy
    tlbi     vmalle1is
    dsb      ish
    isb
    str      x16, [x9]
    dc       civac, x15
    dsb      sy
    tlbi     vmalle1is
    dsb      ish
    isb
.Log60_timing_publish_644:
    mov      w15, wzr
    b        .Log60_timing_publish_650
.Log60_timing_publish_64c:
    mov      w15, #1
.Log60_timing_publish_650:
    mov      x16, xzr
    mov      w17, #0xcd
    mov      w18, #6
    mov      w0, #1
.Log60_timing_publish_660:
    add      w1, w16, #0xf
    and      w2, w1, #0xff
    mul      w2, w2, w17
    lsr      w3, w2, #0xa
    lsl      w4, w3, #2
    umaddl   x3, w3, w18, x12
    add      w2, w4, w2, lsr #10
    add      x4, x8, #0x6f8
    sub      w1, w1, w2
    ldrh     w2, [x3]
    and      x1, x1, #0xff
    ldrb     w1, [x13, x1]
    add      w1, w2, w1, lsl #1
    add      x2, x9, #0x630
    cmp      w1, #1, lsl #12
    and      w1, w1, #0xfff
    csel     x2, x4, x2, lo
    orr      x1, x2, x1
    ldrh     w2, [x1]
    ldrh     w3, [x3, #4]
    cmp      w2, w3
    b.ne     .Log60_timing_publish_6d0
    strh     wzr, [x1]
    lsl      w1, w0, w16
    ldr      w2, [x8, #0xb8]
    orr      w1, w2, w1
    str      w1, [x8, #0xb8]
    b        .Log60_timing_publish_6d8
.Log60_timing_publish_6d0:
    cmp      w2, #0
    csinc    w15, w15, wzr, eq
.Log60_timing_publish_6d8:
    add      x16, x16, #1
    cmp      x16, #0x19
    b.ne     .Log60_timing_publish_660
    add      x16, x9, #0x5f0
.Log60_timing_publish_6e8:
    add      x16, x16, #0x40
    dc       civac, x16
    add      x17, x10, #0x2b0
    cmp      x16, x17
    b.lo     .Log60_timing_publish_6e8
    dsb      sy
    add      x11, x11, #0x703
    mov      w16, #6
    ldr      x10, [x9]
    cmp      x10, x11
    mov      w11, #0xf
    csinc    w10, w15, wzr, eq
    mov      w15, #0xcd
.Log60_timing_publish_71c:
    and      w17, w11, #0xff
    mul      w17, w17, w15
    lsr      w18, w17, #0xa
    lsl      w0, w18, #2
    umull    x18, w18, w16
    add      w17, w0, w17, lsr #10
    add      x0, x8, #0x6f8
    ldrh     w18, [x12, x18]
    sub      w17, w11, w17
    add      w11, w11, #1
    and      x17, x17, #0xff
    ldrb     w17, [x13, x17]
    add      w17, w18, w17, lsl #1
    add      x18, x9, #0x630
    cmp      w17, #1, lsl #12
    and      w17, w17, #0xfff
    csel     x18, x0, x18, lo
    orr      x17, x18, x17
    ldrh     w17, [x17]
    cmp      w17, #0
    csinc    w10, w10, wzr, eq
    cmp      w11, #0x28
    b.ne     .Log60_timing_publish_71c
    cmp      w10, #0
    mov      w10, #4
    cinc     w10, w10, ne
    str      w10, [x8]
.Log60_timing_publish_788:
    ldr      x9, [x9]
    str      x9, [x8, #0x20]
    sub      x9, x8, #0x48
.Log60_timing_publish_794:
    add      x9, x9, #0x40
    dc       civac, x9
    add      x10, x8, #0x1b8
    cmp      x9, x10
    b.lo     .Log60_timing_publish_794
    dsb      sy
    msr      daif, x14
    ldr      w8, [x8]
    cmp      w8, #2
    cset     w0, eq
    ret
.size og60_timing_publish, . - og60_timing_publish

// The publisher binds these timing rows and selectors to the
// existing 60p native branches. Preserve the row order and ABI.
.balign 4
.global timing_rows
timing_rows:
    .hword 0x08d0, 0x0690, 0x0e2c, 0x0b80
    .hword 0x0940, 0x017c, 0x0e30, 0x0bf0
    .hword 0x059c, 0x10e0, 0x0ea0, 0x006c
    .hword 0x1390, 0x1150, 0x017c, 0x1640
    .hword 0x1400, 0x0296, 0x18f0, 0x16b0
    .hword 0x006c, 0x1ba0, 0x1960, 0x2582
patch_rates:
    .byte 0, 1, 3, 4, 9
.balign 2
vd_values:
    .hword 0x0716, 0x087f, 0x10fd, 0x11b7, 0x11b2
