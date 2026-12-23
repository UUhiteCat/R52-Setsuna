// V7.0 Binned OG. Recovered from the accepted publisher layout.
.section .text.s16_half_install, "ax"
.global s16_half_install
.type s16_half_install, %function
s16_half_install:
    stp      x29, x30, [sp, #-0x20]!
    stp      x20, x19, [sp, #0x10]
    mov      w19, #0x5ac0
    mov      x8, #-8
    movk     w19, #0x7d, lsl #16
    mov      x29, sp
.Ls16_half_install_018:
    add      x9, x19, x8
    add      x8, x8, #8
    cmp      x8, #0x438
    str      xzr, [x9, #0x48]
    b.lo     .Ls16_half_install_018
    mov      w8, #0x4153
    mov      w9, #0x4802
    movk     w8, #0x3646, lsl #16
    movk     w9, #0x5336, lsl #16
    str      w8, [x19, #0x40]
    str      w9, [x19, #0x44]
    mrs      x10, currentel
    mrs      x9, ttbr0_el1
    mrs      x8, ttbr1_el1
    cmp      x10, #4
    b.ne     .Ls16_half_install_370
    mov      w20, #0x7838
    movk     w20, #0xdffc, lsl #16
    add      x10, x20, #0x9c8
    cmp      x9, x10
    b.ne     .Ls16_half_install_370
    add      x9, x20, #0x7c8
    cmp      x8, x9
    b.ne     .Ls16_half_install_370
    bl       fullheight_enabled
    cbz      w0, .Ls16_half_install_3a0
    mov      w8, #0x4008
    movk     w8, #0x7c, lsl #16
    ldr      w8, [x8]
    cmp      w8, #4
    b.ne     .Ls16_half_install_3a0
    mov      w8, #0x3100
    mov      w10, #0x4742
    movk     w8, #0x7e, lsl #16
    movk     w10, #0x5331, lsl #16
    ldr      w9, [x8]
    cmp      w9, w10
    b.ne     .Ls16_half_install_3a0
    ldr      w9, [x8, #4]
    mov      w10, #0x3601
    movk     w10, #0x5331, lsl #16
    cmp      w9, w10
    b.ne     .Ls16_half_install_3a0
    ldr      w8, [x8, #8]
    cmp      w8, #4
    b.ne     .Ls16_half_install_3a0
    mov      w8, #0xcf08
    movk     w8, #0x7e, lsl #16
    ldr      w8, [x8]
    cmp      w8, #4
    b.ne     .Ls16_half_install_3a0
    mov      w8, #0x1f08
    movk     w8, #0x7f, lsl #16
    ldr      w8, [x8]
    cmp      w8, #4
    b.ne     .Ls16_half_install_3a0
    mov      w8, #0xbd10
    movk     w8, #0xe193, lsl #16
    ldr      w8, [x8]
    cmp      w8, #0x10
    b.ne     .Ls16_half_install_3a0
    ldr      x9, [x20]
    mov      w8, #0x701
    movk     w8, #0xe0e0, lsl #16
    cmp      x9, x8
    b.ne     .Ls16_half_install_3d8
    mov      w9, #0x1000
    mov      w10, #0x9dc5
    mov      w11, #0x193
    mov      w13, #0x9dc5
    movk     w9, #0xe0e1, lsl #16
    movk     w10, #0x811c, lsl #16
    mov      x12, #-4
    movk     w11, #0x100, lsl #16
    movk     w13, #0x811c, lsl #16
.Ls16_half_install_144:
    add      x14, x12, x9
    add      x12, x12, #4
    ldr      w14, [x14, #4]
    cmp      x12, #0xffc
    eor      w13, w14, w13
    mul      w13, w13, w11
    b.lo     .Ls16_half_install_144
    mov      w12, #0xce91
    movk     w12, #0xda70, lsl #16
    cmp      w13, w12
    b.ne     .Ls16_half_install_408
    mov      w13, #0x40c0
    mov      w14, #0x9dc5
    mov      x12, #-4
    movk     w13, #0x7d, lsl #16
    movk     w14, #0x811c, lsl #16
.Ls16_half_install_184:
    add      x15, x13, x12
    add      x12, x12, #4
    ldr      w15, [x15, #0x44]
    cmp      x12, #0xbb4
    eor      w14, w15, w14
    mul      w14, w14, w11
    b.lo     .Ls16_half_install_184
    mov      w12, #0xb211
    movk     w12, #0x698e, lsl #16
    cmp      w14, w12
    b.ne     .Ls16_half_install_434
    mov      w14, #0xe000
    mov      w12, #0xd003
    mov      x15, xzr
    movk     w14, #0x7c, lsl #16
    movk     w12, #0x7c, lsl #16
    add      x16, x8, #2
.Ls16_half_install_1c8:
    add      x17, x12, x15
    stur     x16, [x17, #-3]
    add      x16, x16, #1, lsl #12
    ldr      x17, [x15, x9]
    str      x17, [x15, x14]
    add      x15, x15, #8
    cmp      x15, #1, lsl #12
    b.ne     .Ls16_half_install_1c8
    add      x17, x14, #0x703
    mov      x15, xzr
    nop
    adr      x16, half_native_entry
    stur     x17, [x12, #0x85]
    adrp     x17, timing_rows
    add      x17, x17, #0x398
.Ls16_half_install_204:
    add      x18, x9, x15
    ldr      w18, [x18, #0xde0]
    ldr      w0, [x16, x15]
    cmp      w18, w0
    b.ne     .Ls16_half_install_464
    ldr      w18, [x17, x15]
    add      x0, x15, #4
    add      x15, x14, x15
    cmp      x0, #0xc
    str      w18, [x15, #0xde0]
    mov      x15, x0
    b.ne     .Ls16_half_install_204
    mov      w16, #0x9dc5
    mov      x15, xzr
    movk     w16, #0x811c, lsl #16
.Ls16_half_install_240:
    ldr      w17, [x15, x14]
    cmp      x15, #0xffc
    add      x15, x15, #4
    eor      w16, w17, w16
    mul      w16, w16, w11
    b.lo     .Ls16_half_install_240
    mov      w15, #0x3176
    movk     w15, #0x27be, lsl #16
    cmp      w16, w15
    b.ne     .Ls16_half_install_494
    sub      x17, x12, #0x43
.Ls16_half_install_26c:
    add      x17, x17, #0x40
    dc       civac, x17
    add      x16, x12, #0xfbd
    cmp      x17, x16
    b.lo     .Ls16_half_install_26c
    dsb      sy
.Ls16_half_install_284:
    add      x16, x16, #0x40
    dc       civac, x16
    add      x17, x14, #0xfc0
    cmp      x16, x17
    b.lo     .Ls16_half_install_284
    dsb      sy
    mov      w14, #0x40c0
    movk     w14, #0x7d, lsl #16
.Ls16_half_install_2a4:
    add      x14, x14, #0x40
    dc       civac, x14
    add      x16, x13, #0xbb8
    cmp      x14, x16
    b.lo     .Ls16_half_install_2a4
    dsb      sy
    mov      w13, #1
    ic       ialluis
    dsb      ish
    isb
    str      w13, [x19, #0x4c]
    str      w13, [x19, #0x48]
    mov      w13, #0x5ac0
    movk     w13, #0x7d, lsl #16
.Ls16_half_install_2dc:
    add      x13, x13, #0x40
    dc       civac, x13
    add      x14, x19, #0x440
    cmp      x13, x14
    b.lo     .Ls16_half_install_2dc
    dsb      sy
    mov      w14, #0x7800
    mrs      x13, daif
    msr      daifset, #0xf
    str      xzr, [x20]
    movk     w14, #0xdffc, lsl #16
    dc       civac, x14
    dsb      sy
    tlbi     vmalle1is
    dsb      ish
    isb
    str      x12, [x20]
    dc       civac, x14
    dsb      sy
    tlbi     vmalle1is
    dsb      ish
    isb
    ldr      x14, [x20]
    cmp      x14, x12
    b.ne     .Ls16_half_install_4c4
    mov      x14, #-4
.Ls16_half_install_344:
    add      x16, x14, x9
    add      x14, x14, #4
    ldr      w16, [x16, #4]
    cmp      x14, #0xffc
    eor      w10, w16, w10
    mul      w10, w10, w11
    b.lo     .Ls16_half_install_344
    cmp      w10, w15
    b.ne     .Ls16_half_install_4c4
    mov      w0, wzr
    b        .Ls16_half_install_540
.Ls16_half_install_370:
    mov      w8, #0x5ac0
    str      wzr, [x19, #0x48]
    movk     w8, #0x7d, lsl #16
    str      wzr, [x19, #0x4c]
.Ls16_half_install_380:
    add      x8, x8, #0x40
    dc       civac, x8
    add      x9, x19, #0x440
    cmp      x8, x9
    b.lo     .Ls16_half_install_380
    dsb      sy
    mov      w0, #1
    b        .Ls16_half_install_3cc
.Ls16_half_install_3a0:
    mov      w8, #0x5ac0
    str      wzr, [x19, #0x48]
    movk     w8, #0x7d, lsl #16
    str      wzr, [x19, #0x4c]
.Ls16_half_install_3b0:
    add      x8, x8, #0x40
    dc       civac, x8
    add      x9, x19, #0x440
    cmp      x8, x9
    b.lo     .Ls16_half_install_3b0
    dsb      sy
    mov      w0, #2
.Ls16_half_install_3cc:
    ldp      x20, x19, [sp, #0x10]
    ldp      x29, x30, [sp], #0x20
    ret
.Ls16_half_install_3d8:
    mov      w8, #0x5ac0
    str      wzr, [x19, #0x48]
    movk     w8, #0x7d, lsl #16
    str      wzr, [x19, #0x4c]
.Ls16_half_install_3e8:
    add      x8, x8, #0x40
    dc       civac, x8
    add      x9, x19, #0x440
    cmp      x8, x9
    b.lo     .Ls16_half_install_3e8
    dsb      sy
    mov      w0, #3
    b        .Ls16_half_install_3cc
.Ls16_half_install_408:
    mov      w8, #0x5ac0
    str      wzr, [x19, #0x48]
    movk     w8, #0x7d, lsl #16
    str      wzr, [x19, #0x4c]
.Ls16_half_install_418:
    add      x8, x8, #0x40
    dc       civac, x8
    add      x9, x19, #0x440
    cmp      x8, x9
    b.lo     .Ls16_half_install_418
    dsb      sy
    b        .Ls16_half_install_48c
.Ls16_half_install_434:
    mov      w8, #0x5ac0
    str      wzr, [x19, #0x48]
    movk     w8, #0x7d, lsl #16
    str      wzr, [x19, #0x4c]
.Ls16_half_install_444:
    add      x8, x8, #0x40
    dc       civac, x8
    add      x9, x19, #0x440
    cmp      x8, x9
    b.lo     .Ls16_half_install_444
    dsb      sy
    mov      w0, #5
    b        .Ls16_half_install_3cc
.Ls16_half_install_464:
    mov      w8, #0x5ac0
    str      wzr, [x19, #0x48]
    movk     w8, #0x7d, lsl #16
    str      wzr, [x19, #0x4c]
.Ls16_half_install_474:
    add      x8, x8, #0x40
    dc       civac, x8
    add      x9, x19, #0x440
    cmp      x8, x9
    b.lo     .Ls16_half_install_474
    dsb      sy
.Ls16_half_install_48c:
    mov      w0, #4
    b        .Ls16_half_install_3cc
.Ls16_half_install_494:
    mov      w8, #0x5ac0
    str      wzr, [x19, #0x48]
    movk     w8, #0x7d, lsl #16
    str      wzr, [x19, #0x4c]
.Ls16_half_install_4a4:
    add      x8, x8, #0x40
    dc       civac, x8
    add      x9, x19, #0x440
    cmp      x8, x9
    b.lo     .Ls16_half_install_4a4
    dsb      sy
    mov      w0, #6
    b        .Ls16_half_install_3cc
.Ls16_half_install_4c4:
    mov      w9, #0x5ac0
    str      wzr, [x19, #0x48]
    movk     w9, #0x7d, lsl #16
    str      wzr, [x19, #0x4c]
.Ls16_half_install_4d4:
    add      x9, x9, #0x40
    dc       civac, x9
    add      x10, x19, #0x440
    cmp      x9, x10
    b.lo     .Ls16_half_install_4d4
    dsb      sy
    ldr      x9, [x20]
    cmp      x9, x12
    b.ne     .Ls16_half_install_530
    str      xzr, [x20]
    mov      w9, #0x7800
    movk     w9, #0xdffc, lsl #16
    dc       civac, x9
    dsb      sy
    tlbi     vmalle1is
    dsb      ish
    isb
    str      x8, [x20]
    dc       civac, x9
    dsb      sy
    tlbi     vmalle1is
    dsb      ish
    isb
.Ls16_half_install_530:
    ldr      x9, [x20]
    cmp      x9, x8
    mov      w8, #7
    cinc     w0, w8, ne
.Ls16_half_install_540:
    ic       ialluis
    dsb      ish
    isb
    msr      daif, x13
    b        .Ls16_half_install_3cc
.size s16_half_install, . - s16_half_install

// The original entry is extracted from the local, verified Main ROM.
.balign 4
half_native_entry:
    .incbin "half-native-entry.bin"
half_published_entry:
    mov x16, #0x4100
    movk x16, #0x7d, lsl #16
    br x16
