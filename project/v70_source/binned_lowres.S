// Low-resolution activation and event callbacks. The precondition table uses the local native entries.
.arch armv8-a+simd
.section .binned_lowres,"ax"
s16_lowres_activation_entry:
    mov      x17, #0
    b        s16_lowres_common
s16_lowres_event_entry:
    mov      x17, #1
    b        s16_lowres_common
s16_lowres_common:
    sub      sp, sp, #0x320
    stp      x0, x1, [sp]
    stp      x2, x3, [sp, #0x10]
    stp      x4, x5, [sp, #0x20]
    stp      x6, x7, [sp, #0x30]
    stp      x8, x9, [sp, #0x40]
    stp      x10, x11, [sp, #0x50]
    stp      x12, x13, [sp, #0x60]
    stp      x14, x15, [sp, #0x70]
    stp      x18, x19, [sp, #0x90]
    stp      x20, x21, [sp, #0xa0]
    stp      x22, x23, [sp, #0xb0]
    stp      x24, x25, [sp, #0xc0]
    stp      x26, x27, [sp, #0xd0]
    stp      x28, x29, [sp, #0xe0]
    str      x30, [sp, #0xf0]
    str      x17, [sp, #0x318]
    add      x16, sp, #0x320
    ldp      x16, x17, [x16]
    stp      x16, x17, [sp, #0x80]
    stp      q0, q1, [sp, #0x100]
    stp      q2, q3, [sp, #0x120]
    stp      q4, q5, [sp, #0x140]
    stp      q6, q7, [sp, #0x160]
    stp      q8, q9, [sp, #0x180]
    stp      q10, q11, [sp, #0x1a0]
    stp      q12, q13, [sp, #0x1c0]
    stp      q14, q15, [sp, #0x1e0]
    stp      q16, q17, [sp, #0x200]
    stp      q18, q19, [sp, #0x220]
    stp      q20, q21, [sp, #0x240]
    stp      q22, q23, [sp, #0x260]
    stp      q24, q25, [sp, #0x280]
    stp      q26, q27, [sp, #0x2a0]
    stp      q28, q29, [sp, #0x2c0]
    stp      q30, q31, [sp, #0x2e0]
    mrs      x16, nzcv
    str      x16, [sp, #0x300]
    mrs      x16, fpcr
    str      x16, [sp, #0x308]
    mrs      x16, fpsr
    str      x16, [sp, #0x310]
    ldr      x1, [sp, #0x318]
    cbnz     x1, .Lbinned_lowres_0c8
    ldr      x0, [sp]
    b        .Lbinned_lowres_0cc
.Lbinned_lowres_0c8:
    ldr      x0, [sp, #0x98]
.Lbinned_lowres_0cc:
    bl       s16_lowres_decide
    str      x0, [sp, #0xf8]
s16_lowres_after_helper:
    ldr      x16, [sp, #0x318]
    cbnz     x16, s16_lowres_route_event
    ldr      x16, [sp, #0xf8]
    cmp      x16, #1
    b.eq     s16_lowres_inactive
    cmp      x16, #2
    b.eq     s16_lowres_active
    b        s16_lowres_native_activation
s16_lowres_route_event:
    ldr      x16, [sp, #0xf8]
    cbz      x16, s16_lowres_native_event
    b        s16_lowres_forced_event
s16_lowres_native_activation:
    ldp      q0, q1, [sp, #0x100]
    ldp      q2, q3, [sp, #0x120]
    ldp      q4, q5, [sp, #0x140]
    ldp      q6, q7, [sp, #0x160]
    ldp      q8, q9, [sp, #0x180]
    ldp      q10, q11, [sp, #0x1a0]
    ldp      q12, q13, [sp, #0x1c0]
    ldp      q14, q15, [sp, #0x1e0]
    ldp      q16, q17, [sp, #0x200]
    ldp      q18, q19, [sp, #0x220]
    ldp      q20, q21, [sp, #0x240]
    ldp      q22, q23, [sp, #0x260]
    ldp      q24, q25, [sp, #0x280]
    ldp      q26, q27, [sp, #0x2a0]
    ldp      q28, q29, [sp, #0x2c0]
    ldp      q30, q31, [sp, #0x2e0]
    ldr      x16, [sp, #0x300]
    msr      nzcv, x16
    ldr      x16, [sp, #0x308]
    msr      fpcr, x16
    ldr      x16, [sp, #0x310]
    msr      fpsr, x16
    ldp      x0, x1, [sp]
    ldp      x2, x3, [sp, #0x10]
    ldp      x4, x5, [sp, #0x20]
    ldp      x6, x7, [sp, #0x30]
    ldp      x8, x9, [sp, #0x40]
    ldp      x10, x11, [sp, #0x50]
    ldp      x12, x13, [sp, #0x60]
    ldp      x14, x15, [sp, #0x70]
    ldp      x16, x17, [sp, #0x80]
    ldp      x18, x19, [sp, #0x90]
    ldp      x20, x21, [sp, #0xa0]
    ldp      x22, x23, [sp, #0xb0]
    ldp      x24, x25, [sp, #0xc0]
    ldp      x26, x27, [sp, #0xd0]
    ldp      x28, x29, [sp, #0xe0]
    ldr      x30, [sp, #0xf0]
    add      sp, sp, #0x320
    ldp      x16, x17, [sp], #0x10
s16_lowres_before_native_activation:
    stp      x29, x30, [sp, #-0x40]!
    mov      x29, sp
    stp      x19, x20, [sp, #0x10]
    mov      x19, x0
    mov      x16, #0x6bd0
    movk     x16, #0xe141, lsl #16
    blr      x16
    mov      x30, #0x5394
    movk     x30, #0xe0c4, lsl #16
    cmp      w0, #2
    mov      x16, #0x5398
    movk     x16, #0xe0c4, lsl #16
    br       x16
s16_lowres_inactive:
    ldp      q0, q1, [sp, #0x100]
    ldp      q2, q3, [sp, #0x120]
    ldp      q4, q5, [sp, #0x140]
    ldp      q6, q7, [sp, #0x160]
    ldp      q8, q9, [sp, #0x180]
    ldp      q10, q11, [sp, #0x1a0]
    ldp      q12, q13, [sp, #0x1c0]
    ldp      q14, q15, [sp, #0x1e0]
    ldp      q16, q17, [sp, #0x200]
    ldp      q18, q19, [sp, #0x220]
    ldp      q20, q21, [sp, #0x240]
    ldp      q22, q23, [sp, #0x260]
    ldp      q24, q25, [sp, #0x280]
    ldp      q26, q27, [sp, #0x2a0]
    ldp      q28, q29, [sp, #0x2c0]
    ldp      q30, q31, [sp, #0x2e0]
    ldr      x16, [sp, #0x300]
    msr      nzcv, x16
    ldr      x16, [sp, #0x308]
    msr      fpcr, x16
    ldr      x16, [sp, #0x310]
    msr      fpsr, x16
    ldp      x0, x1, [sp]
    ldp      x2, x3, [sp, #0x10]
    ldp      x4, x5, [sp, #0x20]
    ldp      x6, x7, [sp, #0x30]
    ldp      x8, x9, [sp, #0x40]
    ldp      x10, x11, [sp, #0x50]
    ldp      x12, x13, [sp, #0x60]
    ldp      x14, x15, [sp, #0x70]
    ldp      x16, x17, [sp, #0x80]
    ldp      x18, x19, [sp, #0x90]
    ldp      x20, x21, [sp, #0xa0]
    ldp      x22, x23, [sp, #0xb0]
    ldp      x24, x25, [sp, #0xc0]
    ldp      x26, x27, [sp, #0xd0]
    ldp      x28, x29, [sp, #0xe0]
    ldr      x30, [sp, #0xf0]
    add      sp, sp, #0x320
    ldp      x16, x17, [sp], #0x10
s16_lowres_before_inactive_return:
    mov      w0, #0
    ret
s16_lowres_active:
    ldp      q0, q1, [sp, #0x100]
    ldp      q2, q3, [sp, #0x120]
    ldp      q4, q5, [sp, #0x140]
    ldp      q6, q7, [sp, #0x160]
    ldp      q8, q9, [sp, #0x180]
    ldp      q10, q11, [sp, #0x1a0]
    ldp      q12, q13, [sp, #0x1c0]
    ldp      q14, q15, [sp, #0x1e0]
    ldp      q16, q17, [sp, #0x200]
    ldp      q18, q19, [sp, #0x220]
    ldp      q20, q21, [sp, #0x240]
    ldp      q22, q23, [sp, #0x260]
    ldp      q24, q25, [sp, #0x280]
    ldp      q26, q27, [sp, #0x2a0]
    ldp      q28, q29, [sp, #0x2c0]
    ldp      q30, q31, [sp, #0x2e0]
    ldr      x16, [sp, #0x300]
    msr      nzcv, x16
    ldr      x16, [sp, #0x308]
    msr      fpcr, x16
    ldr      x16, [sp, #0x310]
    msr      fpsr, x16
    ldp      x0, x1, [sp]
    ldp      x2, x3, [sp, #0x10]
    ldp      x4, x5, [sp, #0x20]
    ldp      x6, x7, [sp, #0x30]
    ldp      x8, x9, [sp, #0x40]
    ldp      x10, x11, [sp, #0x50]
    ldp      x12, x13, [sp, #0x60]
    ldp      x14, x15, [sp, #0x70]
    ldp      x16, x17, [sp, #0x80]
    ldp      x18, x19, [sp, #0x90]
    ldp      x20, x21, [sp, #0xa0]
    ldp      x22, x23, [sp, #0xb0]
    ldp      x24, x25, [sp, #0xc0]
    ldp      x26, x27, [sp, #0xd0]
    ldp      x28, x29, [sp, #0xe0]
    ldr      x30, [sp, #0xf0]
    add      sp, sp, #0x320
    ldp      x16, x17, [sp], #0x10
s16_lowres_before_active_restore:
    mov      x16, #0x3060
    movk     x16, #0xe0c4, lsl #16
    br       x16
s16_lowres_native_event:
    ldp      q0, q1, [sp, #0x100]
    ldp      q2, q3, [sp, #0x120]
    ldp      q4, q5, [sp, #0x140]
    ldp      q6, q7, [sp, #0x160]
    ldp      q8, q9, [sp, #0x180]
    ldp      q10, q11, [sp, #0x1a0]
    ldp      q12, q13, [sp, #0x1c0]
    ldp      q14, q15, [sp, #0x1e0]
    ldp      q16, q17, [sp, #0x200]
    ldp      q18, q19, [sp, #0x220]
    ldp      q20, q21, [sp, #0x240]
    ldp      q22, q23, [sp, #0x260]
    ldp      q24, q25, [sp, #0x280]
    ldp      q26, q27, [sp, #0x2a0]
    ldp      q28, q29, [sp, #0x2c0]
    ldp      q30, q31, [sp, #0x2e0]
    ldr      x16, [sp, #0x300]
    msr      nzcv, x16
    ldr      x16, [sp, #0x308]
    msr      fpcr, x16
    ldr      x16, [sp, #0x310]
    msr      fpsr, x16
    ldp      x0, x1, [sp]
    ldp      x2, x3, [sp, #0x10]
    ldp      x4, x5, [sp, #0x20]
    ldp      x6, x7, [sp, #0x30]
    ldp      x8, x9, [sp, #0x40]
    ldp      x10, x11, [sp, #0x50]
    ldp      x12, x13, [sp, #0x60]
    ldp      x14, x15, [sp, #0x70]
    ldp      x16, x17, [sp, #0x80]
    ldp      x18, x19, [sp, #0x90]
    ldp      x20, x21, [sp, #0xa0]
    ldp      x22, x23, [sp, #0xb0]
    ldp      x24, x25, [sp, #0xc0]
    ldp      x26, x27, [sp, #0xd0]
    ldp      x28, x29, [sp, #0xe0]
    ldr      x30, [sp, #0xf0]
    add      sp, sp, #0x320
    ldp      x16, x17, [sp], #0x10
s16_lowres_before_native_event:
    ldr      x3, [x22]
    mov      w0, #-0x6e
    mov      x2, #0xc000
    movk     x2, #0xe2d0, lsl #16
    mov      w1, #3
    add      x2, x2, #0x530
    ldr      w3, [x3]
    mov      x16, #0x5cb4
    movk     x16, #0xe0c4, lsl #16
    br       x16
s16_lowres_forced_event:
    ldp      q0, q1, [sp, #0x100]
    ldp      q2, q3, [sp, #0x120]
    ldp      q4, q5, [sp, #0x140]
    ldp      q6, q7, [sp, #0x160]
    ldp      q8, q9, [sp, #0x180]
    ldp      q10, q11, [sp, #0x1a0]
    ldp      q12, q13, [sp, #0x1c0]
    ldp      q14, q15, [sp, #0x1e0]
    ldp      q16, q17, [sp, #0x200]
    ldp      q18, q19, [sp, #0x220]
    ldp      q20, q21, [sp, #0x240]
    ldp      q22, q23, [sp, #0x260]
    ldp      q24, q25, [sp, #0x280]
    ldp      q26, q27, [sp, #0x2a0]
    ldp      q28, q29, [sp, #0x2c0]
    ldp      q30, q31, [sp, #0x2e0]
    ldr      x16, [sp, #0x300]
    msr      nzcv, x16
    ldr      x16, [sp, #0x308]
    msr      fpcr, x16
    ldr      x16, [sp, #0x310]
    msr      fpsr, x16
    ldp      x0, x1, [sp]
    ldp      x2, x3, [sp, #0x10]
    ldp      x4, x5, [sp, #0x20]
    ldp      x6, x7, [sp, #0x30]
    ldp      x8, x9, [sp, #0x40]
    ldp      x10, x11, [sp, #0x50]
    ldp      x12, x13, [sp, #0x60]
    ldp      x14, x15, [sp, #0x70]
    ldp      x16, x17, [sp, #0x80]
    ldp      x18, x19, [sp, #0x90]
    ldp      x20, x21, [sp, #0xa0]
    ldp      x22, x23, [sp, #0xb0]
    ldp      x24, x25, [sp, #0xc0]
    ldp      x26, x27, [sp, #0xd0]
    ldp      x28, x29, [sp, #0xe0]
    ldr      x30, [sp, #0xf0]
    add      sp, sp, #0x320
    ldp      x16, x17, [sp], #0x10
s16_lowres_before_forced_event:
    ldr      x3, [x22]
    mov      w0, #-0x6e
    mov      x2, #0xc000
    movk     x2, #0xe2d0, lsl #16
    mov      w1, #3
    add      x2, x2, #0x530
    mov      w3, #0
    mov      x16, #0x5cb4
    movk     x16, #0xe0c4, lsl #16
    br       x16
s16_lowres_decide:
    str      x30, [sp, #-0x20]!
    mov      w8, #0x3136
    nop
    adr      x9, lowres_status
    movk     w8, #0x4c52, lsl #16
    stp      x20, x19, [sp, #0x10]
    mov      w20, w1
    str      w8, [x9]
    mov      w8, #1
    mov      x19, x0
    str      w8, [x9, #4]
    ldr      w8, [x9, #8]
    add      w8, w8, #1
    str      w8, [x9, #8]
    cbz      w1, .Lbinned_lowres_508
    adrp     x8, lowres_feature_enabled
    ldr      w9, [x8, #0x30]
    add      w9, w9, #1
    str      w9, [x8, #0x30]
    b        .Lbinned_lowres_518
.Lbinned_lowres_508:
    adrp     x8, lowres_feature_enabled
    ldr      w9, [x8, #0x2c]
    add      w9, w9, #1
    str      w9, [x8, #0x2c]
.Lbinned_lowres_518:
    adrp     x8, lowres_feature_enabled
    add      x8, x8, #0x44
    adrp     x9, lowres_feature_enabled
    stur     x19, [x8, #4]
    str      wzr, [x8]
    ldr      x8, [x9]
    cbz      x8, .Lbinned_lowres_5d4
    blr      x8
    mov      w8, w0
    mov      w0, wzr
    cbz      x19, .Lbinned_lowres_5d8
    cbz      w8, .Lbinned_lowres_5d8
    ldr      w8, [x19, #0x2cc]
    adrp     x9, lowres_feature_enabled
    add      x9, x9, #0x38
    str      w8, [x9]
    ldr      w8, [x19, #0x2d0]
    str      w8, [x9, #4]
    ldr      w8, [x19, #0x2e4]
    str      w8, [x9, #8]
    ldr      w8, [x9]
    cmp      w8, #0x36
    b.ne     .Lbinned_lowres_5d4
    adrp     x8, lowres_feature_enabled
    ldr      w9, [x8, #0x3c]
    cmp      w9, #0x1f
    b.hi     .Lbinned_lowres_5d4
    ldr      w8, [x8, #0x3c]
    mov      w9, #1
    lsl      w8, w9, w8
    mov      w9, #0x21f
    tst      w8, w9
    b.eq     .Lbinned_lowres_5d4
    mov      w8, #0x6bd0
    movk     w8, #0xe141, lsl #16
    blr      x8
    cmp      w0, #2
    b.ne     .Lbinned_lowres_5d4
    adrp     x8, lowres_feature_enabled
    ldr      w9, [x8, #0x34]
    add      w9, w9, #1
    str      w9, [x8, #0x34]
    adrp     x8, lowres_feature_enabled
    cbz      w20, .Lbinned_lowres_5e4
    mov      w9, #1
    str      w9, [x8, #0x44]
    b        .Lbinned_lowres_604
.Lbinned_lowres_5d4:
    mov      w0, wzr
.Lbinned_lowres_5d8:
    ldp      x20, x19, [sp, #0x10]
    ldr      x30, [sp], #0x20
    ret
.Lbinned_lowres_5e4:
    adrp     x9, lowres_feature_enabled
    add      x9, x9, #0x40
    mov      w11, #1
    ldr      w10, [x9]
    cmp      w10, #0
    cinc     w10, w11, ne
    str      w10, [x9, #4]
    str      wzr, [x19, #0x2e0]
.Lbinned_lowres_604:
    ldr      w0, [x8, #0x44]
    b        .Lbinned_lowres_5d8
s16_lowres_install:
    stp      x30, x21, [sp, #-0x20]!
    mov      w21, #0x6104
    mov      w8, #0x4249
    stp      x20, x19, [sp, #0x10]
    movk     w21, #0x7e, lsl #16
    movk     w8, #0x4c52, lsl #16
    mov      w20, #1
    stur     w8, [x21, #-4]
    str      w20, [x21]
    str      wzr, [x21, #4]
    str      wzr, [x21, #8]
    str      wzr, [x21, #0xc]
    str      wzr, [x21, #0x10]
    cbz      x0, .Lbinned_lowres_9bc
    mov      x19, x0
    blr      x0
    cbz      w0, .Lbinned_lowres_9bc
    mov      w8, #0x7830
    movk     w8, #0xdffc, lsl #16
    ldr      x8, [x8]
    sub      x8, x8, #0x7c5, lsl #12
    cmp      x8, #3
    b.ne     .Lbinned_lowres_9dc
    mov      w11, #0x5228
    movk     w11, #0x7c, lsl #16
    ldr      x8, [x11]
    stur     x8, [x21, #0x14]
    mov      w8, #0x5380
    movk     w8, #0xe0c4, lsl #16
    ldur     x9, [x21, #0x14]
    add      x10, x8, #0x383
    cmp      x9, x10
    b.ne     .Lbinned_lowres_a04
    ldr      w9, [x8]
    mov      w12, #0x7bfd
    movk     w12, #0xa9bc, lsl #16
    cmp      w9, w12
    b.ne     .Lbinned_lowres_a28
    add      x13, x8, #4
    mov      w10, #1
    nop
    adr      x9, lowres_native_activation
.Lbinned_lowres_6b4:
    cmp      x10, #6
    b.eq     .Lbinned_lowres_6dc
    ldr      w14, [x13], #4
    ldr      w15, [x9, x10, lsl #2]
    add      x10, x10, #1
    cmp      w14, w15
    b.eq     .Lbinned_lowres_6b4
    sub      x10, x10, #2
    cmp      x10, #5
    b.lo     .Lbinned_lowres_a28
.Lbinned_lowres_6dc:
    ldr      w10, [x8, #0x91c]
    mov      w13, #0x2c3
    movk     w13, #0xf940, lsl #16
    cmp      w10, w13
    b.ne     .Lbinned_lowres_a28
    add      x15, x8, #0x920
    mov      w14, #1
    adrp     x10, s16_lowres_activation_entry
    add      x10, x10, #0xbd0
.Lbinned_lowres_700:
    cmp      x14, #6
    b.eq     .Lbinned_lowres_728
    ldr      w16, [x15], #4
    ldr      w17, [x10, x14, lsl #2]
    add      x14, x14, #1
    cmp      w16, w17
    b.eq     .Lbinned_lowres_700
    sub      x14, x14, #2
    cmp      x14, #5
    b.lo     .Lbinned_lowres_a28
.Lbinned_lowres_728:
    mov      w14, #0x5000
    mov      w16, #0x6100
    movk     w14, #0x7e, lsl #16
    movk     w16, #0x7e, lsl #16
    add      x15, x14, #1, lsl #12
.Lbinned_lowres_73c:
    str      xzr, [x15], #8
    cmp      x15, x16
    b.ne     .Lbinned_lowres_73c
    adrp     x15, lowres_feature_enabled
    sub      x16, x21, #0x44
    str      x19, [x15]
    add      x15, x14, #0xfc0
.Lbinned_lowres_758:
    add      x15, x15, #0x40
    dc       civac, x15
    cmp      x15, x16
    b.lo     .Lbinned_lowres_758
    dsb      sy
    mov      x15, xzr
.Lbinned_lowres_770:
    add      x16, x8, x15
    sub      x16, x16, #0x380
    ldr      x16, [x16]
    str      x16, [x15, x14]
    add      x15, x15, #8
    cmp      x15, #1, lsl #12
    b.ne     .Lbinned_lowres_770
    mov      x0, xzr
    adrp     x15, s16_lowres_activation_entry
    add      x15, x15, #0xc18
    mov      w1, #1
    nop
    adr      x16, lowres_native_entry_addresses
.Lbinned_lowres_7a4:
    ldr      x18, [x16, x0, lsl #3]
    ldr      x0, [x15, x0, lsl #3]
    mov      x17, xzr
    and      x2, x18, #0xfff
    mov      w18, w1
    add      x1, x2, x14
.Lbinned_lowres_7bc:
    ldr      w2, [x0, x17]
    str      w2, [x1, x17]
    add      x17, x17, #4
    cmp      x17, #0x18
    b.ne     .Lbinned_lowres_7bc
    mov      w1, wzr
    mov      w0, #1
    tbnz     w18, #0, .Lbinned_lowres_7a4
    mov      x17, xzr
.Lbinned_lowres_7e0:
    add      x18, x8, x17, lsl #2
    mov      x2, xzr
    mov      w4, #1
    sub      x0, x18, #0x380
    lsl      x18, x17, #2
    ldr      w1, [x0]
.Lbinned_lowres_7f8:
    ldr      x6, [x16, x2, lsl #3]
    mov      w3, w4
    subs     x5, x0, x6
    b.lo     .Lbinned_lowres_820
    add      x4, x6, #0x18
    cmp      x0, x4
    b.hs     .Lbinned_lowres_820
    ldr      x1, [x15, x2, lsl #3]
    and      x2, x5, #0xfffffffffffffffc
    ldr      w1, [x1, x2]
.Lbinned_lowres_820:
    mov      w4, wzr
    mov      w2, #1
    tbnz     w3, #0, .Lbinned_lowres_7f8
    orr      x18, x18, x14
    ldr      w18, [x18]
    cmp      w18, w1
    b.ne     .Lbinned_lowres_a60
    add      x17, x17, #1
    cmp      x17, #0x400
    b.ne     .Lbinned_lowres_7e0
    mov      w15, #0x4fc0
    mov      w16, #0x4fc0
    movk     w15, #0x7e, lsl #16
    movk     w16, #0x7e, lsl #16
.Lbinned_lowres_858:
    add      x16, x16, #0x40
    dc       civac, x16
    add      x17, x14, #0xfc0
    cmp      x16, x17
    b.lo     .Lbinned_lowres_858
    dsb      sy
    sub      x16, x15, #1, lsl #12
.Lbinned_lowres_874:
    add      x16, x16, #0x40
    dc       civac, x16
    cmp      x16, x15
    b.lo     .Lbinned_lowres_874
    mov      w15, #1
    mov      w16, #2
    dsb      sy
    str      w15, [x21, #8]
    mov      w17, #0x5200
    add      x14, x14, #0x703
    str      w16, [x21]
    mrs      x16, daif
    msr      daifset, #0xf
    str      xzr, [x11]
    movk     w17, #0x7c, lsl #16
    dc       civac, x17
    dsb      sy
    dsb      ishst
    tlbi     vmalle1is
    dsb      ish
    isb
    str      x14, [x11]
    dc       civac, x17
    dsb      sy
    dsb      ishst
    tlbi     vmalle1is
    dsb      ish
    isb
    msr      daif, x16
    str      w15, [x21, #0xc]
    ldr      x16, [x11]
    stur     x16, [x21, #0x1c]
    ldur     x16, [x21, #0x1c]
    cmp      x16, x14
    b.ne     .Lbinned_lowres_a8c
    ldr      w16, [x8]
    mov      w14, #0x47f0
    movk     w14, #0xa9bf, lsl #16
    cmp      w16, w14
    b.ne     .Lbinned_lowres_a8c
    add      x17, x8, #4
    mov      w16, #1
    adrp     x18, s16_lowres_activation_entry
    add      x18, x18, #0xbe8
.Lbinned_lowres_924:
    cmp      x16, #6
    b.eq     .Lbinned_lowres_94c
    ldr      w0, [x17], #4
    ldr      w1, [x18, x16, lsl #2]
    add      x16, x16, #1
    cmp      w0, w1
    b.eq     .Lbinned_lowres_924
    sub      x16, x16, #2
    cmp      x16, #5
    b.lo     .Lbinned_lowres_a8c
.Lbinned_lowres_94c:
    ldr      w16, [x8, #0x91c]
    cmp      w16, w14
    b.ne     .Lbinned_lowres_a8c
    add      x16, x8, #0x920
    mov      w14, #1
    adrp     x17, s16_lowres_activation_entry
    add      x17, x17, #0xc00
.Lbinned_lowres_968:
    cmp      x14, #6
    b.eq     .Lbinned_lowres_990
    ldr      w18, [x16], #4
    ldr      w0, [x17, x14, lsl #2]
    add      x14, x14, #1
    cmp      w18, w0
    b.eq     .Lbinned_lowres_968
    sub      x14, x14, #2
    cmp      x14, #4
    b.ls     .Lbinned_lowres_a8c
.Lbinned_lowres_990:
    mov      w8, #4
    ic       ialluis
    dsb      ish
    isb
    mov      w20, wzr
    str      w8, [x21]
    mov      w8, #0x6100
    movk     w8, #0x7e, lsl #16
    dc       civac, x8
    dsb      sy
    b        .Lbinned_lowres_a50
.Lbinned_lowres_9bc:
    mov      w8, #-0x7fffffff
    str      w20, [x21, #4]
    str      w8, [x21]
    mov      w8, #0x6100
    movk     w8, #0x7e, lsl #16
    dc       civac, x8
    dsb      sy
    b        .Lbinned_lowres_a50
.Lbinned_lowres_9dc:
    mov      w8, #2
    mov      w20, #2
    movk     w8, #0x8000, lsl #16
    str      w20, [x21, #4]
    str      w8, [x21]
    mov      w8, #0x6100
    movk     w8, #0x7e, lsl #16
    dc       civac, x8
    dsb      sy
    b        .Lbinned_lowres_a50
.Lbinned_lowres_a04:
    mov      w20, #3
    mov      w8, #-0x7ffffffd
    str      w20, [x21, #4]
    str      w8, [x21]
    mov      w8, #0x6100
    movk     w8, #0x7e, lsl #16
    dc       civac, x8
    dsb      sy
    b        .Lbinned_lowres_a50
.Lbinned_lowres_a28:
    mov      w8, #2
    mov      w20, #4
    movk     w8, #0x8000, lsl #16
    str      w20, [x21, #4]
    add      w8, w8, #2
    str      w8, [x21]
    mov      w8, #0x6100
    movk     w8, #0x7e, lsl #16
    dc       civac, x8
    dsb      sy
.Lbinned_lowres_a50:
    mov      w0, w20
    ldp      x20, x19, [sp, #0x10]
    ldp      x30, x21, [sp], #0x20
    ret
.Lbinned_lowres_a60:
    mov      w8, #2
    mov      w20, #5
    movk     w8, #0x8000, lsl #16
    str      w20, [x21, #4]
    add      w8, w8, #3
    str      w8, [x21]
    mov      w8, #0x6100
    movk     w8, #0x7e, lsl #16
    dc       civac, x8
    dsb      sy
    b        .Lbinned_lowres_a50
.Lbinned_lowres_a8c:
    ldur     x14, [x21, #0x14]
    mrs      x16, daif
    msr      daifset, #0xf
    str      xzr, [x11]
    mov      w17, #0x5200
    movk     w17, #0x7c, lsl #16
    dc       civac, x17
    dsb      sy
    dsb      ishst
    tlbi     vmalle1is
    dsb      ish
    isb
    str      x14, [x11]
    dc       civac, x17
    dsb      sy
    dsb      ishst
    tlbi     vmalle1is
    dsb      ish
    isb
    msr      daif, x16
    str      w15, [x21, #0x10]
    ldr      x11, [x11]
    ldur     x14, [x21, #0x14]
    cmp      x11, x14
    b.ne     .Lbinned_lowres_b94
    ldr      w11, [x8]
    cmp      w11, w12
    b.ne     .Lbinned_lowres_b94
    add      x12, x8, #4
    mov      w11, #1
.Lbinned_lowres_b04:
    cmp      x11, #6
    b.eq     .Lbinned_lowres_b2c
    ldr      w14, [x12], #4
    ldr      w15, [x9, x11, lsl #2]
    add      x11, x11, #1
    cmp      w14, w15
    b.eq     .Lbinned_lowres_b04
    sub      x9, x11, #2
    cmp      x9, #5
    b.lo     .Lbinned_lowres_b94
.Lbinned_lowres_b2c:
    ldr      w9, [x8, #0x91c]
    cmp      w9, w13
    b.ne     .Lbinned_lowres_b94
    add      x9, x8, #0x920
    mov      w8, #1
.Lbinned_lowres_b40:
    cmp      x8, #6
    b.eq     .Lbinned_lowres_b68
    ldr      w11, [x9], #4
    ldr      w12, [x10, x8, lsl #2]
    add      x8, x8, #1
    cmp      w11, w12
    b.eq     .Lbinned_lowres_b40
    sub      x8, x8, #2
    cmp      x8, #4
    b.ls     .Lbinned_lowres_b94
.Lbinned_lowres_b68:
    mov      w8, #2
    mov      w20, #6
    movk     w8, #0x8000, lsl #16
    str      w20, [x21, #4]
    orr      w8, w8, #4
    str      w8, [x21]
    mov      w8, #0x6100
    movk     w8, #0x7e, lsl #16
    dc       civac, x8
    dsb      sy
    b        .Lbinned_lowres_a50
.Lbinned_lowres_b94:
    mov      w20, #7
    mov      w8, #-0x7ffffff9
    str      w20, [x21, #4]
    str      w8, [x21]
    mov      w8, #0x6100
    movk     w8, #0x7e, lsl #16
    dc       civac, x8
    dsb      sy
    b        .Lbinned_lowres_a50

lowres_native_activation:
    .incbin "lowres-native-activation.bin"
lowres_native_event:
    .incbin "lowres-native-event.bin"

// Each gateway saves x16/x17 and tail-enters its bound handler.
.macro LOWRES_GATEWAY destination
    stp x16, x17, [sp, #-16]!
    ldr x16, 1f
    br x16
    nop
1:
    .quad \destination
.endm
lowres_patch_activation:
    LOWRES_GATEWAY s16_lowres_activation_entry
lowres_patch_event:
    LOWRES_GATEWAY s16_lowres_event_entry
lowres_patch_entries:
    .quad lowres_patch_activation, lowres_patch_event
lowres_native_entry_addresses:
    .quad 0xe0c45380, 0xe0c45c9c

    .org 0x1000
