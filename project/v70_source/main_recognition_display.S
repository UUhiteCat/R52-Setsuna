// FW1.3.2 recognition display entry and ratio-aware projection.
// This file preserves the accepted calls between the stock DrawFrame adapter,
// recognition viewport, and the local panel monitor.
.arch armv8-a+simd

.section .rec_draw,"ax"
.global recognition_draw_entry
recognition_draw_entry:
    ldp      x16, x17, [sp], #0x10
    b        monitor_project_rectangle
native_draw_rectangle:
    stp      x29, x30, [sp, #-0x50]!
    mov      x29, sp
    ldp      w3, w4, [x1]
    cbz      w3, .Lrecognition_20
    ldr      x16, .Lrecognition_28
    br       x16
.Lrecognition_20:
    ldr      x16, .Lrecognition_30
    br       x16
.Lrecognition_28:
    .quad 0xe14b3960
.Lrecognition_30:
    .quad 0xe14b3964
og_draw_rectangle:
    cbz      x2, .Lrecognition_60
    sub      x8, x2, #1
    mov      x9, x0
.Lrecognition_44:
    ldrb     w10, [x1]
    strb     w10, [x9]
    cbz      x8, .Lrecognition_60
    add      x9, x9, #1
    add      x1, x1, #1
    sub      x8, x8, #1
    b        .Lrecognition_44
.Lrecognition_60:
    ret
.Lrecognition_64:
    sub      sp, sp, #0xc0
    str      x30, [sp, #0x90]
    stp      x22, x21, [sp, #0xa0]
    stp      x20, x19, [sp, #0xb0]
    mov      x19, x2
    mov      x20, x0
    mov      x21, x1
    cbz      x0, .Lrecognition_264
    cbz      x21, .Lrecognition_264
    sub      x8, x21, x3
    mov      x22, x3
    cmp      x8, #0x153
    b.le     .Lrecognition_e4
    cmp      x8, #0x154
    b.eq     .Lrecognition_f4
    cmp      x8, #0x640
    b.eq     .Lrecognition_b0
    cmp      x8, #0x16c
    b.ne     .Lrecognition_264
.Lrecognition_b0:
    add      x1, x22, #0x60
    mov      x0, x21
    bl       .Lrecognition_2bc
    cbnz     w0, .Lrecognition_264
    add      x1, x22, #0xa4
    mov      x0, x21
    bl       .Lrecognition_2bc
    cbnz     w0, .Lrecognition_f4
    add      x1, x22, #0x154
    mov      x0, x21
    bl       .Lrecognition_2bc
    cbnz     w0, .Lrecognition_f4
    b        .Lrecognition_264
.Lrecognition_e4:
    cmp      x8, #0x8c
    b.eq     .Lrecognition_f4
    cmp      x8, #0xa4
    b.ne     .Lrecognition_264
.Lrecognition_f4:
    ldr      w8, [x21]
    cmp      w8, #2, lsl #12
    b.ne     .Lrecognition_264
    ldr      w8, [x21, #4]
    mov      w9, #0x1558
    cmp      w8, w9
    b.ne     .Lrecognition_264
    ldr      w8, [x20, #0x60]
    cmp      w8, #2, lsl #12
    b.ne     .Lrecognition_264
    ldr      w8, [x20, #0x64]
    cmp      w8, w9
    b.ne     .Lrecognition_264
    ldr      w8, [x21, #0x10]
    cbz      w8, .Lrecognition_264
    cmp      w8, #2, lsl #12
    b.hi     .Lrecognition_264
    ldr      w9, [x21, #0x14]
    mov      w10, #-0x1559
    mov      w11, #-0x1558
    add      w10, w9, w10
    cmp      w10, w11
    b.lo     .Lrecognition_264
    ldr      w10, [x21, #8]
    mov      w11, #0x2000
    sub      w8, w11, w8
    cmp      w10, w8
    b.hi     .Lrecognition_264
    ldr      w8, [x21, #0xc]
    mov      w10, #0x1558
    sub      w9, w10, w9
    cmp      w8, w9
    b.hi     .Lrecognition_264
    bl       .Lrecognition_328
    tbz      w0, #0, .Lrecognition_264
    ldr      q0, [x21]
    ldr      x8, [x21, #0x10]
    mov      x0, x21
    str      q0, [sp, #0x70]
    str      x8, [sp, #0x80]
    bl       .Lrecognition_4bc
    mov      w8, #0x77b0
    str      w0, [sp, #0x7c]
    movk     w8, #0x2e, lsl #16
    ldr      w8, [x8]
    cmp      w8, #1
    b.ne     .Lrecognition_240
    ldr      w8, [x20, #0x30]
    cmp      w8, #0x400
    b.ne     .Lrecognition_240
    ldr      w8, [x20, #0x34]
    cmp      w8, #0x2aa
    b.ne     .Lrecognition_240
    ldr      w8, [x20, #0x38]
    cbnz     w8, .Lrecognition_240
    ldr      w8, [x20, #0x3c]
    cmp      w8, #0x47
    b.ne     .Lrecognition_240
    ldr      w8, [x20, #0x40]
    cmp      w8, #0x400
    b.ne     .Lrecognition_240
    ldr      w8, [x20, #0x44]
    cmp      w8, #0x21c
    b.ne     .Lrecognition_240
    ldr      w8, [x20]
    cmp      w8, #0x400
    b.ne     .Lrecognition_240
    ldr      w8, [x20, #4]
    cmp      w8, #0x2aa
    b.ne     .Lrecognition_240
    ldr      w8, [x20, #8]
    cbnz     w8, .Lrecognition_240
    ldr      w8, [x20, #0x10]
    cmp      w8, #0x400
    b.ne     .Lrecognition_240
    ldr      w8, [x20, #0xc]
    cmp      w8, #1
    b.eq     .Lrecognition_284
    cmp      w8, #0x47
    b.ne     .Lrecognition_240
    ldr      w8, [x20, #0x14]
    cmp      w8, #0x21c
    b.eq     .Lrecognition_290
.Lrecognition_240:
    add      x1, sp, #0x70
    mov      x0, x20
.Lrecognition_248:
    mov      x2, x19
    bl       native_draw_rectangle
    ldp      x20, x19, [sp, #0xb0]
    ldr      x30, [sp, #0x90]
    ldp      x22, x21, [sp, #0xa0]
    add      sp, sp, #0xc0
    ret
.Lrecognition_264:
    mov      x0, x20
    mov      x1, x21
    mov      x2, x19
    ldp      x20, x19, [sp, #0xb0]
    ldr      x30, [sp, #0x90]
    ldp      x22, x21, [sp, #0xa0]
    add      sp, sp, #0xc0
    b        native_draw_rectangle
.Lrecognition_284:
    ldr      w8, [x20, #0x14]
    cmp      w8, #0x2a8
    b.ne     .Lrecognition_240
.Lrecognition_290:
    add      x0, sp, #8
    mov      x1, x20
    mov      w2, #0x68
    bl       og_draw_rectangle
    mov      w8, #1
    mov      w9, #0x2a8
    add      x0, sp, #8
    add      x1, sp, #0x70
    str      w8, [sp, #0x44]
    str      w9, [sp, #0x4c]
    b        .Lrecognition_248
.Lrecognition_2bc:
    ldr      w8, [x0]
    ldr      w9, [x1]
    cmp      w8, w9
    b.ne     .Lrecognition_320
    ldr      w8, [x0, #4]
    ldr      w9, [x1, #4]
    cmp      w8, w9
    b.ne     .Lrecognition_320
    ldr      w8, [x0, #8]
    ldr      w9, [x1, #8]
    cmp      w8, w9
    b.ne     .Lrecognition_320
    ldr      w8, [x0, #0xc]
    ldr      w9, [x1, #0xc]
    cmp      w8, w9
    b.ne     .Lrecognition_320
    ldr      w8, [x0, #0x10]
    ldr      w9, [x1, #0x10]
    cmp      w8, w9
    b.ne     .Lrecognition_320
    ldr      w8, [x0, #0x14]
    ldr      w9, [x1, #0x14]
    cmp      w8, w9
    cset     w0, eq
    ret
.Lrecognition_320:
    mov      w0, wzr
    ret
.Lrecognition_328:
    mov      w8, #0x3008
    mov      w11, #0x4253
    movk     w8, #0x79, lsl #16
    movk     w11, #0x4f47, lsl #16
    ldr      w9, [x8]
    ldur     w10, [x8, #-8]
    cmp      w10, w11
    b.ne     .Lrecognition_3a8
    ldur     w10, [x8, #-4]
    mov      w0, wzr
    cmp      w10, #4
    b.ne     .Lrecognition_4b8
    cmp      w9, #4
    b.lo     .Lrecognition_4b8
    cmp      w9, #5
    b.hi     .Lrecognition_4b8
    mov      w10, #0xb450
    movk     w10, #0x2d, lsl #16
    ldr      w11, [x10, #8]
    cmp      w11, #2
    b.ne     .Lrecognition_3a8
    mov      w11, #0x7ddc
    mov      w12, #0x480
    movk     w11, #0x11, lsl #16
    movk     w12, #0x260, lsl #16
    ldr      w11, [x11]
    cmp      w11, w12
    b.ne     .Lrecognition_3a8
    mov      w11, #0x2ec8
    movk     w11, #0x28, lsl #16
    ldr      w11, [x11]
    cbz      w11, .Lrecognition_3b0
.Lrecognition_3a8:
    mov      w0, wzr
    ret
.Lrecognition_3b0:
    ldr      x11, [x10]
    cbz      x11, .Lrecognition_3a8
    mov      w13, #0x9550
    ldr      w12, [x11, #0x1fc]
    movk     w13, #0x28, lsl #16
    ldr      w14, [x13]
    ldr      w15, [x11, #0x198]
    cmp      w15, #1
    b.ne     .Lrecognition_3a8
    ldr      w15, [x11, #0x204]
    cmp      w15, #1
    b.ne     .Lrecognition_3a8
    ldr      w15, [x11, #0x1b4]
    cmp      w15, #0xc
    b.ne     .Lrecognition_3a8
    cmp      w12, #0x40
    b.eq     .Lrecognition_3fc
    cmp      w12, #0x36
    b.ne     .Lrecognition_3a8
.Lrecognition_3fc:
    mov      w0, #0xdbdc
    movk     w0, #0x2e, lsl #16
    ldr      w17, [x0, #4]
    ldr      w16, [x0, #0x20]
    ldr      w15, [x0, #0x28]
    ldr      w1, [x0]
    cmp      w1, #0x808
    b.ne     .Lrecognition_3a8
    ldr      w1, [x0, #0x1c]
    cmp      w1, #4
    b.ne     .Lrecognition_3a8
    ldr      w1, [x0, #0x24]
    cmp      w1, #0x800
    b.ne     .Lrecognition_3a8
    ldr      w1, [x0, #0x40]
    cmp      w1, #0x480
    b.ne     .Lrecognition_3a8
    ldr      w0, [x0, #0x44]
    cmp      w0, #0x260
    b.ne     .Lrecognition_3a8
    cmp      w14, #0x10
    mov      w0, wzr
    b.ne     .Lrecognition_4b8
    cmp      w17, #0x2ac
    b.ne     .Lrecognition_4b8
    cmp      w16, #2
    b.ne     .Lrecognition_4b8
    cmp      w15, #0x2a8
    b.ne     .Lrecognition_4b8
    ldr      x14, [x10]
    cmp      x11, x14
    b.ne     .Lrecognition_3a8
    ldr      w10, [x10, #8]
    cmp      w10, #2
    b.ne     .Lrecognition_3a8
    ldr      w10, [x13]
    cmp      w10, #0x10
    b.ne     .Lrecognition_3a8
    ldr      w10, [x11, #0x1fc]
    cmp      w10, w12
    b.ne     .Lrecognition_3a8
    ldr      w10, [x11, #0x204]
    cmp      w10, #1
    b.ne     .Lrecognition_3a8
    ldr      w8, [x8]
    cmp      w8, w9
    cset     w0, eq
.Lrecognition_4b8:
    ret
.Lrecognition_4bc:
    ldr      w9, [x0, #0xc]
    ldr      w10, [x0, #0x14]
    mov      w8, #0x300
    ldr      w11, [x0, #4]
    mov      w12, #0x130
    add      w9, w10, w9, lsl #1
    sub      w9, w9, w11
    cmp      w9, #0
    cneg     w12, w12, lt
    madd     w8, w9, w8, w12
    mov      w9, #0x1af3
    movk     w9, #0x6bca, lsl #16
    smull    x8, w8, w9
    lsr      x9, x8, #0x3f
    asr      x8, x8, #0x28
    add      w9, w8, w9
    sub      w8, w11, w10
    add      w9, w8, w9
    cmn      w9, #2
    b.ge     .Lrecognition_514
    mov      w0, wzr
    ret
.Lrecognition_514:
    cmn      w9, #1
    add      w10, w9, #2
    csinc    w9, w10, w9, lt
    asr      w9, w9, #1
    cmp      w9, w8
    csel     w0, w9, w8, lo
    ret
    .space 208

.section .rec_projection,"ax"
monitor_project_rectangle:
    sub      sp, sp, #0xc0
    stp      x30, x23, [sp, #0x90]
    stp      x22, x21, [sp, #0xa0]
    stp      x20, x19, [sp, #0xb0]
    mov      w8, #0x3018
    mov      x19, x2
    mov      x22, x1
    movk     w8, #0x79, lsl #16
    mov      x20, x0
    ldr      w21, [x8]
    cbz      x2, .Lrecognition_a04
    cbz      x22, .Lrecognition_a04
    cbz      x20, .Lrecognition_a04
    cbz      w21, .Lrecognition_a04
    bl       ogboot_monitor_camera_video
    cbz      w0, .Lrecognition_9d8
    ldr      w8, [x20]
    cmp      w8, #0x640
    b.eq     .Lrecognition_9f8
    cmp      w8, #0x400
    b.ne     .Lrecognition_a04
    ldr      w8, [x20, #4]
    cmp      w8, #0x2aa
    b.ne     .Lrecognition_a04
.Lrecognition_860:
    mov      x8, xzr
    add      x9, sp, #0x28
.Lrecognition_868:
    ldrb     w10, [x20, x8]
    strb     w10, [x9, x8]
    add      x8, x8, #1
    cmp      x8, #0x68
    b.ne     .Lrecognition_868
    add      x1, sp, #0x28
    mov      w0, w21
    add      x23, sp, #0x28
    bl       .Lrecognition_a7c
    add      x1, x23, #0x30
    mov      w0, w21
    bl       .Lrecognition_a7c
    add      x0, sp, #0x28
    mov      x1, x22
    mov      x2, x19
    mov      x3, x20
    bl       .Lrecognition_64
    cbz      w0, .Lrecognition_a48
    ldp      x1, x2, [sp, #0x30]
    mov      w20, w0
    add      x3, sp, #8
    mov      w0, w21
    bl       .Lrecognition_bd0
    tbz      w0, #0, .Lrecognition_a44
    ldr      w8, [x19, #8]
    cbnz     w8, .Lrecognition_8d8
    ldr      w8, [x19, #0xc]
    cbz      w8, .Lrecognition_a28
.Lrecognition_8d8:
    ldr      x21, [sp, #0x28]
    ldr      x22, [x19, #8]
    mov      x0, xzr
    mov      x1, x21
    bl       .Lrecognition_c84
    mov      w8, w0
    mov      w0, wzr
    tbz      w8, #0, .Lrecognition_a48
    cmp      w22, #1
    b.lt     .Lrecognition_a48
    lsr      x8, x22, #0x20
    cmp      w8, #1
    b.lt     .Lrecognition_a48
    ldr      x11, [x19]
    lsr      x10, x21, #0x20
    mov      w0, wzr
    sxtw     x9, w11
    add      x12, x8, x11, asr #32
    bic      w8, w11, w11, asr #31
    add      x9, x9, w22, uxtw
    cmp      x9, w21, sxtw
    csel     w9, w9, w21, lt
    cmp      x12, x21, asr #32
    csel     w12, w12, w10, lt
    subs     w9, w9, w8
    b.le     .Lrecognition_a48
    lsr      x11, x11, #0x20
    bic      w15, w11, w11, asr #31
    cmp      w15, w12
    b.ge     .Lrecognition_a48
    ldr      w13, [sp, #0xc]
    ldr      w14, [sp, #0x24]
    mov      w16, #-2
    ldr      w11, [sp, #0x14]
    ldr      w0, [sp, #0x1c]
    sub      w15, w15, w13
    sub      w12, w12, w13
    mul      w15, w15, w14
    mul      w12, w12, w14
    cmp      w15, #0
    cneg     w17, w16, ge
    cmp      w12, #0
    cneg     w1, w16, ge
    sdiv     w17, w11, w17
    sdiv     w1, w11, w1
    add      w15, w17, w15
    add      w12, w1, w12
    sdiv     w17, w15, w11
    sdiv     w15, w12, w11
    add      w12, w0, w17
    cmp      w15, w17
    add      w15, w15, w0
    b.ne     .Lrecognition_a68
    sub      w10, w10, w13
    mul      w10, w10, w14
    cmp      w10, #0
    cneg     w13, w16, ge
    sdiv     w13, w11, w13
    add      w10, w13, w10
    sdiv     w10, w10, w11
    cmp      w17, w10
    b.ne     .Lrecognition_a64
    sub      w12, w12, #1
    b        .Lrecognition_a68
.Lrecognition_9d8:
    mov      x0, x20
    mov      x1, x22
    mov      x2, x19
    ldp      x20, x19, [sp, #0xb0]
    ldp      x22, x21, [sp, #0xa0]
    ldp      x30, x23, [sp, #0x90]
    add      sp, sp, #0xc0
    b        native_draw_rectangle
.Lrecognition_9f8:
    ldr      w8, [x20, #4]
    cmp      w8, #0x4b0
    b.eq     .Lrecognition_860
.Lrecognition_a04:
    mov      x0, x20
    mov      x1, x22
    mov      x2, x19
    mov      x3, x20
    ldp      x20, x19, [sp, #0xb0]
    ldp      x22, x21, [sp, #0xa0]
    ldp      x30, x23, [sp, #0x90]
    add      sp, sp, #0xc0
    b        .Lrecognition_64
.Lrecognition_a28:
    ldr      x1, [x19]
    add      x0, sp, #8
    mov      x2, sp
    bl       .Lrecognition_ce0
    tbz      w0, #0, .Lrecognition_a5c
    ldr      d0, [sp]
    str      d0, [x19]
.Lrecognition_a44:
    mov      w0, w20
.Lrecognition_a48:
    ldp      x20, x19, [sp, #0xb0]
    ldp      x22, x21, [sp, #0xa0]
    ldp      x30, x23, [sp, #0x90]
    add      sp, sp, #0xc0
    ret
.Lrecognition_a5c:
    mov      w0, wzr
    b        .Lrecognition_a48
.Lrecognition_a64:
    add      w15, w15, #1
.Lrecognition_a68:
    stp      w8, w12, [x19]
    sub      w8, w15, w12
    mov      w0, w20
    stp      w9, w8, [x19, #8]
    b        .Lrecognition_a48
.Lrecognition_a7c:
    sub      w8, w0, #7
    cmn      w8, #6
    b.lo     .Lrecognition_bcc
    sub      sp, sp, #0x80
    stp      x29, x30, [sp, #0x20]
    stp      x28, x27, [sp, #0x30]
    stp      x26, x25, [sp, #0x40]
    stp      x24, x23, [sp, #0x50]
    stp      x22, x21, [sp, #0x60]
    stp      x20, x19, [sp, #0x70]
    ldr      w8, [x1]
    mov      w20, w0
    mov      x19, x1
    cmp      w8, #0x640
    b.eq     .Lrecognition_ae8
    cmp      w8, #0x400
    b.ne     .Lrecognition_bb0
    ldr      w8, [x19, #4]
    cmp      w8, #0x2aa
    b.ne     .Lrecognition_bb0
    ldr      w8, [x19, #8]
    cbnz     w8, .Lrecognition_bb0
    ldr      w8, [x19, #0x10]
    cmp      w8, #0x400
    b.ne     .Lrecognition_bb0
    mov      x8, xzr
    b        .Lrecognition_b28
.Lrecognition_ae8:
    ldr      w8, [x19, #4]
    cmp      w8, #0x4b0
    b.ne     .Lrecognition_bb0
    ldr      w8, [x19, #8]
    cmp      w8, #0x60
    b.eq     .Lrecognition_b18
    cbnz     w8, .Lrecognition_bb0
    ldr      w8, [x19, #0x10]
    cmp      w8, #0x640
    b.ne     .Lrecognition_bb0
    mov      w8, #1
    b        .Lrecognition_b28
.Lrecognition_b18:
    ldr      w8, [x19, #0x10]
    cmp      w8, #0x580
    b.ne     .Lrecognition_bb0
    mov      w8, #2
.Lrecognition_b28:
    ldp      x9, x10, [x19, #8]
    add      x8, x8, x8, lsl #1
    nop
    adr      x11, panel_geometry_offsets
    mov      x23, xzr
    add      x26, x11, x8, lsl #1
    nop
    adr      x11, panel_geometry_heights
    lsr      x24, x9, #0x20
    lsr      x25, x10, #0x20
    add      x27, x11, x8, lsl #1
    and      x28, x10, #0xffffffff
    and      x29, x9, #0xffffffff
.Lrecognition_b5c:
    ldrh     w8, [x27, x23]
    ldrh     w9, [x26, x23]
    mov      x3, sp
    mov      w0, w20
    orr      x21, x28, x8, lsl #32
    orr      x22, x29, x9, lsl #32
    mov      x1, x22
    mov      x2, x21
    bl       .Lrecognition_bd0
    tbz      w0, #0, .Lrecognition_b9c
    ldr      w8, [sp, #0x14]
    cmp      w8, w24
    b.ne     .Lrecognition_b9c
    ldr      w8, [sp, #0x1c]
    cmp      w8, w25
    b.eq     .Lrecognition_bac
.Lrecognition_b9c:
    add      x23, x23, #2
    cmp      x23, #6
    b.ne     .Lrecognition_b5c
    b        .Lrecognition_bb0
.Lrecognition_bac:
    stp      x22, x21, [x19, #8]
.Lrecognition_bb0:
    ldp      x20, x19, [sp, #0x70]
    ldp      x22, x21, [sp, #0x60]
    ldp      x24, x23, [sp, #0x50]
    ldp      x26, x25, [sp, #0x40]
    ldp      x28, x27, [sp, #0x30]
    ldp      x29, x30, [sp, #0x20]
    add      sp, sp, #0x80
.Lrecognition_bcc:
    ret
.Lrecognition_bd0:
    str      x30, [sp, #-0x30]!
    stp      x22, x21, [sp, #0x10]
    stp      x20, x19, [sp, #0x20]
    mov      w22, w0
    cmp      w0, #6
    mov      w0, wzr
    b.hi     .Lrecognition_c74
    mov      x19, x3
    cbz      x3, .Lrecognition_c74
    mov      x21, x1
    mov      x0, x1
    mov      x1, x2
    mov      x20, x2
    bl       .Lrecognition_c84
    tbz      w0, #0, .Lrecognition_c70
    lsr      x9, x20, #0x20
    lsr      x8, x21, #0x20
    cmp      w9, #2
    mov      w10, w9
    b.lt     .Lrecognition_c50
    nop
    adr      x10, stock_display_rows
    add      x10, x10, w22, uxtw #4
    ldrb     w11, [x10, #1]
    ldrb     w10, [x10]
    madd     w11, w11, w9, w10
    lsl      w10, w10, #1
    udiv     w12, w11, w10
    cmp      w10, w11
    mov      w10, #2
    lsl      w12, w12, #1
    csel     w10, w10, w12, hi
.Lrecognition_c50:
    subs     w9, w9, w10
    mov      w0, #1
    stp      x21, x20, [x19]
    cinc     w9, w9, lt
    stp      w20, w10, [x19, #0x18]
    add      w8, w8, w9, asr #1
    stp      w21, w8, [x19, #0x10]
    b        .Lrecognition_c74
.Lrecognition_c70:
    mov      w0, wzr
.Lrecognition_c74:
    ldp      x20, x19, [sp, #0x20]
    ldp      x22, x21, [sp, #0x10]
    ldr      x30, [sp], #0x30
    ret
.Lrecognition_c84:
    mov      x8, x0
    and      x9, x0, #0x8000000080000000
    mov      w0, wzr
    cbnz     x9, .Lrecognition_cdc
    cmp      w1, #1
    b.lt     .Lrecognition_cdc
    lsr      x9, x1, #0x20
    cmp      w9, #1
    b.lt     .Lrecognition_cdc
    cmp      w1, #8, lsl #12
    b.ge     .Lrecognition_cdc
    cmp      w9, #8, lsl #12
    b.ge     .Lrecognition_cdc
    mov      w10, #0x7fff
    sub      w10, w10, w1
    cmp      w10, w8
    b.lt     .Lrecognition_cdc
    lsr      x8, x8, #0x20
    mov      w10, #0x7fff
    sub      w9, w10, w9
    cmp      w9, w8
    cset     w0, hs
.Lrecognition_cdc:
    ret
.Lrecognition_ce0:
    cbz      x0, .Lrecognition_d70
    mov      x8, x0
    mov      w0, wzr
    cbz      x2, .Lrecognition_d70
    ldr      w9, [x8]
    cmp      w1, w9
    b.lt     .Lrecognition_d70
    ldr      w10, [x8, #8]
    add      w9, w9, w10
    cmp      w9, w1
    b.le     .Lrecognition_d70
    ldr      w9, [x8, #4]
    lsr      x12, x1, #0x20
    subs     w10, w12, w9
    b.lt     .Lrecognition_d70
    ldr      w11, [x8, #0xc]
    add      w9, w9, w11
    cmp      w9, w12
    b.le     .Lrecognition_d70
    ldr      w9, [x8, #0x14]
    ldr      w12, [x8, #0x1c]
    subs     w8, w11, #1
    b.ne     .Lrecognition_d4c
    subs     w8, w12, #1
    csel     w8, w12, w8, lt
    asr      w8, w8, #1
    b        .Lrecognition_d64
.Lrecognition_d4c:
    sub      w12, w12, #1
    cmp      w8, #0
    mul      w10, w10, w12
    csel     w11, w11, w8, lt
    add      w10, w10, w11, asr #1
    sdiv     w8, w10, w8
.Lrecognition_d64:
    add      w8, w8, w9
    mov      w0, #1
    stp      w1, w8, [x2]
.Lrecognition_d70:
    ret
panel_geometry_heights:
    .hword 0x0240, 0x021c, 0x02a8, 0x0384, 0x034c, 0x042a, 0x0318, 0x02e6
    .hword 0x03ac
panel_geometry_offsets:
    .hword 0x0035, 0x0047, 0x0001, 0x0053, 0x006f, 0x0000, 0x00cc, 0x00e5
    .hword 0x0082
stock_display_rows:
    .word 0x00000101, 0x00000000, 0x0073ee2c, 0x00000000, 0x00000405, 0x00000000
    .word 0x0073ee08, 0x00000000, 0x00006485, 0x00000000, 0x0073ee0e, 0x00000000
    .word 0x00000203, 0x00000000, 0x0073ee20, 0x00000000, 0x00000508, 0x00000000
    .word 0x0073ee1a, 0x00000000, 0x00000509, 0x00000000, 0x0073ee14, 0x00000000
    .word 0x00000102, 0x00000000, 0x0073ee26, 0x00000000, 0x35322e31, 0x2e310078
    .word 0x00783333, 0x30382e31, 0x2e310078, 0x00783036, 0x30352e31, 0x2e320078
    .word 0x00783030, 0x0066664f, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
recognition_rawpost_hook:
    ldr      x16, recognition_route_target
    br       x16
recognition_route_target:
    .quad recognition_route_entry
