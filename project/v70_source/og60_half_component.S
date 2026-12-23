// V7.0 59.94p Binned Open Gate half-height path.
// The entry calls the native selector before applying the project timing.
.arch armv8-a+simd
.section .half_code, "ax"
.global og60_half_entry
.type og60_half_entry, %function
og60_half_entry:
    stp      x29, x30, [sp, #-0x30]!
    mov      x29, sp
    stp      x19, x20, [sp, #0x10]
    mov      x19, x0
    mov      x20, x1
    bl       resume_native_selector
    sub      sp, sp, #0x320
    stp      x0, x1, [sp]
    stp      x2, x3, [sp, #0x10]
    stp      x4, x5, [sp, #0x20]
    stp      x6, x7, [sp, #0x30]
    stp      x8, x9, [sp, #0x40]
    stp      x10, x11, [sp, #0x50]
    stp      x12, x13, [sp, #0x60]
    stp      x14, x15, [sp, #0x70]
    stp      x16, x17, [sp, #0x80]
    stp      x18, x19, [sp, #0x90]
    stp      x20, x21, [sp, #0xa0]
    stp      x22, x23, [sp, #0xb0]
    stp      x24, x25, [sp, #0xc0]
    stp      x26, x27, [sp, #0xd0]
    stp      x28, x29, [sp, #0xe0]
    str      x30, [sp, #0xf0]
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
    mov      x2, x0
    mov      x0, x19
    mov      x1, x20
    ldr      x3, [sp, #0x328]
    bl       apply_half_readout
    ldr      x16, [sp, #0x300]
    msr      nzcv, x16
    ldr      x16, [sp, #0x308]
    msr      fpcr, x16
    ldr      x16, [sp, #0x310]
    msr      fpsr, x16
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
    ldp      x19, x20, [sp, #0x10]
    ldp      x29, x30, [sp], #0x30
    ret
resume_native_selector:
    ldp      x4, x2, [x1]
    add      x3, x0, #0x20
    ldr      x6, [x1, #0x10]
    ldr      x16, .Lnative_continuation
    br       x16
    nop
.Lnative_continuation:
    .quad 0xe0e11dec
apply_half_readout:
    stp      x29, x30, [sp, #-0x60]!
    stp      x28, x27, [sp, #0x10]
    stp      x26, x25, [sp, #0x20]
    stp      x24, x23, [sp, #0x30]
    stp      x22, x21, [sp, #0x40]
    stp      x20, x19, [sp, #0x50]
    sub      sp, sp, #0x1f0
    mov      w21, #0x5b80
    mov      w9, #0x4153
    movk     w21, #0x7d, lsl #16
    movk     w9, #0x3646, lsl #16
    ldur     w8, [x21, #-0x80]
    cmp      w8, w9
    b.ne     .Lhalf_800
    ldur     w8, [x21, #-0x7c]
    mov      w9, #0x4802
    movk     w9, #0x5336, lsl #16
    cmp      w8, w9
    b.ne     .Lhalf_800
    ldur     w8, [x21, #-0x78]
    cmp      w8, #1
    b.ne     .Lhalf_800
    ldur     w8, [x21, #-0x74]
    cmp      w8, #1
    b.ne     .Lhalf_800
    ldur     w8, [x21, #-0x70]
    mov      w10, #1
    mov      x19, x0
    mov      w12, #0xbd10
    mov      w28, #0xf560
    mov      w11, #0xffbf
    add      w9, w8, #1
    movk     w12, #0xe193, lsl #16
    movk     w28, #0x22, lsl #16
    cmp      w9, #1
    mov      w9, #0xd3d4
    mov      x20, x1
    csinc    w0, w10, w8, ls
    mov      w8, #0x9550
    movk     w9, #0x22, lsl #16
    movk     w8, #0x28, lsl #16
    stur     w0, [x21, #-0x70]
    movk     w11, #0x7fff, lsl #16
    ldr      w6, [x9]
    ldr      w5, [x12]
    ldr      w9, [x8]
    ldr      w4, [x28]
    ldr      w1, [x28, #4]
    mov      x23, xzr
    cmp      x19, x11
    mov      w8, #-1
    b.hi     .Lhalf_2f0
    cmp      x19, #0x100, lsl #12
    b.lo     .Lhalf_2f0
    and      x11, x19, #3
    mov      x14, x23
    mov      w25, #-1
    cbnz     x11, .Lhalf_300
    mov      w8, #0xffd7
    mov      x23, xzr
    movk     w8, #0x7fff, lsl #16
    cmp      x20, x8
    mov      w8, #-1
    b.hi     .Lhalf_2fc
    cmp      x20, #0x100, lsl #12
    b.lo     .Lhalf_2fc
    and      x11, x20, #3
    mov      x14, x23
    cbnz     x11, .Lhalf_300
    ldr      w10, [x20]
    ldr      w11, [x20, #4]
    ldr      w12, [x20, #8]
    ldr      w13, [x20, #0xc]
    ldr      w8, [x20, #0x20]
    orr      x14, x10, x11, lsl #32
    tst      x12, #3
    mov      w10, #1
    orr      x23, x12, x13, lsl #32
    b.ne     .Lhalf_300
    sub      x11, x23, #0x100, lsl #12
    mov      w12, #0xffb7
    sub      x11, x11, #0x40
    movk     w12, #0x7fef, lsl #16
    cmp      x11, x12
    b.hi     .Lhalf_300
    ldur     w25, [x23, #-0x40]
    mov      w10, wzr
    b        .Lhalf_300
.Lhalf_2f0:
    mov      x14, x23
    mov      w25, #-1
    b        .Lhalf_300
.Lhalf_2fc:
    mov      x14, x23
.Lhalf_300:
    orr      w11, w10, #2
    cmp      w6, #0x36
    csel     w10, w10, w11, eq
    cmp      w5, #0x10
    orr      w11, w10, #4
    csel     w10, w10, w11, eq
    cmp      w25, #4
    orr      w11, w10, #8
    csel     w10, w10, w11, eq
    cmp      w8, #3
    b.ne     .Lhalf_7ec
    cbnz     w10, .Lhalf_7f0
    str      x14, [sp, #0x80]
    mov      w8, #0x140
    add      x12, sp, #0xb0
    ldur     w13, [x21, #-0x5c]
    add      x14, x12, #0x10
    add      x22, x12, #0xe8
    add      x26, x12, #0xf4
    mov      x10, xzr
    umaddl   x11, w13, w8, x21
    add      x8, x12, #0x120
    str      x13, [sp, #0x60]
    cmp      w13, #3
    add      x13, x11, #0x120
    add      x15, x11, #0x10
    add      x7, x11, #0xe8
    csel     x13, x13, x8, lo
    csel     x8, x11, x12, lo
    csel     x18, x15, x14, lo
    str      x13, [sp, #0x58]
    add      x24, x11, #0xf4
    add      x30, x11, #0xfc
    str      wzr, [x13]
    orr      x13, x12, #4
    csel     x26, x24, x26, lo
    str      w0, [x8]
    add      x8, x11, #4
    add      x24, x12, #0xf8
    dmb      ish
    csel     x17, x8, x13, lo
    ldr      w8, [x28, #0x148]
    str      x8, [sp, #0x78]
    ldr      w14, [x28, #0x14c]
    ldr      w16, [x28, #0x150]
    ldr      w8, [x28, #0x154]
    str      x8, [sp, #0x30]
    ldr      w8, [x28, #0x158]
    str      w8, [sp, #0x38]
    ldr      w8, [x28, #0x130]
    str      x8, [sp, #0x70]
    ldr      w13, [x28, #0x134]
    ldr      w8, [x28, #0x138]
    str      x8, [sp, #0x88]
    ldr      w29, [x28, #0x13c]
    ldr      w8, [x28, #0x140]
    str      w0, [sp, #0x6c]
    str      w8, [sp, #0x3c]
    add      x8, x12, #0xfc
    str      w0, [x17]
    add      x17, x11, #0x14
    add      x0, x12, #0x14
    csel     x17, x17, x0, lo
    stp      w5, w6, [sp, #0x10]
    add      x0, x12, #0x1c
    str      w6, [x18]
    add      x18, x12, #0x18
    add      x6, x12, #0xe0
    str      w5, [x17]
    add      x17, x11, #0x18
    add      x5, x11, #0xe0
    csel     x17, x17, x18, lo
    add      x18, x11, #0x1c
    csel     x8, x30, x8, lo
    str      w9, [x17]
    csel     x9, x18, x0, lo
    add      x17, x12, #0x28
    str      wzr, [x9]
    add      x9, x11, #0x28
    add      x18, x12, #0x2c
    csel     x9, x9, x17, lo
    add      x17, x11, #0x2c
    stp      w1, w4, [sp, #8]
    str      w4, [x9]
    csel     x9, x17, x18, lo
    add      x17, x11, #0x124
    str      w1, [x9]
    mov      w9, #0x3034
    add      x18, x12, #0x124
    movk     w9, #0x7e, lsl #16
    csel     x17, x17, x18, lo
    add      x18, x12, #0x38
    ldr      w9, [x9]
    add      x0, x12, #0x108
    add      x1, x11, #0x114
    add      x4, x12, #0xd8
    str      w9, [x17]
    add      x9, x11, #0x30
    add      x17, x12, #0x30
    csel     x9, x9, x17, lo
    add      x17, x11, #0x38
    str      x19, [x9]
    csel     x9, x17, x18, lo
    add      x17, x12, #0x128
    str      x20, [x9]
    add      x9, x11, #0x128
    add      x18, x12, #0x130
    csel     x9, x9, x17, lo
    add      x17, x11, #0x130
    str      x2, [x9]
    csel     x9, x17, x18, lo
    add      x17, x12, #0x100
    str      x3, [x9]
    add      x9, x11, #0x100
    add      x18, x11, #0x108
    csel     x17, x9, x17, lo
    csel     x9, x18, x0, lo
    add      x18, x11, #0x110
    add      x0, x12, #0x110
    add      x2, x12, #0x114
    add      x3, x11, #0xd8
    csel     x15, x18, x0, lo
    csel     x27, x1, x2, lo
    add      x18, x11, #0x118
    add      x0, x12, #0x118
    add      x1, x11, #0x11c
    add      x2, x12, #0x11c
    csel     x0, x18, x0, lo
    csel     x18, x1, x2, lo
    add      x1, x11, #0xd0
    add      x2, x12, #0xd0
    csel     x1, x1, x2, lo
    csel     x2, x3, x4, lo
    add      x3, x11, #0xdc
    add      x4, x12, #0xdc
    csel     x3, x3, x4, lo
    csel     x4, x5, x6, lo
    add      x5, x11, #0xe4
    add      x6, x12, #0xe4
    csel     x5, x5, x6, lo
    csel     x6, x7, x22, lo
    add      x7, x11, #0xf0
    add      x22, x12, #0xf0
    add      x12, x12, #0x50
    csel     x7, x7, x22, lo
    add      x22, x11, #0xf8
    add      x11, x11, #0x50
    csel     x22, x22, x24, lo
    ldr      x24, [sp, #0x78]
    csel     x11, x11, x12, lo
    mov      w12, #0x12000000
    orr      x30, x24, x14, lsl #32
    ldr      x24, [sp, #0x70]
    and      x14, x14, #0xff000000
    cmp      x14, x12
    orr      x24, x24, x13, lsl #32
    and      x14, x30, #0xffffffffffffff
    and      x13, x13, #0xff000000
    csel     x14, x14, xzr, eq
    cmp      x13, x12
    ldr      x13, [sp, #0x30]
    and      x12, x24, #0xffffffffffffff
    stp      x14, x15, [sp, #0x40]
    str      x14, [x17]
    csel     x14, x12, xzr, eq
    ldr      w12, [sp, #0x38]
    str      x14, [sp, #0x28]
    str      x14, [x9]
    mov      w9, #-1
    str      w9, [x15]
    str      x27, [sp, #0x50]
    str      w9, [x27]
    mov      w9, #0x6800
    movk     w9, #0x25, lsl #16
    str      w9, [x0]
    mov      w9, #0xfa00
    movk     w9, #0x123, lsl #16
    str      w9, [x18]
    str      x30, [x1]
    str      w16, [x2]
    str      w13, [x3]
    str      w12, [x4]
    str      wzr, [x5]
    stp      x24, x29, [sp, #0x70]
    str      x24, [x6]
    ldr      x9, [sp, #0x88]
    str      w9, [x7]
    str      w29, [x26]
    ldr      w9, [sp, #0x3c]
    str      w9, [x22]
    mov      w22, w9
    str      wzr, [x8]
.Lhalf_600:
    ldr      w8, [x19, x10]
    str      w8, [x11, x10]
    add      x10, x10, #4
    cmp      x10, #0x40
    b.ne     .Lhalf_600
    mov      w8, #0xf250
    mov      w9, #0x88
    movk     w8, #0x16, lsl #16
    movk     w9, #0xe1a4, lsl #16
    ldr      w8, [x8]
    cmp      w8, #3
    cset     w8, ne
    lsl      w26, w8, #4
    ldr      x8, [sp, #0x80]
    cmp      x8, x9
    b.ne     .Lhalf_670
    ldr      w8, [x9]
    ldr      w10, [x9, #4]
    orr      x8, x8, x10, lsl #32
    mov      x10, #0x2140
    movk     x10, #0x468, lsl #32
    cmp      x8, x10
    b.ne     .Lhalf_670
    ldr      w8, [x9, #8]
    ldr      w9, [x9, #0xc]
    orr      x8, x8, x9, lsl #32
    cmp      x8, x10
    b.eq     .Lhalf_674
.Lhalf_670:
    orr      w26, w26, #0x20
.Lhalf_674:
    mov      w11, #0x7a0
    movk     w11, #0x29, lsl #16
    ldr      w8, [x11, #8]
    ldr      w9, [x11, #0xc]
    ldr      w10, [x11]
    ldr      w11, [x11, #4]
    ldr      x1, [x19]
    orr      x14, x8, x9, lsl #32
    orr      x8, x10, x11, lsl #32
    str      x8, [sp, #0x18]
    cbz      x1, .Lhalf_6c0
    ldr      x9, [x19, #0x20]
    cbz      x9, .Lhalf_6c0
    cmp      x1, x9
    b.eq     .Lhalf_6c0
    cmp      x1, x14
    b.ne     .Lhalf_6c0
    cmp      x9, x8
    b.eq     .Lhalf_6c4
.Lhalf_6c0:
    orr      w26, w26, #0x40
.Lhalf_6c4:
    ldr      x8, [x19, #8]
    cbnz     x8, .Lhalf_6f0
    ldr      w8, [x19, #0x10]
    mov      w9, #0x4280
    cmp      w8, w9
    b.ne     .Lhalf_6f0
    ldr      w8, [x19, #0x14]
    cmp      w8, #0x233
    b.ne     .Lhalf_6f0
    ldr      w8, [x19, #0x18]
    cbz      w8, .Lhalf_6f4
.Lhalf_6f0:
    orr      w26, w26, #0x80
.Lhalf_6f4:
    ldr      x8, [x19, #0x28]
    str      x14, [sp, #0x20]
    sub      x8, x8, #0x31, lsl #12
    cmp      x8, #0xe00
    b.ne     .Lhalf_72c
    ldr      w8, [x19, #0x30]
    sub      w8, w8, #0x10, lsl #12
    cmp      w8, #0xa00
    b.ne     .Lhalf_72c
    ldr      w8, [x19, #0x34]
    cmp      w8, #0x8c
    b.ne     .Lhalf_72c
    ldr      w8, [x19, #0x38]
    cbz      w8, .Lhalf_730
.Lhalf_72c:
    orr      w26, w26, #0x100
.Lhalf_730:
    add      x0, sp, #0x90
    add      x2, sp, #0xac
    mov      x27, x30
    str      x30, [sp, #0x90]
    mov      x29, x16
    mov      x24, x13
    stp      w16, w13, [sp, #0x98]
    stp      w12, wzr, [sp, #0xa0]
    bl       synchronize_timing_shadow
    ldp      x8, x9, [sp, #0x70]
    cmp      w0, #0
    ldr      x1, [x19, #0x20]
    add      x0, sp, #0x90
    add      x2, sp, #0xa8
    stp      w22, wzr, [sp, #0xa0]
    str      x8, [sp, #0x90]
    ldr      x8, [sp, #0x88]
    stp      w8, w9, [sp, #0x98]
    orr      w8, w26, #0x200
    csel     w22, w8, w26, eq
    bl       synchronize_timing_shadow
    ldp      x9, x10, [sp, #0x48]
    cmp      w0, #0
    ldr      w8, [sp, #0xac]
    str      w8, [x9]
    orr      w8, w22, #0x400
    ldr      w9, [sp, #0xa8]
    csel     w8, w8, w22, eq
    str      w9, [x10]
    ldr      x11, [sp, #0x40]
    cbz      x11, .Lhalf_820
    ldr      x15, [sp, #0x80]
    ldr      x12, [sp, #0x28]
    cbz      x12, .Lhalf_824
    eor      x9, x12, x11
    lsr      x9, x9, #0x20
    cbnz     x9, .Lhalf_824
    umaddl   x9, w24, w29, x11
    cmp      x9, x12
    b.ls     .Lhalf_824
    ldr      x9, [sp, #0x78]
    ldr      x10, [sp, #0x88]
    umaddl   x9, w9, w10, x12
    orr      w10, w8, #0x800
    cmp      x9, x11
    csel     w8, w10, w8, hi
    b        .Lhalf_824
.Lhalf_7ec:
    orr      w10, w10, #0x10
.Lhalf_7f0:
    ldur     w8, [x21, #-0x68]
    add      w8, w8, #1
    stur     w8, [x21, #-0x68]
    stur     w10, [x21, #-0x64]
.Lhalf_800:
    add      sp, sp, #0x1f0
    ldp      x20, x19, [sp, #0x50]
    ldp      x22, x21, [sp, #0x40]
    ldp      x24, x23, [sp, #0x30]
    ldp      x26, x25, [sp, #0x20]
    ldp      x28, x27, [sp, #0x10]
    ldp      x29, x30, [sp], #0x60
    ret
.Lhalf_820:
    ldr      x15, [sp, #0x80]
.Lhalf_824:
    dmb      ish
    ldr      w11, [x28, #0x148]
    ldr      w12, [x28, #0x14c]
    ldr      w10, [x28, #0x150]
    ldr      w9, [x28, #0x154]
    ldr      wzr, [x28, #0x158]
    orr      x11, x11, x12, lsl #32
    cmp      x27, x11
    b.ne     .Lhalf_9a4
    cmp      w29, w10
    b.ne     .Lhalf_9a4
    cmp      w24, w9
    b.ne     .Lhalf_9a4
    ldr      w11, [x28, #0x130]
    ldr      w12, [x28, #0x134]
    ldr      w10, [x28, #0x138]
    ldr      w9, [x28, #0x13c]
    ldr      wzr, [x28, #0x140]
    orr      x11, x11, x12, lsl #32
    ldr      x12, [sp, #0x70]
    cmp      x12, x11
    b.ne     .Lhalf_9a4
    ldr      x11, [sp, #0x88]
    cmp      w11, w10
    b.ne     .Lhalf_9a4
    ldr      x10, [sp, #0x78]
    cmp      w10, w9
    b.ne     .Lhalf_9a4
    mov      w10, #0x7a0
    movk     w10, #0x29, lsl #16
    ldr      w9, [x10, #8]
    ldr      w10, [x10, #0xc]
    orr      x9, x9, x10, lsl #32
    ldr      x10, [sp, #0x20]
    cmp      x9, x10
    b.ne     .Lhalf_9a4
    mov      w10, #0x7a0
    movk     w10, #0x29, lsl #16
    ldr      w9, [x10]
    ldr      w10, [x10, #4]
    orr      x9, x9, x10, lsl #32
    ldr      x10, [sp, #0x18]
    cmp      x9, x10
    b.ne     .Lhalf_9a4
    mov      w9, #0xd3d4
    movk     w9, #0x22, lsl #16
    ldr      w9, [x9]
    ldr      w10, [sp, #0x14]
    cmp      w9, w10
    b.ne     .Lhalf_9a4
    mov      w9, #0xbd10
    movk     w9, #0xe193, lsl #16
    ldr      w9, [x9]
    ldr      w10, [sp, #0x10]
    cmp      w9, w10
    b.ne     .Lhalf_9a4
    mov      w9, #0xf250
    movk     w9, #0x16, lsl #16
    ldr      w9, [x9]
    cmp      w9, #3
    b.ne     .Lhalf_9a4
    ldr      w9, [x28]
    ldr      w10, [sp, #0xc]
    cmp      w9, w10
    b.ne     .Lhalf_9a4
    ldr      w9, [x28, #4]
    ldr      w10, [sp, #8]
    cmp      w9, w10
    b.ne     .Lhalf_9a4
    ldr      w9, [x20]
    ldr      w10, [x20, #4]
    orr      x9, x9, x10, lsl #32
    cmp      x9, x15
    b.ne     .Lhalf_9a4
    ldr      w9, [x20, #8]
    ldr      w10, [x20, #0xc]
    orr      x9, x9, x10, lsl #32
    cmp      x9, x23
    b.ne     .Lhalf_9a4
    ldr      w9, [x20, #0x20]
    cmp      w9, #3
    b.ne     .Lhalf_9a4
    cmn      w25, #1
    b.eq     .Lhalf_980
    ldur     w9, [x23, #-0x40]
    cmp      w9, w25
    b.ne     .Lhalf_9a4
.Lhalf_980:
    ldur     w9, [x21, #-0x78]
    cmp      w9, #1
    b.ne     .Lhalf_9a4
    ldur     w9, [x21, #-0x74]
    cmp      w9, #1
    b.ne     .Lhalf_9a4
    cbz      w8, .Lhalf_ac0
    mov      w9, wzr
    b        .Lhalf_b08
.Lhalf_9a4:
    ldr      w16, [sp, #0x6c]
    mov      w9, wzr
    orr      w8, w8, #0x1000
.Lhalf_9b0:
    ldp      x18, x17, [sp, #0x58]
    mov      w11, #0x140
    add      x12, sp, #0xb0
    mov      x10, xzr
    add      x14, x12, #0xc
    add      x12, x12, #0x90
    umaddl   x11, w17, w11, x21
    cmp      w17, #3
    add      x13, x11, #0xc
    add      x11, x11, #0x90
    csel     x13, x13, x14, lo
    csel     x11, x11, x12, lo
    str      w9, [x13]
.Lhalf_9e4:
    ldr      w12, [x19, x10]
    str      w12, [x11, x10]
    add      x10, x10, #4
    cmp      x10, #0x40
    b.ne     .Lhalf_9e4
    mov      w10, #0x140
    cmp      w17, #3
    mov      w14, #3
    umaddl   x11, w17, w10, x21
    add      x10, sp, #0xb0
    add      x12, x10, #0x40
    add      x13, x11, #0x40
    csel     x12, x13, x12, lo
    add      x13, x10, #0x48
    str      x15, [x12]
    add      x12, x11, #0x48
    add      x15, x11, #0x20
    csel     x12, x12, x13, lo
    add      x13, x10, #0x20
    csel     x13, x15, x13, lo
    str      x23, [x12]
    add      x12, x10, #0x24
    add      x15, x11, #0x24
    add      x11, x11, #8
    str      w25, [x13]
    add      x13, x10, #8
    csel     x12, x15, x12, lo
    csel     x11, x11, x13, lo
    str      w14, [x12]
    str      w8, [x11]
    tbnz     w9, #0, .Lhalf_a88
    mov      w9, #0x140
    ldur     w11, [x21, #-0x68]
    add      x10, x10, #0xc
    umaddl   x9, w17, w9, x21
    cmp      w17, #3
    add      w11, w11, #1
    stur     w11, [x21, #-0x68]
    add      x9, x9, #0xc
    csel     x9, x9, x10, lo
    str      wzr, [x9]
.Lhalf_a88:
    stur     w8, [x21, #-0x64]
    cmp      w17, #2
    dmb      ish
    str      w16, [x18]
    dmb      ish
    b.hi     .Lhalf_ab0
    add      w8, w17, #1
    stur     w16, [x21, #-0x60]
    stur     w8, [x21, #-0x5c]
    b        .Lhalf_800
.Lhalf_ab0:
    ldur     w8, [x21, #-0x58]
    add      w8, w8, #1
    stur     w8, [x21, #-0x58]
    b        .Lhalf_800
.Lhalf_ac0:
    ldr      x9, [x19]
    mov      w10, #0x6800
    adrp     x12, og60_half_entry
    movk     w10, #0x25, lsl #16
    mov      w11, #0xa00
    ldr      d0, [x12, #0xcb0]
    ldr      x12, [x19, #0x20]
    movk     w11, #1, lsl #16
    add      x9, x9, x10
    stp      x9, x11, [x19]
    add      x9, x12, x10
    str      d0, [x19, #0x10]
    stp      x9, x11, [x19, #0x20]
    str      d0, [x19, #0x30]
    ldur     w9, [x21, #-0x6c]
    add      w9, w9, #1
    stur     w9, [x21, #-0x6c]
    mov      w9, #1
.Lhalf_b08:
    ldr      w16, [sp, #0x6c]
    ldr      x15, [sp, #0x80]
    b        .Lhalf_9b0
synchronize_timing_shadow:
    ldr      x9, [x0]
    ldp      w11, w12, [x0, #8]
    lsr      x10, x9, #0x38
    and      x9, x9, #0xffffffffffffff
    cmp      x10, #0x12
    csel     x10, x9, xzr, eq
    mov      w9, #-1
    str      w9, [x2]
    cbz      x10, .Lhalf_b98
    ldr      w9, [x0, #8]
    mov      x8, x0
    cbz      w9, .Lhalf_b98
    subs     x13, x1, x10
    mov      w0, wzr
    b.lo     .Lhalf_ba8
    eor      x14, x10, x1
    lsr      x14, x14, #0x20
    cbnz     x14, .Lhalf_ba8
    ldr      w8, [x8, #0xc]
    mov      w14, #0xd400
    movk     w14, #0x16f, lsl #16
    cmp      w8, w14
    b.lo     .Lhalf_ba8
    umull    x11, w12, w11
    and      x10, x10, #0xffffffff
    eor      x10, x10, #0xffffffff
    cmp      x11, x10
    b.hi     .Lhalf_ba8
    udiv     x10, x13, x8
    msub     x8, x10, x8, x13
    cmp      x8, #0
    ccmp     x10, x9, #2, eq
    b.lo     .Lhalf_ba0
.Lhalf_b98:
    mov      w0, wzr
    ret
.Lhalf_ba0:
    mov      w0, #1
    str      w10, [x2]
.Lhalf_ba8:
    ret
    .zero 4
    .word 68096  // Target line duration
    .word 140    // Final timing index
