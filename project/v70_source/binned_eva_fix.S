// EVA RawPost adaptation, regular entry and geometry probes.
.arch armv8-a+simd
.section .binned_eva_fix,"ax"
s16_eva_geometry_redirect:
    b binned_eva_geometry_live
    mov      w8, #0x414f
    stp      x22, x21, [sp, #0x20]
    nop
    adr      x22, binned_eva_fix_status
    movk     w8, #0x4556, lsl #16
    str      x30, [sp, #0x10]
    add      w9, w8, #0x509
    stp      x20, x19, [sp, #0x30]
    mov      x19, x3
    str      w9, [x22]
    mov      w9, #0x3602
    mov      x20, x2
    movk     w9, #0x5331, lsl #16
    mov      x21, x1
    str      w9, [x22, #4]
    adrp     x9, binned_eva_fix_binding_007ef000
    add      x9, x9, #0x208
    str      w0, [x22, #0x20]
.L_04c:
    ldxr     w10, [x9]
    add      w10, w10, #1
    stxr     w11, w10, [x9]
    cbnz     w11, .L_04c
    sub      w9, w0, #3
    cmn      w9, #3
    b.hi     .L_098
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x224
    str      wzr, [x8, #4]
    str      wzr, [x8]
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x218
.L_080:
    ldxr     w9, [x8]
    add      w9, w9, #1
    stxr     w10, w9, [x8]
    cbnz     w10, .L_080
.L_090:
    mov      x0, xzr
    b        .L_1c8
.L_098:
    adrp     x9, binned_eva_fix_binding_007ef000
    add      x9, x9, #0x20c
    cmp      w0, #1
    add      x10, x9, #4
    csel     x9, x9, x10, eq
.L_0ac:
    ldxr     w10, [x9]
    add      w10, w10, #1
    stxr     w11, w10, [x9]
    cbnz     w11, .L_0ac
    mov      w9, #0xf000
    movk     w9, #0x7e, lsl #16
    ldr      w10, [x9]
    cmp      w10, w8
    b.ne     .L_190
    ldr      w8, [x9, #4]
    cmp      w8, #1
    b.ne     .L_190
    ldr      x8, [x9, #0x20]
    cbz      x8, .L_208
    blr      x8
    cbz      w0, .L_1dc
    mov      w8, #0xbd10
    movk     w8, #0xe193, lsl #16
    ldr      w8, [x8]
    cmp      w8, #0x10
    b.ne     .L_1dc
    cbz      x21, .L_23c
    ldr      x8, [x21]
    adrp     x9, binned_eva_fix_binding_007ef000
    add      x9, x9, #0x238
    str      x21, [x9]
    str      x8, [x9, #8]
    cbz      x8, .L_270
    ldr      w9, [x8, #0x460]
    adrp     x10, binned_eva_fix_binding_007ef000
    cmp      w9, #0x36
    str      w9, [x10, #0x22c]
    b.ne     .L_2a4
    ldr      w8, [x8, #0x4a0]
    adrp     x9, binned_eva_fix_binding_007ef000
    cmp      w8, #1
    str      w8, [x9, #0x230]
    b.ne     .L_2d4
    cbz      x20, .L_310
    cbz      x19, .L_310
    tst      x19, #0xf
    b.eq     .L_34c
.L_154:
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x224
    mov      w9, #6
    mov      w10, #2
    mov      x0, #2
    str      w9, [x8, #4]
    str      w10, [x8]
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x21c
    movk     x0, #6, lsl #32
.L_17c:
    ldxr     w9, [x8]
    add      w9, w9, #1
    stxr     w10, w9, [x8]
    cbnz     w10, .L_17c
    b        .L_1c8
.L_190:
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x224
    mov      w9, #1
    mov      w10, #2
    str      w9, [x8, #4]
    str      w10, [x8]
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x21c
.L_1b0:
    ldxr     w9, [x8]
    add      w9, w9, #1
    stxr     w10, w9, [x8]
    cbnz     w10, .L_1b0
.L_1c0:
    mov      x0, #2
    movk     x0, #1, lsl #32
.L_1c8:
    ldp      x20, x19, [sp, #0x30]
    ldr      x30, [sp, #0x10]
    ldp      x22, x21, [sp, #0x20]
    add      sp, sp, #0x40
    ret
.L_1dc:
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x224
    str      wzr, [x8, #4]
    str      wzr, [x8]
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x218
.L_1f4:
    ldxr     w9, [x8]
    add      w9, w9, #1
    stxr     w10, w9, [x8]
    cbnz     w10, .L_1f4
    b        .L_090
.L_208:
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x224
    mov      w9, #1
    mov      w10, #2
    str      w9, [x8, #4]
    str      w10, [x8]
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x21c
.L_228:
    ldxr     w9, [x8]
    add      w9, w9, #1
    stxr     w10, w9, [x8]
    cbnz     w10, .L_228
    b        .L_1c0
.L_23c:
    mov      w8, #2
    adrp     x9, binned_eva_fix_binding_007ef000
    add      x9, x9, #0x224
    str      w8, [x9, #4]
    mov      x0, #0x200000002
    str      w8, [x9]
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x21c
.L_25c:
    ldxr     w9, [x8]
    add      w9, w9, #1
    stxr     w10, w9, [x8]
    cbnz     w10, .L_25c
    b        .L_1c8
.L_270:
    mov      w8, #2
    adrp     x9, binned_eva_fix_binding_007ef000
    add      x9, x9, #0x224
    str      w8, [x9, #4]
    mov      x0, #0x200000002
    str      w8, [x9]
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x21c
.L_290:
    ldxr     w9, [x8]
    add      w9, w9, #1
    stxr     w10, w9, [x8]
    cbnz     w10, .L_290
    b        .L_1c8
.L_2a4:
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x224
    mov      x0, xzr
    str      wzr, [x8, #4]
    str      wzr, [x8]
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x218
.L_2c0:
    ldxr     w9, [x8]
    add      w9, w9, #1
    stxr     w10, w9, [x8]
    cbnz     w10, .L_2c0
    b        .L_1c8
.L_2d4:
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x224
    mov      w9, #4
    mov      w10, #2
    mov      x0, #2
    str      w9, [x8, #4]
    str      w10, [x8]
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x21c
    movk     x0, #4, lsl #32
.L_2fc:
    ldxr     w9, [x8]
    add      w9, w9, #1
    stxr     w10, w9, [x8]
    cbnz     w10, .L_2fc
    b        .L_1c8
.L_310:
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x224
    mov      w9, #3
    mov      w10, #2
    mov      x0, #2
    str      w9, [x8, #4]
    str      w10, [x8]
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x21c
    movk     x0, #3, lsl #32
.L_338:
    ldxr     w9, [x8]
    add      w9, w9, #1
    stxr     w10, w9, [x8]
    cbnz     w10, .L_338
    b        .L_1c8
.L_34c:
    cmn      x20, #0x11
    b.hi     .L_154
    cmn      x19, #0x11
    b.hi     .L_154
    add      x8, x20, #0x10
    cmp      x8, x19
    b.ls     .L_374
    add      x8, x19, #0x10
    cmp      x8, x20
    b.hi     .L_154
.L_374:
    mov      x8, xzr
    mov      x9, sp
.L_37c:
    ldrh     w10, [x20, x8]
    add      x11, x22, x8
    strh     w10, [x9, x8]
    add      x8, x8, #2
    cmp      x8, #0x10
    strh     w10, [x11, #0x48]
    b.ne     .L_37c
    mov      x9, xzr
    nop
    adr      x10, binned_eva_fix_binding_007ea458
    mov      x11, sp
    adrp     x8, binned_eva_fix_binding_007ef000
    add      x8, x8, #0x21c
.L_3b0:
    ldrh     w12, [x11, x9]
    ldrh     w13, [x10, x9]
    cmp      w12, w13
    b.ne     .L_414
    add      x9, x9, #2
    cmp      x9, #0x10
    b.ne     .L_3b0
    mov      w9, #0x2ac
    mov      x8, xzr
    mov      w10, #0x2a8
    strh     w9, [sp, #2]
    mov      x9, sp
    strh     w10, [sp, #6]
.L_3e4:
    ldrh     w10, [x9, x8]
    add      x11, x22, x8
    strh     w10, [x19, x8]
    add      x8, x8, #2
    cmp      x8, #0x10
    strh     w10, [x11, #0x58]
    b.ne     .L_3e4
    mov      w10, wzr
    add      x8, x22, #0x14
    mov      w9, #1
    mov      w0, #1
    b        .L_424
.L_414:
    mov      x0, #2
    mov      w9, #2
    mov      w10, #5
    movk     x0, #5, lsl #32
.L_424:
    adrp     x11, binned_eva_fix_binding_007ef000
    add      x11, x11, #0x224
    str      w10, [x11, #4]
    str      w9, [x11]
.L_434:
    ldxr     w9, [x8]
    add      w9, w9, #1
    stxr     w10, w9, [x8]
    cbnz     w10, .L_434
    b        .L_1c8
s16_eva_geometry_prepare:
    str      x30, [sp, #-0x10]!
    bl       s16_eva_geometry_redirect
    ldr      x30, [sp], #0x10
    ret
binned_eva_fix_binding_007ea458:
    .word 0x043c0808
    .word 0x04380800
    .word 0x00000000
    .word 0x02600480
    .org 0x470
s16_rawpost_callback:
    .incbin "eva-rawpost-native.bin", 0x0, 4
    .incbin "eva-rawpost-native.bin", 0x4, 4
    .incbin "eva-rawpost-native.bin", 0x8, 4
    .incbin "eva-rawpost-native.bin", 0xc, 4
    .incbin "eva-rawpost-native.bin", 0x10, 4
    .incbin "eva-rawpost-native.bin", 0x14, 4
    mov      x21, #0xe000
    movk     x21, #0x2e, lsl #16
    .incbin "eva-rawpost-native.bin", 0x1c, 4
    .incbin "eva-rawpost-native.bin", 0x20, 4
    mov      x16, #0x1a40
    movk     x16, #0xe154, lsl #16
    blr      x16
    .incbin "eva-rawpost-native.bin", 0x28, 4
    mov      x16, #0x1a60
    movk     x16, #0xe154, lsl #16
    blr      x16
    sub      sp, sp, #0xa0
    stp      x0, x1, [sp]
    stp      x2, x3, [sp, #0x10]
    stp      x4, x5, [sp, #0x20]
    stp      x6, x7, [sp, #0x30]
    stp      x8, x9, [sp, #0x40]
    stp      x10, x11, [sp, #0x50]
    stp      x12, x13, [sp, #0x60]
    stp      x14, x15, [sp, #0x70]
    stp      x16, x17, [sp, #0x80]
    stp      x18, x30, [sp, #0x90]
    mov      x1, x19
    bl       s16_group_record
    ldp      x0, x1, [sp]
    ldp      x2, x3, [sp, #0x10]
    ldp      x4, x5, [sp, #0x20]
    ldp      x6, x7, [sp, #0x30]
    ldp      x8, x9, [sp, #0x40]
    ldp      x10, x11, [sp, #0x50]
    ldp      x12, x13, [sp, #0x60]
    ldp      x14, x15, [sp, #0x70]
    ldp      x16, x17, [sp, #0x80]
    ldp      x18, x30, [sp, #0x90]
    add      sp, sp, #0xa0
    cmp      x19, #2
    .incbin "eva-rawpost-native.bin", 0x34, 4
    b.eq     .L_594
    .incbin "eva-rawpost-native.bin", 0x3c, 4
    .incbin "eva-rawpost-native.bin", 0x40, 4
    b.eq     .L_5dc
    .incbin "eva-rawpost-native.bin", 0x48, 4
    .incbin "eva-rawpost-native.bin", 0x4c, 4
    b.eq     .L_5f8
.L_538:
    .incbin "eva-rawpost-native.bin", 0x54, 4
    .incbin "eva-rawpost-native.bin", 0x58, 4
    .incbin "eva-rawpost-native.bin", 0x5c, 4
    .incbin "eva-rawpost-native.bin", 0x60, 4
    .incbin "eva-rawpost-native.bin", 0x64, 4
    .incbin "eva-rawpost-native.bin", 0x68, 4
.L_550:
    .incbin "eva-rawpost-native.bin", 0x6c, 4
    .incbin "eva-rawpost-native.bin", 0x70, 4
    .incbin "eva-rawpost-native.bin", 0x74, 4
    .incbin "eva-rawpost-native.bin", 0x78, 4
.L_560:
    .incbin "eva-rawpost-native.bin", 0x7c, 4
    mov      x16, #0x1a80
    movk     x16, #0xe154, lsl #16
    blr      x16
    mov      x0, #0x9000
    movk     x0, #0x1e, lsl #16
    .incbin "eva-rawpost-native.bin", 0x88, 4
    .incbin "eva-rawpost-native.bin", 0x8c, 4
    .incbin "eva-rawpost-native.bin", 0x90, 4
    .incbin "eva-rawpost-native.bin", 0x94, 4
    .incbin "eva-rawpost-native.bin", 0x98, 4
    .incbin "eva-rawpost-native.bin", 0x9c, 4
    .incbin "eva-rawpost-native.bin", 0xa0, 4
.L_594:
    .incbin "eva-rawpost-native.bin", 0xa4, 4
    mov      x16, #0x2530
    movk     x16, #0xe14d, lsl #16
    blr      x16
    .incbin "eva-rawpost-native.bin", 0xac, 4
    mov      x16, #0x2530
    movk     x16, #0xe14d, lsl #16
    blr      x16
    .incbin "eva-rawpost-native.bin", 0xb4, 4
    mov      x16, #0x2530
    movk     x16, #0xe14d, lsl #16
    blr      x16
    mov      x0, #0x9000
    movk     x0, #0x1e, lsl #16
    .incbin "eva-rawpost-native.bin", 0xc0, 4
    .incbin "eva-rawpost-native.bin", 0xc4, 4
    .incbin "eva-rawpost-native.bin", 0xc8, 4
    b        .L_538
.L_5dc:
    .incbin "eva-rawpost-native.bin", 0xd0, 4
    mov      x16, #0x2530
    movk     x16, #0xe14d, lsl #16
    blr      x16
    .incbin "eva-rawpost-native.bin", 0xd8, 4
    .incbin "eva-rawpost-native.bin", 0xdc, 4
    b.ne     .L_538
.L_5f8:
    .incbin "eva-rawpost-native.bin", 0xe4, 4
    mov      x16, #0x2530
    movk     x16, #0xe14d, lsl #16
    blr      x16
    .incbin "eva-rawpost-native.bin", 0xec, 4
    mov      x16, #0x2530
    movk     x16, #0xe14d, lsl #16
    blr      x16
    b        .L_538
s16_group_record:
    mov      w8, #0xf420
    sub      x10, x1, #3
    movk     w8, #0x7e, lsl #16
    cmn      x10, #2
    sub      x9, x8, #0x1c
    ldar     w9, [x9]
    b.lo     .L_6b0
    cbz      w9, .L_6b0
    ldur     w9, [x8, #-0x18]
    cmp      w9, #7
    b.hi     .L_6a8
    sub      x11, x8, #0x18
    ldxr     w10, [x11]
    cmp      w10, w9
    b.ne     .L_6a4
    add      x10, x9, #1
    stxr     w12, w10, [x11]
    cbnz     w12, .L_6a8
    mov      w11, #0x18
    umaddl   x9, w9, w11, x8
    mov      w11, #0xedd8
    movk     w11, #0x2e, lsl #16
    str      w1, [x9, #4]
    str      w0, [x9, #8]
    ldr      w12, [x11]
    str      w12, [x9, #0xc]
    ldr      w11, [x11, #0x54]
    str      w11, [x9, #0x10]
    ldur     w11, [x8, #-0x5c]
    ldur     w8, [x8, #-0x58]
    orr      w8, w11, w8, lsl #16
    str      w8, [x9, #0x14]
    stlr     w10, [x9]
    ret
.L_6a4:
    clrex
.L_6a8:
    mov      w9, #1
    stur     w9, [x8, #-0x10]
.L_6b0:
    ret
s16_group_install:
    mov      w8, #0xf418
    mov      w9, #0x4f33
    mov      w10, #0xe210
    movk     w8, #0x7e, lsl #16
    movk     w9, #0x4752, lsl #16
    mov      w11, #0xaea8
    stur     w9, [x8, #-0x18]
    mov      x12, xzr
    movk     w10, #0xe155, lsl #16
    ldur     w9, [x8, #-4]
    movk     w11, #0x2e, lsl #16
    add      w9, w9, #1
    stur     w9, [x8, #-4]
    nop
    adr      x9, s16_rawpost_callback
.L_6f0:
    cmp      x12, #2
    b.eq     .L_734
    orr      x13, x11, x12, lsl #4
    add      x12, x12, #1
    ldar     x14, [x13]
    ldr      x13, [x13, #8]
    cmp      x13, x12
    b.ne     .L_79c
    cmp      x14, x10
    mov      x12, x13
    b.eq     .L_6f0
    cmp      x14, x9
    mov      x12, x13
    b.eq     .L_6f0
    b        .L_79c
.L_72c:
    stlxr    w13, x9, [x11]
    cbz      w13, .L_750
.L_734:
    ldxr     x12, [x11]
    cmp      x12, x10
    b.eq     .L_72c
    mov      w13, wzr
    clrex
    tbz      w13, #0, .L_758
    b        .L_76c
.L_750:
    mov      w13, #1
    tbnz     w13, #0, .L_76c
.L_758:
    cmp      x12, x9
    b.ne     .L_79c
    b        .L_76c
.L_764:
    stlxr    w14, x9, [x13]
    cbz      w14, .L_78c
.L_76c:
    add      x13, x11, #0x10
    ldxr     x12, [x13]
    cmp      x12, x10
    b.eq     .L_764
    mov      w10, wzr
    clrex
    tbz      w10, #0, .L_794
    b        .L_7ac
.L_78c:
    mov      w10, #1
    tbnz     w10, #0, .L_7ac
.L_794:
    cmp      x12, x9
    b.eq     .L_7ac
.L_79c:
    ldr      w9, [x8]
    add      w9, w9, #1
    str      w9, [x8]
    b        s16_group_stop
.L_7ac:
    mov      w9, #3
    sub      x10, x8, #0x14
    mov      w11, #1
    str      w9, [x8, #4]
    stlr     w11, [x10]
    ret
state_format:
    .asciz "G3S %x %x %x %x %x %x"
event_format:
    .asciz "G3R %x %x %x %x %x %x %x"
    .org 0x800
s16_pipeline_probe:
    cbz      x1, .L_c50
    sub      sp, sp, #0x100
    sub      w8, w0, #3
    stp      x22, x21, [sp, #0xe0]
    mov      w21, w0
    cmn      w8, #2
    stp      x29, x30, [sp, #0xa0]
    stp      x28, x27, [sp, #0xb0]
    stp      x26, x25, [sp, #0xc0]
    stp      x24, x23, [sp, #0xd0]
    stp      x20, x19, [sp, #0xf0]
    b.lo     .L_c34
    mov      w27, #0xf3cc
    mov      w9, #0x414f
    movk     w27, #0x7e, lsl #16
    movk     w9, #0x4556, lsl #16
    sub      x8, x27, #0x3cc
    ldr      w8, [x8]
    cmp      w8, w9
    b.ne     .L_c34
    sub      x8, x27, #0x3c8
    ldr      w8, [x8]
    cmp      w8, #1
    b.ne     .L_c34
    mov      w8, #0x1f08
    movk     w8, #0x7f, lsl #16
    ldr      w8, [x8]
    cmp      w8, #4
    b.ne     .L_c34
    mov      w8, #0xd3d4
    movk     w8, #0x22, lsl #16
    ldr      w8, [x8]
    cmp      w8, #0x36
    b.ne     .L_c34
    mov      w8, #0x9550
    movk     w8, #0x28, lsl #16
    ldr      w8, [x8]
    cmp      w8, #0x10
    b.ne     .L_c34
    sub      x8, x27, #0x350
    ldr      w8, [x8]
    cmp      w8, #3
    b.ne     .L_c34
    sub      x8, x27, #0x3ac
    ldr      x8, [x8]
    cbz      x8, .L_c34
    mov      x20, x1
    blr      x8
    cbz      w0, .L_c34
    cmp      w21, #1
    mov      x8, #-4
    mov      x9, #-8
    csel     x8, x9, x8, eq
    sub      x10, x27, #4
    ldr      w9, [x27, x8]
    sub      x8, x27, #8
    csel     x8, x8, x10, eq
    cmp      w9, #2
    b.hi     .L_c34
    ldxr     w10, [x8]
    cmp      w10, w9
    b.ne     .L_a74
    add      x9, x9, #1
    stxr     w10, w9, [x8]
    cbnz     w10, .L_c34
    orr      w9, w9, w21, lsl #8
    mov      w8, #0x4453
    cmp      w21, #1
    movk     w8, #0x5032, lsl #16
    stur     w8, [x27, #-0xc]
    str      w9, [sp, #0x30]
    str      w9, [x27, #8]
    b.ne     .L_928
    bl       s16_group_install
.L_928:
    mov      w25, #0xede0
    mov      w19, #0x4c30
    mov      w0, #0x41
    movk     w25, #0x2e, lsl #16
    movk     w19, #0xe14d, lsl #16
    ldr      w9, [x25, #0x3c]
    str      w9, [sp, #0x2c]
    ldr      w8, [x25, #0x44]
    str      w8, [sp, #0x28]
    stp      w9, w8, [sp, #0x94]
    ldr      w8, [x25, #0x48]
    str      w8, [sp, #0x20]
    str      w8, [sp, #0x9c]
    blr      x19
    mov      w8, #0x32a0
    str      w0, [sp, #0x24]
    mov      w0, #0x41
    movk     w8, #0xd24d, lsl #16
    ldr      w9, [x8, #4]
    ldr      w8, [x8]
    stp      w8, w9, [sp, #0x18]
    sub      x8, x19, #0x20
    blr      x8
    mov      x29, xzr
    mov      w21, wzr
    mov      w22, wzr
    add      x10, sp, #0x7c
    add      x24, sp, #0x34
    add      x26, sp, #0x4c
    add      x28, sp, #0x64
    mov      w19, #1
    add      x11, sp, #0x94
    str      w0, [sp, #0x14]
.L_9ac:
    cmp      x29, #5
    ldr      w0, [x25]
    str      wzr, [x24, x29, lsl #2]
    cinc     x8, x19, eq
    cmp      x29, #3
    str      w0, [x10, x29, lsl #2]
    csel     x8, xzr, x8, lo
    str      wzr, [x26, x29, lsl #2]
    ldr      w8, [x11, x8, lsl #2]
    str      wzr, [x28, x29, lsl #2]
    cmp      w8, #1
    b.ne     .L_a2c
    lsl      w8, w19, w29
    sub      w9, w0, #0x15
    cmn      w9, #8
    orr      w21, w21, w8
    b.hi     .L_9f8
    orr      w22, w22, w8
    b        .L_a2c
.L_9f8:
    mov      w8, #0x1300
    movk     w8, #0xd24d, lsl #16
    add      x23, x8, x0, lsl #8
    mov      w8, #0x4c30
    movk     w8, #0xe14d, lsl #16
    blr      x8
    str      w0, [x28, x29, lsl #2]
    add      x11, sp, #0x94
    add      x10, sp, #0x7c
    ldr      w8, [x23, #0xa4]
    str      w8, [x26, x29, lsl #2]
    ldr      w8, [x23, #0xa0]
    str      w8, [x24, x29, lsl #2]
.L_a2c:
    add      x29, x29, #1
    add      x25, x25, #4
    cmp      x29, #6
    b.ne     .L_9ac
    ldr      w8, [x27, #4]
    orr      w8, w8, w22
    str      w8, [x27, #4]
    mov      w8, #0x4302
    movk     w8, #0x5331, lsl #16
    ldur     w9, [x27, #-0xcc]
    add      w10, w8, #0x46
    cmp      w9, w10
    b.ne     .L_a7c
    ldur     w9, [x27, #-0xc8]
    cmp      w9, w8
    cset     w8, eq
    str      w8, [sp, #0x10]
    b        .L_a80
.L_a74:
    clrex
    b        .L_c34
.L_a7c:
    str      wzr, [sp, #0x10]
.L_a80:
    ldr      w19, [sp, #0x30]
    mov      w28, #0xb650
    nop
    adr      x2, h
    movk     w28, #0xe053, lsl #16
    mov      w0, #-0x39
    mov      w1, #1
    mov      w3, w19
    mov      w4, w20
    mov      w5, w21
    mov      w6, w22
    mov      w29, #1
    blr      x28
    ldp      w5, w4, [sp, #0x28]
    ldr      w6, [sp, #0x20]
    adrp     x2, s16_eva_geometry_redirect
    add      x2, x2, #0xc64
    mov      w0, #-0x39
    mov      w1, #1
    mov      w3, w19
    blr      x28
    ldp      w6, w5, [sp, #0x18]
    ldr      w4, [sp, #0x24]
    ldr      w7, [sp, #0x14]
    adrp     x2, s16_eva_geometry_redirect
    add      x2, x2, #0xc74
    mov      w0, #-0x39
    mov      w1, #1
    mov      w3, w19
    blr      x28
    ldr      w8, [x27]
    mov      x20, xzr
    add      x19, sp, #0x7c
    add      x25, sp, #0x4c
    adrp     x23, s16_eva_geometry_redirect
    add      x23, x23, #0xc94
    add      w8, w8, #3
    add      x26, sp, #0x34
    adrp     x24, s16_eva_geometry_redirect
    add      x24, x24, #0xc87
    str      w8, [x27]
.L_b24:
    lsl      w8, w29, w20
    tst      w8, w21
    b.eq     .L_b90
    ldr      w5, [x19, x20, lsl #2]
    tst      w8, w22
    b.eq     .L_b58
    ldr      w3, [sp, #0x30]
    mov      w0, #-0x39
    mov      w1, #1
    mov      x2, x24
    mov      w4, w20
    blr      x28
    b        .L_b84
.L_b58:
    add      x8, sp, #0x64
    ldr      w7, [x25, x20, lsl #2]
    ldr      w3, [sp, #0x30]
    ldr      w6, [x8, x20, lsl #2]
    ldr      w8, [x26, x20, lsl #2]
    mov      w0, #-0x39
    mov      w1, #1
    mov      x2, x23
    mov      w4, w20
    str      w8, [sp]
    blr      x28
.L_b84:
    ldr      w8, [x27]
    add      w8, w8, #1
    str      w8, [x27]
.L_b90:
    add      x20, x20, #1
    cmp      x20, #6
    b.ne     .L_b24
    ldur     w5, [x27, #-0xac]
    ldur     w6, [x27, #-0xa8]
    adrp     x2, s16_eva_geometry_redirect
    add      x2, x2, #0xcaa
    ldur     w7, [x27, #-0xa4]
    ldr      w19, [sp, #0x30]
    ldr      w4, [sp, #0x10]
    mov      w0, #-0x39
    mov      w1, #1
    mov      w3, w19
    blr      x28
    ldur     w4, [x27, #-0xa0]
    ldur     w5, [x27, #-0x9c]
    adrp     x2, s16_eva_geometry_redirect
    add      x2, x2, #0xcbd
    ldur     w6, [x27, #-0x98]
    ldur     w7, [x27, #-0x94]
    mov      w0, #-0x39
    mov      w1, #1
    mov      w3, w19
    blr      x28
    ldur     w4, [x27, #-0xc4]
    ldur     w5, [x27, #-0xc0]
    adrp     x2, s16_eva_geometry_redirect
    add      x2, x2, #0xcd0
    ldur     w6, [x27, #-0x8c]
    ldur     w7, [x27, #-0x7c]
    ldur     w8, [x27, #-0xbc]
    mov      w0, #-0x39
    mov      w1, #1
    mov      w3, w19
    str      w8, [sp]
    blr      x28
    ldr      w8, [x27]
    mov      w0, w19
    add      w8, w8, #3
    str      w8, [x27]
    bl       s16_group_dump
.L_c34:
    ldp      x20, x19, [sp, #0xf0]
    ldp      x22, x21, [sp, #0xe0]
    ldp      x24, x23, [sp, #0xd0]
    ldp      x26, x25, [sp, #0xc0]
    ldp      x28, x27, [sp, #0xb0]
    ldp      x29, x30, [sp, #0xa0]
    add      sp, sp, #0x100
.L_c50:
    ret
h:
    .asciz "P2H %x %x %x %x"
f:
    .asciz "P2F %x %x %x %x"
r:
    .asciz "P2R %x %x %x %x %x"
x:
    .asciz "P2X %x %x %x"
w:
    .asciz "P2W %x %x %x %x %x %x"
i:
    .asciz "P2I %x %x %x %x %x"
o:
    .asciz "P2O %x %x %x %x %x"
s:
    .asciz "P2S %x %x %x %x %x %x"
    .org 0xcf0
s16_group_stop:
    mov      w9, #0xe210
    mov      w8, #0xf404
    mov      w10, #0xaea8
    movk     w9, #0xe155, lsl #16
    movk     w8, #0x7e, lsl #16
    movk     w10, #0x2e, lsl #16
    nop
    adr      x11, s16_rawpost_callback
    stlr     wzr, [x8]
.L_d14:
    ldxr     x12, [x10]
    cmp      x12, x11
    b.ne     .L_d2c
    stlxr    w12, x9, [x10]
    cbnz     w12, .L_d14
    b        .L_d30
.L_d2c:
    clrex
.L_d30:
    add      x12, x10, #0x10
    ldxr     x13, [x12]
    cmp      x13, x11
    b.ne     .L_d4c
    stlxr    w13, x9, [x12]
    cbnz     w13, .L_d30
    b        .L_d50
.L_d4c:
    clrex
.L_d50:
    str      wzr, [x8, #0x18]
    ret
s16_group_dump:
    sub      sp, sp, #0x50
    stp      x22, x21, [sp, #0x30]
    mov      w22, #0xf40c
    mov      w9, #0x4f33
    str      x30, [sp, #0x10]
    movk     w22, #0x7e, lsl #16
    movk     w9, #0x4752, lsl #16
    stp      x24, x23, [sp, #0x20]
    stp      x20, x19, [sp, #0x40]
    ldur     w8, [x22, #-0xc]
    cmp      w8, w9
    b.ne     .L_e78
    ldr      w20, [x22]
    mov      w19, w0
    cmp      w0, #0x300
    b.ne     .L_dc8
    sub      x8, x22, #8
    ldar     w8, [x8]
    cbz      w8, .L_e78
    cmp      w20, #7
    b.hi     .L_e78
    mov      w8, #0x18
    add      w9, w20, #1
    umaddl   x8, w20, w8, x22
    add      x8, x8, #0x14
    ldar     w8, [x8]
    cmp      w8, w9
    b.ne     .L_e78
.L_dc8:
    ldur     w4, [x22, #-4]
    ldr      w5, [x22, #4]
    mov      w23, #0xb650
    ldr      w6, [x22, #8]
    ldr      w7, [x22, #0xc]
    movk     w23, #0xe053, lsl #16
    ldr      w8, [x22, #0x10]
    nop
    adr      x2, state_format
    mov      w0, #-0x39
    mov      w1, #1
    mov      w3, w19
    str      w8, [sp]
    blr      x23
    cmp      w20, #7
    b.hi     .L_e78
    mov      w8, #0x18
    adrp     x21, s16_eva_geometry_redirect
    add      x21, x21, #0x7da
    umaddl   x8, w20, w8, x22
    add      x20, x20, #1
    add      x24, x8, #0x20
.L_e20:
    sub      x8, x24, #0xc
    ldar     w8, [x8]
    cmp      x20, x8
    b.ne     .L_e78
    ldur     w5, [x24, #-8]
    ldur     w6, [x24, #-4]
    mov      w0, #-0x39
    ldr      w7, [x24]
    ldr      w8, [x24, #4]
    mov      w1, #1
    ldr      w9, [x24, #8]
    mov      x2, x21
    mov      w3, w19
    mov      w4, w20
    str      w8, [sp]
    str      w9, [sp, #8]
    blr      x23
    str      w20, [x22]
    add      x20, x20, #1
    add      x24, x24, #0x18
    cmp      x20, #9
    b.ne     .L_e20
.L_e78:
    ldp      x20, x19, [sp, #0x40]
    ldr      x30, [sp, #0x10]
    ldp      x22, x21, [sp, #0x30]
    ldp      x24, x23, [sp, #0x20]
    add      sp, sp, #0x50
    ret
s16_group_guard_entry:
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
    add      x16, sp, #0x320
    ldp      x16, x17, [x16]
    stp      x16, x17, [sp, #0x80]
    mov      w0, #0x300
    bl       s16_group_dump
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
    add      sp, sp, #0x330
    stp      x29, x30, [sp, #-0x20]!
    mov      x29, sp
    str      x19, [sp, #0x10]
    adrp     x19, binned_eva_fix_binding_0022d000
    ldr      w3, [x19, #0x3a0]
    cmp      w3, #1
    mov      x16, #0xb718
    movk     x16, #0xe060, lsl #16
    br       x16
