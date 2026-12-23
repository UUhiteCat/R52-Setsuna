/* V7.0 HQ resident support recovered as editable AArch64 source.
 * Original C is retained separately where available (CP and ring modules).
 * Remaining final-release code uses instruction mnemonics and labels.
 * Constants and short original-hook signatures are declared as data.
 * No application BIN, captured state or original firmware image is input. */

.section .hq_support_04000,"ax"
/* File 0x4000..0x5000; RAM 0x438000. */
.org 0x0

/* Private 6112 x 3224 geometry: primary 62 words; L contract; Q3 contract. */
hq_00438000:
    .long 0x00000000 /* data */
.org 0xc
    .long 0x00000001 /* data */
.org 0x14
    .long 0x00002120 /* data */
    .long 0x00001198 /* data */
.org 0x20
    .long 0x00000100 /* data */
    .long 0x000000a0 /* data */
    .long 0x00002020 /* data */
    .long 0x000010f8 /* data */
    .long 0x00001110 /* data */
    .long 0x0000091c /* data */
    .long 0x01010404 /* data */
    .long 0x00000002 /* data */
.org 0x48
    .long 0x00002120 /* data */
    .long 0x00001198 /* data */
.org 0x54
    .long 0x00000100 /* data */
    .long 0x000000a0 /* data */
    .long 0x00002020 /* data */
    .long 0x000010f8 /* data */
.org 0x70
    .long 0x00002020 /* data */
    .long 0x000010f8 /* data */
    .long 0x00001010 /* data */
    .long 0x0000087c /* data */
    .long 0x01010404 /* data */
    .long 0x00000002 /* data */
.org 0x90
    .long 0x0000201f /* data */
    .long 0x000010f7 /* data */
.org 0x9c
    .long 0x00000004 /* data */
    .long 0x00002020 /* data */
    .long 0x000010f0 /* data */
    .long 0x00000005 /* data */
    .long 0x00000003 /* data */
    .long 0x00002016 /* data */
    .long 0x000010eb /* data */
    .long 0x0000000e /* data */
    .long 0x0000017d /* data */
    .long 0x00000200 /* data */
    .long 0x00000043 /* data */
    .long 0x0000005a /* data */
    .long 0x01ad0030 /* data */
    .long 0x02a7032a /* data */
    .long 0x0000005e /* data */
    .long 0x000017e0 /* data */
    .long 0x00000c98 /* data */
.org 0xe8
    .long 0x000017e0 /* data */
    .long 0x00000c98 /* data */
.org 0x100
    .long 0x000017e0 /* data */
    .long 0x00000c98 /* data */
.org 0x110
    .long 0x00000004 /* data */
    .long 0x00000020 /* data */
.org 0x120
    .long 0x000017e0 /* data */
.org 0x12c
    .long 0x000017e0 /* data */
.org 0x13c
    .long 0x00000c98 /* data */
.org 0x150
    .long 0x00000006 /* data */
.org 0x200
    .long 0x000017e0 /* data */
    .long 0x00000c98 /* data */
    .long 0x00000004 /* data */
.org 0x210
    .long 0x000017d8 /* data */
    .long 0x00000c98 /* data */
    .long 0x00000001 /* data */
    .long 0x00000001 /* data */
.org 0x22c
    .long 0x000017e0 /* data */
    .long 0x00000c98 /* data */
    .long 0x00000001 /* data */
.org 0x240
    .long 0x00000003 /* data */
    .long 0x00000004 /* data */
    .long 0x00000002 /* data */
    .long 0x0001017e /* data */
    .long 0x00ca0002 /* data */
    .long 0x00020001 /* data */
    .long 0x0000017e /* data */
    .long 0x00000018 /* data */
    .long 0x000d000b /* data */
    .long 0x000b0000 /* data */
    .long 0x00000018 /* data */
.org 0x1000

.section .hq_support_0f000,"ax"
/* File 0xf000..0xf100; RAM 0x443000. */
.org 0x0
hq_00443000:
    b hq_0040c200
    movk x16, #0x44, lsl #16
    ldr w16, [x16]
    cmp w16, #0x37
    b.ne hq_00443078
    ldr w16, [x0]
    cmp w16, #0x37
    b.ne hq_00443078
    ldr w16, [x0, #4]
    cbnz w16, hq_00443078
    ldr x17, [x0, #8]
    ldr w16, [x17, #4]
    cbnz w16, hq_00443078
    ldr w16, [x17, #0x64]
    cmp w16, #0x37
    b.ne hq_00443078
    ldr w16, [x17, #0x6c]
    cbnz w16, hq_00443078
    ldr w16, [x17, #0x60]
    mov w17, #0x1770
    cmp w16, w17
    b.ne hq_00443078
    stp x29, x30, [sp, #-0x10]!
    mov x29, sp
    bl hq_00443078
    cmp w0, #0x60
    b.ne hq_00443070
    mov w0, #0x43
hq_00443070:
    ldp x29, x30, [sp], #0x10
    ret
hq_00443078:
    stp x29, x30, [sp, #-0x10]!
    mov x1, x0
    mov x29, sp
    mov x16, #0x81ec
    movk x16, #0xe0e4, lsl #16
    br x16
.org 0x100

.section .hq_support_0f14c,"ax"
/* File 0xf14c..0x11000; RAM 0x44314c. */
.org 0xb4
    cmp w0, #0x43
    b.ne hq_004432fc
    mov x16, #0x3400
    movk x16, #0x44, lsl #16
    ldr w16, [x16]
    cmp w16, #1
    b.ne hq_004432fc
    mov x16, #0x3404
    movk x16, #0x44, lsl #16
    ldr w16, [x16]
    cmp w16, #0x37
    b.ne hq_004432fc
    mov x16, #0xa4a4
    movk x16, #0xe0e2, lsl #16
    cmp x30, x16
    b.eq hq_004432b8
    mov x16, #0xa59c
    movk x16, #0xe0e2, lsl #16
    cmp x30, x16
    b.eq hq_004432b8
    mov x16, #0xc964
    movk x16, #0xe0e3, lsl #16
    cmp x30, x16
    b.eq hq_00443288
    mov x16, #0xb68c
    movk x16, #0xe0e2, lsl #16
    cmp x30, x16
    b.eq hq_00443290
    mov x16, #0xe24c
    movk x16, #0xe0e3, lsl #16
    cmp x30, x16
    b.ne hq_004432fc
    ldr x16, [x20, #0x448]
    b hq_004432bc
hq_00443288:
    mov x16, x21
    b hq_004432bc
hq_00443290:
    mov w17, #0
    b hq_00443298
hq_00443298:
    stp x0, x30, [sp, #-0x10]!
    mov w0, w17
    mov x16, #0x4390
    movk x16, #0xe0e4, lsl #16
    blr x16
    mov x16, x0
    ldp x0, x30, [sp], #0x10
    b hq_004432bc
hq_004432b8:
    ldr x16, [sp, #0x98]
hq_004432bc:
    cbz x16, hq_004432fc
    tst x16, #3
    b.ne hq_004432fc
    ldr w17, [x16, #0x64]
    cmp w17, #0x37
    b.ne hq_004432fc
    b hq_00407400
    cbnz w17, hq_004432fc
    ldr w17, [x16, #0x60]
    mov w15, #0x1770
    cmp w17, w15
    b.ne hq_004432fc
hq_004432ec:
    ldr w17, [x16, #0x6c]
    cbnz w17, hq_004432fc
    mov w0, #0
    ret
hq_004432fc:
    adrp x1, hq_e2ae4000
    add x3, x1, #0x4b0
    mov x2, x3
    mov x16, #0x9c7c
    movk x16, #0xe163, lsl #16
    br x16
.org 0x2b4
hq_00443400:
    .long 0x00000000 /* data */
.org 0x3b4
hq_00443500:
    mov x16, #0x6c00
    movk x16, #0x41, lsl #16
    br x16
    mov w11, #0x5148
    movk w11, #0x3149, lsl #16
    cmp w10, w11
    b.ne hq_004435bc
    ldr w10, [x9, #4]
    cmp w10, #1
    b.ne hq_004435bc
    ldr w10, [x9, #8]
    cmp w10, #1
    b.ne hq_004435bc
    cbz x0, hq_004435bc
    tst x0, #3
    b.ne hq_004435bc
    ldr w10, [x0, #0xbb0]
    cbnz w10, hq_004435bc
    ldr x9, [x0]
    cbz x9, hq_004435bc
    tst x9, #3
    b.ne hq_004435bc
    ldr w10, [x9, #0x460]
    cmp w10, #0x37
    b.ne hq_004435bc
    ldr w10, [x9, #0x49c]
    cmp w10, #0x43
    b.ne hq_004435bc
    ldr w10, [x9, #0x4a0]
    cbnz w10, hq_004435bc
    ldr x9, [x9, #0x448]
    cbz x9, hq_004435bc
    tst x9, #3
    b.ne hq_004435bc
    ldr w10, [x9, #0x64]
    cmp w10, #0x37
    b.ne hq_004435bc
    ldr w10, [x9, #4]
    cbnz w10, hq_004435bc
    ldr w10, [x9, #0x60]
    mov w11, #0x1770
    cmp w10, w11
    b.ne hq_004435bc
    ldr w10, [x9, #0x6c]
    cbnz w10, hq_004435bc
    mov w0, #1
    ret
hq_004435bc:
    mov w0, #0
    ret
.org 0x4b4
    stp x29, x30, [sp, #-0x30]!
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    mov w19, w0
    mov x20, x21
    bl hq_00443780
    str x0, [sp, #0x20]
    cbnz w19, hq_00443664
    ldr x16, [sp, #8]
    mov x17, #0xf3e0
    movk x17, #0xe150, lsl #16
    cmp x16, x17
    b.ne hq_00443664
    sub x0, x20, #0xbb0
    bl hq_00443500
    cbz w0, hq_00443664
    ldr x0, [sp, #0x20]
    ldr x16, [x0]
    mov x17, #0xdab8
    movk x17, #0xe2a8, lsl #16
    cmp x16, x17
    b.ne hq_00443664
    mov x0, #0x3c00
    movk x0, #0x44, lsl #16
    b hq_00443668
hq_00443664:
    ldr x0, [sp, #0x20]
hq_00443668:
    ldp x19, x20, [sp, #0x10]
    ldp x29, x30, [sp], #0x30
    ret
.org 0x634
hq_00443780:
    stp x29, x30, [sp, #-0x30]!
    mov w1, w0
    mov x29, sp
    mov x16, #0x117c
    movk x16, #0xe151, lsl #16
    br x16
.org 0x6b4
    mov w14, #0
    b hq_00443840
.org 0x6c4
    mov w14, #1
    b hq_00443840
.org 0x6d4
    mov w14, #2
    b hq_00443840
.org 0x6f4
hq_00443840:
    stp x29, x30, [sp, #-0x20]!
    mov x29, sp
    str w14, [sp, #0x10]
    mov x16, #0xe874
    movk x16, #0xe060, lsl #16
    add x16, x16, x14, lsl #3
    cmp x30, x16
    b.ne hq_004438ac
    cbz x19, hq_004438ac
    cbz x20, hq_004438ac
    ldr w10, [x20, #0x20]
    cbz w10, hq_00443880
    ldr w10, [x20, #0x6c]
    cbnz w10, hq_00443880
    ldrb w10, [x19, #0x4b]
    b hq_00443884
hq_00443880:
    ldrb w10, [x19, #0x48]
hq_00443884:
    add x10, x10, #6
    ldr x0, [x19, x10, lsl #3]
    bl hq_00443500
    cbz w0, hq_004438ac
    ldr w14, [sp, #0x10]
    mov x9, #0x3c50
    movk x9, #0x44, lsl #16
    ldr w0, [x9, x14, lsl #2]
    ldp x29, x30, [sp], #0x20
    ret
hq_004438ac:
    ldr w14, [sp, #0x10]
    mov x15, #0xc0
    mov x16, #0xfa80
    movk x16, #0xe062, lsl #16
    madd x16, x14, x15, x16
    mov x17, #0x2460
    movk x17, #0x10, lsl #16
    ldr w0, [x17]
    ldp x29, x30, [sp], #0x20
    br x16
.org 0xab4

/* Private geometry pointers and Q3 allocation lengths; immutable data. */
hq_00443c00:
    .long 0x00443c10 /* data */
.org 0xac4
    .long 0x00438000 /* data */
.org 0xacc
    .long 0xe2a8ea50 /* data */
.org 0xad4
    .long 0xe2a8e638 /* data */
.org 0xadc
    .long 0x00438200 /* data */
.org 0xaec
    .long 0x00438120 /* data */
.org 0xb04
    .long 0x00096242 /* data */
    .long 0x00025ad8 /* data */
    .long 0x00000270 /* data */
.org 0xbb4

/* Initial source sampling state (release defaults, not captured camera state). */
hq_00443d00:
    .long 0x31495148 /* data */
    .long 0x00000001 /* data */
.org 0xbc4
hq_00443d10:
    ldr x9, [sp, #0x48]
    mov x10, #0x8edc
    movk x10, #0xe0c4, lsl #16
    cmp x9, x10
    b.eq hq_00443d7c
    mov x10, #0x6440
    movk x10, #0xe0c4, lsl #16
    cmp x9, x10
    b.eq hq_00443d5c
    mov x10, #0x8dbc
    movk x10, #0xe0c5, lsl #16
    cmp x9, x10
    b.eq hq_00443d5c
    mov x10, #0x8f98
    movk x10, #0xe0c5, lsl #16
    cmp x9, x10
    b.eq hq_00443d5c
hq_00443d54:
    mov w0, #0
    ret
hq_00443d5c:
    ldr x9, [sp, #0x50]
    cmp x9, x21
    b.ne hq_00443d54
    ldr w9, [x21, #0x3a0]
    cbnz w9, hq_00443d54
    add x20, x21, #0x258
    mov w0, #1
    ret
hq_00443d7c:
    ldr x20, [sp, #0x50]
    add x9, x21, #0x258
    cmp x9, x20
    b.ne hq_00443d54
    ldr x9, [sp, #0x70]
    cbz x9, hq_00443d54
    ldr x10, [x9]
    cmp x10, x20
    b.ne hq_00443d54
    ldr w9, [x9, #0xc]
    cbnz w9, hq_00443d54
    mov w0, #1
    ret
hq_00443db0:
    ldr w9, [x19]
    ldr w10, [x19, #4]
    cmp w10, #1
    b.hi hq_00443dfc
    mov w11, #0x1770
    mov w12, #0x1388
    cmp w10, #0
    csel w11, w11, w12, eq
    cmp w9, w11
    b.ne hq_00443dfc
    ldr w11, [x19, #0x2c]
    cmp w11, w10
    b.ne hq_00443dfc
    ldr w11, [x20]
    cmp w11, w9
    ldrb w11, [x20, #0x3c]
    ccmp w11, w10, #0, eq
    b.ne hq_00443dfc
    b hq_00443ee4
hq_00443dfc:
    b hq_00443fa8
.org 0xcf4
    stp x29, x30, [sp, #-0x30]!
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    mov x19, x0
    bl hq_00443fe0
    str w0, [sp, #0x20]
    cbnz w0, hq_00443fa8
    ldr x9, [sp, #8]
    mov x10, #0x62b8
    movk x10, #0xe0c4, lsl #16
    cmp x9, x10
    b.ne hq_00443fa8
    cmp w19, #0
    b.eq hq_00443fa8
    cmp x22, x19
    b.ne hq_00443fa8
    add x9, x21, #0x2a4
    cmp x9, x19
    b.ne hq_00443fa8
    bl hq_00443d10
    cbz w0, hq_00443fa8
    nop
    nop
    mov x9, #0x3d00
    movk x9, #0x44, lsl #16
    ldr w10, [x9]
    mov w11, #0x5148
    movk w11, #0x3149, lsl #16
    cmp w10, w11
    b.ne hq_00443fa8
    ldr w10, [x9, #4]
    cmp w10, #1
    b.ne hq_00443fa8
    ldr w10, [x9, #8]
    cmp w10, #1
    b.ne hq_00443fa8
    ldr w10, [x19, #0x28]
    cmp w10, #0x1c
    b.ne hq_00443fa8
    b hq_00443db0
    cbnz w10, hq_00443fa8
hq_00443ee4:
    ldr w10, [x19, #0x30]
    cmp w10, #5
    b.ne hq_00443fa8
    adr x9, hq_00443fc0
    add x10, x19, #8
    mov w11, #8
hq_00443efc:
    ldr w12, [x9], #4
    ldr w13, [x10], #4
    cmp w12, w13
    b.ne hq_00443fa8
    subs w11, w11, #1
    b.ne hq_00443efc
    mov x0, x20
    mov w1, #0x7f
    bl hq_00444c00
    cbz w0, hq_00443f34
    bl hq_00409388
    b hq_00443f84
    nop
    nop
hq_00443f34:
    mov x0, x21
    mov x1, x19
    mov x2, x20
    bl hq_004098bc
    cbz w0, hq_00443fa8
    b hq_00443f84
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
    nop
hq_00443f84:
    mov x0, x21
    bl hq_00444000
    cbz w0, hq_00443fa8
    nop
    nop
    nop
    nop
    mov w9, #0x37
    str w9, [x19, #0x28]
hq_00443fa8:
    ldr w0, [sp, #0x20]
    ldp x19, x20, [sp, #0x10]
    ldp x29, x30, [sp], #0x30
    ret

/* Original Movie format tuple used by the sampler. */
hq_00443fb8:
    .long 0x00001770 /* data */
.org 0xe74
hq_00443fc0:
    .long 0x00000005 /* data */
.org 0xe90
    .long 0x00000005 /* data */
hq_00443fe0:
    adrp x1, hq_e183b000
    add x6, x1, #0x338
    ldr w4, [x0]
    mov x16, #0x21c
    movk x16, #0xe0c6, lsl #16
    br x16
.org 0xeb4
hq_00444000:
    stp x19, x30, [sp, #-0x20]!
    mov x19, x0
    mov w0, #2
    mov x16, #0x6b90
    movk x16, #0xe141, lsl #16
    blr x16
    cbz x0, hq_004440ac
    ldr w9, [x0, #0x38]
    cbnz w9, hq_004440ac
    mov x9, #0x4f00
    movk x9, #0x44, lsl #16
    ldar w10, [x9]
    cbnz w10, hq_004440ac
    ldr w10, [x9, #4]
    cbnz w10, hq_004440ac
    add x10, x9, #8
    ldar x11, [x10]
    cbz x11, hq_004440ac
    tbnz w11, #0, hq_004440ac
    ldp x12, x13, [x9, #0x10]
    cmp x12, x19
    b.ne hq_004440ac
    mvn x14, x19
    cmp x13, x14
    b.ne hq_004440ac
    ldr w12, [x9, #0x20]
    cbnz w12, hq_004440ac
    ldr w12, [x9, #0x24]
    mov w13, #0x5332
    movk w13, #0x4549, lsl #16
    cmp w12, w13
    b.ne hq_004440ac
    dmb ishld
    ldar x12, [x10]
    cmp x12, x11
    b.ne hq_004440ac
    ldar w10, [x9]
    cbnz w10, hq_004440ac
    ldr w10, [x9, #4]
    cbnz w10, hq_004440ac
    mov w0, #1
    ldp x19, x30, [sp], #0x20
    ret
hq_004440ac:
    mov w0, #0
    ldp x19, x30, [sp], #0x20
    ret
.org 0xfb4
hq_00444100:
    mov x9, #0x4f00
    movk x9, #0x44, lsl #16
    ldaxr w10, [x9]
    cbnz w10, hq_00444168
    mov w11, #1
    stlxr w12, w11, [x9]
    cbnz w12, hq_00444168
    add x10, x9, #8
    ldr x11, [x10]
    add x11, x11, #1
    orr x11, x11, #1
    stlr x11, [x10]
    str wzr, [x9, #0x24]
    dmb ish
    mvn x12, x0
    stp x0, x12, [x9, #0x10]
    str w1, [x9, #0x20]
    str w2, [x9, #0x28]
    mov w12, #0x5332
    movk w12, #0x4549, lsl #16
    str w12, [x9, #0x24]
    dmb ish
    add x11, x11, #1
    stlr x11, [x10]
    stlr wzr, [x9]
    ret
hq_00444168:
    clrex
    mov w10, #1
    str w10, [x9, #4]
    dmb ish
    ret
.org 0x11b4
hq_00444300:
    cmp w1, #0xa
    b.hi hq_00444318
    adrp x9, hq_e1833000
    add x9, x9, #0x150
    ldr w1, [x9, w1, uxtw #2]
    b hq_00444100
hq_00444318:
    mov w1, #-1
    b hq_00444100
.org 0x12b4
hq_00444400:
    stp x0, x1, [sp, #-0x110]!
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    mrs x9, nzcv
    stp x30, x9, [sp, #0xf0]
    mov x0, x20
    ldr w1, [x19, #0xff0]
    mov w2, #1
    bl hq_00444300
    ldp x30, x9, [sp, #0xf0]
    msr nzcv, x9
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldp x0, x1, [sp], #0x110
    ret
.org 0x14b4
hq_00444600:
    stp x0, x1, [sp, #-0x110]!
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    mrs x9, nzcv
    stp x30, x9, [sp, #0xf0]
    mov x0, x19
    ldr w1, [x20, #0xff0]
    mov w2, #2
    bl hq_00444300
    ldp x30, x9, [sp, #0xf0]
    msr nzcv, x9
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldp x0, x1, [sp], #0x110
    ret
.org 0x16b4
hq_00444800:
    stp x0, x1, [sp, #-0x110]!
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    mrs x9, nzcv
    stp x30, x9, [sp, #0xf0]
    mov x0, x19
    mov w1, w21
    mov w2, #3
    bl hq_00444100
    ldp x30, x9, [sp, #0xf0]
    msr nzcv, x9
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldp x0, x1, [sp], #0x110
    ret
.org 0x18b4
    stp x30, xzr, [sp, #-0x10]!
    bl hq_00444400
    ldp x30, xzr, [sp], #0x10
    mov x0, x19
    adrp x19, hq_0027f000
    add x19, x19, #0xed0
    mov x16, #0x9874
    movk x16, #0xe0c4, lsl #16
    br x16
.org 0x1934
    stp x30, xzr, [sp, #-0x10]!
    bl hq_00444600
    ldp x30, xzr, [sp], #0x10
    ldp w4, w0, [x20, #0x38]
    ldr w1, [x19, #0x308]
    str w0, [x19, #0x308]
    mov x16, #0xa510
    movk x16, #0xe0c4, lsl #16
    br x16
.org 0x19b4
    ldr w3, [x22, #4]
    mov w4, w20
    str w21, [x0, #0x38]
    stp x30, xzr, [sp, #-0x10]!
    bl hq_00444800
    ldp x30, xzr, [sp], #0x10
    mov x16, #0x5a20
    movk x16, #0xe0c4, lsl #16
    br x16
.org 0x1ab4
hq_00444c00:
    cbz x0, hq_00444ca0
    tst x0, #3
    b.ne hq_00444ca0
    b hq_00444e00
    mov w10, #0x1770
    cmp w9, w10
    b.ne hq_00444ca0
    ldr w9, [x0, #4]
    mov w10, #0x176a
    cmp w9, w10
    b.ne hq_00444ca0
hq_00444c2c:
    ldrb w9, [x0, #0x13]
    cmp w9, #5
    b.ne hq_00444ca0
    ldrb w9, [x0, #0x38]
    cmp w9, #5
    b.ne hq_00444ca0
    ldr w9, [x0, #0x34]
    mov w10, #0xfffe
    movk w10, #0xffff, lsl #16
    tst w9, w10
    b.ne hq_00444ca0
    ldr w10, [x0, #8]
    ldr w11, [x0, #0xc]
    and w11, w11, #0xffffff
    adr x9, hq_00444ca8
    mov w12, #7
hq_00444c6c:
    ldp w13, w14, [x9]
    cmp w10, w13
    b.ne hq_00444c94
    cmp w11, w14
    b.ne hq_00444c94
    ldr w13, [x9, #8]
    tst w13, w1
    b.eq hq_00444ca0
    mov w0, w13
    ret
hq_00444c94:
    add x9, x9, #0xc
    subs w12, w12, #1
    b.ne hq_00444c6c
hq_00444ca0:
    mov w0, #0
    ret

/* Seven scalar movie format tuples: format bytes and mask bit. */
hq_00444ca8:
    .long 0x00000103 /* data */
    .long 0x00020a01 /* data */
    .long 0x00000001 /* data */
    .long 0x00000103 /* data */
    .long 0x00020a02 /* data */
    .long 0x00000002 /* data */
    .long 0x00000103 /* data */
    .long 0x00010a02 /* data */
    .long 0x00000004 /* data */
    .long 0x00020101 /* data */
    .long 0x00010a02 /* data */
    .long 0x00000008 /* data */
    .long 0x00000101 /* data */
    .long 0x00010a02 /* data */
    .long 0x00000010 /* data */
    .long 0x00010101 /* data */
    .long 0x00010a02 /* data */
    .long 0x00000020 /* data */
    .long 0x00000103 /* data */
    .long 0x00010801 /* data */
    .long 0x00000040 /* data */
.org 0x1cb4
hq_00444e00:
    ldr w9, [x0]
    mov w10, #0x1770
    cmp w9, w10
    b.eq hq_00444e38
    mov w10, #0x1388
    cmp w9, w10
    b.ne hq_00444e54
    ldr w9, [x0, #4]
    cmp w9, w10
    b.ne hq_00444e54
    ldrb w9, [x0, #0x3c]
    cmp w9, #1
    b.ne hq_00444e54
    b hq_00444c2c
hq_00444e38:
    ldr w9, [x0, #4]
    mov w10, #0x176a
    cmp w9, w10
    b.ne hq_00444e54
    ldrb w9, [x0, #0x3c]
    cbnz w9, hq_00444e54
    b hq_00444c2c
hq_00444e54:
    b hq_00444ca0
.org 0x1eb4

.section .hq_support_22000,"ax"
/* File 0x22000..0x24000; RAM 0x417000. */
.org 0x0
hq_00417000:
    adrp x8, hq_00418000
    mov w10, #0x4732
    ldr x8, [x8, #0xb8]
    movk w10, #0x434c, lsl #16
    ldr w9, [x8, #0x28]
    cmp w9, w10
    b.ne hq_00417040
    ldr w9, [x8, #0x24]
    cmp w9, #1
    b.ne hq_00417040
    ldr w8, [x8, #4]
    cbnz w8, hq_00417040
    nop
    adr x8, hq_0041e210
    ldr w8, [x8, #4]
    cbz w8, hq_00417048
hq_00417040:
    mov w0, wzr
    ret
hq_00417048:
    mov x8, xzr
    nop
    adr x9, hq_00417e4c
    adrp x10, hq_00417000
    add x10, x10, #0xeac
    adrp x11, hq_00417000
    add x11, x11, #0xf2c
    nop
    adr x12, hq_00417e2c
    adrp x13, hq_00417000
    add x13, x13, #0xe0c
hq_00417074:
    ldr w14, [x12, x8, lsl #2]
    mov x15, xzr
    mov w16, wzr
hq_00417080:
    ldrb w17, [x14, x15]
    ldrb w0, [x9, x15]
    add x15, x15, #1
    cmp x15, #0xc
    eor w17, w0, w17
    and w17, w17, #0xff
    orr w16, w16, w17
    b.ne hq_00417080
    cbnz w16, hq_00417040
    mov x16, xzr
    mov w15, wzr
    add w14, w14, #0xc
hq_004170b0:
    ldrb w17, [x16, w14, uxtw]
    ldrb w0, [x10, x16]
    add x16, x16, #1
    cmp x16, #0x10
    eor w17, w0, w17
    and w17, w17, #0xff
    orr w15, w15, w17
    b.ne hq_004170b0
    cbnz w15, hq_00417040
    ldr w15, [x13, x8, lsl #2]
    mov x14, xzr
    mov w16, wzr
hq_004170e0:
    ldrb w17, [x15, x14]
    ldrb w0, [x11, x14]
    add x14, x14, #1
    cmp x14, #0xc
    eor w17, w0, w17
    and w17, w17, #0xff
    orr w16, w16, w17
    b.ne hq_004170e0
    cbnz w16, hq_00417040
    add x8, x8, #1
    add x9, x9, #0xc
    add x10, x10, #0x10
    cmp x8, #8
    add x11, x11, #0xc
    b.ne hq_00417074
    mov w8, #0xf744
    mov w9, #0xdc00
    movk w8, #0xe0b2, lsl #16
    movk w9, #0xb94b, lsl #16
    ldr w8, [x8]
    cmp w8, w9
    b.ne hq_00417040
    mov w8, #0x3c44
    mov w9, #0xe0d4
    movk w8, #0xe061, lsl #16
    movk w9, #0xd08f, lsl #16
    ldr w8, [x8]
    cmp w8, w9
    cset w0, eq
    ret
    stp x30, x19, [sp, #-0x10]!
    cmp w0, #2
    b.lo hq_00417180
    adrp x8, hq_00418000
    mov w0, wzr
    ldr x8, [x8, #0xb8]
    str wzr, [x8, #0x24]
    str wzr, [x8, #0x28]
    dmb ish
    b hq_004171b0
hq_00417180:
    adrp x19, hq_00418000
    mov w8, #0x4732
    cmp w0, #1
    ldr x19, [x19, #0xb8]
    movk w8, #0x434c, lsl #16
    str w0, [x19, #0x24]
    str w8, [x19, #0x28]
    dmb ish
    b.ne hq_004171ac
    bl hq_00417000
    cbz w0, hq_004171b8
hq_004171ac:
    mov w0, #1
hq_004171b0:
    ldp x30, x19, [sp], #0x10
    ret
hq_004171b8:
    str wzr, [x19, #0x28]
    b hq_004171b0
hq_004171c0:
    stp x30, x23, [sp, #-0x30]!
    stp x22, x21, [sp, #0x10]
    stp x20, x19, [sp, #0x20]
    mov w20, w4
    mov w21, w3
    mov x22, x2
    mov w23, w1
    mov x19, x0
    bl hq_00417000
    mov w8, w0
    cmp w23, #1
    mov w0, wzr
    b.ne hq_00417340
    cbz x22, hq_00417340
    cbz x19, hq_00417340
    cbz w8, hq_00417340
    mov x9, xzr
    mov w8, wzr
    adrp x10, hq_00417000
    add x10, x10, #0xf8c
hq_00417210:
    ldrb w11, [x22, x9]
    ldrb w12, [x10, x9]
    add x9, x9, #1
    cmp x9, #0x88
    eor w11, w12, w11
    and w11, w11, #0xff
    orr w8, w8, w11
    b.ne hq_00417210
    cbz w8, hq_0041723c
    mov w0, wzr
    b hq_00417340
hq_0041723c:
    orr w8, w20, w21
    cbz w8, hq_004172d8
hq_00417244:
    cmp w21, #3
    b.ne hq_00417254
    cmp w20, #1
    b.eq hq_00417268
hq_00417254:
    cmp w21, #4
    mov w0, wzr
    b.ne hq_00417340
    cmp w20, #2
    b.ne hq_00417340
hq_00417268:
    mov x9, xzr
    mov w8, wzr
    adrp x10, hq_00418000
    add x10, x10, #0x14
hq_00417278:
    ldrb w11, [x19, x9]
    ldrb w12, [x10, x9]
    add x9, x9, #1
    cmp x9, #0x44
    eor w11, w12, w11
    and w11, w11, #0xff
    orr w8, w8, w11
    b.ne hq_00417278
    cbz w8, hq_0041733c
    mov x9, xzr
    mov w8, wzr
    adrp x10, hq_00418000
    add x10, x10, #0x58
hq_004172ac:
    ldrb w11, [x19, x9]
    ldrb w12, [x10, x9]
    add x9, x9, #1
    cmp x9, #0x44
    eor w11, w12, w11
    and w11, w11, #0xff
    orr w8, w8, w11
    b.ne hq_004172ac
    cmp w8, #0
    cset w0, eq
    b hq_00417340
hq_004172d8:
    mov x9, xzr
    adrp x10, hq_00418000
    add x10, x10, #0x14
hq_004172e4:
    ldrb w11, [x19, x9]
    ldrb w12, [x10, x9]
    add x9, x9, #1
    cmp x9, #0x44
    eor w11, w12, w11
    and w11, w11, #0xff
    orr w8, w8, w11
    b.ne hq_004172e4
    cbz w8, hq_0041733c
    mov x9, xzr
    mov w8, wzr
    adrp x10, hq_00418000
    add x10, x10, #0x58
hq_00417318:
    ldrb w11, [x19, x9]
    ldrb w12, [x10, x9]
    add x9, x9, #1
    cmp x9, #0x44
    eor w11, w12, w11
    and w11, w11, #0xff
    orr w8, w8, w11
    b.ne hq_00417318
    cbnz w8, hq_00417244
hq_0041733c:
    mov w0, #1
hq_00417340:
    ldp x20, x19, [sp, #0x20]
    ldp x22, x21, [sp, #0x10]
    ldp x30, x23, [sp], #0x30
    ret
hq_00417350:
    nop
    adr x8, hq_0041e210
    add x9, x8, #8
    stlr wzr, [x9]
    mov w9, #1
hq_00417364:
    ldaxr w10, [x8]
    stxr w11, w9, [x8]
    cbnz w11, hq_00417364
    mov w9, #1
    cbz w10, hq_00417380
    str w9, [x8, #4]
    ret
hq_00417380:
    str w9, [x8, #0xc]
    str x0, [x8, #0x18]
    ldr x9, [x8, #0x10]
    add x9, x9, #1
    orr x9, x9, #1
    str x9, [x8, #0x10]
    stlr wzr, [x8]
    ret
hq_004173a0:
    stp x30, x19, [sp, #-0x10]!
    adrp x19, hq_00418000
    mov x8, x0
    mov w9, #1
    ldr x19, [x19, #0xc0]
    add x10, x19, #8
    stlr wzr, [x10]
hq_004173bc:
    ldaxr w10, [x19]
    stxr w11, w9, [x19]
    cbnz w11, hq_004173bc
    mov w0, wzr
    cbz w10, hq_004173dc
    mov w8, #1
    str w8, [x19, #4]
    b hq_004174f8
hq_004173dc:
    cbz x8, hq_004174cc
    cbz x1, hq_004174cc
    ldr x9, [x19, #0x18]
    cmp x9, x8
    b.ne hq_004174c8
    ldr w9, [x19, #0xc]
    cbz w9, hq_004174c8
    ldr w9, [x19, #4]
    cbnz w9, hq_004174c8
    ldr x10, [x1]
    add x9, x8, #0x258
    cmp x10, x9
    b.ne hq_004174c8
    ldr w10, [x1, #0xc]
    ldr w8, [x8, #0x3a0]
    cmp w10, w8
    b.ne hq_004174c8
    ldr w10, [x1, #0xc]
    mov x8, xzr
    str w10, [x19, #0x20]
hq_0041742c:
    ldrb w10, [x9, x8]
    add x11, x19, x8
    add x8, x8, #1
    cmp x8, #0x44
    strb w10, [x11, #0x28]
    b.ne hq_0041742c
    mov x10, xzr
    add x8, x1, #0x10
hq_0041744c:
    ldrb w11, [x8, x10]
    add x12, x19, x10
    add x10, x10, #1
    cmp x10, #0x88
    strb w11, [x12, #0x6c]
    b.ne hq_0041744c
    dmb ish
    mov x10, xzr
    mov w11, wzr
hq_00417470:
    add x12, x19, x10
    ldrb w12, [x12, #0x28]
    ldrb w13, [x9, x10]
    add x10, x10, #1
    cmp x10, #0x44
    eor w12, w13, w12
    and w12, w12, #0xff
    orr w11, w11, w12
    b.ne hq_00417470
    cbnz w11, hq_004174c8
    mov x10, xzr
    mov w9, wzr
hq_004174a0:
    add x11, x19, x10
    ldrb w11, [x11, #0x6c]
    ldrb w12, [x8, x10]
    add x10, x10, #1
    cmp x10, #0x88
    eor w11, w12, w11
    and w11, w11, #0xff
    orr w9, w9, w11
    b.ne hq_004174a0
    cbz w9, hq_00417500
hq_004174c8:
    mov w0, wzr
hq_004174cc:
    str wzr, [x19, #0xc]
    ldr x8, [x19, #0x10]
    add x8, x8, #1
    and x8, x8, #0xfffffffffffffffe
    str x8, [x19, #0x10]
    dmb ish
    cbz w0, hq_004174f4
    mov w8, #0x4732
    movk w8, #0x434c, lsl #16
    str w8, [x19, #8]
hq_004174f4:
    stlr wzr, [x19]
hq_004174f8:
    ldp x30, x19, [sp], #0x10
    ret
hq_00417500:
    ldr w1, [x19, #0x20]
    add x0, x19, #0x28
    add x2, x19, #0x6c
    mov w3, wzr
    mov w4, wzr
    bl hq_004171c0
    b hq_004174cc
hq_0041751c:
    stp x30, x21, [sp, #-0x20]!
    stp x20, x19, [sp, #0x10]
    nop
    adr x19, hq_0041e210
    add x8, x19, #0x10
    ldar x20, [x8]
    mov w8, wzr
    cbz x0, hq_004175b8
    tbnz w20, #0, hq_004175b8
    ldr w8, [x19, #0xc]
    cbnz w8, hq_004175b4
    ldr w8, [x19, #4]
    cbnz w8, hq_004175b4
    ldr w8, [x19, #8]
    mov w21, #0x4732
    movk w21, #0x434c, lsl #16
    cmp w8, w21
    b.ne hq_004175b4
    ldr x8, [x19, #0x18]
    cmp x8, x0
    b.ne hq_004175b4
    ldr w8, [x0, #0x3a0]
    ldr w9, [x19, #0x20]
    cmp w8, w9
    b.ne hq_004175b4
    mov x9, xzr
    mov w8, wzr
    add x0, x0, #0x258
hq_0041758c:
    add x10, x19, x9
    ldrb w11, [x0, x9]
    add x9, x9, #1
    ldrb w10, [x10, #0x28]
    cmp x9, #0x44
    eor w10, w10, w11
    and w10, w10, #0xff
    orr w8, w8, w10
    b.ne hq_0041758c
    cbz w8, hq_004175c8
hq_004175b4:
    mov w8, wzr
hq_004175b8:
    ldp x20, x19, [sp, #0x10]
    mov w0, w8
    ldp x30, x21, [sp], #0x20
    ret
hq_004175c8:
    ldr w1, [x19, #0x20]
    add x2, x19, #0x6c
    mov w3, wzr
    mov w4, wzr
    bl hq_004171c0
    cbz w0, hq_004175b4
    dmb ish
    add x8, x19, #0x10
    ldar x8, [x8]
    cmp x20, x8
    b.ne hq_004175b4
    ldr w8, [x19, #0xc]
    cbnz w8, hq_004175b4
    ldr w8, [x19, #8]
    cmp w8, w21
    cset w8, eq
    b hq_004175b8
    str x30, [sp, #-0x30]!
    stp x22, x21, [sp, #0x10]
    stp x20, x19, [sp, #0x20]
    mov w22, #0x4ac0
    mov x19, x1
    mov x21, x0
    movk w22, #0xe141, lsl #16
    blr x22
    mov x20, x0
    add x8, x22, #0x50
    mov x0, x21
    blr x8
    mov x21, x0
    mov x0, x20
    mov w2, wzr
    mov x1, x21
    bl hq_00417740
    mov w8, w0
    mov w0, wzr
    cbz x19, hq_00417694
    cbz w8, hq_00417694
    add x8, x19, #0x44
    cmp x8, x20
    b.ls hq_0041767c
    mov w9, #0x1100
    add x9, x20, x9
    cmp x9, x19
    b.hi hq_00417690
hq_0041767c:
    cmp x8, x21
    b.ls hq_004176a4
    add x8, x21, #0xcc
    cmp x8, x19
    b.ls hq_004176a4
hq_00417690:
    mov w0, wzr
hq_00417694:
    ldp x20, x19, [sp, #0x20]
    ldp x22, x21, [sp, #0x10]
    ldr x30, [sp], #0x30
    ret
hq_004176a4:
    mov x8, xzr
    adrp x9, hq_00418000
    add x9, x9, #0x9c
    adrp x10, hq_00418000
    add x10, x10, #0xa8
hq_004176b8:
    ldrb w11, [x9, x8]
    ldr w11, [x19, x11]
    ldrb w12, [x10, x8]
    ldr w12, [x21, x12]
    cmp w11, w12
    b.ne hq_00417690
    add x8, x8, #1
    cmp x8, #0xc
    b.ne hq_004176b8
    ldr w8, [x19, #0x30]
    ldr w9, [x20, #0x280]
    ubfx w9, w9, #0xb, #1
    cmp w8, w9
    b.ne hq_00417690
    ldr w8, [x19, #0x38]
    ldr w9, [x20, #0xea8]
    cmp w8, w9
    b.ne hq_00417690
    ldrb w8, [x19, #0x40]
    ldr w9, [x21, #0x14]
    cmp w9, #0
    cset w9, ne
    cmp w8, w9
    b.ne hq_00417690
    dmb ish
    mov x0, x20
    mov x1, x21
    mov w2, wzr
    bl hq_00417740
    cbz w0, hq_00417694
    mov w8, #0x72
    mov w0, #1
    str w8, [x19, #0x2c]
    b hq_00417694
hq_00417740:
    str x30, [sp, #-0x20]!
    stp x20, x19, [sp, #0x10]
    cbz x0, hq_0041778c
    mov x20, x1
    cbz x1, hq_0041778c
    mov x8, x0
    ldr w1, [x0, #0x90]
    ldr w3, [x0, #0xff0]
    ldr w4, [x20, #0x38]
    mov w19, w2
    add x0, x0, #0x24c
    add x2, x8, #0xf54
    bl hq_004171c0
    cbz w0, hq_0041778c
    mov x0, x20
    mov w1, w19
    ldp x20, x19, [sp, #0x10]
    ldr x30, [sp], #0x20
    b hq_00417d6c
hq_0041778c:
    ldp x20, x19, [sp, #0x10]
    mov w0, wzr
    ldr x30, [sp], #0x20
    ret
hq_0041779c:
    str x30, [sp, #-0x30]!
    stp x22, x21, [sp, #0x10]
    stp x20, x19, [sp, #0x20]
    adrp x21, hq_00418000
    mov x19, x0
    ldr x21, [x21, #0xb8]
    add x8, x21, #8
    stlr wzr, [x8]
    mov w8, #1
hq_004177c0:
    ldaxr w9, [x21]
    stxr w10, w8, [x21]
    cbnz w10, hq_004177c0
    cbz w9, hq_004177ec
    add x8, x21, #8
    mov w9, #1
    mov x0, xzr
    stlr wzr, [x8]
    str w9, [x21, #4]
    dmb ish
    b hq_0041796c
hq_004177ec:
    ldr w8, [x21, #0xc]
    cbz w8, hq_00417810
    add x8, x21, #8
    mov w9, #1
    mov x0, xzr
    stlr wzr, [x8]
    str w9, [x21, #4]
    dmb ish
    b hq_00417968
hq_00417810:
    mov w8, #1
    mov w22, #0x4ac0
    mov x0, x19
    str w8, [x21, #0xc]
    movk w22, #0xe141, lsl #16
    str wzr, [x21, #0x20]
    str wzr, [x21, #0x2c]
    ldr x8, [x21, #0x10]
    add x8, x8, #1
    orr x8, x8, #1
    str x8, [x21, #0x10]
    str x19, [x21, #0x18]
    blr x22
    mov x20, x0
    add x8, x22, #0x50
    mov x0, x19
    blr x8
    mov x19, x0
    mov x0, x20
    mov w2, #1
    mov x1, x19
    bl hq_00417740
    cbz w0, hq_00417964
    mov x8, xzr
    add x9, x20, #0x24c
hq_00417874:
    ldrb w10, [x9, x8]
    add x11, x21, x8
    add x8, x8, #1
    cmp x8, #0x44
    strb w10, [x11, #0x30]
    b.ne hq_00417874
    mov x10, xzr
    add x8, x20, #0xf54
hq_00417894:
    ldrb w11, [x8, x10]
    add x12, x21, x10
    add x10, x10, #1
    cmp x10, #0x88
    strb w11, [x12, #0x74]
    b.ne hq_00417894
    mov x10, xzr
hq_004178b0:
    ldrb w11, [x19, x10]
    add x12, x21, x10
    add x10, x10, #1
    cmp x10, #0xcc
    strb w11, [x12, #0xfc]
    b.ne hq_004178b0
    dmb ish
    mov x10, xzr
    mov w11, wzr
hq_004178d4:
    add x12, x21, x10
    ldrb w12, [x12, #0x30]
    ldrb w13, [x9, x10]
    add x10, x10, #1
    cmp x10, #0x44
    eor w12, w13, w12
    and w12, w12, #0xff
    orr w11, w11, w12
    b.ne hq_004178d4
    cbnz w11, hq_00417964
    mov x10, xzr
    mov w9, wzr
hq_00417904:
    add x11, x21, x10
    ldrb w11, [x11, #0x74]
    ldrb w12, [x8, x10]
    add x10, x10, #1
    cmp x10, #0x88
    eor w11, w12, w11
    and w11, w11, #0xff
    orr w9, w9, w11
    b.ne hq_00417904
    cbnz w9, hq_00417964
    mov x9, xzr
    mov w8, wzr
hq_00417934:
    add x10, x21, x9
    ldrb w10, [x10, #0xfc]
    ldrb w11, [x19, x9]
    add x9, x9, #1
    cmp x9, #0xcc
    eor w10, w11, w10
    and w10, w10, #0xff
    orr w8, w8, w10
    b.ne hq_00417934
    cbnz w8, hq_00417964
    mov w8, #1
    str w8, [x21, #0x20]
hq_00417964:
    ldr x0, [x21, #0x10]
hq_00417968:
    stlr wzr, [x21]
hq_0041796c:
    ldp x20, x19, [sp, #0x20]
    ldp x22, x21, [sp, #0x10]
    ldr x30, [sp], #0x30
    ret
hq_0041797c:
    stp x30, x19, [sp, #-0x10]!
    nop
    adr x19, hq_0041e000
    cbz x0, hq_004179a0
    mov w8, #1
hq_00417990:
    ldaxr w9, [x19]
    stxr w10, w8, [x19]
    cbnz w10, hq_00417990
    cbz w9, hq_004179bc
hq_004179a0:
    add x8, x19, #8
    mov w9, #1
    mov w0, wzr
    stlr wzr, [x8]
    str w9, [x19, #4]
    dmb ish
    b hq_00417a4c
hq_004179bc:
    ldr w8, [x19, #0xc]
    cbz w8, hq_00417a2c
    ldr x8, [x19, #0x10]
    cmp x8, x0
    b.ne hq_00417a2c
    bl hq_00417a54
    cbz w0, hq_00417a2c
    mov w9, #0xb9b8
    mov x8, xzr
    movk w9, #0x2b, lsl #16
hq_004179e4:
    ldrb w10, [x8, x9]
    add x11, x19, x8
    add x8, x8, #1
    cmp x8, #0x44
    strb w10, [x11, #0x1c8]
    b.ne hq_004179e4
    mov w8, #1
    str w8, [x19, #0x2c]
    str wzr, [x19, #0xc]
    ldr x8, [x19, #0x10]
    add x8, x8, #1
    and x8, x8, #0xfffffffffffffffe
    str x8, [x19, #0x10]
    mov w8, #0x4732
    dmb ish
    movk w8, #0x434c, lsl #16
    str w8, [x19, #8]
    b hq_00417a48
hq_00417a2c:
    str wzr, [x19, #0xc]
    mov w0, wzr
    ldr x8, [x19, #0x10]
    add x8, x8, #1
    and x8, x8, #0xfffffffffffffffe
    str x8, [x19, #0x10]
    dmb ish
hq_00417a48:
    stlr wzr, [x19]
hq_00417a4c:
    ldp x30, x19, [sp], #0x10
    ret
hq_00417a54:
    str x30, [sp, #-0x20]!
    stp x20, x19, [sp, #0x10]
    bl hq_00417000
    cbz w0, hq_00417ac4
    nop
    adr x19, hq_0041e000
    ldr w8, [x19, #0x20]
    cbz w8, hq_00417ac0
    mov w8, #0xca88
    movk w8, #0x2b, lsl #16
    ldr w8, [x8]
    cmp w8, #1
    b.ne hq_00417ac0
    mov w20, #0xb7a8
    mov x9, xzr
    mov w8, wzr
    movk w20, #0x2b, lsl #16
hq_00417a98:
    add x10, x19, x9
    ldrb w11, [x20, x9]
    add x9, x9, #1
    ldrb w10, [x10, #0x74]
    cmp x9, #0x44
    eor w10, w10, w11
    and w10, w10, #0xff
    orr w8, w8, w10
    b.ne hq_00417a98
    cbz w8, hq_00417ad0
hq_00417ac0:
    mov w0, wzr
hq_00417ac4:
    ldp x20, x19, [sp, #0x10]
    ldr x30, [sp], #0x20
    ret
hq_00417ad0:
    add x0, x19, #0xfc
    mov w1, #1
    bl hq_00417d6c
    cbz w0, hq_00417ac4
    mov x8, xzr
    adrp x9, hq_00418000
    add x9, x9, #0x9c
    adrp x10, hq_00418000
    add x10, x10, #0xa8
hq_00417af4:
    ldrb w11, [x9, x8]
    add x11, x20, x11
    ldr w11, [x11, #0x210]
    ldrb w12, [x10, x8]
    add x12, x19, x12
    ldr w12, [x12, #0xfc]
    cmp w11, w12
    b.ne hq_00417ac0
    add x8, x8, #1
    cmp x8, #0xc
    b.ne hq_00417af4
    ldr w8, [x20, #0x240]
    cbnz w8, hq_00417ac0
    ldrb w8, [x20, #0x250]
    ldr w9, [x19, #0x110]
    cmp w9, #0
    cset w9, ne
    cmp w8, w9
    cset w0, eq
    b hq_00417ac4
hq_00417b44:
    nop
    adr x8, hq_0041e000
    add x8, x8, #8
    stlr wzr, [x8]
    ret
hq_00417b58:
    stp x30, x19, [sp, #-0x10]!
    nop
    adr x19, hq_0041e000
    ldr w8, [x19, #0xc]
    cbnz w8, hq_00417c20
    mov w8, #1
hq_00417b70:
    ldaxr w9, [x19]
    stxr w10, w8, [x19]
    cbnz w10, hq_00417b70
    cbz w9, hq_00417b98
    add x8, x19, #8
    mov w9, #1
    stlr wzr, [x8]
    str w9, [x19, #4]
    dmb ish
    b hq_00417c20
hq_00417b98:
    ldr x8, [x19, #0x10]
    add x8, x8, #1
    orr x8, x8, #1
    str x8, [x19, #0x10]
    bl hq_00417a54
    cbz w0, hq_00417c04
    mov w9, #0xb9b8
    mov x8, xzr
    movk w9, #0x2b, lsl #16
hq_00417bbc:
    ldrb w10, [x8, x9]
    add x11, x19, x8
    add x8, x8, #1
    cmp x8, #0x44
    strb w10, [x11, #0x1c8]
    b.ne hq_00417bbc
    mov w8, #1
    str w8, [x19, #0x2c]
    ldr x8, [x19, #0x10]
    add x8, x8, #1
    and x8, x8, #0xfffffffffffffffe
    str x8, [x19, #0x10]
    dmb ish
    cbz w0, hq_00417c1c
    mov w8, #0x4732
    movk w8, #0x434c, lsl #16
    str w8, [x19, #8]
    b hq_00417c1c
hq_00417c04:
    str wzr, [x19, #0x2c]
    ldr x8, [x19, #0x10]
    add x8, x8, #1
    and x8, x8, #0xfffffffffffffffe
    str x8, [x19, #0x10]
    dmb ish
hq_00417c1c:
    stlr wzr, [x19]
hq_00417c20:
    ldp x30, x19, [sp], #0x10
    ret
hq_00417c28:
    stp x30, x23, [sp, #-0x30]!
    stp x22, x21, [sp, #0x10]
    stp x20, x19, [sp, #0x20]
    mov w20, #0xb06c
    movk w20, #0x2b, lsl #16
    add x8, x20, #0x44
    cmp x0, x8
    mov w0, wzr
    b.ne hq_00417d1c
    mov x19, x1
    cbz x1, hq_00417d1c
    bl hq_00417000
    cbz w0, hq_00417d1c
    mov w8, #0xd0af
    movk w8, #0x2b, lsl #16
    cmp x19, x8
    b.hi hq_00417c74
    cmp x19, x20
    b.hi hq_00417d18
hq_00417c74:
    nop
    adr x21, hq_0041e000
    add x8, x21, #0x10
    ldar x22, [x8]
    tbnz w22, #0, hq_00417d18
    ldr w8, [x21, #0xc]
    cbnz w8, hq_00417d18
    ldr w8, [x21, #8]
    mov w23, #0x4732
    movk w23, #0x434c, lsl #16
    cmp w8, w23
    b.ne hq_00417d18
    ldr w8, [x21, #0x2c]
    cbz w8, hq_00417d18
    ldr w8, [x19, #0x2c]
    cmp w8, #0x37
    b.ne hq_00417d18
    mov x9, xzr
    mov w8, wzr
hq_00417cc0:
    add x10, x21, x9
    ldrb w11, [x19, x9]
    add x9, x9, #1
    ldrb w10, [x10, #0x1c8]
    cmp x9, #0x44
    eor w10, w10, w11
    and w10, w10, #0xff
    orr w8, w8, w10
    b.ne hq_00417cc0
    cbnz w8, hq_00417d18
    mov x9, xzr
hq_00417cec:
    add x10, x20, x9
    add x11, x21, x9
    add x9, x9, #1
    ldrb w10, [x10, #0x94c]
    ldrb w11, [x11, #0x1c8]
    cmp x9, #0x44
    eor w10, w11, w10
    and w10, w10, #0xff
    orr w8, w8, w10
    b.ne hq_00417cec
    cbz w8, hq_00417d2c
hq_00417d18:
    mov w0, wzr
hq_00417d1c:
    ldp x20, x19, [sp, #0x20]
    ldp x22, x21, [sp, #0x10]
    ldp x30, x23, [sp], #0x30
    ret
hq_00417d2c:
    bl hq_00417a54
    cbz w0, hq_00417d1c
    dmb ish
    add x8, x21, #0x10
    ldar x8, [x8]
    cmp x22, x8
    b.ne hq_00417d18
    ldr w8, [x21, #8]
    cmp w8, w23
    b.ne hq_00417d18
    ldr w8, [x21, #0xc]
    cbnz w8, hq_00417d18
    mov w8, #0x72
    mov w0, #1
    str w8, [x19, #0x2c]
    b hq_00417d1c
hq_00417d6c:
    ldr w9, [x0, #0x64]
    cmp w9, #0x37
    b.eq hq_00417d88
    mov w8, wzr
    cbz w1, hq_00417e04
    cmp w9, #0x70
    b.ne hq_00417e04
hq_00417d88:
    ldr w8, [x0, #4]
    cbnz w8, hq_00417e00
    ldr w8, [x0, #0xc]
    cmp w8, #5
    b.ne hq_00417e00
    ldr w8, [x0, #0x1c]
    cmp w8, #0xf
    b.ne hq_00417db0
    ldr w8, [x0, #0x38]
    cbz w8, hq_00417de0
hq_00417db0:
    ldr w8, [x0, #0x1c]
    cmp w8, #0x10
    b.ne hq_00417dc8
    ldr w8, [x0, #0x38]
    cmp w8, #1
    b.eq hq_00417de0
hq_00417dc8:
    ldr w8, [x0, #0x1c]
    cmp w8, #0x11
    b.ne hq_00417e00
    ldr w8, [x0, #0x38]
    cmp w8, #2
    b.ne hq_00417e00
hq_00417de0:
    ldr w8, [x0, #0x60]
    mov w9, #0x1770
    cmp w8, w9
    b.ne hq_00417e00
    ldr w8, [x0, #0x6c]
    cmp w8, #0
    cset w8, eq
    b hq_00417e04
hq_00417e00:
    mov w8, wzr
hq_00417e04:
    mov w0, w8
    ret

/* Color dispatch and native hook addresses (32-bit addresses). */
hq_00417e0c:
    .long 0x0041a000 /* data */
    .long 0x0041a080 /* data */
    .long 0x0041a100 /* data */
    .long 0x0041a180 /* data */
    .long 0x0041a200 /* data */
    .long 0x0041a800 /* data */
    .long 0x0041a700 /* data */
    .long 0x0041a900 /* data */
hq_00417e2c:
    .long 0xe1253cc0 /* data */
    .long 0xe1255d70 /* data */
    .long 0xe124ec20 /* data */
    .long 0xe1254df0 /* data */
    .long 0xe124e800 /* data */
    .long 0xe0c48890 /* data */
    .long 0xe0c49194 /* data */
    .long 0xe0c60210 /* data */

/* Assembled replacement gateways used by the color installer. */
hq_00417e4c:
    mov x16, #0x9000
    movk x16, #0x41, lsl #16
    br x16
    mov x16, #0x9300
    movk x16, #0x41, lsl #16
    br x16
    mov x16, #0x9600
    movk x16, #0x41, lsl #16
    br x16
    mov x16, #0x9900
    movk x16, #0x41, lsl #16
    br x16
    mov x16, #0x9c00
    movk x16, #0x41, lsl #16
    br x16
    mov x16, #0xa400
    movk x16, #0x41, lsl #16
    br x16
    mov x16, #0xa700
    movk x16, #0x41, lsl #16
    br x16
    mov x16, #0x6600
    movk x16, #0x41, lsl #16
    br x16

/* Short native instruction signatures compared by installer; not executed in this table. */
hq_00417eac:
    .long 0xaa0103f3 /* data */
    .long 0xa9025bf5 /* data */
    .long 0xaa0003f5 /* data */
    .long 0xa90363f7 /* data */
    .long 0xaa0103f3 /* data */
    .long 0xa9025bf5 /* data */
    .long 0xaa0003f5 /* data */
    .long 0x52800e40 /* data */
    .long 0x910003fd /* data */
    .long 0xf9400041 /* data */
    .long 0xd000dbe3 /* data */
    .long 0x9127c063 /* data */
    .long 0xf9400835 /* data */
    .long 0xa90153f3 /* data */
    .long 0xaa0003f4 /* data */
    .long 0xa90363f7 /* data */
    .long 0x910003fd /* data */
    .long 0xa90153f3 /* data */
    .long 0xaa0003f4 /* data */
    .long 0xf9400000 /* data */
    .long 0xa90353f3 /* data */
    .long 0xaa0003f4 /* data */
    .long 0x52800040 /* data */
    .long 0xa9045bf5 /* data */
    .long 0x97fff078 /* data */
    .long 0xb9403675 /* data */
    .long 0x52800040 /* data */
    .long 0x941f3679 /* data */
    .long 0xaa0003e5 /* data */
    .long 0xaa0603e2 /* data */
    .long 0x52800003 /* data */
    .long 0x5282ee01 /* data */
    .long 0xa9bc7bfd /* data */
    .long 0x910003fd /* data */
    .long 0xa90153f3 /* data */
    .long 0xa9bc7bfd /* data */
    .long 0x910003fd /* data */
    .long 0xa90153f3 /* data */
    .long 0xaa0003e2 /* data */
    .long 0xa9bf7bfd /* data */
    .long 0xaa0103e0 /* data */
    .long 0xa9ad7bfd /* data */
    .long 0x910003fd /* data */
    .long 0xa9025bf5 /* data */
    .long 0xa9be7bfd /* data */
    .long 0xd0714d81 /* data */
    .long 0x9127c021 /* data */
    .long 0xd10403ff /* data */
    .long 0xa9027bfd /* data */
    .long 0x910083fd /* data */
    .long 0xb9400ee0 /* data */
    .long 0xb903a280 /* data */
    .long 0xaa1403e0 /* data */
    .long 0xb070a101 /* data */
    .long 0x910ce026 /* data */
    .long 0xb9400004 /* data */
.org 0xf90

/* Color/format state template records, field offsets and private storage addresses. */
hq_00417f90:
    .long 0x01030500 /* data */
.org 0xf9c
    .long 0x00000001 /* data */
.org 0xfa8
    .long 0x00005f00 /* data */
    .long 0x01000000 /* data */
.org 0xfb4
    .long 0x00101010 /* data */
.org 0xfc4
    .long 0x00101010 /* data */
    .long 0x10100000 /* data */
    .long 0x00000010 /* data */
.org 0xfd4
    .long 0x01030500 /* data */
.org 0xfe0
    .long 0x00000001 /* data */
.org 0xfe8
    .long 0x00010000 /* data */
    .long 0x00005f00 /* data */
    .long 0x01000000 /* data */
.org 0xff8
    .long 0x00101010 /* data */
.org 0x1000
hq_00418000:
    .long 0x00000000 /* data */
.org 0x1008
    .long 0x00101010 /* data */
    .long 0x10100000 /* data */
    .long 0x00000010 /* data */
    .long 0x00001770 /* data */
    .long 0x0000176a /* data */
    .long 0x00000103 /* data */
    .long 0x01020a01 /* data */
    .long 0x05000101 /* data */
    .long 0x00000bb5 /* data */
    .long 0x00000103 /* data */
    .long 0x01020a01 /* data */
    .long 0x00000101 /* data */
    .long 0x00000bb5 /* data */
    .long 0x00000103 /* data */
    .long 0x01010801 /* data */
    .long 0x00000101 /* data */
.org 0x104c
    .long 0x00000005 /* data */
    .long 0x00000100 /* data */
    .long 0x00000001 /* data */
    .long 0x00001770 /* data */
    .long 0x0000176a /* data */
    .long 0x00000103 /* data */
    .long 0x01020a02 /* data */
    .long 0x05000101 /* data */
    .long 0x00000bb5 /* data */
    .long 0x00000103 /* data */
    .long 0x01020a01 /* data */
    .long 0x00000101 /* data */
    .long 0x00000bb5 /* data */
    .long 0x00000103 /* data */
    .long 0x01010801 /* data */
    .long 0x00000101 /* data */
.org 0x1090
    .long 0x00000005 /* data */
    .long 0x00000100 /* data */
    .long 0x00000001 /* data */
    .long 0x10080400 /* data */
    .long 0x24201c14 /* data */
    .long 0x3c342c28 /* data */
    .long 0x34040800 /* data */
    .long 0x6c1c0c24 /* data */
    .long 0xc0b86450 /* data */
.org 0x10b8
    .long 0x0041e000 /* data */
.org 0x10c0
    .long 0x0041e210 /* data */
.org 0x10f0
    b hq_0040a87c
    sub sp, sp, #0x50
    stp x30, x23, [sp, #0x20]
    stp x22, x21, [sp, #0x30]
    stp x20, x19, [sp, #0x40]
    mov x21, x0
    mov w0, #0xb448
    mov x19, x2
    movk w0, #0x2d, lsl #16
    mov x20, x1
    str wzr, [x2, #0x34]
    bl hq_00418d78
    sub x9, x0, #1
    mov x8, x0
    mov w0, wzr
    cmp x9, x21
    b.hs hq_00418498
    add x9, x8, #0x7f8
    cmp x9, x21
    b.ls hq_00418498
    sub x9, x21, x8
    mov x8, #0xa0a1
    mov x11, #-0xcc
    movk x8, #0xa0a0, lsl #16
    movk x8, #0xa0a0, lsl #32
    movk x8, #0xa0a0, lsl #48
    umulh x8, x9, x8
    lsr x10, x8, #7
    ubfx x8, x8, #7, #0x20
    mul x10, x10, x11
    cmn x10, x9
    mov w9, #-1
    ccmp x8, x9, #4, eq
    b.eq hq_00418494
    mov w22, #0xe43c
    mov w10, #0x4e47
    movk w22, #0x41, lsl #16
    movk w10, #0x5249, lsl #16
    ldur w9, [x22, #-0x3c]
    cmp w9, w10
    b.ne hq_00418494
    mov w9, #0x38
    mov w10, wzr
    umaddl x9, w8, w9, x22
    add x9, x9, #0xc
hq_004181a4:
    ldar x11, [x9]
    tbnz w11, #0, hq_00418494
    orr x12, x11, #1
hq_004181b0:
    ldaxr x13, [x9]
    cmp x13, x11
    b.ne hq_004181c8
    stlxr w13, x12, [x9]
    cbnz w13, hq_004181b0
    b hq_004181e8
hq_004181c8:
    add w10, w10, #1
    mov w0, wzr
    clrex
    cmp w10, #8
    b.ne hq_004181a4
    b hq_00418498
    mov w0, wzr
    ret
hq_004181e8:
    mov w10, #0x38
    mov w0, wzr
    umaddl x8, w8, w10, x22
    add x10, x11, #2
    add x8, x8, #0x40
    stlr wzr, [x8]
    sub x8, x22, #0x2c
    stlr x10, [x9]
    str x10, [x19, #0x40]
    ldar x9, [x8]
    cbz x9, hq_00418498
    tbnz w9, #0, hq_00418498
    add x10, x22, #4
    mov w11, #0x4947
    ldar w10, [x10]
    movk w11, #0x4f52, lsl #16
    cmp w10, w11
    b.ne hq_00418494
    ldur x10, [x22, #-0x24]
    cmp x10, x20
    b.ne hq_00418494
    mov w14, #0x3400
    mov w23, #0x6f08
    movk w14, #0x44, lsl #16
    movk w23, #0x41, lsl #16
    ldrb w10, [x23]
    ldrb w11, [x23, #1]
    ldrb w13, [x23, #2]
    ldrb w12, [x23, #3]
    ldrb w15, [x14]
    ldrb w16, [x14, #1]
    orr w15, w15, w16, lsl #8
    ldrb w16, [x14, #2]
    orr w15, w15, w16, lsl #16
    ldrb w16, [x14, #3]
    orr w15, w15, w16, lsl #24
    cmp w15, #1
    b.ne hq_00418494
    ldrb w15, [x14, #4]
    ldrb w16, [x14, #5]
    ldrb w17, [x14, #6]
    ldrb w14, [x14, #7]
    orr w15, w15, w16, lsl #8
    orr w15, w15, w17, lsl #16
    orr w14, w15, w14, lsl #24
    cmp w14, #0x37
    b.ne hq_00418494
    ldurb w14, [x23, #-8]
    ldurb w15, [x23, #-7]
    ldurb w16, [x23, #-6]
    ldurb w17, [x23, #-5]
    orr w14, w14, w15, lsl #8
    orr w14, w14, w16, lsl #16
    orr w14, w14, w17, lsl #24
    cbnz w14, hq_00418494
    ldurb w14, [x23, #-4]
    ldurb w15, [x23, #-3]
    ldurb w16, [x23, #-2]
    ldurb w17, [x23, #-1]
    orr w14, w14, w15, lsl #8
    orr w14, w14, w16, lsl #16
    orr w14, w14, w17, lsl #24
    cbnz w14, hq_00418494
    lsl w13, w13, #0x10
    orr w11, w13, w11, lsl #8
    orr w11, w11, w12, lsl #24
    ldur x12, [x22, #-0xc]
    orr w11, w11, w10
    cmp x12, w11, uxtw
    b.ne hq_00418494
    add x0, x23, #8
    stp w11, w10, [sp, #0x18]
    stp x9, x8, [sp, #8]
    bl hq_00418d78
    ldur x8, [x22, #-0x1c]
    cmp x0, x8
    b.ne hq_00418494
    ldrb w8, [x23, #0x18]
    ldrb w9, [x23, #0x19]
    ldrb w10, [x23, #0x1a]
    ldrb w11, [x23, #0x1b]
    ldr w12, [x22]
    orr w8, w8, w9, lsl #8
    mov w9, #1
    cmp w12, #1
    orr w8, w8, w10, lsl #16
    cinc w9, w9, hi
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_00418494
    ldrb w8, [x23, #0x1c]
    ldrb w9, [x23, #0x1d]
    ldrb w10, [x23, #0x1e]
    ldrb w11, [x23, #0x1f]
    orr w8, w8, w9, lsl #8
    mov w9, #0x5332
    movk w9, #0x4549, lsl #16
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_00418494
    add x0, x23, #0x28
    bl hq_00418d78
    cmp x0, x20
    b.ne hq_00418494
    add x0, x23, #0x40
    bl hq_00418d78
    ldur x8, [x22, #-0x14]
    cmp x0, x8
    b.ne hq_00418494
    ldrb w8, [x23, #0x38]
    ldrb w9, [x23, #0x39]
    ldrb w10, [x23, #0x3a]
    ldrb w11, [x23, #0x3b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.ne hq_00418494
    ldrb w8, [x23, #0x3c]
    ldrb w9, [x23, #0x3d]
    ldrb w10, [x23, #0x3e]
    ldrb w11, [x23, #0x3f]
    orr w8, w8, w9, lsl #8
    ldr w9, [x22]
    orr w8, w8, w10, lsl #16
    and w9, w9, #1
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_00418494
    ldrb w8, [x23]
    ldrb w9, [x23, #1]
    mov w0, wzr
    ldrb w10, [x23, #2]
    ldrb w11, [x23, #3]
    ldr w12, [sp, #0x1c]
    tbnz w12, #0, hq_00418498
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w9, w8, w11, lsl #24
    ldr w8, [sp, #0x18]
    cmp w9, w8
    b.ne hq_00418498
    ldr w1, [x22]
    mov x0, x20
    bl hq_00418e18
    cbz w0, hq_00418498
    stp x21, x20, [x19]
    mov x0, x20
    ldur x8, [x22, #-0x1c]
    str x8, [x19, #0x10]
    ldur x8, [x22, #-0x14]
    str x8, [x19, #0x18]
    ldur x8, [x22, #-0xc]
    str x8, [x19, #0x20]
    ldur w8, [x22, #-4]
    str w8, [x19, #0x28]
    ldr w8, [x22]
    str w8, [x19, #0x2c]
    bl hq_00418db8
    ldp x9, x8, [sp, #8]
    str w0, [x19, #0x30]
    str x9, [x19, #0x38]
    ldar x8, [x8]
    cmp x8, x9
    b.ne hq_00418494
    mov w8, #0x4947
    mov w0, #1
    movk w8, #0x4f52, lsl #16
    str w8, [x19, #0x34]
    b hq_00418498
hq_00418494:
    mov w0, wzr
hq_00418498:
    ldp x20, x19, [sp, #0x40]
    ldp x22, x21, [sp, #0x30]
    ldp x30, x23, [sp, #0x20]
    add sp, sp, #0x50
    ret
    b hq_0040ac38
    stp x30, x25, [sp, #-0x40]!
    stp x24, x23, [sp, #0x10]
    stp x22, x21, [sp, #0x20]
    stp x20, x19, [sp, #0x30]
    ldr w8, [x2, #0x34]
    mov w21, #0x4947
    mov x19, x2
    movk w21, #0x4f52, lsl #16
    cmp w8, w21
    b.ne hq_004185b4
    ldr x8, [x19]
    mov x20, x0
    cmp x8, x0
    b.ne hq_004185b4
    ldr x8, [x19, #8]
    cmp x8, x1
    b.ne hq_004185b4
    mov w22, #0xe448
    movk w22, #0x41, lsl #16
    sub x0, x22, #0x143, lsl #12
    bl hq_00418d78
    sub x9, x0, #1
    mov x8, x0
    mov w0, wzr
    cmp x9, x20
    b.hs hq_004185b8
    add x9, x8, #0x7f8
    cmp x9, x20
    b.ls hq_004185b8
    mov x9, #0xa0a1
    sub x8, x20, x8
    mov x11, #-0xcc
    movk x9, #0xa0a0, lsl #16
    movk x9, #0xa0a0, lsl #32
    movk x9, #0xa0a0, lsl #48
    umulh x9, x8, x9
    lsr x10, x9, #7
    ubfx x24, x9, #7, #0x20
    mul x10, x10, x11
    cmn x10, x8
    mov w8, #-1
    ccmp x24, x8, #4, eq
    b.eq hq_004185b4
    mov w8, #0x38
    umaddl x23, w24, w8, x22
    ldar x8, [x23]
    ldr x9, [x19, #0x40]
    cmp x8, x9
    b.ne hq_004185b4
    mov w8, wzr
hq_00418578:
    ldar x25, [x23]
    tbnz w25, #0, hq_004185b4
    orr x9, x25, #1
hq_00418584:
    ldaxr x10, [x23]
    cmp x10, x25
    b.ne hq_0041859c
    stlxr w10, x9, [x23]
    cbnz w10, hq_00418584
    b hq_004185d4
hq_0041859c:
    add w8, w8, #1
    mov w0, wzr
    clrex
    cmp w8, #8
    b.ne hq_00418578
    b hq_004185b8
hq_004185b4:
    mov w0, wzr
hq_004185b8:
    ldp x20, x19, [sp, #0x30]
    ldp x22, x21, [sp, #0x20]
    ldp x24, x23, [sp, #0x10]
    ldp x30, x25, [sp], #0x40
    ret
    mov w0, wzr
    ret
hq_004185d4:
    ldr x8, [x19, #0x40]
    cmp x25, x8
    b.ne hq_0041864c
    ldr w1, [x19, #0x2c]
    mov x0, x20
    bl hq_00418e18
    cbz w0, hq_00418650
    mov x0, x20
    bl hq_00418db8
    ldr w8, [x19, #0x30]
    cmp w0, w8
    b.ne hq_0041864c
    mov w8, #0x38
    umaddl x8, w24, w8, x22
    str wzr, [x8, #0x34]!
    stur x20, [x8, #-0x2c]
    ldr x9, [x19, #0x10]
    stur x9, [x8, #-0x24]
    ldr x9, [x19, #0x18]
    stur x9, [x8, #-0x1c]
    ldr x9, [x19, #0x20]
    stur x9, [x8, #-0x14]
    ldr w9, [x19, #0x28]
    stur w9, [x8, #-0xc]
    stur w0, [x8, #-8]
    mov w0, #1
    ldr w9, [x19, #0x2c]
    stur w9, [x8, #-4]
    stlr w21, [x8]
    b hq_00418650
hq_0041864c:
    mov w0, wzr
hq_00418650:
    add x8, x25, #2
    stlr x8, [x23]
    b hq_004185b8
hq_0041865c:
    b hq_00403e34
    stp x26, x25, [sp, #0x10]
    stp x24, x23, [sp, #0x20]
    stp x22, x21, [sp, #0x30]
    stp x20, x19, [sp, #0x40]
    mov x21, x0
    mov w0, wzr
    cbz x1, hq_00418aa0
    cbz x21, hq_00418aa0
    mov w19, w2
    cmp w2, #3
    b.hi hq_00418aa0
    mov x20, x1
    tst x1, #3
    b.ne hq_00418a9c
    mov w8, #0x3400
    movk w8, #0x44, lsl #16
    ldrb w9, [x8]
    ldrb w10, [x8, #1]
    ldrb w11, [x8, #2]
    ldrb w12, [x8, #3]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cmp w9, #1
    b.ne hq_00418a9c
    ldrb w9, [x8, #4]
    ldrb w10, [x8, #5]
    ldrb w11, [x8, #6]
    ldrb w8, [x8, #7]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w8, w9, w8, lsl #24
    cmp w8, #0x37
    b.ne hq_00418a9c
    bl hq_00418ce0
    cbz w0, hq_00418aa0
    mov w25, #0x6f08
    mov w0, wzr
    movk w25, #0x41, lsl #16
    ldrb w8, [x25]
    ldrb w9, [x25, #1]
    ldrb w11, [x25, #2]
    ldrb w10, [x25, #3]
    tbnz w8, #0, hq_00418aa0
    lsl w11, w11, #0x10
    orr w9, w11, w9, lsl #8
    orr w9, w9, w10, lsl #24
    orr w24, w9, w8
    cbz w24, hq_00418aa0
    ldurb w8, [x25, #-8]
    ldurb w9, [x25, #-7]
    ldurb w10, [x25, #-6]
    ldurb w11, [x25, #-5]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_00418a9c
    ldurb w8, [x25, #-4]
    ldurb w9, [x25, #-3]
    ldurb w10, [x25, #-2]
    ldurb w11, [x25, #-1]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_00418a9c
    add x0, x25, #8
    bl hq_00418d78
    cmp x0, x21
    b.ne hq_00418a9c
    ldrb w8, [x25, #0x18]
    ldrb w9, [x25, #0x19]
    cmp w19, #1
    ldrb w10, [x25, #0x1a]
    ldrb w11, [x25, #0x1b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w22, w8, w11, lsl #24
    mov w8, #1
    cinc w8, w8, hi
    cmp w22, w8
    b.ne hq_00418a9c
    ldrb w8, [x25, #0x1c]
    ldrb w9, [x25, #0x1d]
    ldrb w10, [x25, #0x1e]
    ldrb w11, [x25, #0x1f]
    orr w8, w8, w9, lsl #8
    mov w9, #0x5332
    movk w9, #0x4549, lsl #16
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_00418a9c
    ldrb w8, [x25, #0x20]
    ldrb w9, [x25, #0x21]
    ldrb w10, [x25, #0x22]
    ldrb w11, [x25, #0x23]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.eq hq_00418818
    ldrb w8, [x25, #0x20]
    ldrb w9, [x25, #0x21]
    ldrb w10, [x25, #0x22]
    ldrb w11, [x25, #0x23]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #2
    b.ne hq_00418a9c
hq_00418818:
    ldrb w8, [x25, #0x38]
    ldrb w9, [x25, #0x39]
    ldrb w10, [x25, #0x3a]
    ldrb w11, [x25, #0x3b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.ne hq_00418a9c
    ldrb w8, [x25, #0x3c]
    ldrb w9, [x25, #0x3d]
    ldrb w10, [x25, #0x3e]
    ldrb w11, [x25, #0x3f]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w26, w8, w11, lsl #24
    and w8, w19, #1
    cmp w26, w8
    b.ne hq_00418a9c
    add x0, x25, #0x40
    bl hq_00418d78
    cmp x0, x20
    b.ne hq_00418a9c
    add x0, x25, #0x28
    bl hq_00418d78
    mov x23, x0
    mov w0, #0xb450
    movk w0, #0x2d, lsl #16
    bl hq_00418d78
    sub x9, x0, #1
    mov x8, x0
    mov w0, wzr
    cmp x9, x23
    b.hs hq_00418aa0
    add x9, x8, #0xbf4
    cmp x9, x23
    b.ls hq_00418aa0
    sub x9, x23, x8
    mov x8, #0xa0a1
    mov x11, #-0xcc
    movk x8, #0xa0a0, lsl #16
    mov w0, wzr
    movk x8, #0xa0a0, lsl #32
    movk x8, #0xa0a0, lsl #48
    umulh x8, x9, x8
    lsr x10, x8, #7
    mul x10, x10, x11
    cmn x10, x9
    b.ne hq_00418aa0
    ubfx x8, x8, #7, #0x20
    cmp x8, #2
    b.ne hq_00418aa0
    ldrb w8, [x20, #0x90]
    ldrb w9, [x20, #0x91]
    ldrb w10, [x20, #0x92]
    ldrb w11, [x20, #0x93]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w26
    b.ne hq_00418a9c
    ldrb w8, [x20, #0xff0]
    ldrb w9, [x20, #0xff1]
    cmp w19, #1
    ldrb w10, [x20, #0xff2]
    ldrb w11, [x20, #0xff3]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w3, w8, w11, lsl #24
    mov w8, #3
    cinc w8, w8, hi
    cmp w3, w8
    b.ne hq_00408cb0
hq_0041893c:
    ldrb w8, [x23, #0x1c]
    ldrb w9, [x23, #0x1d]
    cmp w19, #1
    ldrb w10, [x23, #0x1e]
    ldrb w11, [x23, #0x1f]
    orr w8, w8, w9, lsl #8
    mov w9, #0x10
    cinc w9, w9, hi
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_00418a9c
    ldrb w8, [x23, #0x38]
    ldrb w9, [x23, #0x39]
    ldrb w10, [x23, #0x3a]
    ldrb w11, [x23, #0x3b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w22
    b.ne hq_00418a9c
    cbz w26, hq_004189b4
    add x8, x25, #0x2b8
    add x0, x20, #0x24c
    add x2, x20, #0xf54
    mov w1, #1
    mov w4, w22
    blr x8
    cbnz w0, hq_004189cc
    b hq_00418aa0
hq_004189b4:
    mov w8, #0x4c00
    add x0, x20, #0x24c
    mov w1, #0x7f
    movk w8, #0x44, lsl #16
    blr x8
    cbz w0, hq_00408c90
hq_004189cc:
    ldrb w8, [x25]
    ldrb w9, [x25, #1]
    ldrb w10, [x25, #2]
    ldrb w11, [x25, #3]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w24, w8
    b.ne hq_00418a9c
    add x0, x25, #0x28
    bl hq_00418d78
    cmp x0, x23
    b.ne hq_00418a9c
    ldrb w8, [x25, #0x38]
    ldrb w9, [x25, #0x39]
    ldrb w10, [x25, #0x3a]
    ldrb w11, [x25, #0x3b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.ne hq_00418a9c
    mov w8, #0xe410
    mov w10, #0x4e47
    movk w8, #0x41, lsl #16
    movk w10, #0x5249, lsl #16
    ldur w9, [x8, #-0x10]
    cmp w9, w10
    b.eq hq_00418a5c
    mov w10, #0x4e47
    sub x9, x8, #0x10
    movk w10, #0x5249, lsl #16
hq_00418a4c:
    ldaxr w11, [x9]
    cbnz w11, hq_00418b18
    stlxr w11, w10, [x9]
    cbnz w11, hq_00418a4c
hq_00418a5c:
    mov w10, wzr
hq_00418a60:
    ldar x9, [x8]
    tbnz w9, #0, hq_00418a9c
    orr x11, x9, #1
hq_00418a6c:
    ldaxr x12, [x8]
    cmp x12, x9
    b.ne hq_00418a84
    stlxr w12, x11, [x8]
    cbnz w12, hq_00418a6c
    b hq_00418ab8
hq_00418a84:
    add w10, w10, #1
    mov w0, wzr
    clrex
    cmp w10, #8
    b.ne hq_00418a60
    b hq_00418aa0
hq_00418a9c:
    mov w0, wzr
hq_00418aa0:
    ldp x20, x19, [sp, #0x40]
    ldp x22, x21, [sp, #0x30]
    ldp x24, x23, [sp, #0x20]
    ldp x26, x25, [sp, #0x10]
    ldr x30, [sp], #0x50
    ret
hq_00418ab8:
    sub x10, x8, #8
hq_00418abc:
    ldaxr w11, [x10]
    add w12, w11, #1
    stlxr w13, w12, [x10]
    cbnz w13, hq_00418abc
    adds w0, w11, #1
    b.lo hq_00418adc
    mov w0, wzr
    b hq_00418b0c
hq_00418adc:
    mov w10, #0xe410
    mov w11, #0x4947
    movk w10, #0x41, lsl #16
    movk w11, #0x4f52, lsl #16
    str wzr, [x10, #0x30]!
    stur x23, [x10, #-0x28]
    stur x21, [x10, #-0x20]
    stur x20, [x10, #-0x18]
    stur x24, [x10, #-0x10]
    stur w0, [x10, #-8]
    stur w19, [x10, #-4]
    stlr w11, [x10]
hq_00418b0c:
    add x9, x9, #2
    stlr x9, [x8]
    b hq_00418aa0
hq_00418b18:
    mov w0, wzr
    clrex
    b hq_00418aa0
hq_00418b24:
    b hq_0040b348
    stp x26, x25, [sp, #0x10]
    stp x24, x23, [sp, #0x20]
    stp x22, x21, [sp, #0x30]
    stp x20, x19, [sp, #0x40]
    mov w22, #0xe448
    mov x20, x0
    cmp w1, #3
    movk w22, #0x41, lsl #16
    mov w0, wzr
    ldur w8, [x22, #-0x48]
    b.hi hq_00418cc8
    mov w9, #0x4e47
    movk w9, #0x5249, lsl #16
    cmp w8, w9
    b.ne hq_00418cc8
    mov w0, #0xb448
    mov w19, w1
    movk w0, #0x2d, lsl #16
    bl hq_00418d78
    sub x9, x0, #1
    mov x8, x0
    mov w0, wzr
    cmp x9, x20
    b.hs hq_00418cc8
    add x9, x8, #0x7f8
    cmp x9, x20
    b.ls hq_00418cc8
    mov x9, #0xa0a1
    sub x8, x20, x8
    mov x11, #-0xcc
    movk x9, #0xa0a0, lsl #16
    movk x9, #0xa0a0, lsl #32
    movk x9, #0xa0a0, lsl #48
    umulh x9, x8, x9
    lsr x10, x9, #7
    ubfx x23, x9, #7, #0x20
    mul x10, x10, x11
    cmn x10, x8
    mov w8, #-1
    ccmp x23, x8, #4, eq
    b.eq hq_00418cc4
    mov w8, #0x38
    umaddl x24, w23, w8, x22
    ldar x25, [x24]
    and x8, x25, #1
    cmp x25, #0
    ccmp x8, #0, #0, ne
    b.ne hq_00418cc4
    mov w8, #0x38
    mov w27, #0x4947
    umaddl x8, w23, w8, x22
    movk w27, #0x4f52, lsl #16
    add x26, x8, #0x34
    ldar w8, [x26]
    cmp w8, w27
    b.ne hq_00418cc4
    mov w8, #0x38
    umaddl x8, w23, w8, x22
    ldr x8, [x8, #8]
    cmp x8, x20
    b.ne hq_00418cc4
    mov w8, #0x38
    umaddl x8, w23, w8, x22
    ldr w8, [x8, #0x30]
    cmp w8, w19
    b.ne hq_00418cc4
    mov w8, #0x38
    umaddl x8, w23, w8, x22
    ldr w8, [x8, #0x28]
    cbz w8, hq_00418cc4
    mov w8, #0x38
    umaddl x8, w23, w8, x22
    ldr x8, [x8, #0x10]
    cbz x8, hq_00418cc4
    mov w8, #0x38
    umaddl x8, w23, w8, x22
    ldr x8, [x8, #0x18]
    cbz x8, hq_00418cc4
    mov w8, #0x38
    umaddl x8, w23, w8, x22
    ldr x9, [x8, #0x20]!
    cbz x9, hq_00418cc4
    ldr x8, [x8]
    tbnz w8, #0, hq_00418cc4
    mov x0, x20
    bl hq_00418db8
    mov w21, w0
    mov x0, x20
    mov w1, w19
    bl hq_00418e18
    cbz w0, hq_00418cc8
    mov w8, #0x38
    umaddl x8, w23, w8, x22
    ldr w8, [x8, #0x2c]
    cmp w21, w8
    b.ne hq_00418cc4
    ldar w8, [x26]
    cmp w8, w27
    b.ne hq_00418cc4
    ldar x8, [x24]
    cmp x8, x25
    cset w0, eq
    b hq_00418cc8
hq_00418cc4:
    mov w0, wzr
hq_00418cc8:
    ldp x20, x19, [sp, #0x40]
    ldp x22, x21, [sp, #0x30]
    ldp x24, x23, [sp, #0x20]
    ldp x26, x25, [sp, #0x10]
    ldp x30, x27, [sp], #0x50
    ret
hq_00418ce0:
    mov w8, #0x6ae8
    movk w8, #0xe141, lsl #16
    ldrb w9, [x8]
    ldrb w10, [x8, #1]
    ldrb w11, [x8, #2]
    ldrb w12, [x8, #3]
    orr w9, w9, w10, lsl #8
    mov w10, #0xe010
    movk w10, #0xd29c, lsl #16
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cmp w9, w10
    b.ne hq_00418d70
    ldrb w9, [x8, #4]
    ldrb w10, [x8, #5]
    ldrb w11, [x8, #6]
    ldrb w12, [x8, #7]
    orr w9, w9, w10, lsl #8
    mov w10, #0x830
    movk w10, #0xf2a0, lsl #16
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cmp w9, w10
    b.ne hq_00418d70
    ldrb w9, [x8, #8]
    ldrb w10, [x8, #9]
    ldrb w11, [x8, #0xa]
    ldrb w8, [x8, #0xb]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w8, w9, w8, lsl #24
    mov w9, #0x200
    movk w9, #0xd61f, lsl #16
    cmp w8, w9
    cset w0, eq
    ret
hq_00418d70:
    mov w0, wzr
    ret
hq_00418d78:
    ldrb w8, [x0]
    ldrb w9, [x0, #1]
    ldrb w10, [x0, #2]
    ldrb w11, [x0, #3]
    ldrb w12, [x0, #4]
    ldrb w13, [x0, #5]
    orr x8, x8, x9, lsl #8
    ldrb w9, [x0, #6]
    orr x8, x8, x10, lsl #16
    ldrb w10, [x0, #7]
    orr x8, x8, x11, lsl #24
    orr x8, x8, x12, lsl #32
    orr x8, x8, x13, lsl #40
    orr x8, x8, x9, lsl #48
    orr x0, x8, x10, lsl #56
    ret
hq_00418db8:
    mov w8, #0x9dc5
    mov w11, #0x193
    mov x9, xzr
    movk w8, #0x811c, lsl #16
    nop
    adr x10, hq_00418f60
    movk w11, #0x100, lsl #16
hq_00418dd4:
    ldrb w12, [x10, x9]
    add x9, x9, #1
    cmp x9, #8
    add x12, x0, x12
    ldrb w13, [x12]
    ldrb w14, [x12, #1]
    ldrb w15, [x12, #2]
    ldrb w12, [x12, #3]
    orr w13, w13, w14, lsl #8
    orr w13, w13, w15, lsl #16
    orr w12, w13, w12, lsl #24
    eor w8, w12, w8
    mul w8, w8, w11
    b.ne hq_00418dd4
    cmp w8, #1
    csinc w0, w8, wzr, hi
    ret
hq_00418e18:
    cmp w1, #3
    b.hi hq_00418f58
    ldrb w8, [x0, #4]
    ldrb w9, [x0, #5]
    ldrb w10, [x0, #6]
    ldrb w11, [x0, #7]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_00418f58
    ldrb w8, [x0, #0xc]
    ldrb w9, [x0, #0xd]
    ldrb w10, [x0, #0xe]
    ldrb w11, [x0, #0xf]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #5
    b.ne hq_00418f58
    ldrb w8, [x0, #0x1c]
    ldrb w9, [x0, #0x1d]
    cmp w1, #1
    ldrb w10, [x0, #0x1e]
    ldrb w11, [x0, #0x1f]
    orr w8, w8, w9, lsl #8
    mov w9, #0x10
    cinc w9, w9, hi
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_00418f58
    ldrb w8, [x0, #0x38]
    ldrb w9, [x0, #0x39]
    cmp w1, #1
    ldrb w10, [x0, #0x3a]
    ldrb w11, [x0, #0x3b]
    orr w8, w8, w9, lsl #8
    mov w9, #1
    cinc w9, w9, hi
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_00418f58
    ldrb w8, [x0, #0x48]
    ldrb w9, [x0, #0x49]
    ldrb w10, [x0, #0x4a]
    ldrb w11, [x0, #0x4b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_00418f58
    ldrb w8, [x0, #0x60]
    ldrb w9, [x0, #0x61]
    ldrb w10, [x0, #0x62]
    ldrb w11, [x0, #0x63]
    orr w8, w8, w9, lsl #8
    mov w9, #0x1770
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_00418f58
    ldrb w8, [x0, #0x64]
    ldrb w9, [x0, #0x65]
    ldrb w10, [x0, #0x66]
    ldrb w11, [x0, #0x67]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #0x37
    b.ne hq_00418f58
    ldrb w8, [x0, #0x6c]
    ldrb w9, [x0, #0x6d]
    ldrb w10, [x0, #0x6e]
    ldrb w11, [x0, #0x6f]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #0
    cset w0, eq
    ret
hq_00418f58:
    mov w0, wzr
    ret

/* Movie/context field offset list. */
hq_00418f60:
    .long 0x381c0c04 /* data */
    .long 0x6c646048 /* data */
.org 0x2000

.section .hq_support_2440c,"ax"
/* File 0x2440c..0x27000; RAM 0x41940c. */
.org 0x1f4
    stp x29, x30, [sp, #-0x40]!
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    stp x21, x22, [sp, #0x20]
    stp x23, x24, [sp, #0x30]
    mov x19, x0
    mov x20, x1
    bl hq_0041a100
    sub sp, sp, #0xb0
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    mrs x9, nzcv
    stp x18, x9, [sp, #0x90]
    str x30, [sp, #0xa0]
    cbnz x0, hq_00419664
    mov x0, x19
    mov x1, x20
    bl hq_00417c28
hq_00419664:
    ldr x30, [sp, #0xa0]
    ldp x18, x9, [sp, #0x90]
    msr nzcv, x9
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    add sp, sp, #0xb0
    ldp x19, x20, [sp, #0x10]
    ldp x21, x22, [sp, #0x20]
    ldp x23, x24, [sp, #0x30]
    ldp x29, x30, [sp], #0x40
    ret
.org 0x4f4
    stp x29, x30, [sp, #-0x40]!
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    stp x21, x22, [sp, #0x20]
    stp x23, x24, [sp, #0x30]
    mov x19, x0
    mov x20, x1
    sub sp, sp, #0xb0
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    mrs x9, nzcv
    stp x18, x9, [sp, #0x90]
    str x30, [sp, #0xa0]
    bl hq_0041779c
    mov x21, x0
    ldr x30, [sp, #0xa0]
    ldp x18, x9, [sp, #0x90]
    msr nzcv, x9
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    add sp, sp, #0xb0
    bl hq_0041a180
    sub sp, sp, #0xb0
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    mrs x9, nzcv
    stp x18, x9, [sp, #0x90]
    str x30, [sp, #0xa0]
    mov x0, x21
    bl hq_0041797c
    ldr x30, [sp, #0xa0]
    ldp x18, x9, [sp, #0x90]
    msr nzcv, x9
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    add sp, sp, #0xb0
    ldp x19, x20, [sp, #0x10]
    ldp x21, x22, [sp, #0x20]
    ldp x23, x24, [sp, #0x30]
    ldp x29, x30, [sp], #0x40
    ret
.org 0x7f4
    stp x29, x30, [sp, #-0x40]!
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    stp x21, x22, [sp, #0x20]
    stp x23, x24, [sp, #0x30]
    mov x19, x0
    mov x20, x1
    sub sp, sp, #0xb0
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    mrs x9, nzcv
    stp x18, x9, [sp, #0x90]
    str x30, [sp, #0xa0]
    bl hq_00417b44
    ldr x30, [sp, #0xa0]
    ldp x18, x9, [sp, #0x90]
    msr nzcv, x9
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    add sp, sp, #0xb0
    bl hq_0041a200
    sub sp, sp, #0xb0
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    mrs x9, nzcv
    stp x18, x9, [sp, #0x90]
    str x30, [sp, #0xa0]
    bl hq_00417b58
    ldr x30, [sp, #0xa0]
    ldp x18, x9, [sp, #0x90]
    msr nzcv, x9
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    add sp, sp, #0xb0
    ldp x19, x20, [sp, #0x10]
    ldp x21, x22, [sp, #0x20]
    ldp x23, x24, [sp, #0x30]
    ldp x29, x30, [sp], #0x40
    ret
.org 0xbf4
    stp x29, x30, [sp, #-0x40]!
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    mov x16, #0x3ccc
    movk x16, #0xe125, lsl #16
    br x16
.org 0xc74
    stp x29, x30, [sp, #-0x40]!
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    mov x16, #0x5d7c
    movk x16, #0xe125, lsl #16
    br x16
.org 0xcf4
hq_0041a100:
    mov x2, x0
    stp x29, x30, [sp, #-0x10]!
    mov x0, x1
    mov x16, #0xec2c
    movk x16, #0xe124, lsl #16
    br x16
.org 0xd74
hq_0041a180:
    stp x29, x30, [sp, #-0x130]!
    mov x29, sp
    stp x21, x22, [sp, #0x20]
    mov x16, #0x4dfc
    movk x16, #0xe125, lsl #16
    br x16
.org 0xdf4
hq_0041a200:
    stp x29, x30, [sp, #-0x20]!
    adrp x1, hq_e2dcc000
    add x1, x1, #0x9f0
    mov x16, #0xe80c
    movk x16, #0xe124, lsl #16
    br x16
.org 0xff4
    stp x29, x30, [sp, #-0x40]!
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    stp x21, x22, [sp, #0x20]
    stp x23, x24, [sp, #0x30]
    mov x19, x0
    mov x20, x1
    sub sp, sp, #0xb0
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    mrs x9, nzcv
    stp x18, x9, [sp, #0x90]
    str x30, [sp, #0xa0]
    bl hq_00417350
    ldr x30, [sp, #0xa0]
    ldp x18, x9, [sp, #0x90]
    msr nzcv, x9
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    add sp, sp, #0xb0
    bl hq_0041a800
    ldp x19, x20, [sp, #0x10]
    ldp x21, x22, [sp, #0x20]
    ldp x23, x24, [sp, #0x30]
    ldp x29, x30, [sp], #0x40
    ret
.org 0x12f4
    ldr w0, [x23, #0xc]
    str w0, [x20, #0x3a0]
    mov x0, x20
    sub sp, sp, #0xb0
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    mrs x9, nzcv
    stp x18, x9, [sp, #0x90]
    str x30, [sp, #0xa0]
    mov x0, x20
    mov x1, x23
    bl hq_004173a0
    ldr x30, [sp, #0xa0]
    ldp x18, x9, [sp, #0x90]
    msr nzcv, x9
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    add sp, sp, #0xb0
    mov x16, #0x91a0
    movk x16, #0xe0c4, lsl #16
    br x16
.org 0x13f4
hq_0041a800:
    sub sp, sp, #0x100
    stp x29, x30, [sp, #0x20]
    add x29, sp, #0x20
    mov x16, #0x889c
    movk x16, #0xe0c4, lsl #16
    br x16
.org 0x1474
    ldr w0, [x23, #0xc]
    str w0, [x20, #0x3a0]
    mov x0, x20
    mov x16, #0x91a0
    movk x16, #0xe0c4, lsl #16
    br x16
.org 0x14f4
hq_0041a900:
    adrp x1, hq_e183b000
    add x6, x1, #0x338
    ldr w4, [x0]
    mov x16, #0x21c
    movk x16, #0xe0c6, lsl #16
    br x16
.org 0x1bf4
hq_0041b000:
    stp x29, x30, [sp, #-0x30]!
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    mov x19, x0
    str wzr, [sp, #0x2c]
    bl hq_0041a900
    str w0, [sp, #0x20]
    cbnz w0, hq_0041b39c
    ldr x9, [sp, #8]
    mov x10, #0x62b8
    movk x10, #0xe0c4, lsl #16
    cmp x9, x10
    b.ne hq_0041b39c
    cmp w19, #0
    b.eq hq_0041b39c
    cmp x22, x19
    b.ne hq_0041b39c
    add x9, x21, #0x2a4
    cmp x9, x19
    b.ne hq_0041b39c
    bl hq_00443d10
    cbz w0, hq_0041b12c
    nop
    nop
    mov x9, #0x3d00
    movk x9, #0x44, lsl #16
    ldr w10, [x9]
    mov w11, #0x5148
    movk w11, #0x3149, lsl #16
    cmp w10, w11
    b.ne hq_0041b39c
    ldr w10, [x9, #4]
    cmp w10, #1
    b.ne hq_0041b39c
    ldr w10, hq_00443400
    cmp w10, #1
    b.ne hq_0041b39c
    ldr w10, [x19, #0x28]
    cmp w10, #0x1c
    b.ne hq_0041b39c
    b hq_00407800
    cbnz w10, hq_0041b39c
hq_0041b0a8:
    ldr w10, [x19, #0x30]
    cmp w10, #5
    b.ne hq_0041b39c
    adr x9, hq_0041b3b8
    add x10, x19, #8
    mov w11, #8
hq_0041b0c0:
    ldr w12, [x9], #4
    ldr w13, [x10], #4
    cmp w12, w13
    b.ne hq_0041b39c
    subs w11, w11, #1
    b.ne hq_0041b0c0
    mov x0, x20
    mov w1, #0x7f
    bl hq_00444c00
    cbz w0, hq_0041b0f8
    bl hq_00409388
    b hq_0041b114
    nop
    nop
hq_0041b0f8:
    mov x0, x19
    mov x1, x20
    mov x2, x21
    bl hq_00409740
    cbz w0, hq_0041b39c
    b hq_0041b114
    nop
hq_0041b114:
    mov x0, x21
    bl hq_00444000
    cbz w0, hq_0041b39c
    mov w9, #0x37
    str w9, [x19, #0x28]
    b hq_0041b39c
hq_0041b12c:
    ldr w9, [x19, #0x28]
    cmp w9, #0x70
    b.ne hq_0041b39c
    ldr w9, [x19, #0x2c]
    cbnz w9, hq_0041b39c
    ldr w9, [x19, #0x30]
    cmp w9, #5
    b.ne hq_0041b39c
    adr x9, hq_0041b3d8
    mov x10, x19
    mov w11, #0xa
hq_0041b158:
    ldr w12, [x9], #4
    ldr w13, [x10], #4
    cmp w12, w13
    b.ne hq_0041b39c
    subs w11, w11, #1
    b.ne hq_0041b158
    mov x0, x21
    bl hq_00444000
    cbz w0, hq_0041b18c
    mov w9, #0
    str w9, [sp, #0x24]
    str w9, [sp, #0x28]
    b hq_0041b1d0
hq_0041b18c:
    mov x0, x21
    ldr x1, [sp, #0x48]
    bl hq_00414000
    cbz w0, hq_0041b1b0
    mov w9, #3
    str w9, [sp, #0x24]
    mov w9, #1
    str w9, [sp, #0x28]
    b hq_0041b1d0
hq_0041b1b0:
    mov x0, x21
    ldr x1, [sp, #0x48]
    bl hq_0044515c
    cbz w0, hq_0041b39c
    mov w9, #4
    str w9, [sp, #0x24]
    mov w9, #2
    str w9, [sp, #0x28]
hq_0041b1d0:
    ldr w9, [sp, #0x24]
    cbnz w9, hq_0041b1ec
    mov x10, #0x6f20
    movk x10, #0x41, lsl #16
    ldr w10, [x10]
    cmp w10, #2
    b.eq hq_0041b39c
hq_0041b1ec:
    cmp w9, #3
    b.eq hq_0041b204
    mov x0, x21
    ldr x1, [sp, #0x48]
    bl hq_00414000
    cbz w0, hq_0041b26c
hq_0041b204:
    mov x9, #0xabdc
    movk x9, #0x27, lsl #16
    ldr w10, [x9]
    str w10, [sp, #0x2c]
    mov x11, #0x3400
    movk x11, #0x41, lsl #16
    str w10, [x11, #0x14]
    ldr w12, [sp, #0x24]
    str w12, [x11, #0x18]
    ldr w12, [x19, #0x28]
    str w12, [x11, #0x1c]
    str w12, [x11, #0x20]
    mov w12, #2
    str w12, [x11, #0x24]
    sub w10, w10, #1
    cmp w10, #2
    b.ls hq_0041b26c
    ldr w10, [sp, #0x2c]
    mov x9, x11
    cbz w10, hq_0041b258
    add x9, x9, #0x10
hq_0041b258:
    ldr w12, [x9]
    add w12, w12, #1
    str w12, [x9]
    str wzr, [x11, #0x24]
    b hq_0041b39c
hq_0041b26c:
    ldr x9, [sp, #0x48]
    mov x10, #0x8edc
    movk x10, #0xe0c4, lsl #16
    cmp x9, x10
    b.eq hq_0041b2cc
    mov x10, #0x6440
    movk x10, #0xe0c4, lsl #16
    cmp x9, x10
    b.eq hq_0041b2b0
    mov x10, #0x8dbc
    movk x10, #0xe0c5, lsl #16
    cmp x9, x10
    b.eq hq_0041b2b0
    mov x10, #0x8f98
    movk x10, #0xe0c5, lsl #16
    cmp x9, x10
    b.ne hq_0041b39c
hq_0041b2b0:
    ldr x9, [sp, #0x50]
    cmp x9, x21
    b.ne hq_0041b39c
    mov x0, x21
    bl hq_0041751c
    cbz w0, hq_0041b39c
    b hq_0041b308
hq_0041b2cc:
    ldr x0, [sp, #0x50]
    add x9, x21, #0x258
    cmp x0, x9
    b.ne hq_0041b39c
    ldr x9, [sp, #0x70]
    cbz x9, hq_0041b39c
    ldr x10, [x9]
    cmp x10, x0
    b.ne hq_0041b39c
    ldr w1, [x9, #0xc]
    add x2, x9, #0x10
    ldr w3, [sp, #0x24]
    ldr w4, [sp, #0x28]
    bl hq_004171c0
    cbz w0, hq_0041b39c
hq_0041b308:
    ldr w9, [sp, #0x24]
    cmp w9, #3
    b.eq hq_0041b330
    cmp w9, #4
    b.ne hq_0041b358
    ldr w9, [sp, #0x28]
    cmp w9, #2
    b.ne hq_0041b39c
    mov w2, #3
    b hq_0041b340
hq_0041b330:
    ldr w9, [sp, #0x28]
    cmp w9, #1
    b.ne hq_0041b39c
    mov w2, #1
hq_0041b340:
    mov x0, x21
    mov x9, #0x6f48
    movk x9, #0x41, lsl #16
    ldr x1, [x9]
    bl hq_0041865c
    cbz w0, hq_0041b39c
hq_0041b358:
    b hq_00407e00
hq_0041b35c:
    str w9, [x19, #0x28]
    ldr w10, [sp, #0x2c]
    cbz w10, hq_0041b39c
    mov x11, #0x3400
    movk x11, #0x41, lsl #16
    sub w10, w10, #1
    add x12, x11, w10, uxtw #2
    add x12, x12, #4
    ldr w9, [x12]
    add w9, w9, #1
    str w9, [x12]
    mov w9, #0x37
    str w9, [x11, #0x20]
    mov w9, #1
    str w9, [x11, #0x24]
    b hq_0041b39c
hq_0041b39c:
    b hq_0040fc00
    ldp x19, x20, [sp, #0x10]
    ldp x29, x30, [sp], #0x30
    ret
    nop

/* Movie reference format tuples. */
hq_0041b3b0:
    .long 0x00001770 /* data */
.org 0x1fac
hq_0041b3b8:
    .long 0x00000005 /* data */
.org 0x1fc8
    .long 0x00000005 /* data */
hq_0041b3d8:
    .long 0x00001770 /* data */
.org 0x1fd4
    .long 0x00000005 /* data */
.org 0x1fec
    .long 0x00000001 /* data */
    .long 0x00000005 /* data */
    sub sp, sp, #0x100
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    str x30, [sp, #0xf0]
    mrs x9, nzcv
    str x9, [sp, #0xf8]
    mov x1, x30
    bl hq_0041b600
    cbz w0, hq_0041b468
    ldr w0, [sp]
    ldr x1, [sp, #0xf0]
    bl hq_004123d0
    bl hq_0041e9c0
hq_0041b468:
    ldr x16, [sp, #0xf8]
    msr nzcv, x16
    ldr x30, [sp, #0xf0]
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    add sp, sp, #0x100
    stp x29, x30, [sp, #-0x20]!
    mov w3, w0
    mov w1, #0x26
    mov x16, #0x1e9c
    movk x16, #0xe164, lsl #16
    br x16
.org 0x21f4
hq_0041b600:
    cmp w0, #2
    b.ne hq_0041b638
    mov w8, #0x2877
    mov x3, x1
    mov w0, wzr
    movk w8, #0xe164, lsl #16
    cmp x1, x8
    b.gt hq_0041b640
    mov w8, #0x260c
    movk w8, #0xe164, lsl #16
    cmp x3, x8
    b.eq hq_0041b660
    mov w8, #0x26bc
    b hq_0041b654
hq_0041b638:
    mov w0, wzr
hq_0041b63c:
    ret
hq_0041b640:
    mov w8, #0x2930
    movk w8, #0xe164, lsl #16
    cmp x3, x8
    b.eq hq_0041b660
    mov w8, #0x2878
hq_0041b654:
    movk w8, #0xe164, lsl #16
    cmp x3, x8
    b.ne hq_0041b63c
hq_0041b660:
    str x30, [sp, #-0x30]!
    stp x22, x21, [sp, #0x10]
    stp x20, x19, [sp, #0x20]
    mov w20, #0xe840
    mov w8, #1
    movk w20, #0x41, lsl #16
hq_0041b678:
    ldaxr w9, [x20]
    cbnz w9, hq_0041b75c
    stlxr w9, w8, [x20]
    cbnz w9, hq_0041b678
    mov w9, #2
    mov w10, #0x6500
    mov x8, xzr
    str w9, [x20, #4]
    movk w10, #0x2f, lsl #16
    mov w5, wzr
    str x3, [x20, #8]
    mov w11, #1
    ldr w9, [x10]
    str w9, [x20, #0x10]
    orr x9, x10, #8
    orr x10, x10, #0x10
hq_0041b6b8:
    ldr w12, [x9], #0x10
    add x14, x20, x8, lsl #2
    lsl w15, w11, w8
    ldr x13, [x10], #0x10
    cmp w12, #0
    add x16, x20, x8, lsl #3
    add x8, x8, #1
    str w12, [x14, #0x18]
    csel w12, wzr, w15, eq
    cmp x8, #8
    orr w5, w12, w5
    str x13, [x16, #0x38]
    b.ne hq_0041b6b8
    mov w8, #0x3253
    str w5, [x20, #0x14]
    mov w21, #0xb650
    movk w8, #0x4645, lsl #16
    movk w21, #0xe053, lsl #16
    nop
    adr x2, hq_0041b78f
    stlr w8, [x20]
    mov w0, #-0x64
    ldr w4, [x20, #0x10]
    mov w1, #0x26
    blr x21
    mov x19, xzr
    add x22, x20, #0x40
    adrp x20, hq_0041b000
    add x20, x20, #0x774
hq_0041b72c:
    ldur x4, [x22, #-8]
    ldr x5, [x22], #0x10
    mov w0, #-0x64
    mov w1, #0x26
    mov x2, x20
    mov w3, w19
    blr x21
    add x19, x19, #1
    cmp x19, #4
    b.ne hq_0041b72c
    mov w0, #1
    b hq_0041b764
hq_0041b75c:
    mov w0, wzr
    clrex
hq_0041b764:
    ldp x20, x19, [sp, #0x20]
    ldp x22, x21, [sp, #0x10]
    ldr x30, [sp], #0x30
    ret

/* Existing bounded FE diagnostics: format strings. */
hq_0041b774:
    .ascii "FE2 pair%u:%016llx %016llx\000FE2 lr:%08x latch:%08x free:%02x\000"
.org 0x2bf4

.section .hq_support_29000,"ax"
/* File 0x29000..0x2a000; RAM 0x41e000. */
.org 0x0
hq_0041e000:
    .long 0x00000000 /* data */
.org 0x210
hq_0041e210:
    .long 0x00000000 /* data */
.org 0x700
    sub sp, sp, #0x110
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x30, [sp, #0x90]
    mrs x9, nzcv
    str x9, [sp, #0xa0]
    str x0, [sp, #0xa8]
    str x1, [sp, #0xb0]
    add x2, sp, #0xc0
    mov x16, #0x80f0
    movk x16, #0x41, lsl #16
    blr x16
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x30, [sp, #0x90]
    ldr x9, [sp, #0xa0]
    msr nzcv, x9
    mov x16, #0x5be0
    movk x16, #0xe148, lsl #16
    blr x16
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x30, [sp, #0x90]
    mrs x9, nzcv
    str x9, [sp, #0xa0]
    ldr x0, [sp, #0xa8]
    ldr x1, [sp, #0xb0]
    add x2, sp, #0xc0
    mov x16, #0x84ac
    movk x16, #0x41, lsl #16
    blr x16
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x30, [sp, #0x90]
    ldr x9, [sp, #0xa0]
    msr nzcv, x9
    add sp, sp, #0x110
    cmp w20, #0xa
    mov x0, x19
    mov x30, #0x6aec
    movk x30, #0xe141, lsl #16
    mov x16, #0x6af4
    movk x16, #0xe141, lsl #16
    br x16
.org 0x900
    sub sp, sp, #0x100
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    str x30, [sp, #0xf0]
    mrs x9, nzcv
    str x9, [sp, #0xf8]
    mov x3, x30
    bl hq_0041ec60
    ldr x16, [sp, #0xf8]
    msr nzcv, x16
    ldr x30, [sp, #0xf0]
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    add sp, sp, #0x100
    stp x29, x30, [sp, #-0x10]!
    mov w1, #0x2064
    movk w1, #0x1161, lsl #16
    mov x16, #0x1e3c
    movk x16, #0xe164, lsl #16
    br x16
.org 0x9c0
hq_0041e9c0:
    str x30, [sp, #-0x60]!
    stp x28, x27, [sp, #0x10]
    stp x26, x25, [sp, #0x20]
    stp x24, x23, [sp, #0x30]
    stp x22, x21, [sp, #0x40]
    stp x20, x19, [sp, #0x50]
    mov w24, #0xef20
    mov w8, #1
    movk w24, #0x41, lsl #16
hq_0041e9e4:
    ldaxr w9, [x24]
    cbnz w9, hq_0041ec40
    stlxr w9, w8, [x24]
    cbnz w9, hq_0041e9e4
    ldur w3, [x24, #-0x30]
    ldur w4, [x24, #-0x2c]
    mov w26, #0xb650
    ldur w5, [x24, #-0x28]
    ldur w6, [x24, #-0x24]
    movk w26, #0xe053, lsl #16
    mov w25, #0x4752
    nop
    adr x2, hq_0041ee87
    mov w0, #-0x64
    mov w1, #0x26
    movk w25, #0x5354, lsl #16
    blr x26
    mov x19, xzr
    adrp x20, hq_0041e000
    add x20, x20, #0xe1c
    adrp x21, hq_0041e000
    add x21, x21, #0xe5d
    adrp x22, hq_0041e000
    add x22, x22, #0xe6f
    mov w27, #0x44
    adrp x23, hq_0041e000
    add x23, x23, #0xe3f
hq_0041ea50:
    madd x8, x19, x27, x24
    add x8, x8, #8
    ldar w8, [x8]
    cmp w8, w25
    b.ne hq_0041ec2c
    madd x28, x19, x27, x24
    add x19, x19, #1
    ldrb w8, [x28, #0x14]
    ldrb w9, [x28, #0x15]
    ldrb w10, [x28, #0x16]
    ldrb w11, [x28, #0x17]
    ldrb w12, [x28, #0x18]
    ldrb w13, [x28, #0x19]
    ldrb w14, [x28, #0x1a]
    ldrb w15, [x28, #0x1b]
    ldrb w16, [x28, #0x1c]
    ldrb w17, [x28, #0x1d]
    ldrb w0, [x28, #0x1e]
    ldrb w1, [x28, #0x1f]
    ldrb w2, [x28, #0x20]
    ldrb w3, [x28, #0x21]
    orr w8, w8, w9, lsl #8
    orr w9, w12, w13, lsl #8
    orr w12, w16, w17, lsl #8
    ldrb w16, [x28, #0x22]
    orr w13, w2, w3, lsl #8
    orr w8, w8, w10, lsl #16
    mov x2, x20
    orr w9, w9, w14, lsl #16
    orr w10, w12, w0, lsl #16
    mov w0, #-0x64
    orr w12, w13, w16, lsl #16
    ldrb w13, [x28, #0x23]
    orr w4, w8, w11, lsl #24
    orr w5, w9, w15, lsl #24
    orr w6, w10, w1, lsl #24
    mov w1, #0x26
    orr w7, w12, w13, lsl #24
    mov w3, w19
    blr x26
    ldrb w8, [x28, #0x24]
    ldrb w9, [x28, #0x25]
    mov w0, #-0x64
    ldrb w10, [x28, #0x26]
    ldrb w11, [x28, #0x27]
    mov w1, #0x26
    ldrb w12, [x28, #0x28]
    ldrb w13, [x28, #0x29]
    orr w8, w8, w9, lsl #8
    mov x2, x21
    mov w3, w19
    orr w9, w12, w13, lsl #8
    ldrb w12, [x28, #0x2a]
    orr w8, w8, w10, lsl #16
    ldrb w10, [x28, #0x2b]
    orr w9, w9, w12, lsl #16
    orr w4, w8, w11, lsl #24
    orr w5, w9, w10, lsl #24
    blr x26
    ldrb w8, [x28, #0x2c]
    ldrb w9, [x28, #0x2d]
    mov w0, #-0x64
    ldrb w10, [x28, #0x2e]
    ldrb w11, [x28, #0x2f]
    mov w1, #0x26
    ldrb w12, [x28, #0x30]
    ldrb w13, [x28, #0x31]
    orr w8, w8, w9, lsl #8
    ldrb w14, [x28, #0x32]
    ldrb w15, [x28, #0x33]
    mov x2, x22
    ldrb w16, [x28, #0x34]
    ldrb w17, [x28, #0x35]
    orr w9, w12, w13, lsl #8
    ldrb w13, [x28, #0x36]
    orr w8, w8, w10, lsl #16
    mov w3, w19
    orr w12, w16, w17, lsl #8
    orr w9, w9, w14, lsl #16
    orr w4, w8, w11, lsl #24
    orr w10, w12, w13, lsl #16
    ldrb w12, [x28, #0x37]
    orr w5, w9, w15, lsl #24
    orr w6, w10, w12, lsl #24
    blr x26
    ldrb w8, [x28, #0x38]
    ldrb w9, [x28, #0x39]
    ldrb w10, [x28, #0x3a]
    ldrb w11, [x28, #0x3b]
    ldrb w12, [x28, #0x3c]
    ldrb w13, [x28, #0x3d]
    orr w8, w8, w9, lsl #8
    ldrb w14, [x28, #0x3e]
    ldrb w15, [x28, #0x3f]
    orr w9, w12, w13, lsl #8
    ldrb w16, [x28, #0x40]
    ldrb w17, [x28, #0x41]
    orr w8, w8, w10, lsl #16
    ldrb w0, [x28, #0x42]
    ldrb w1, [x28, #0x43]
    orr w12, w16, w17, lsl #8
    orr w9, w9, w14, lsl #16
    ldrb w2, [x28, #0x44]
    ldrb w3, [x28, #0x45]
    orr w4, w8, w11, lsl #24
    ldrb w16, [x28, #0x46]
    orr w10, w12, w0, lsl #16
    orr w5, w9, w15, lsl #24
    mov w0, #-0x64
    orr w13, w2, w3, lsl #8
    mov x2, x23
    mov w3, w19
    orr w6, w10, w1, lsl #24
    mov w1, #0x26
    orr w12, w13, w16, lsl #16
    ldrb w13, [x28, #0x47]
    orr w7, w12, w13, lsl #24
    blr x26
    b hq_0041ec30
hq_0041ec2c:
    add x19, x19, #1
hq_0041ec30:
    cmp x19, #3
    b.ne hq_0041ea50
    stlr w25, [x24]
    b hq_0041ec44
hq_0041ec40:
    clrex
hq_0041ec44:
    ldp x20, x19, [sp, #0x50]
    ldp x22, x21, [sp, #0x40]
    ldp x24, x23, [sp, #0x30]
    ldp x26, x25, [sp, #0x20]
    ldp x28, x27, [sp, #0x10]
    ldr x30, [sp], #0x60
    ret
hq_0041ec60:
    mov w9, #0x2064
    movk w9, #0x1161, lsl #16
    cmp w0, w9
    b.ne hq_0041ed60
    mov w8, #0x68f0
    movk w8, #0xe143, lsl #16
    cmp x3, x8
    mov w8, #0xeef8
    movk w8, #0x41, lsl #16
    b.eq hq_0041ecc4
    mov w10, #0x661c
    movk w10, #0xe143, lsl #16
    cmp x3, x10
    b.ne hq_0041ed78
    sub x10, x8, #8
hq_0041ec9c:
    ldxr w11, [x10]
    add w11, w11, #1
    stxr w12, w11, [x10]
    cbnz w12, hq_0041ec9c
    mov w10, #0x661c
    movk w10, #0xe143, lsl #16
    str x10, [x8, #8]
    str w2, [x8, #0x18]
    str w9, [x8, #0x20]
    ret
hq_0041ecc4:
    cbz x1, hq_0041ed64
    cmp w2, #0x40
    b.ne hq_0041ed64
    ldrb w9, [x1]
    ldrb w10, [x1, #1]
    mov w14, #0x4753
    ldrb w11, [x1, #2]
    ldrb w12, [x1, #3]
    movk w14, #0x3254, lsl #16
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w11, w9, w12, lsl #24
    ldrb w9, [x1, #4]
    ldrb w10, [x1, #5]
    ldrb w12, [x1, #6]
    ldrb w13, [x1, #7]
    cmp w11, w14
    b.ne hq_0041ed50
    mov w11, w9
    bfi w11, w10, #8, #8
    sub w14, w11, #4
    cmn w14, #3
    b.lo hq_0041ed50
    lsl w12, w12, #0x10
    orr w12, w12, w13, lsl #24
    cmp w12, #0x10, lsl #12
    b.ne hq_0041ed50
    ldrb w12, [x1, #0x3c]
    ldrb w13, [x1, #0x3d]
    ldrb w14, [x1, #0x3e]
    ldrb w15, [x1, #0x3f]
    orr w12, w12, w13, lsl #8
    orr w12, w12, w14, lsl #16
    orr w12, w12, w15, lsl #24
    cbz w12, hq_0041ed9c
hq_0041ed50:
    ldxr w9, [x8]
    add w9, w9, #1
    stxr w10, w9, [x8]
    cbnz w10, hq_0041ed50
hq_0041ed60:
    ret
hq_0041ed64:
    ldxr w9, [x8]
    add w9, w9, #1
    stxr w10, w9, [x8]
    cbnz w10, hq_0041ed64
    b hq_0041ed60
hq_0041ed78:
    sub x10, x8, #4
hq_0041ed7c:
    ldxr w11, [x10]
    add w11, w11, #1
    stxr w12, w11, [x10]
    cbnz w12, hq_0041ed7c
    str x3, [x8, #0x10]
    str w2, [x8, #0x1c]
    str w9, [x8, #0x24]
    ret
hq_0041ed9c:
    sub w11, w11, #1
    mov w12, #0x44
    umaddl x11, w11, w12, x8
    lsl w12, w10, #8
    add x10, x11, #0x30
    mov w11, #1
hq_0041edb4:
    ldaxr w13, [x10]
    cbnz w13, hq_0041ee14
    stlxr w13, w11, [x10]
    cbnz w13, hq_0041edb4
    add w9, w12, w9
    mov w12, #0x44
    mov x11, xzr
    sub w9, w9, #1
    umaddl x9, w9, w12, x8
    add x9, x9, #0x34
hq_0041eddc:
    ldrb w12, [x1, x11]
    strb w12, [x9, x11]
    add x11, x11, #1
    cmp x11, #0x40
    b.ne hq_0041eddc
    mov w9, #0x4752
    movk w9, #0x5354, lsl #16
    stlr w9, [x10]
hq_0041edfc:
    add x9, x8, #4
    ldxr w10, [x9]
    add w10, w10, #1
    stxr w11, w10, [x9]
    cbnz w11, hq_0041edfc
    b hq_0041ed60
hq_0041ee14:
    clrex
    ret

/* Existing bounded stage diagnostics: format strings. */
hq_0041ee1c:
    .ascii "STG%u lr:%08x g:%08x c:%08x n:%08x\000STG%u p:%08x %08x %08x m:%08x\000STG%u f:%08x %08x\000STG%u fr:%08x %08x %08x\000STG meta t:%u u:%u bad:%u ok:%u\000\000"
.org 0x1000

.section .hq_support_30000,"ax"
/* File 0x30000..0x33000; RAM 0x414000. */
.org 0x0
hq_00414000:
    stp x19, x30, [sp, #-0x20]!
    str x20, [sp, #0x10]
    mov x19, x0
    mov x20, x1
    mov w0, #2
    mov x16, #0x6b90
    movk x16, #0xe141, lsl #16
    blr x16
    cbz x0, hq_0041414c
    mov x15, x0
    mov x9, #0x6f00
    movk x9, #0x41, lsl #16
    ldar w10, [x9]
    cbnz w10, hq_0041414c
    ldr w10, [x9, #4]
    cbnz w10, hq_0041414c
    add x10, x9, #8
    ldar x11, [x10]
    cbz x11, hq_0041414c
    tbnz w11, #0, hq_0041414c
    ldp x12, x13, [x9, #0x10]
    cmp x12, x19
    b.ne hq_0041414c
    mvn x14, x19
    cmp x13, x14
    b.ne hq_0041414c
    ldr x12, [x9, #0x30]
    cmp x12, x15
    b.ne hq_0041414c
    ldr w12, [x9, #0x20]
    cmp w12, #1
    b.ne hq_0041414c
    ldr w12, [x9, #0x40]
    cmp w12, #1
    b.ne hq_0041414c
    ldr w12, [x9, #0x28]
    cmp w12, #1
    b.eq hq_004140a0
    cmp w12, #2
    b.ne hq_0041414c
hq_004140a0:
    ldr w12, [x9, #0x24]
    mov w13, #0x5332
    movk w13, #0x4549, lsl #16
    cmp w12, w13
    b.ne hq_0041414c
    mov x12, #0x8edc
    movk x12, #0xe0c4, lsl #16
    cmp x20, x12
    b.eq hq_00414114
    mov x12, #0x6440
    movk x12, #0xe0c4, lsl #16
    cmp x20, x12
    b.eq hq_004140f8
    mov x12, #0x8dbc
    movk x12, #0xe0c5, lsl #16
    cmp x20, x12
    b.eq hq_004140f8
    mov x12, #0x8f98
    movk x12, #0xe0c5, lsl #16
    cmp x20, x12
    b.eq hq_004140f8
    b hq_0041414c
hq_004140f8:
    ldr w12, [x15, #0x38]
    cmp w12, #1
    b.ne hq_0041414c
    ldr w12, [x15, #0x1c]
    cmp w12, #0x10
    b.ne hq_0041414c
    b hq_00414124
hq_00414114:
    ldr w12, [x9, #0x28]
    cmp w12, #1
    b.ne hq_0041414c
    b hq_004140f8
hq_00414124:
    dmb ishld
    ldar x12, [x10]
    cmp x12, x11
    b.ne hq_0041414c
    ldar w12, [x9]
    cbnz w12, hq_0041414c
    ldr w12, [x9, #4]
    cbnz w12, hq_0041414c
    mov w0, #1
    b hq_00414150
hq_0041414c:
    mov w0, #0
hq_00414150:
    ldr x20, [sp, #0x10]
    ldp x19, x30, [sp], #0x20
    ret
.org 0x200
hq_00414200:
    stp x19, x20, [sp, #-0x40]!
    str x23, [sp, #0x30]
    stp x21, x22, [sp, #0x10]
    str x30, [sp, #0x20]
    mov x19, x0
    mov w20, w1
    mov w21, w2
    mov x22, x3
    mov w0, #2
    mov x16, #0x6b90
    movk x16, #0xe141, lsl #16
    blr x16
    mov x15, x0
    mov w14, #0
    mov w23, #0
    mov w4, #0
    mov w6, #0
    mov w8, #0
    cmp w21, #3
    b.eq hq_0041429c
    str x15, [sp, #0x28]
    mov x0, x22
    mov x1, x15
    bl hq_00416400
    ldr x15, [sp, #0x28]
    mov w14, w0
    ldr w23, [x22, #0x90]
    ldrb w6, [x22, #0xf54]
    ldrb w7, [x22, #0xf98]
    ldrb w8, [x22, #0xf57]
    ldrb w5, [x22, #0xf58]
    cmp w8, #1
    ccmp w5, w8, #2, ls
    cset w8, hi
    mov w4, #0x1c
    cmp w6, #1
    b.hi hq_004142a0
    mov w4, #0x70
    b hq_004142a0
hq_0041429c:
    mov x22, xzr
hq_004142a0:
    mov x0, x19
    mov w1, w20
    mov w2, w21
    mov x9, #0x6f00
    movk x9, #0x41, lsl #16
    ldaxr w10, [x9]
    cbnz w10, hq_004143dc
    mov w11, #1
    stlxr w12, w11, [x9]
    cbnz w12, hq_004143dc
    add x10, x9, #8
    ldr x11, [x10]
    cmp w2, #3
    b.ne hq_00414334
    cbz x11, hq_00414334
    tbnz w11, #0, hq_00414334
    ldr w12, [x9, #0x24]
    mov w13, #0x5332
    movk w13, #0x4549, lsl #16
    cmp w12, w13
    b.ne hq_00414334
    ldr x12, [x9, #0x10]
    cmp x12, x0
    b.ne hq_00414334
    mvn x13, x0
    ldr x12, [x9, #0x18]
    cmp x12, x13
    b.ne hq_00414334
    ldr x12, [x9, #0x30]
    cmp x12, x15
    b.ne hq_00414334
    ldr w12, [x9, #0x20]
    cmp w12, w1
    b.ne hq_00414334
    ldr w14, [x9, #0x40]
    ldr w23, [x9, #0x44]
    ldr x22, [x9, #0x48]
hq_00414334:
    add x11, x11, #1
    orr x11, x11, #1
    stlr x11, [x10]
    str wzr, [x9, #0x24]
    dmb ish
    mvn x12, x0
    stp x0, x12, [x9, #0x10]
    str w1, [x9, #0x20]
    str w2, [x9, #0x28]
    str x15, [x9, #0x30]
    str w14, [x9, #0x40]
    str w23, [x9, #0x44]
    str x22, [x9, #0x48]
    mov w5, #0
    cmp w21, #3
    b.eq hq_0041439c
    cmp w14, #1
    b.eq hq_00414384
    cmp w14, #2
    b.ne hq_0041439c
hq_00414384:
    cmp w23, #1
    b.ne hq_0041439c
    cmp w6, w7
    b.ne hq_0041439c
    cbnz w8, hq_0041439c
    mov w5, w14
hq_0041439c:
    str w6, [x9, #0x50]
    str w8, [x9, #0x54]
    str w4, [x9, #0x58]
    str w5, [x9, #0x5c]
    mov w12, #0x5332
    movk w12, #0x4549, lsl #16
    str w12, [x9, #0x24]
    dmb ish
    add x11, x11, #1
    b hq_007a4ab4
    stlr wzr, [x9]
    b hq_00408bf0
hq_004143cc:
    ldp x21, x22, [sp, #0x10]
    ldr x23, [sp, #0x30]
    ldp x19, x20, [sp], #0x40
    ret
hq_004143dc:
    clrex
    mov w10, #1
    str w10, [x9, #4]
    dmb ish
    ldr x30, [sp, #0x20]
    ldp x21, x22, [sp, #0x10]
    ldr x23, [sp, #0x30]
    ldp x19, x20, [sp], #0x40
    ret
hq_00414400:
    cmp w1, #0xa
    b.hi hq_00414418
    adrp x9, hq_e1833000
    add x9, x9, #0x150
    ldr w1, [x9, w1, uxtw #2]
    b hq_00414200
hq_00414418:
    mov w1, #-1
    b hq_00414200
.org 0x600
hq_00414600:
    stp x0, x1, [sp, #-0x110]!
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    mrs x9, nzcv
    stp x30, x9, [sp, #0xf0]
    mov x3, x19
    mov x0, x20
    ldr w1, [x19, #0xff0]
    mov w2, #1
    bl hq_00414400
    ldp x30, x9, [sp, #0xf0]
    msr nzcv, x9
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldp x0, x1, [sp], #0x110
    ret
.org 0x800
hq_00414800:
    stp x0, x1, [sp, #-0x110]!
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    mrs x9, nzcv
    stp x30, x9, [sp, #0xf0]
    mov x3, x20
    mov x0, x19
    ldr w1, [x20, #0xff0]
    mov w2, #2
    bl hq_00414400
    ldp x30, x9, [sp, #0xf0]
    msr nzcv, x9
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldp x0, x1, [sp], #0x110
    ret
.org 0xa00
hq_00414a00:
    stp x0, x1, [sp, #-0x110]!
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    mrs x9, nzcv
    stp x30, x9, [sp, #0xf0]
    mov x3, xzr
    mov x0, x19
    mov w1, w21
    mov w2, #3
    bl hq_00414200
    ldp x30, x9, [sp, #0xf0]
    msr nzcv, x9
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldp x0, x1, [sp], #0x110
    ret
.org 0xc00
    stp x30, xzr, [sp, #-0x10]!
    bl hq_00444400
    bl hq_00414600
    ldp x30, xzr, [sp], #0x10
    mov x0, x19
    adrp x19, hq_0027f000
    add x19, x19, #0xed0
    mov x16, #0x9874
    movk x16, #0xe0c4, lsl #16
    br x16
.org 0xc80
    stp x30, xzr, [sp, #-0x10]!
    bl hq_00444600
    bl hq_00414800
    ldp x30, xzr, [sp], #0x10
    ldp w4, w0, [x20, #0x38]
    ldr w1, [x19, #0x308]
    str w0, [x19, #0x308]
    mov x16, #0xa510
    movk x16, #0xe0c4, lsl #16
    br x16
.org 0xd00
    ldr w3, [x22, #4]
    mov w4, w20
    str w21, [x0, #0x38]
    stp x30, xzr, [sp, #-0x10]!
    bl hq_00444800
    bl hq_00414a00
    ldp x30, xzr, [sp], #0x10
    mov x16, #0x5a20
    movk x16, #0xe0c4, lsl #16
    br x16
.org 0x1000
    stp x29, x30, [sp, #-0x30]!
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    mov x19, x0
    bl hq_00443fe0
    str w0, [sp, #0x20]
    cbnz w0, hq_00415198
    ldr x9, [sp, #8]
    mov x10, #0x62b8
    movk x10, #0xe0c4, lsl #16
    cmp x9, x10
    b.ne hq_00415198
    cmp w19, #0
    b.eq hq_00415198
    cmp x22, x19
    b.ne hq_00415198
    add x9, x21, #0x2a4
    cmp x9, x19
    b.ne hq_00415198
    bl hq_00443d10
    cbz w0, hq_00415198
    nop
    nop
    mov x9, #0x3d00
    movk x9, #0x44, lsl #16
    ldr w10, [x9]
    mov w11, #0x5148
    movk w11, #0x3149, lsl #16
    cmp w10, w11
    b.ne hq_00415198
    ldr w10, [x9, #4]
    cmp w10, #1
    b.ne hq_00415198
    ldr w10, hq_00443400
    cmp w10, #1
    b.ne hq_00415198
    ldr w10, [x19, #0x28]
    cmp w10, #0x1c
    b.ne hq_00415198
    b hq_00407900
    cbnz w10, hq_00415198
hq_004150a4:
    ldr w10, [x19, #0x30]
    cmp w10, #5
    b.ne hq_00415198
    adr x9, hq_004151b0
    add x10, x19, #8
    mov w11, #8
hq_004150bc:
    ldr w12, [x9], #4
    ldr w13, [x10], #4
    cmp w12, w13
    b.ne hq_00415198
    subs w11, w11, #1
    b.ne hq_004150bc
    mov x0, x20
    mov w1, #0x7f
    bl hq_00444c00
    cbnz w0, hq_004150f8
    mov x0, x21
    mov x1, x19
    bl hq_00408040
    cbz w0, hq_00415198
    b hq_0041510c
hq_004150f8:
    ldr w9, [x20, #0x34]
    mov w10, #0xdffe
    movk w10, #0xffff, lsl #16
    tst w9, w10
    b.ne hq_00415198
hq_0041510c:
    mov x0, x21
    ldr x1, [sp, #0x48]
    bl hq_00414000
    cbnz w0, hq_00415134
    mov x0, x21
    ldr x1, [sp, #0x48]
    bl hq_00445000
    cbz w0, hq_00415198
    mov w2, #2
    b hq_00415138
hq_00415134:
    mov w2, #0
hq_00415138:
    mov x9, #0xabdc
    movk x9, #0x27, lsl #16
    ldr w10, [x9]
hq_00415144:
    cbnz w10, hq_00415178
    mov x0, x21
    mov x1, #0x6f00
    movk x1, #0x41, lsl #16
    str w2, [sp, #0x24]
    bl hq_00409ca0
    cbnz w0, hq_00415174
    mov x0, x21
    mov x1, #0x6f00
    movk x1, #0x41, lsl #16
    bl hq_00409cc0
    cbz w0, hq_00415198
hq_00415174:
    ldr w2, [sp, #0x24]
hq_00415178:
    mov x0, x21
    mov x9, #0x6f48
    movk x9, #0x41, lsl #16
    ldr x1, [x9]
    bl hq_0041865c
    cbz w0, hq_00415198
    mov w9, #0x37
    str w9, [x19, #0x28]
hq_00415198:
    ldr w0, [sp, #0x20]
    ldp x19, x20, [sp, #0x10]
    ldp x29, x30, [sp], #0x30
    ret

/* Movie reference format tuple. */
hq_004151a8:
    .long 0x00001770 /* data */
.org 0x11b0
hq_004151b0:
    .long 0x00000005 /* data */
.org 0x11cc
    .long 0x00000005 /* data */
.org 0x1400
hq_00415400:
    mov x16, #0x3404
    movk x16, #0x44, lsl #16
    ldr w16, [x16]
    cmp w16, #0x37
    b.ne hq_00415490
    ldr w16, [x0]
    cmp w16, #0x37
    b.ne hq_00415490
    ldr w16, [x0, #4]
    cbnz w16, hq_00415490
    ldr x17, [x0, #8]
    b hq_00407200
    cbnz w16, hq_00415490
    ldr w16, [x17, #0x64]
    cmp w16, #0x37
    b.ne hq_00415490
    ldr w16, [x17, #0x6c]
    cbnz w16, hq_00415490
    ldr w16, [x17, #0x60]
    mov w17, #0x1770
    cmp w16, w17
    b.ne hq_00415490
hq_00415458:
    stp x0, x30, [sp, #-0x10]!
    ldr x0, [x0, #8]
    bl hq_00416000
    mov w16, w0
    ldp x0, x30, [sp], #0x10
    cbz w16, hq_00415490
    stp x29, x30, [sp, #-0x10]!
    mov x29, sp
    bl hq_00415490
    cmp w0, #0x61
    b.ne hq_00415488
    mov w0, #0x44
hq_00415488:
    ldp x29, x30, [sp], #0x10
    ret
hq_00415490:
    stp x29, x30, [sp, #-0x10]!
    mov x1, x0
    mov x29, sp
    mov x16, #0x81ec
    movk x16, #0xe0e4, lsl #16
    br x16
.org 0x1800
    cmp w0, #0x44
    b.ne hq_004158dc
    mov x16, #0x3400
    movk x16, #0x44, lsl #16
    ldr w16, [x16]
    cmp w16, #1
    b.ne hq_004158dc
    mov x16, #0x3404
    movk x16, #0x44, lsl #16
    ldr w16, [x16]
    cmp w16, #0x37
    b.ne hq_004158dc
    mov x16, #0xa4a4
    movk x16, #0xe0e2, lsl #16
    cmp x30, x16
    b.eq hq_004158b8
    mov x16, #0xa59c
    movk x16, #0xe0e2, lsl #16
    cmp x30, x16
    b.eq hq_004158b8
    mov x16, #0xc964
    movk x16, #0xe0e3, lsl #16
    cmp x30, x16
    b.eq hq_00415888
    mov x16, #0xb68c
    movk x16, #0xe0e2, lsl #16
    cmp x30, x16
    b.eq hq_00415890
    mov x16, #0xe24c
    movk x16, #0xe0e3, lsl #16
    cmp x30, x16
    b.ne hq_004158dc
    ldr x16, [x20, #0x448]
    b hq_004158bc
hq_00415888:
    mov x16, x21
    b hq_004158bc
hq_00415890:
    mov w17, #0
    b hq_00415898
hq_00415898:
    stp x0, x30, [sp, #-0x10]!
    mov w0, w17
    mov x16, #0x4390
    movk x16, #0xe0e4, lsl #16
    blr x16
    mov x16, x0
    ldp x0, x30, [sp], #0x10
    b hq_004158bc
hq_004158b8:
    ldr x16, [sp, #0x98]
hq_004158bc:
    stp x0, x30, [sp, #-0x10]!
    mov x0, x16
    bl hq_00416000
    mov w16, w0
    ldp x0, x30, [sp], #0x10
    cbz w16, hq_004158dc
    mov w0, #0
    ret
hq_004158dc:
    adrp x1, hq_e2ae4000
    add x3, x1, #0x4b0
    mov x2, x3
    mov x16, #0x9c7c
    movk x16, #0xe163, lsl #16
    br x16
.org 0x1c00
    mov x16, #0x3404
    movk x16, #0x44, lsl #16
    ldr w16, [x16]
    cmp w16, #0x37
    b.ne hq_00415c30
    cmp w0, #0x37
    b.ne hq_00415c30
    cmp w1, #1
    b.ne hq_00415c30
    cmp w2, #5
    b.ne hq_00415c30
    mov w2, #0xa
hq_00415c30:
    mov w3, w0
    cmp w1, #3
    and w2, w2, #0xff
    mov x16, #0xa54c
    movk x16, #0xe0e4, lsl #16
    br x16
.org 0x2000
hq_00416000:
    b hq_0040bc00
    tst x0, #3
    b.ne hq_004161ac
    mov x15, x0
    b hq_00407600
    mov w10, #0
    cmp w9, w10
    b.ne hq_004161ac
hq_00416020:
    ldr w9, [x15, #0xc]
    mov w10, #5
    cmp w9, w10
    b.ne hq_004161ac
    ldr w9, [x15, #0x1c]
    mov w10, #0x10
    cmp w9, w10
    b.ne hq_004161ac
    ldr w9, [x15, #0x38]
    mov w10, #1
    cmp w9, w10
    b.ne hq_004161ac
    ldr w9, [x15, #0x48]
    mov w10, #0
    cmp w9, w10
    b.ne hq_004161ac
    b hq_00416070
    mov w10, #0x1770
    cmp w9, w10
    b.ne hq_004161ac
hq_00416070:
    ldr w9, [x15, #0x64]
    mov w10, #0x37
    cmp w9, w10
    b.ne hq_004161ac
    ldr w9, [x15, #0x6c]
    mov w10, #0
    cmp w9, w10
    b.ne hq_004161ac
    sub sp, sp, #0x60
    stp x1, x2, [sp]
    stp x3, x4, [sp, #0x10]
    stp x5, x6, [sp, #0x20]
    stp x7, x8, [sp, #0x30]
    stp x15, x16, [sp, #0x40]
    stp x17, x30, [sp, #0x50]
    mov x0, x15
    mov w1, #0
    bl hq_00418b24
    cbnz w0, hq_004160ec
    ldr x0, [sp, #0x40]
    mov w1, #1
    bl hq_00418b24
    cbnz w0, hq_004160ec
    ldp x17, x30, [sp, #0x50]
    ldp x15, x16, [sp, #0x40]
    ldp x7, x8, [sp, #0x30]
    ldp x5, x6, [sp, #0x20]
    ldp x3, x4, [sp, #0x10]
    ldp x1, x2, [sp]
    add sp, sp, #0x60
    b hq_00416110
hq_004160ec:
    ldp x17, x30, [sp, #0x50]
    ldp x15, x16, [sp, #0x40]
    ldp x7, x8, [sp, #0x30]
    ldp x5, x6, [sp, #0x20]
    ldp x3, x4, [sp, #0x10]
    ldp x1, x2, [sp]
    add sp, sp, #0x60
    mov w0, #1
    ret
hq_00416110:
    mov x9, #0x6f00
    movk x9, #0x41, lsl #16
    ldar w10, [x9]
    cbnz w10, hq_004161ac
    ldr w10, [x9, #4]
    cbnz w10, hq_004161ac
    add x13, x9, #8
    ldar x12, [x13]
    cbz x12, hq_004161ac
    tbnz w12, #0, hq_004161ac
    ldp x10, x11, [x9, #0x10]
    cbz x10, hq_004161ac
    mvn x14, x10
    cmp x11, x14
    b.ne hq_004161ac
    ldr w10, [x9, #0x20]
    cmp w10, #1
    b.ne hq_004161ac
    ldr w10, [x9, #0x40]
    cmp w10, #1
    b.ne hq_004161ac
    ldr x10, [x9, #0x30]
    cmp x10, x15
    b.ne hq_004161ac
    ldr w10, [x9, #0x24]
    mov w11, #0x5332
    movk w11, #0x4549, lsl #16
    cmp w10, w11
    b.ne hq_004161ac
    dmb ishld
    ldar x10, [x13]
    cmp x10, x12
    b.ne hq_004161ac
    ldar w10, [x9]
    cbnz w10, hq_004161ac
    ldr w10, [x9, #4]
    cbnz w10, hq_004161ac
    mov w0, #1
    ret
hq_004161ac:
    mov w0, #0
    ret
.org 0x2400
hq_00416400:
    stp x19, x30, [sp, #-0x20]!
    str x20, [sp, #0x10]
    mov x19, x0
    mov x20, x1
    cbz x19, hq_004165c4
    ldr w9, [x19, #0x90]
    cbz w9, hq_0041657c
    cmp w9, #1
    b.ne hq_004165c4
    cbz x1, hq_004165c4
    mov x0, x19
    mov x1, x20
    bl hq_0040c600
    cbnz w0, hq_004165c8
    mov x1, x20
    mov w12, #1
    str w12, [sp, #0x18]
    ldr w9, [x19, #0xff0]
    cbz w9, hq_004164a8
    bl hq_00408d00
    b.eq hq_00416460
    cmp w9, #4
    b.eq hq_00416484
    b hq_004165c4
hq_00416460:
    ldr w9, [x1, #0x1c]
    cmp w9, #0x10
    b.ne hq_004165c4
    ldr w9, [x1, #0x38]
    cmp w9, #1
    b.ne hq_004165c4
    mov w3, #3
    mov w4, #1
    b hq_004164c8
hq_00416484:
    ldr w9, [x1, #0x1c]
    cmp w9, #0x11
    b.ne hq_004165c4
    ldr w9, [x1, #0x38]
    cmp w9, #2
    b.ne hq_004165c4
    mov w3, #4
    mov w4, #2
    b hq_004164c8
hq_004164a8:
    mov w12, #2
    str w12, [sp, #0x18]
    ldr w9, [x1, #0x1c]
    cmp w9, #0xf
    b.ne hq_004165c4
    ldr w9, [x1, #0x38]
    cbnz w9, hq_004165c4
    b hq_004164f8
hq_004164c8:
    ldr w9, [x1, #0x64]
    cmp w9, #0x70
    b.eq hq_004164dc
    cmp w9, #0x37
    b.ne hq_004164f8
hq_004164dc:
    add x0, x19, #0x24c
    mov w1, #1
    add x2, x19, #0xf00
    add x2, x2, #0x54
    bl hq_004171c0
    cbz w0, hq_004164f8
    b hq_004165c8
hq_004164f8:
    cbz x20, hq_004165c4
    tst x20, #3
    b.ne hq_004165c4
    ldrb w9, [x19, #0xf54]
    ldrb w10, [x19, #0xf98]
    cmp w9, w10
    b.ne hq_004165c4
    cmp w9, #1
    b.ls hq_0041653c
    cmp w9, #3
    b.eq hq_0041653c
    cmp w9, #4
    b.eq hq_0041653c
    cmp w9, #8
    b.eq hq_0041653c
    cmp w9, #9
    b.ne hq_004165c4
hq_0041653c:
    ldrb w11, [x19, #0xf57]
    cmp w11, #1
    b.hi hq_004165c4
    ldrb w10, [x19, #0xf58]
    cmp w10, w11
    b.hi hq_004165c4
    ldr w10, [x20, #0x48]
    cbnz w10, hq_004165c4
    ldr w10, [x20, #0x6c]
    cbnz w10, hq_004165c4
    add x0, x19, #0x24c
    mov w1, #0x7f
    bl hq_00444c00
    cbz w0, hq_004165c4
    ldr w0, [sp, #0x18]
    b hq_004165c8
hq_0041657c:
    bl hq_0040c000
    cbnz w0, hq_004165c8
    b.eq hq_004165ac
    cmp w9, #4
    b.ne hq_004165c4
    cbz x1, hq_004165c4
    ldr w9, [x1, #0x1c]
    cmp w9, #0x11
    b.ne hq_004165c4
    ldr w9, [x1, #0x38]
    cmp w9, #2
    b.ne hq_004165c4
hq_004165ac:
    add x0, x19, #0x24c
    mov w1, #0x7f
    bl hq_00444c00
    b hq_00408bc0
    cset w0, ne
    b hq_004165c8
hq_004165c4:
    mov w0, #0
hq_004165c8:
    ldr x20, [sp, #0x10]
    ldp x19, x30, [sp], #0x20
    ret
.org 0x2600
    sub sp, sp, #0xb0
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    mrs x9, nzcv
    stp x18, x9, [sp, #0x90]
    str x30, [sp, #0xa0]
    mov x0, x21
    ldr x1, [sp, #0xc8]
    bl hq_00414000
    cbnz w0, hq_00416654
    mov x0, x21
    ldr x1, [sp, #0xc8]
    bl hq_00445000
    cbz w0, hq_0041666c
hq_00416654:
    mov x16, #0x6f44
    movk x16, #0x41, lsl #16
    ldr w0, [x16]
    cbnz w0, hq_0041666c
    mov w0, #1
    b hq_00416670
hq_0041666c:
    mov w0, #0
hq_00416670:
    str w0, [sp, #0xa8]
    ldr x30, [sp, #0xa0]
    ldp x18, x9, [sp, #0x90]
    msr nzcv, x9
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldr w16, [sp, #0xa8]
    add sp, sp, #0xb0
    cbnz w16, hq_004166bc
    mov x16, #0xb000
    movk x16, #0x41, lsl #16
    br x16
hq_004166bc:
    mov x16, #0x5000
    movk x16, #0x41, lsl #16
    br x16
.org 0x2800
    sub sp, sp, #0xb0
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    mrs x9, nzcv
    stp x18, x9, [sp, #0x90]
    str x30, [sp, #0xa0]
    cbz x0, hq_0041684c
    tst x0, #7
    b.ne hq_0041684c
    ldr x0, [x0, #8]
    bl hq_00416000
    b hq_00416850
hq_0041684c:
    mov w0, #0
hq_00416850:
    str w0, [sp, #0xa8]
    ldr x30, [sp, #0xa0]
    ldp x18, x9, [sp, #0x90]
    msr nzcv, x9
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldr w16, [sp, #0xa8]
    add sp, sp, #0xb0
    cbnz w16, hq_004168e8
    cbz x0, hq_004168d0
    and x16, x0, #7
    cbnz x16, hq_004168d0
    sub sp, sp, #0x20
    stp x0, x30, [sp]
    mrs x16, nzcv
    str x16, [sp, #0x10]
    ldr x0, [x0, #8]
    bl hq_00445200
    str w0, [sp, #0x18]
    ldr x16, [sp, #0x10]
    msr nzcv, x16
    ldr w16, [sp, #0x18]
    ldp x0, x30, [sp]
    add sp, sp, #0x20
    cbnz w16, hq_004168dc
hq_004168d0:
    mov x16, #0x3000
    movk x16, #0x44, lsl #16
    br x16
hq_004168dc:
    b hq_0040c500
    movk x16, #0x44, lsl #16
    br x16
hq_004168e8:
    b hq_0040c400
    movk x16, #0x41, lsl #16
    br x16
.org 0x2a00
    sub w16, w0, #0x44
    cbz w16, hq_00416a28
    sub w16, w0, #0x45
    cbz w16, hq_00416a1c
    mov x16, #0x3200
    movk x16, #0x44, lsl #16
    br x16
hq_00416a1c:
    mov x16, #0x5500
    movk x16, #0x44, lsl #16
    br x16
hq_00416a28:
    mov x16, #0x5800
    movk x16, #0x41, lsl #16
    br x16
.org 0x2c00
    mov x9, #0x3d00
    movk x9, #0x44, lsl #16
    ldr w10, [x9]
    mov w11, #0x5148
    movk w11, #0x3149, lsl #16
    cmp w10, w11
    b.ne hq_00416d10
    ldr w10, [x9, #4]
    cmp w10, #1
    b.ne hq_00416d10
    ldr w10, hq_00443400
    cmp w10, #1
    b.ne hq_00416d10
    cbz x0, hq_00416d10
    tst x0, #3
    b.ne hq_00416d10
    ldr w10, [x0, #0xbb0]
    cbnz w10, hq_00416d10
    ldr x9, [x0]
    cbz x9, hq_00416d10
    tst x9, #3
    b.ne hq_00416d10
    ldr w10, [x9, #0x460]
    cmp w10, #0x37
    b.ne hq_00416d10
    ldr w10, [x9, #0x49c]
    cmp w10, #0x43
    b.eq hq_00416c80
    cmp w10, #0x44
    b.eq hq_00416c80
    cmp w10, #0x45
    b.ne hq_00416d10
hq_00416c80:
    ldr w10, [x9, #0x4a0]
    cbnz w10, hq_00416d10
    ldr x9, [x9, #0x448]
    cbz x9, hq_00416d10
    tst x9, #3
    b.ne hq_00416d10
    ldr w10, [x9, #0x64]
    cmp w10, #0x37
    b.ne hq_00416d10
    b hq_00407500
    cbnz w10, hq_00416d10
    ldr w10, [x9, #0x60]
    mov w11, #0x1770
    cmp w10, w11
    b.ne hq_00416d10
hq_00416cbc:
    ldr w10, [x9, #0x6c]
    cbnz w10, hq_00416d10
    ldr x10, [x0]
    ldr w10, [x10, #0x49c]
    cmp w10, #0x44
    b.eq hq_00416ce0
    cmp w10, #0x45
    b.eq hq_00416cf4
    b hq_00416d08
hq_00416ce0:
    stp x0, x30, [sp, #-0x10]!
    mov x0, x9
    bl hq_00416000
    ldp x9, x30, [sp], #0x10
    ret
hq_00416cf4:
    stp x0, x30, [sp, #-0x10]!
    mov x0, x9
    bl hq_00445200
    ldp x9, x30, [sp], #0x10
    ret
hq_00416d08:
    mov w0, #1
    ret
hq_00416d10:
    mov w0, #0
    ret
.org 0x3000

.section .hq_support_34000,"ax"
/* File 0x34000..0x36000; RAM 0x412000. */
.org 0x0
hq_00412000:
    mov w0, #0x3800
    movk w0, #0x41, lsl #16
    b hq_004127ac
hq_0041200c:
    mov x2, x1
    mov w1, w0
    mov w0, #0x3800
    movk w0, #0x41, lsl #16
    b hq_004127f0
hq_00412020:
    mov w9, #0x64f0
    mov x8, x1
    mov w3, wzr
    movk w9, #0x2f, lsl #16
    mov w1, #9
    cmp x0, x9
    b.lo hq_0041207c
    cmp x8, x9
    b.ne hq_0041207c
    mov w3, wzr
    tst x0, #0xf
    mov w1, #9
    b.ne hq_0041207c
    sub x8, x0, #0x2f6, lsl #12
    sub x8, x8, #0x4f0
    cmp x8, #0x7f
    b.hi hq_0041207c
    lsr x1, x8, #4
    cmp w1, #7
    b.hi hq_00412078
    ldr w3, [x0, #0x18]
    b hq_0041207c
hq_00412078:
    mov w3, wzr
hq_0041207c:
    mov w0, #0x3800
    movk w0, #0x41, lsl #16
    b hq_00412850
hq_00412088:
    cmp x0, #8
    b.ne hq_00412098
    mov w1, #8
    b hq_004120d4
hq_00412098:
    mov w9, #0x64f0
    mov x8, x1
    mov w1, #9
    movk w9, #0x2f, lsl #16
    cmp x0, x9
    b.lo hq_004120d4
    sub x10, x0, #0x2f6, lsl #12
    and x11, x0, #0xf
    sub x10, x10, #0x4f0
    cmp x10, #0x7f
    lsr x10, x10, #4
    ccmp x11, #0, #0, ls
    csel w10, w1, w10, ne
    cmp x8, x9
    csel w1, w1, w10, ne
hq_004120d4:
    mov w0, #0x3800
    movk w0, #0x41, lsl #16
    b hq_004128c8
hq_004120e0:
    mov w8, #0xa98c
    movk w8, #0xe0e3, lsl #16
    cmp x1, x8
    mov w8, #0x3980
    movk w8, #0x41, lsl #16
    b.ne hq_004121c0
    ldr w9, [x0, #0x34]
    cmp w9, #1
    b.ne hq_004121dc
    sub x9, x8, #0x44
    mov w10, #1
hq_0041210c:
    ldaxr w11, [x9]
    cbnz w11, hq_0041237c
    stxr w11, w10, [x9]
    cbnz w11, hq_0041210c
    ldur w12, [x8, #-0x48]
    sub x13, x8, #0x48
    mov x11, xzr
    mov w9, wzr
    mov w10, wzr
    orr w12, w12, #1
    stlr w12, [x13]
    mov w13, #0x3133
    ldur w12, [x8, #-0x4c]
    ldur w14, [x8, #-0x38]
    movk w13, #0x464a, lsl #16
    stur xzr, [x8, #-0x40]
    add w12, w12, #1
    stp w13, w12, [x8, #-0x50]
    add w13, w14, #1
    sub x12, x8, #0x178
    stur w13, [x8, #-0x38]
    ldr w13, [x12]
    stur w13, [x8, #-0x24]
    sub x13, x8, #0x164
    ldr w13, [x13]
    stur w13, [x8, #-0x20]
hq_00412174:
    add x13, x8, x11
    add x11, x11, #0x20
    sub x13, x13, #0x150
    cmp x11, #0x100
    ldr w14, [x13]
    ldr w13, [x13, #4]
    add w9, w14, w9
    add w10, w13, w10
    b.ne hq_00412174
    stp w9, w10, [x8, #-0x14]
    sub x9, x8, #0x170
    ldr w9, [x9]
    stur w9, [x8, #-0xc]
    sub x9, x8, #0x16c
    ldr w9, [x9]
    stur w9, [x8, #-8]
    ldr w9, [x12]
    stur w9, [x8, #-4]
    b hq_00412228
hq_004121c0:
    sub x9, x8, #0x44
    mov w10, #1
hq_004121c8:
    ldaxr w11, [x9]
    cbnz w11, hq_0041237c
    stxr w11, w10, [x9]
    cbnz w11, hq_004121c8
    b hq_00412208
hq_004121dc:
    sub x9, x8, #0x28
hq_004121e0:
    ldxr w10, [x9]
    add w10, w10, #1
    stxr w11, w10, [x9]
    cbnz w11, hq_004121e0
    sub x9, x8, #0x44
    mov w10, #1
hq_004121f8:
    ldaxr w11, [x9]
    cbnz w11, hq_0041237c
    stxr w11, w10, [x9]
    cbnz w11, hq_004121f8
hq_00412208:
    ldur w9, [x8, #-0x50]
    mov w10, #0x3133
    movk w10, #0x464a, lsl #16
    cmp w9, w10
    b.ne hq_00412398
    ldur w9, [x8, #-0x3c]
    cmp w9, #0xd
    b.hs hq_004123b0
hq_00412228:
    ldur w10, [x8, #-0x48]
    sub x9, x8, #0x48
    mov w15, #0x193
    mov x13, xzr
    movk w15, #0x100, lsl #16
    add x16, x0, #0x2ac
    orr w10, w10, #1
    stlr w10, [x9]
    ldur w11, [x8, #-0x3c]
    ldr x14, [x0, #8]
    add x12, x8, x11, lsl #7
    str x14, [x12]
    ldr x14, [x0, #0x20]
    str w1, [x12, #0x10]
    str x14, [x12, #8]
    sub x14, x8, #0x178
    ldr w14, [x14]
    str w14, [x12, #0x14]
    ldr w14, [x0, #0x18]
    str w14, [x12, #0x18]
    ldr w14, [x0, #0x1c]
    str w14, [x12, #0x1c]
    ldr w14, [x0, #0x28]
    str w14, [x12, #0x20]
    ldr w14, [x0, #0x2c]
    str w14, [x12, #0x24]
    ldr w14, [x0, #0x30]
    str w14, [x12, #0x28]
    ldr w14, [x0, #0x34]
    str w14, [x12, #0x2c]
    ldr w14, [x0, #0x38]
    str w14, [x12, #0x30]
    ldr w14, [x0, #0x240]
    str w14, [x12, #0x34]
    ldr w14, [x0, #0x244]
    str w14, [x12, #0x38]
    ldr w14, [x0, #0x2ac]
    str w14, [x12, #0x3c]
    ldr w14, [x0, #0x2b0]
    str w14, [x12, #0x40]
    ldr w14, [x0, #0x2b4]
    str w14, [x12, #0x44]
    ldr w14, [x0, #0x2b8]
    str w14, [x12, #0x48]
    ldr w14, [x0, #0x2bc]
    str w14, [x12, #0x4c]
    ldr w14, [x0, #0x2e0]
    str w14, [x12, #0x50]
    mov w14, #0x9dc5
    ldr w17, [x0, #0x2e4]
    movk w14, #0x811c, lsl #16
    str w17, [x12, #0x54]
    mov w17, #0x9dc5
    movk w17, #0x811c, lsl #16
hq_00412300:
    ldrb w1, [x16, x13]
    add x13, x13, #1
    cmp x13, #0x44
    eor w17, w17, w1
    mul w17, w17, w15
    b.ne hq_00412300
    str w17, [x12, #0x58]
    mov x13, xzr
    ldr w16, [x0, #0x310]
    str w16, [x12, #0x5c]
    ldr w16, [x0, #0x32c]
    str w16, [x12, #0x60]
    ldr w16, [x0, #0x358]
    str w16, [x12, #0x64]
    add x16, x0, #0x2f4
    ldr w17, [x0, #0x354]
    str w17, [x12, #0x68]
hq_00412344:
    ldrb w17, [x16, x13]
    add x13, x13, #1
    cmp x13, #0xcc
    eor w14, w14, w17
    mul w14, w14, w15
    b.ne hq_00412344
    add w11, w11, #1
    add w10, w10, #1
    stp w14, w2, [x12, #0x6c]
    stp w3, w4, [x12, #0x74]
    str w5, [x12, #0x7c]
    stur w11, [x8, #-0x3c]
    stlr w10, [x9]
    b hq_004123c4
hq_0041237c:
    sub x8, x8, #0x2c
    clrex
hq_00412384:
    ldxr w9, [x8]
    add w9, w9, #1
    stxr w10, w9, [x8]
    cbnz w10, hq_00412384
    ret
hq_00412398:
    sub x9, x8, #0x34
hq_0041239c:
    ldxr w10, [x9]
    add w10, w10, #1
    stxr w11, w10, [x9]
    cbnz w11, hq_0041239c
    b hq_004123c4
hq_004123b0:
    sub x9, x8, #0x30
hq_004123b4:
    ldxr w10, [x9]
    add w10, w10, #1
    stxr w11, w10, [x9]
    cbnz w11, hq_004123b4
hq_004123c4:
    sub x8, x8, #0x44
    stlr wzr, [x8]
    ret
hq_004123d0:
    stp x29, x30, [sp, #-0x60]!
    stp x28, x27, [sp, #0x10]
    stp x26, x25, [sp, #0x20]
    stp x24, x23, [sp, #0x30]
    stp x22, x21, [sp, #0x40]
    stp x20, x19, [sp, #0x50]
    cmp w0, #2
    b.ne hq_0041273c
    mov w8, #0x2877
    mov x2, x1
    movk w8, #0xe164, lsl #16
    cmp x1, x8
    b.gt hq_0041241c
    mov w8, #0x260c
    movk w8, #0xe164, lsl #16
    cmp x2, x8
    b.eq hq_0041243c
    mov w8, #0x26bc
    b hq_00412430
hq_0041241c:
    mov w8, #0x2930
    movk w8, #0xe164, lsl #16
    cmp x2, x8
    b.eq hq_0041243c
    mov w8, #0x2878
hq_00412430:
    movk w8, #0xe164, lsl #16
    cmp x2, x8
    b.ne hq_0041273c
hq_0041243c:
    mov w28, #0x3944
    mov w3, #0xb650
    mov w1, #2
    movk w28, #0x41, lsl #16
    movk w3, #0xe053, lsl #16
    sub x0, x28, #0x144
    bl hq_00412954
    sub x20, x28, #4
    mov w8, #1
hq_00412460:
    ldaxr w9, [x20]
    cbnz w9, hq_00412738
    stlxr w9, w8, [x20]
    cbnz w9, hq_00412460
    sub x29, x28, #8
    mov w8, #1
hq_00412478:
    ldaxr w9, [x29]
    cbnz w9, hq_00412758
    stxr w9, w8, [x29]
    cbnz w9, hq_00412478
    sub x8, x28, #0xc
    ldar w3, [x8]
    tbnz w3, #0, hq_004126f8
    ldur w8, [x28, #-0x14]
    mov w9, #0x3133
    movk w9, #0x464a, lsl #16
    cmp w8, w9
    b.ne hq_004126f8
    sub x8, x28, #0x13c
    adrp x2, hq_00413000
    add x2, x2, #0x6e
    ldr w7, [x8]
    ldur w3, [x28, #-0x10]
    ldr w6, [x28, #0x18]
    ldp w4, w5, [x28]
    mov w8, #0xb650
    mov w0, #-0x64
    mov w1, #0x26
    movk w8, #0xe053, lsl #16
    str w7, [x28, #0x20]
    blr x8
    ldp w5, w4, [x28, #8]
    ldp w3, w6, [x28, #0x10]
    ldr w7, [x28, #0x1c]
    mov w8, #0xb650
    adrp x2, hq_00412000
    add x2, x2, #0xfd8
    mov w0, #-0x64
    mov w1, #0x26
    movk w8, #0xe053, lsl #16
    blr x8
    ldp w3, w4, [x28, #0x28]
    ldp w5, w6, [x28, #0x30]
    mov w7, #0xb650
    adrp x2, hq_00412000
    add x2, x2, #0xf67
    mov w0, #-0x64
    mov w1, #0x26
    movk w7, #0xe053, lsl #16
    blr x7
    ldr w3, [x28, #0x18]
    ldr w4, [x28, #0x38]
    mov w7, #0xb650
    ldr w5, [x28, #0x20]
    adrp x2, hq_00413000
    add x2, x2, #0x1a
    cmp w3, w4
    mov w0, #-0x64
    mov w1, #0x26
    cset w6, ne
    movk w7, #0xe053, lsl #16
    blr x7
    ldr w8, [x28]
    cbz w8, hq_004126ec
    mov x19, xzr
    adrp x22, hq_00413000
    add x22, x22, #0xa9
    adrp x23, hq_00412000
    add x23, x23, #0xef4
    adrp x24, hq_00413000
    add x24, x24, #0x53
    adrp x25, hq_00412000
    add x25, x25, #0xf26
    adrp x26, hq_00412000
    add x26, x26, #0xf0d
    add x21, x28, #0x7c
    adrp x27, hq_00413000
    add x27, x27, #0x36
hq_00412598:
    ldur w4, [x21, #-0x30]
    ldur x5, [x21, #-0x40]
    mov w6, #0xb650
    mov w0, #-0x64
    mov w1, #0x26
    nop
    adr x2, hq_00412ec8
    mov w3, w19
    movk w6, #0xe053, lsl #16
    blr x6
    ldp w4, w5, [x21, #-0x28]
    ldp w6, w7, [x21, #-0x20]
    mov w8, #0xb650
    mov w0, #-0x64
    mov w1, #0x26
    adrp x2, hq_00412000
    add x2, x2, #0xfbf
    mov w3, w19
    movk w8, #0xe053, lsl #16
    blr x8
    ldp w4, w5, [x21, #-0x14]
    ldp w6, w7, [x21, #-0xc]
    mov w8, #0xb650
    mov w0, #-0x64
    mov w1, #0x26
    mov x2, x22
    mov w3, w19
    movk w8, #0xe053, lsl #16
    blr x8
    ldp w4, w5, [x21, #-4]
    ldr w6, [x21, #4]
    ldr w7, [x21, #0x18]
    mov w8, #0xb650
    mov w0, #-0x64
    mov w1, #0x26
    mov x2, x23
    mov w3, w19
    movk w8, #0xe053, lsl #16
    blr x8
    ldp w5, w6, [x21, #0x1c]
    ldr w4, [x21, #8]
    ldr w7, [x21, #0x24]
    mov w8, #0xb650
    mov w0, #-0x64
    mov w1, #0x26
    mov x2, x24
    mov w3, w19
    movk w8, #0xe053, lsl #16
    blr x8
    ldp w6, w7, [x21, #0x10]
    ldur w4, [x21, #-0x2c]
    ldr w5, [x21, #0x2c]
    mov w8, #0xb650
    mov w0, #-0x64
    mov w1, #0x26
    mov x2, x25
    mov w3, w19
    movk w8, #0xe053, lsl #16
    blr x8
    ldp w4, w5, [x21, #0x30]
    ldp w6, w7, [x21, #0x38]
    mov w8, #0xb650
    mov w0, #-0x64
    mov w1, #0x26
    mov x2, x26
    mov w3, w19
    movk w8, #0xe053, lsl #16
    blr x8
    ldur x4, [x21, #-0x38]
    ldr w5, [x21, #0xc]
    mov w7, #0xb650
    ldr w6, [x21, #0x28]
    mov w0, #-0x64
    mov w1, #0x26
    mov x2, x27
    mov w3, w19
    movk w7, #0xe053, lsl #16
    blr x7
    cmp x19, #0xb
    b.hi hq_004126ec
    ldr w8, [x28]
    add x19, x19, #1
    add x21, x21, #0x80
    cmp x19, x8
    b.lo hq_00412598
hq_004126ec:
    mov w8, #2
    stlr w8, [x20]
    b hq_00412730
hq_004126f8:
    add x8, x28, #0x24
    ldxr w9, [x8]
    add w9, w9, #1
    stxr w10, w9, [x8]
    cbnz w10, hq_004126f8
    ldur w4, [x28, #-0x10]
    ldr w5, [x28]
    mov w6, #0xb650
    adrp x2, hq_00412000
    add x2, x2, #0xf9e
    mov w0, #-0x64
    mov w1, #0x26
    movk w6, #0xe053, lsl #16
    blr x6
hq_00412730:
    stlr wzr, [x29]
    b hq_0041273c
hq_00412738:
    clrex
hq_0041273c:
    ldp x20, x19, [sp, #0x50]
    ldp x22, x21, [sp, #0x40]
    ldp x24, x23, [sp, #0x30]
    ldp x26, x25, [sp, #0x20]
    ldp x28, x27, [sp, #0x10]
    ldp x29, x30, [sp], #0x60
    ret
hq_00412758:
    clrex
hq_0041275c:
    add x8, x28, #0x24
    ldxr w9, [x8]
    add w9, w9, #1
    stxr w10, w9, [x8]
    cbnz w10, hq_0041275c
    ldp w4, w3, [x28, #-0x10]
    ldr w5, [x28]
    ldp x20, x19, [sp, #0x50]
    ldp x22, x21, [sp, #0x40]
    mov w6, #0xb650
    ldp x24, x23, [sp, #0x30]
    adrp x2, hq_00412000
    add x2, x2, #0xf83
    ldp x26, x25, [sp, #0x20]
    ldp x28, x27, [sp, #0x10]
    mov w0, #-0x64
    mov w1, #0x26
    movk w6, #0xe053, lsl #16
    ldp x29, x30, [sp], #0x60
    br x6
hq_004127ac:
    ldar w9, [x0]
    mov w8, #0x4c43
    movk w8, #0x4645, lsl #16
    cmp w9, w8
    b.ne hq_004127cc
    ldr w9, [x0, #4]
    add w9, w9, #1
    b hq_004127d0
hq_004127cc:
    mov w9, #1
hq_004127d0:
    mov x10, xzr
hq_004127d4:
    strb wzr, [x0, x10]
    add x10, x10, #1
    cmp x10, #0x130
    b.ne hq_004127d4
    str w9, [x0, #4]
    stlr w8, [x0]
    ret
hq_004127f0:
    ldar w8, [x0]
    mov w9, #0x4c43
    movk w9, #0x4645, lsl #16
    cmp w8, w9
    b.ne hq_0041284c
    cmp w1, #8
    b.lo hq_00412814
    add x8, x0, #0x20
    b hq_0041283c
hq_00412814:
    add x8, x0, #8
hq_00412818:
    ldxr w9, [x8]
    add w9, w9, #1
    stxr w10, w9, [x8]
    cbnz w10, hq_00412818
    mov w8, w1
    add x10, x0, x8, lsl #5
    add x8, x10, #0x30
    str x2, [x10, #0x48]
    str w9, [x10, #0x3c]
hq_0041283c:
    ldxr w9, [x8]
    add w9, w9, #1
    stxr w10, w9, [x8]
    cbnz w10, hq_0041283c
hq_0041284c:
    ret
hq_00412850:
    ldar w8, [x0]
    mov w9, #0x4c43
    movk w9, #0x4645, lsl #16
    cmp w8, w9
    b.ne hq_004128c4
    cmp w1, #8
    b.lo hq_00412874
    add x10, x0, #0x20
    b hq_004128b4
hq_00412874:
    add x9, x0, #8
hq_00412878:
    ldxr w8, [x9]
    add w8, w8, #1
    stxr w10, w8, [x9]
    cbnz w10, hq_00412878
    mov w9, w1
    add x9, x0, x9, lsl #5
    cbz w3, hq_004128a8
    add x10, x9, #0x38
hq_00412898:
    ldxr w11, [x10]
    add w11, w11, #1
    stxr w12, w11, [x10]
    cbnz w12, hq_00412898
hq_004128a8:
    add x10, x9, #0x34
    str x2, [x9, #0x48]
    str w8, [x9, #0x40]
hq_004128b4:
    ldxr w8, [x10]
    add w8, w8, #1
    stxr w9, w8, [x10]
    cbnz w9, hq_004128b4
hq_004128c4:
    ret
hq_004128c8:
    ldar w8, [x0]
    mov w9, #0x4c43
    movk w9, #0x4645, lsl #16
    cmp w8, w9
    b.ne hq_00412950
    add x9, x0, #8
hq_004128e0:
    ldxr w8, [x9]
    add w8, w8, #1
    stxr w10, w8, [x9]
    cbnz w10, hq_004128e0
    add x9, x0, #0x10
hq_004128f4:
    ldxr w10, [x9]
    add w10, w10, #1
    stxr w11, w10, [x9]
    cbnz w11, hq_004128f4
    cmp w1, #8
    b.ne hq_00412918
    str x2, [x0, #0x28]
    add x9, x0, #0x14
    b hq_00412924
hq_00412918:
    cmp w1, #9
    b.lo hq_00412934
    add x9, x0, #0x20
hq_00412924:
    ldxr w10, [x9]
    add w10, w10, #1
    stxr w11, w10, [x9]
    cbnz w11, hq_00412924
hq_00412934:
    cbz w3, hq_00412950
    str w8, [x0, #0x1c]
    add x8, x0, #0x18
hq_00412940:
    ldxr w9, [x8]
    add w9, w9, #1
    stxr w10, w9, [x8]
    cbnz w10, hq_00412940
hq_00412950:
    ret
hq_00412954:
    stp x30, x23, [sp, #-0x30]!
    stp x22, x21, [sp, #0x10]
    stp x20, x19, [sp, #0x20]
    mov x20, x0
    cmp w1, #2
    mov w0, wzr
    b.ne hq_00412adc
    mov x19, x3
    cbz x3, hq_00412adc
    ldar w8, [x20]
    mov w9, #0x4c43
    movk w9, #0x4645, lsl #16
    cmp w8, w9
    b.ne hq_004129b8
    mov w8, #0x2877
    mov w0, wzr
    movk w8, #0xe164, lsl #16
    cmp x2, x8
    b.gt hq_004129c0
    mov w8, #0x260c
    movk w8, #0xe164, lsl #16
    cmp x2, x8
    b.eq hq_004129e0
    mov w8, #0x26bc
    b hq_004129d4
hq_004129b8:
    mov w0, wzr
    b hq_00412adc
hq_004129c0:
    mov w8, #0x2930
    movk w8, #0xe164, lsl #16
    cmp x2, x8
    b.eq hq_004129e0
    mov w8, #0x2878
hq_004129d4:
    movk w8, #0xe164, lsl #16
    cmp x2, x8
    b.ne hq_00412adc
hq_004129e0:
    add x22, x20, #0xc
    mov w8, #1
hq_004129e8:
    ldaxr w9, [x22]
    cbnz w9, hq_00412ad4
    stlxr w9, w8, [x22]
    cbnz w9, hq_004129e8
    mov x8, xzr
    mov w4, wzr
    mov w5, wzr
    mov w21, wzr
hq_00412a08:
    add x9, x20, x8
    add x8, x8, #0x20
    ldr w10, [x9, #0x30]
    ldr w11, [x9, #0x34]
    ldr w9, [x9, #0x38]
    cmp x8, #0x100
    add w4, w10, w4
    add w5, w11, w5
    add w21, w9, w21
    b.ne hq_00412a08
    ldr w3, [x20, #4]
    ldr w6, [x20, #0x10]
    adrp x2, hq_00413000
    add x2, x2, #2
    mov w0, #-0x64
    mov w1, #0x26
    blr x19
    ldp w3, w5, [x20, #0x14]
    ldp w6, w7, [x20, #0x1c]
    adrp x2, hq_00412000
    add x2, x2, #0xf41
    mov w0, #-0x64
    mov w1, #0x26
    mov w4, w21
    blr x19
    ldr w3, [x20, #8]
    ldr x4, [x20, #0x28]
    nop
    adr x2, hq_00412edf
    mov w0, #-0x64
    mov w1, #0x26
    blr x19
    mov x21, xzr
    add x23, x20, #0x40
    adrp x20, hq_00413000
    add x20, x20, #0x8f
hq_00412a98:
    ldp w4, w5, [x23, #-0x10]
    ldp w6, w7, [x23, #-4]
    mov w0, #-0x64
    mov w1, #0x26
    mov x2, x20
    mov w3, w21
    blr x19
    add x21, x21, #1
    add x23, x23, #0x20
    cmp x21, #8
    b.ne hq_00412a98
    mov w8, #2
    mov w0, #1
    stlr w8, [x22]
    b hq_00412adc
hq_00412ad4:
    mov w0, wzr
    clrex
hq_00412adc:
    ldp x20, x19, [sp, #0x20]
    ldp x22, x21, [sp, #0x10]
    ldp x30, x23, [sp], #0x30
    ret
    sub sp, sp, #0x100
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    str x30, [sp, #0xf0]
    mrs x9, nzcv
    str x9, [sp, #0xf8]
    bl hq_00412000
    ldr x9, [sp, #0xf8]
    msr nzcv, x9
    ldr x30, [sp, #0xf0]
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    add sp, sp, #0x100
    add x0, x19, #0x18
    add x1, x19, #0x98
    mov w2, #1
    mov x16, #0x2064
    movk x16, #0xe164, lsl #16
    br x16
    sub sp, sp, #0x100
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    str x30, [sp, #0xf0]
    mrs x9, nzcv
    str x9, [sp, #0xf8]
    ldr w0, [sp, #0x10]
    ldr x1, [sp, #0x20]
    ldr x1, [x1, #8]
    bl hq_0041200c
    ldr x9, [sp, #0xf8]
    msr nzcv, x9
    ldr x30, [sp, #0xf0]
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    add sp, sp, #0x100
    str wzr, [x5, x3]
    str w2, [x0]
    ldr x0, [x4, #8]
    mov x16, #0x1f5c
    movk x16, #0xe164, lsl #16
    br x16
    sub sp, sp, #0x100
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    str x30, [sp, #0xf0]
    mrs x9, nzcv
    str x9, [sp, #0xf8]
    ldr x0, [sp, #8]
    ldr x1, [sp, #0xa0]
    ldr x2, [sp, #0x18]
    bl hq_00412020
    ldr x9, [sp, #0xf8]
    msr nzcv, x9
    ldr x30, [sp, #0xf0]
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    add sp, sp, #0x100
    str w0, [x1, #0x18]
    mov x16, #0x27d4
    movk x16, #0xe164, lsl #16
    br x16
    sub sp, sp, #0x100
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    str x30, [sp, #0xf0]
    mrs x9, nzcv
    str x9, [sp, #0xf8]
    ldr x0, [sp, #8]
    ldr x1, [sp, #0xa0]
    ldr x2, [sp, #0x18]
    ldr x3, [sp, #0x98]
    ldr w3, [x3]
    bl hq_00412088
    ldr x9, [sp, #0xf8]
    msr nzcv, x9
    ldr x30, [sp, #0xf0]
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    add sp, sp, #0x100
    ldr w0, [x19]
    cbnz w0, hq_00412de0
    mov x1, x19
    mov x16, #0x27e0
    movk x16, #0xe164, lsl #16
    br x16
hq_00412de0:
    mov x16, #0x27f4
    movk x16, #0xe164, lsl #16
    br x16
    sub sp, sp, #0x100
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    str x30, [sp, #0xf0]
    mrs x9, nzcv
    str x9, [sp, #0xf8]
    ldr x0, [sp]
    ldr x1, [sp, #0xf0]
    mov x7, #0x3400
    movk x7, #0x44, lsl #16
    ldr w2, [x7]
    ldr w3, [x7, #4]
    mov x7, #0x4088
    movk x7, #0x17, lsl #16
    ldr w4, [x7]
    ldr w5, [x7, #4]
    bl hq_004120e0
    ldr x9, [sp, #0xf8]
    msr nzcv, x9
    ldr x30, [sp, #0xf0]
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    add sp, sp, #0x100
    ldr x3, [x0, #8]
    mov x4, #0x1db0
    movk x4, #0xe164, lsl #16
    mov x16, #0x2470
    movk x16, #0xe164, lsl #16
    br x16

/* Existing bounded frame/job diagnostics: format strings. */
hq_00412ec8:
    .ascii "FJ%u lr:%08x t:%016llx\000FEL q:%u bad:%016llx\000FJ%u M:%u/%u s:%x h:%08x\000FJ%u a:%u r:%u z:%x n:%x\000FJ%u q:%u H:%08x F:%x B:%x\000FEL u:%u d:%u close:%u qclose:%u x:%u\000FJ base a:%u r:%u c:%u u:%u\000FJ busy:%u gen:%u count:%u\000FJ incoherent:%u gen:%u count:%u\000FJ%u k:%u g:%u z:%u p:%u\000FJ drop:%u over:%u pre:%u bad:%u close:%u\000FEL e:%u a:%u r:%u c:%u\000FJ q0:%u q1:%u qR:%u amb:%u\000FJ%u key:%016llx b:%08x R:%u\000FJ%u m:%08x C:%u E:%u P:%u\000FJ g:%u n:%u init:%u f0:%u f1:%u\000FEL s%u a:%u r:%u q:%u/%u\000FJ%u f:%u c:%u id:%u/%u"
.org 0x2000

.section .hq_support_36000,"ax"
/* File 0x36000..0x36600; RAM 0x445000. */
.org 0x0
hq_00445000:
    stp x19, x30, [sp, #-0x20]!
    str x20, [sp, #0x10]
    mov x19, x0
    mov x20, x1
    mov w0, #2
    mov x16, #0x6b90
    movk x16, #0xe141, lsl #16
    blr x16
    cbz x0, hq_0044514c
    mov x15, x0
    mov x9, #0x6f00
    movk x9, #0x41, lsl #16
    ldar w10, [x9]
    cbnz w10, hq_0044514c
    ldr w10, [x9, #4]
    cbnz w10, hq_0044514c
    add x10, x9, #8
    ldar x11, [x10]
    cbz x11, hq_0044514c
    tbnz w11, #0, hq_0044514c
    ldp x12, x13, [x9, #0x10]
    cmp x12, x19
    b.ne hq_0044514c
    mvn x14, x19
    cmp x13, x14
    b.ne hq_0044514c
    ldr x12, [x9, #0x30]
    cmp x12, x15
    b.ne hq_0044514c
    ldr w12, [x9, #0x20]
    cmp w12, #2
    b.ne hq_0044514c
    ldr w12, [x9, #0x40]
    cmp w12, #1
    b.ne hq_0044514c
    ldr w12, [x9, #0x28]
    cmp w12, #1
    b.eq hq_004450a0
    cmp w12, #2
    b.ne hq_0044514c
hq_004450a0:
    ldr w12, [x9, #0x24]
    mov w13, #0x5332
    movk w13, #0x4549, lsl #16
    cmp w12, w13
    b.ne hq_0044514c
    mov x12, #0x8edc
    movk x12, #0xe0c4, lsl #16
    cmp x20, x12
    b.eq hq_00445114
    mov x12, #0x6440
    movk x12, #0xe0c4, lsl #16
    cmp x20, x12
    b.eq hq_004450f8
    mov x12, #0x8dbc
    movk x12, #0xe0c5, lsl #16
    cmp x20, x12
    b.eq hq_004450f8
    mov x12, #0x8f98
    movk x12, #0xe0c5, lsl #16
    cmp x20, x12
    b.eq hq_004450f8
    b hq_0044514c
hq_004450f8:
    ldr w12, [x15, #0x38]
    cmp w12, #2
    b.ne hq_0044514c
    ldr w12, [x15, #0x1c]
    cmp w12, #0x11
    b.ne hq_0044514c
    b hq_00445124
hq_00445114:
    ldr w12, [x9, #0x28]
    cmp w12, #1
    b.ne hq_0044514c
    b hq_004450f8
hq_00445124:
    dmb ishld
    ldar x12, [x10]
    cmp x12, x11
    b.ne hq_0044514c
    ldar w12, [x9]
    cbnz w12, hq_0044514c
    ldr w12, [x9, #4]
    cbnz w12, hq_0044514c
    mov w0, #1
    b hq_00445150
hq_0044514c:
    mov w0, #0
hq_00445150:
    ldr x20, [sp, #0x10]
    ldp x19, x30, [sp], #0x20
    ret
hq_0044515c:
    str x30, [sp, #-0x10]!
    bl hq_00445000
    cbz w0, hq_00445180
    mov x9, #0xabdc
    movk x9, #0x27, lsl #16
    ldr w10, [x9]
    sub w10, w10, #1
    cmp w10, #2
    cset w0, ls
hq_00445180:
    ldr x30, [sp], #0x10
    ret
.org 0x200
hq_00445200:
    b hq_0040bc7c
    tst x0, #3
    b.ne hq_004453ac
    mov x15, x0
    b hq_00407700
    mov w10, #0
    cmp w9, w10
    b.ne hq_004453ac
hq_00445220:
    ldr w9, [x15, #0xc]
    mov w10, #5
    cmp w9, w10
    b.ne hq_004453ac
    ldr w9, [x15, #0x1c]
    mov w10, #0x11
    cmp w9, w10
    b.ne hq_004453ac
    ldr w9, [x15, #0x38]
    mov w10, #2
    cmp w9, w10
    b.ne hq_004453ac
    ldr w9, [x15, #0x48]
    mov w10, #0
    cmp w9, w10
    b.ne hq_004453ac
    b hq_00445270
    mov w10, #0x1770
    cmp w9, w10
    b.ne hq_004453ac
hq_00445270:
    ldr w9, [x15, #0x64]
    mov w10, #0x37
    cmp w9, w10
    b.ne hq_004453ac
    ldr w9, [x15, #0x6c]
    mov w10, #0
    cmp w9, w10
    b.ne hq_004453ac
    sub sp, sp, #0x60
    stp x1, x2, [sp]
    stp x3, x4, [sp, #0x10]
    stp x5, x6, [sp, #0x20]
    stp x7, x8, [sp, #0x30]
    stp x15, x16, [sp, #0x40]
    stp x17, x30, [sp, #0x50]
    mov x0, x15
    mov w1, #2
    bl hq_00418b24
    cbnz w0, hq_004452ec
    ldr x0, [sp, #0x40]
    mov w1, #3
    bl hq_00418b24
    cbnz w0, hq_004452ec
    ldp x17, x30, [sp, #0x50]
    ldp x15, x16, [sp, #0x40]
    ldp x7, x8, [sp, #0x30]
    ldp x5, x6, [sp, #0x20]
    ldp x3, x4, [sp, #0x10]
    ldp x1, x2, [sp]
    add sp, sp, #0x60
    b hq_00445310
hq_004452ec:
    ldp x17, x30, [sp, #0x50]
    ldp x15, x16, [sp, #0x40]
    ldp x7, x8, [sp, #0x30]
    ldp x5, x6, [sp, #0x20]
    ldp x3, x4, [sp, #0x10]
    ldp x1, x2, [sp]
    add sp, sp, #0x60
    mov w0, #1
    ret
hq_00445310:
    mov x9, #0x6f00
    movk x9, #0x41, lsl #16
    ldar w10, [x9]
    cbnz w10, hq_004453ac
    ldr w10, [x9, #4]
    cbnz w10, hq_004453ac
    add x13, x9, #8
    ldar x12, [x13]
    cbz x12, hq_004453ac
    tbnz w12, #0, hq_004453ac
    ldp x10, x11, [x9, #0x10]
    cbz x10, hq_004453ac
    mvn x14, x10
    cmp x11, x14
    b.ne hq_004453ac
    ldr w10, [x9, #0x20]
    cmp w10, #2
    b.ne hq_004453ac
    ldr w10, [x9, #0x40]
    cmp w10, #1
    b.ne hq_004453ac
    ldr x10, [x9, #0x30]
    cmp x10, x15
    b.ne hq_004453ac
    ldr w10, [x9, #0x24]
    mov w11, #0x5332
    movk w11, #0x4549, lsl #16
    cmp w10, w11
    b.ne hq_004453ac
    dmb ishld
    ldar x10, [x13]
    cmp x10, x12
    b.ne hq_004453ac
    ldar w10, [x9]
    cbnz w10, hq_004453ac
    ldr w10, [x9, #4]
    cbnz w10, hq_004453ac
    mov w0, #1
    ret
hq_004453ac:
    mov w0, #0
    ret
.org 0x400
hq_00445400:
    mov x16, #0x3404
    movk x16, #0x44, lsl #16
    ldr w16, [x16]
    cmp w16, #0x37
    b.ne hq_00445490
    ldr w16, [x0]
    cmp w16, #0x37
    b.ne hq_00445490
    ldr w16, [x0, #4]
    cbnz w16, hq_00445490
    ldr x17, [x0, #8]
    b hq_00407300
    cbnz w16, hq_00445490
    ldr w16, [x17, #0x64]
    cmp w16, #0x37
    b.ne hq_00445490
    ldr w16, [x17, #0x6c]
    cbnz w16, hq_00445490
    ldr w16, [x17, #0x60]
    mov w17, #0x1770
    cmp w16, w17
    b.ne hq_00445490
hq_00445458:
    stp x0, x30, [sp, #-0x10]!
    ldr x0, [x0, #8]
    bl hq_00445200
    mov w16, w0
    ldp x0, x30, [sp], #0x10
    cbz w16, hq_00445490
    stp x29, x30, [sp, #-0x10]!
    mov x29, sp
    bl hq_00445490
    cmp w0, #0x62
    b.ne hq_00445488
    mov w0, #0x45
hq_00445488:
    ldp x29, x30, [sp], #0x10
    ret
hq_00445490:
    stp x29, x30, [sp, #-0x10]!
    mov x1, x0
    mov x29, sp
    mov x16, #0x81ec
    movk x16, #0xe0e4, lsl #16
    br x16
.org 0x500
    cmp w0, #0x45
    b.ne hq_004455dc
    mov x16, #0x3400
    movk x16, #0x44, lsl #16
    ldr w16, [x16]
    cmp w16, #1
    b.ne hq_004455dc
    mov x16, #0x3404
    movk x16, #0x44, lsl #16
    ldr w16, [x16]
    cmp w16, #0x37
    b.ne hq_004455dc
    mov x16, #0xa4a4
    movk x16, #0xe0e2, lsl #16
    cmp x30, x16
    b.eq hq_004455b8
    mov x16, #0xa59c
    movk x16, #0xe0e2, lsl #16
    cmp x30, x16
    b.eq hq_004455b8
    mov x16, #0xc964
    movk x16, #0xe0e3, lsl #16
    cmp x30, x16
    b.eq hq_00445588
    mov x16, #0xb68c
    movk x16, #0xe0e2, lsl #16
    cmp x30, x16
    b.eq hq_00445590
    mov x16, #0xe24c
    movk x16, #0xe0e3, lsl #16
    cmp x30, x16
    b.ne hq_004455dc
    ldr x16, [x20, #0x448]
    b hq_004455bc
hq_00445588:
    mov x16, x21
    b hq_004455bc
hq_00445590:
    mov w17, #0
    b hq_00445598
hq_00445598:
    stp x0, x30, [sp, #-0x10]!
    mov w0, w17
    mov x16, #0x4390
    movk x16, #0xe0e4, lsl #16
    blr x16
    mov x16, x0
    ldp x0, x30, [sp], #0x10
    b hq_004455bc
hq_004455b8:
    ldr x16, [sp, #0x98]
hq_004455bc:
    stp x0, x30, [sp, #-0x10]!
    mov x0, x16
    bl hq_00445200
    mov w16, w0
    ldp x0, x30, [sp], #0x10
    cbz w16, hq_004455dc
    mov w0, #0
    ret
hq_004455dc:
    adrp x1, hq_e2ae4000
    add x3, x1, #0x4b0
    mov x2, x3
    mov x16, #0x9c7c
    movk x16, #0xe163, lsl #16
    br x16
.org 0x600

.section .hq_support_38000,"ax"
/* File 0x38000..0x39c00; RAM 0x40f000. */
.org 0x0
hq_0040f000:
    cbz x0, hq_0040f3b8
    cbz x1, hq_0040f3b8
    cbz x2, hq_0040f3b8
    cbz x3, hq_0040f3b8
    tst x2, #7
    b.ne hq_0040f3b8
    mov x9, #0x3400
    movk x9, #0x44, lsl #16
    ldr w10, [x9]
    cmp w10, #1
    b.ne hq_0040f3b8
    ldr w10, [x9, #4]
    cmp w10, #0x37
    b.ne hq_0040f3b8
    add x9, x0, #0x2a4
    cmp x1, x9
    b.ne hq_0040f3b8
    ldr w9, [x3]
    cbnz w9, hq_0040f3b8
    ldr w9, [x3, #4]
    cbnz w9, hq_0040f3b8
    ldr x15, [x3, #8]
    cbz x15, hq_0040f3b8
    tbnz w15, #0, hq_0040f3b8
    ldr x9, [x3, #0x10]
    cmp x9, x0
    b.ne hq_0040f3b8
    ldr w9, [x3, #0x40]
    cmp w9, #1
    b.eq hq_0040f080
    cmp w9, #2
    b.ne hq_0040f3b8
hq_0040f080:
    ldr w9, [x3, #0x44]
    cmp w9, #1
    b.ne hq_0040f3b8
    ldr w10, [x3, #0x5c]
    ldr w9, [x3, #0x40]
    cmp w10, w9
    b.ne hq_0040f3b8
    ldr w9, [x3, #0x54]
    cbnz w9, hq_0040f3b8
    ldr w13, [x3, #0x20]
    cbz w13, hq_0040f0fc
    cmp w13, #1
    b.eq hq_0040f138
    cmp w13, #2
    b.ne hq_0040f3b8
    ldr w9, [x3, #0x28]
    cmp w9, #1
    b.eq hq_0040f0d0
    cmp w9, #2
    b.ne hq_0040f3b8
hq_0040f0d0:
    ldr x16, [x3, #0x30]
    cbz x16, hq_0040f3b8
    tst x16, #3
    b.ne hq_0040f3b8
    ldr w9, [x16, #0x1c]
    cmp w9, #0x11
    b.ne hq_0040f3b8
    ldr w9, [x16, #0x38]
    cmp w9, #2
    b.ne hq_0040f3b8
    b hq_0040f174
hq_0040f0fc:
    ldr w9, [x3, #0x28]
    cmp w9, #1
    b.eq hq_0040f110
    cmp w9, #2
    b.ne hq_0040f3b8
hq_0040f110:
    ldr x16, [x3, #0x30]
    cbz x16, hq_0040f3b8
    tst x16, #3
    b.ne hq_0040f3b8
    ldr w9, [x16, #0x1c]
    cmp w9, #0xf
    b.ne hq_0040f3b8
    ldr w9, [x16, #0x38]
    cbnz w9, hq_0040f3b8
    b hq_0040f174
hq_0040f138:
    ldr w9, [x3, #0x28]
    cmp w9, #1
    b.eq hq_0040f14c
    cmp w9, #2
    b.ne hq_0040f3b8
hq_0040f14c:
    ldr x16, [x3, #0x30]
    cbz x16, hq_0040f3b8
    tst x16, #3
    b.ne hq_0040f3b8
    ldr w9, [x16, #0x1c]
    cmp w9, #0x10
    b.ne hq_0040f3b8
    ldr w9, [x16, #0x38]
    cmp w9, #1
    b.ne hq_0040f3b8
hq_0040f174:
    ldr w9, [x16, #0x48]
    cbnz w9, hq_0040f3b8
    ldr w9, [x16, #0x6c]
    cbnz w9, hq_0040f3b8
    b hq_00407b00
    mov w10, #0x1770
    cmp w9, w10
    b.ne hq_0040f3b8
hq_0040f194:
    ldr w12, [x3, #0x58]
    ldr w9, [x3, #0x50]
    cmp w9, #1
    b.ls hq_0040f1d0
    cmp w9, #3
    b.eq hq_0040f1c4
    cmp w9, #4
    b.eq hq_0040f1c4
    cmp w9, #8
    b.eq hq_0040f1c4
    cmp w9, #9
    b.ne hq_0040f3b8
hq_0040f1c4:
    mov w10, #0x1c
    mov w11, #0
    b hq_0040f1d8
hq_0040f1d0:
    mov w10, #0x70
    mov w11, #1
hq_0040f1d8:
    mov w16, #1
    cbnz w13, hq_0040f1e4
    mov w16, #2
hq_0040f1e4:
    ldr w17, [x3, #0x40]
    cmp w17, w16
    b.ne hq_0040f3b8
    cmp w12, w10
    b.ne hq_0040f3b8
    ldr w10, [x1, #0x20]
    cmp w10, w11
    b.ne hq_0040f3b8
    ldr w10, [x1, #0x28]
    cmp w10, w12
    b.ne hq_0040f3b8
    mov x10, #0xabdc
    movk x10, #0x27, lsl #16
    ldr w14, [x10]
    cbz w13, hq_0040f2b8
    sub w10, w14, #1
    cmp w10, #2
    b.ls hq_0040f2b8
    cbnz w14, hq_0040f3b8
    ldr w10, [x2, #0xc]
    cbnz w10, hq_0040f264
    stp x0, x1, [sp, #-0x40]!
    stp x2, x9, [sp, #0x10]
    stp x12, x30, [sp, #0x20]
    mov x1, x3
    mov w2, w12
    bl hq_00409cc0
    mov w10, w0
    ldp x12, x30, [sp, #0x20]
    ldp x2, x9, [sp, #0x10]
    ldp x0, x1, [sp], #0x40
    cbnz w10, hq_0040f2b8
hq_0040f264:
    ldr w10, [x0, #0x2e0]
    cbnz w10, hq_0040f3b8
    ldr w10, [x0, #0x2e4]
    cbnz w10, hq_0040f3b8
    ldr w10, [x0, #0x154]
    cmp w10, w12
    b.ne hq_0040f3b8
    ldr x10, [x3, #0x30]
    ldr w10, [x10, #0x64]
    cmp w10, w12
    b.ne hq_0040f3b8
    mov x10, #0x3f94
    movk x10, #0x17, lsl #16
    ldr w10, [x10]
    cmp w10, w12
    b.ne hq_0040f3b8
    mov x10, #0xe608
    movk x10, #0x21, lsl #16
    ldr w10, [x10]
    cmp w10, #1
    b.ne hq_0040f3b8
hq_0040f2b8:
    ldr x10, [x3, #8]
    cmp x10, x15
    b.ne hq_0040f3b8
    ldr w10, [x3]
    cbnz w10, hq_0040f3b8
    ldr w10, [x3, #4]
    cbnz w10, hq_0040f3b8
    ldr w10, [x3, #0x40]
    cmp w10, w16
    b.ne hq_0040f3b8
    ldr w11, [x3, #0x5c]
    cmp w11, w16
    b.ne hq_0040f3b8
    add x10, x3, #0x60
    ldaxr x11, [x10]
    cmp x11, x15
    b.eq hq_0040f35c
    ldr x11, [x2, #0x10]
    cmp x11, x15
    b.eq hq_0040f3b4
    stlxr w17, x15, [x10]
    cbnz w17, hq_0040f3b8
    ldr x11, [x3, #8]
    cmp x11, x15
    b.ne hq_0040f3b8
    ldr w10, [x3, #0x40]
    cmp w10, w16
    b.ne hq_0040f3b8
    ldr w11, [x3, #0x5c]
    cmp w11, w16
    b.ne hq_0040f3b8
    ldr x11, [x3, #0x48]
    str w12, [x2]
    str w9, [x2, #4]
    str w13, [x2, #8]
    str w14, [x2, #0xc]
    str x15, [x2, #0x10]
    str x11, [x2, #0x18]
    str x0, [x2, #0x20]
    mov w0, #1
    ret
hq_0040f35c:
    clrex
    ldr w10, [x2]
    cmp w10, w12
    b.ne hq_0040f3b8
    ldr w10, [x2, #4]
    cmp w10, w9
    b.ne hq_0040f3b8
    ldr w10, [x2, #8]
    cmp w10, w13
    b.ne hq_0040f3b8
    ldr x10, [x2, #0x10]
    cmp x10, x15
    b.ne hq_0040f3b8
    ldr x10, [x3, #0x48]
    ldr x11, [x2, #0x18]
    cmp x10, x11
    b.ne hq_0040f3b8
    ldr x10, [x2, #0x20]
    cmp x10, x0
    b.ne hq_0040f3b8
    mov w0, #1
    ret
hq_0040f3b4:
    clrex
hq_0040f3b8:
    mov w0, #0
    ret
.org 0x400
hq_0040f400:
    stp x30, x27, [sp, #-0x50]!
    stp x26, x25, [sp, #0x10]
    stp x24, x23, [sp, #0x20]
    stp x22, x21, [sp, #0x30]
    stp x20, x19, [sp, #0x40]
    mov x20, x0
    mov w0, wzr
    cbz x20, hq_0040f774
    mov x21, x1
    cbz x1, hq_0040f774
    mov x22, x2
    cbz x2, hq_0040f774
    mov x19, x3
    cbz x3, hq_0040f774
    and x8, x19, #7
    cbnz x8, hq_0040f774
    mov w8, #0x3400
    movk w8, #0x44, lsl #16
    ldrb w9, [x8]
    ldrb w10, [x8, #1]
    ldrb w11, [x8, #2]
    ldrb w12, [x8, #3]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cmp w9, #1
    b.ne hq_0040f770
    ldrb w9, [x8, #4]
    ldrb w10, [x8, #5]
    ldrb w11, [x8, #6]
    ldrb w8, [x8, #7]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w8, w9, w8, lsl #24
    cmp w8, #0x37
    b.ne hq_0040f770
    mov w8, #0xabdc
    movk w8, #0x27, lsl #16
    ldrb w9, [x8]
    ldrb w10, [x8, #1]
    ldrb w11, [x8, #2]
    ldrb w8, [x8, #3]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w23, w9, w8, lsl #24
    cbz w23, hq_0040f4c4
    cmp w23, #3
    b.ls hq_0040f5e4
    b hq_0040f770
hq_0040f4c4:
    add x0, x22, #0x30
    bl hq_0040fb70
    ldr w9, [x19, #0xc]
    mov x8, x0
    mov w0, wzr
    cbnz w9, hq_0040f774
    cbz x8, hq_0040f774
    ldrb w9, [x20, #0x2e0]
    ldrb w10, [x20, #0x2e1]
    ldrb w11, [x20, #0x2e2]
    ldrb w12, [x20, #0x2e3]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cbz w9, hq_0040f508
    ldr w2, [x19]
    b hq_0040f5cc
hq_0040f508:
    ldrb w9, [x20, #0x2e4]
    ldrb w10, [x20, #0x2e5]
    ldrb w11, [x20, #0x2e6]
    ldrb w12, [x20, #0x2e7]
    ldr w2, [x19]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cbnz w9, hq_0040f5cc
    ldrb w9, [x20, #0x154]
    ldrb w10, [x20, #0x155]
    ldrb w11, [x20, #0x156]
    ldrb w12, [x20, #0x157]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cmp w9, w2
    b.ne hq_0040f5cc
    ldrb w9, [x8, #0x64]
    ldrb w10, [x8, #0x65]
    ldrb w11, [x8, #0x66]
    ldrb w8, [x8, #0x67]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w8, w9, w8, lsl #24
    cmp w8, w2
    b.ne hq_0040f5cc
    mov w8, #0x3f94
    movk w8, #0x17, lsl #16
    ldrb w9, [x8]
    ldrb w10, [x8, #1]
    ldrb w11, [x8, #2]
    ldrb w8, [x8, #3]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w8, w9, w8, lsl #24
    cmp w8, w2
    b.ne hq_0040f5cc
    mov w8, #0xe608
    movk w8, #0x21, lsl #16
    ldrb w9, [x8]
    ldrb w10, [x8, #1]
    ldrb w11, [x8, #2]
    ldrb w8, [x8, #3]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w8, w9, w8, lsl #24
    cmp w8, #1
    b.eq hq_0040f5e4
hq_0040f5cc:
    mov w8, #0x9cc0
    mov x0, x20
    mov x1, x22
    movk w8, #0x40, lsl #16
    blr x8
    cbz w0, hq_0040f774
hq_0040f5e4:
    mov w8, #0x8ce0
    mov w24, #0x6f00
    movk w8, #0x41, lsl #16
    movk w24, #0x41, lsl #16
    blr x8
    mov w8, w0
    cmp x22, x24
    mov w0, wzr
    b.ne hq_0040f774
    cbz w8, hq_0040f774
    ldrb w8, [x24]
    ldrb w9, [x24, #1]
    ldrb w10, [x24, #2]
    ldrb w11, [x24, #3]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040f770
    ldrb w8, [x24, #4]
    ldrb w9, [x24, #5]
    ldrb w10, [x24, #6]
    ldrb w11, [x24, #7]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040f770
    ldrb w8, [x24, #0x40]
    ldrb w9, [x24, #0x41]
    ldrb w10, [x24, #0x42]
    ldrb w11, [x24, #0x43]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.ne hq_0040f770
    ldrb w8, [x24, #0x44]
    ldrb w9, [x24, #0x45]
    ldrb w10, [x24, #0x46]
    ldrb w11, [x24, #0x47]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.ne hq_0040f770
    ldrb w8, [x24, #0x5c]
    ldrb w9, [x24, #0x5d]
    ldrb w10, [x24, #0x5e]
    ldrb w11, [x24, #0x5f]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.ne hq_0040f770
    ldrb w8, [x24, #0x54]
    ldrb w9, [x24, #0x55]
    ldrb w10, [x24, #0x56]
    ldrb w11, [x24, #0x57]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040f770
    add x0, x24, #0x10
    bl hq_0040fb70
    cmp x0, x20
    b.ne hq_0040f770
    ldrb w8, [x24, #0x24]
    ldrb w9, [x24, #0x25]
    ldrb w10, [x24, #0x26]
    ldrb w11, [x24, #0x27]
    orr w8, w8, w9, lsl #8
    mov w9, #0x5332
    movk w9, #0x4549, lsl #16
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_0040f770
    ldrb w8, [x24, #0x20]
    ldrb w9, [x24, #0x21]
    ldrb w10, [x24, #0x22]
    ldrb w11, [x24, #0x23]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w26, w8, w11, lsl #24
    sub w8, w26, #3
    cmn w8, #2
    b.lo hq_0040f770
    ldrb w8, [x24, #0x28]
    ldrb w9, [x24, #0x29]
    cmp w26, #1
    ldrb w10, [x24, #0x2a]
    ldrb w11, [x24, #0x2b]
    orr w8, w8, w9, lsl #8
    mov w9, #3
    csinc w25, w9, wzr, ne
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    sub w8, w8, #3
    cmn w8, #2
    b.hs hq_0040f78c
hq_0040f770:
    mov w0, wzr
hq_0040f774:
    ldp x20, x19, [sp, #0x40]
    ldp x22, x21, [sp, #0x30]
    ldp x24, x23, [sp, #0x20]
    ldp x26, x25, [sp, #0x10]
    ldp x30, x27, [sp], #0x50
    ret
hq_0040f78c:
    add x0, x24, #8
    bl hq_0040fb70
    mov x22, x0
    mov w0, wzr
    cbz x22, hq_0040f774
    tbnz w22, #0, hq_0040f774
    add x0, x24, #0x60
    bl hq_0040fb70
    cmp x0, x22
    b.ne hq_0040f770
    ldr x8, [x19, #0x10]
    cmp x8, x22
    b.ne hq_0040f770
    ldr x8, [x19, #0x20]
    cmp x8, x20
    b.ne hq_0040f770
    ldr x27, [x19, #0x18]
    add x0, x24, #0x48
    bl hq_0040fb70
    cmp x27, x0
    b.ne hq_0040f770
    ldr x8, [x19, #0x18]
    cbz x8, hq_0040f770
    ldr w8, [x19, #8]
    cmp w8, w26
    b.ne hq_0040f770
    ldr w9, [x19, #4]
    ldrb w8, [x24, #0x50]
    ldrb w10, [x24, #0x51]
    ldrb w11, [x24, #0x52]
    ldrb w12, [x24, #0x53]
    orr w8, w8, w10, lsl #8
    orr w8, w8, w11, lsl #16
    orr w8, w8, w12, lsl #24
    cmp w9, w8
    b.ne hq_0040f770
    ldr w8, [x19]
    ldrb w10, [x24, #0x58]
    ldrb w11, [x24, #0x59]
    ldrb w12, [x24, #0x5a]
    ldrb w13, [x24, #0x5b]
    orr w10, w10, w11, lsl #8
    orr w10, w10, w12, lsl #16
    orr w10, w10, w13, lsl #24
    cmp w8, w10
    b.ne hq_0040f770
    cmp w9, #9
    mov w0, wzr
    b.hi hq_0040f774
    mov w10, #1
    mov w11, #0x31b
    lsl w10, w10, w9
    tst w10, w11
    b.eq hq_0040f774
    cmp w9, #2
    mov w10, #0x1c
    mov w11, #0x70
    csel w10, w11, w10, lo
    cmp w8, w10
    b.ne hq_0040f770
    ldrb w10, [x21, #0x20]
    ldrb w11, [x21, #0x21]
    cmp w9, #2
    ldrb w12, [x21, #0x22]
    ldrb w13, [x21, #0x23]
    orr w10, w10, w11, lsl #8
    orr w10, w10, w12, lsl #16
    orr w9, w10, w13, lsl #24
    cset w10, lo
    cmp w9, w10
    b.ne hq_0040f770
    ldrb w9, [x21, #0x28]
    ldrb w10, [x21, #0x29]
    ldrb w11, [x21, #0x2a]
    ldrb w12, [x21, #0x2b]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cmp w9, w8
    b.ne hq_0040f770
    add x0, x24, #0x30
    bl hq_0040fb70
    mov x21, x0
    mov w0, #0xb450
    movk w0, #0x2d, lsl #16
    bl hq_0040fb70
    mov x8, x0
    mov w0, wzr
    cbz x21, hq_0040f774
    cbz x8, hq_0040f774
    add x8, x8, #0x198
    cmp x21, x8
    b.ne hq_0040f774
    ldrb w8, [x21, #0x1c]
    ldrb w9, [x21, #0x1d]
    cmp w26, #1
    ldrb w10, [x21, #0x1e]
    ldrb w11, [x21, #0x1f]
    orr w8, w8, w9, lsl #8
    mov w9, #0x10
    cinc w9, w9, ne
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_0040f770
    ldrb w8, [x21, #0x38]
    ldrb w9, [x21, #0x39]
    ldrb w10, [x21, #0x3a]
    ldrb w11, [x21, #0x3b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w26
    b.ne hq_0040f770
    ldrb w8, [x21, #0x48]
    ldrb w9, [x21, #0x49]
    ldrb w10, [x21, #0x4a]
    ldrb w11, [x21, #0x4b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040f770
    ldrb w8, [x21, #0x6c]
    ldrb w9, [x21, #0x6d]
    ldrb w10, [x21, #0x6e]
    ldrb w11, [x21, #0x6f]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040f770
    mov w8, #0x4c00
    add x0, x20, #0x258
    mov w1, #0x7f
    movk w8, #0x44, lsl #16
    blr x8
    cbz w0, hq_0040f774
    add x0, x24, #8
    bl hq_0040fb70
    cmp x0, x22
    b.ne hq_0040f770
    ldrb w8, [x24]
    ldrb w9, [x24, #1]
    ldrb w10, [x24, #2]
    ldrb w11, [x24, #3]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040f770
    ldrb w8, [x24, #4]
    ldrb w9, [x24, #5]
    ldrb w10, [x24, #6]
    ldrb w11, [x24, #7]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040f770
    ldrb w8, [x24, #0x5c]
    ldrb w9, [x24, #0x5d]
    ldrb w10, [x24, #0x5e]
    ldrb w11, [x24, #0x5f]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.ne hq_0040f770
    mov w8, #0xe410
    mov w10, #0x4e47
    movk w8, #0x41, lsl #16
    movk w10, #0x5249, lsl #16
    ldur w9, [x8, #-0x10]
    cmp w9, w10
    b.eq hq_0040fa58
    mov w10, #0x4e47
    sub x9, x8, #0x10
    movk w10, #0x5249, lsl #16
hq_0040fa48:
    ldaxr w11, [x9]
    cbnz w11, hq_0040fb64
    stlxr w11, w10, [x9]
    cbnz w11, hq_0040fa48
hq_0040fa58:
    mov w10, wzr
hq_0040fa5c:
    ldar x9, [x8]
    tbnz w9, #0, hq_0040f770
    orr x11, x9, #1
hq_0040fa68:
    ldaxr x12, [x8]
    cmp x12, x9
    b.ne hq_0040fa80
    stlxr w12, x11, [x8]
    cbnz w12, hq_0040fa68
    b hq_0040fa98
hq_0040fa80:
    add w10, w10, #1
    mov w0, wzr
    clrex
    cmp w10, #8
    b.ne hq_0040fa5c
    b hq_0040f774
hq_0040fa98:
    cbnz w23, hq_0040fb00
    ldr w10, [x8, #0x30]
    mov w11, #0x4947
    movk w11, #0x4f52, lsl #16
    cmp w10, w11
    b.ne hq_0040fb00
    ldr x10, [x8, #8]
    cmp x10, x21
    b.ne hq_0040fb00
    ldr x10, [x8, #0x10]
    cmp x10, x20
    b.ne hq_0040fb00
    ldr x10, [x8, #0x18]
    ldr x11, [x19, #0x18]
    cmp x10, x11
    b.ne hq_0040fb00
    ldr x10, [x8, #0x20]
    cmp x10, x22
    b.ne hq_0040fb00
    ldr w10, [x8, #0x2c]
    cmp w10, w25
    b.ne hq_0040fb00
    ldr w10, [x8, #0x28]
    cbz w10, hq_0040fb00
    ldr w0, [x8, #0x28]
    b hq_0040fb58
hq_0040fb00:
    sub x11, x8, #8
    ldaxr w10, [x11]
    add w12, w10, #1
    stlxr w13, w12, [x11]
    cbnz w13, hq_0040fb00
    adds w0, w10, #1
    b.lo hq_0040fb24
    mov w0, wzr
    b hq_0040fb58
hq_0040fb24:
    mov w10, #0xe410
    movk w10, #0x41, lsl #16
    str wzr, [x10, #0x30]!
    stur x21, [x10, #-0x28]
    stur x20, [x10, #-0x20]
    ldr x11, [x19, #0x18]
    stur x11, [x10, #-0x18]
    mov w11, #0x4947
    movk w11, #0x4f52, lsl #16
    stur x22, [x10, #-0x10]
    stur w0, [x10, #-8]
    stur w25, [x10, #-4]
    stlr w11, [x10]
hq_0040fb58:
    add x9, x9, #2
    stlr x9, [x8]
    b hq_0040f774
hq_0040fb64:
    mov w0, wzr
    clrex
    b hq_0040f774
hq_0040fb70:
    ldrb w8, [x0]
    ldrb w9, [x0, #1]
    ldrb w10, [x0, #2]
    ldrb w11, [x0, #3]
    ldrb w12, [x0, #4]
    ldrb w13, [x0, #5]
    orr x8, x8, x9, lsl #8
    ldrb w9, [x0, #6]
    orr x8, x8, x10, lsl #16
    ldrb w10, [x0, #7]
    orr x8, x8, x11, lsl #24
    orr x8, x8, x12, lsl #32
    orr x8, x8, x13, lsl #40
    orr x8, x8, x9, lsl #48
    orr x0, x8, x10, lsl #56
    ret
.org 0xc00
hq_0040fc00:
    ldr w0, [sp, #0x20]
    cbnz w0, hq_0040fdcc
    sub sp, sp, #0xb0
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    str x18, [sp, #0x90]
    str x30, [sp, #0x98]
    mrs x9, nzcv
    str x9, [sp, #0xa0]
    mov x0, x21
    mov x1, x19
    add x2, sp, #0xb0
    mov x3, x22
    bl hq_0040d000
    mov x0, x21
    mov x1, x19
    add x2, sp, #0xb0
    mov x3, x22
    bl hq_0040b800
    mov x0, x21
    mov x1, x19
    add x2, sp, #0xb0
    mov x3, x22
    bl hq_0040ca00
    mov x0, x21
    mov x1, x19
    mov x2, #0x6f80
    movk x2, #0x41, lsl #16
    mov x3, #0x6f00
    movk x3, #0x41, lsl #16
    bl hq_0040f000
    cbz w0, hq_0040fd94
    mov x14, #0x6f80
    movk x14, #0x41, lsl #16
    ldr w9, [x14, #8]
    cbz w9, hq_0040fce4
    mov x15, #0x6f00
    movk x15, #0x41, lsl #16
    mov x0, x21
    mov x1, x19
    mov x2, x15
    mov x3, x14
    bl hq_0040f400
    cbz w0, hq_0040fd94
    mov x14, #0x6f80
    movk x14, #0x41, lsl #16
    mov x15, #0x6f00
    movk x15, #0x41, lsl #16
    mov w16, #1
    b hq_0040fcf0
hq_0040fce4:
    mov x15, #0x6f00
    movk x15, #0x41, lsl #16
    mov w16, #2
hq_0040fcf0:
    ldr x9, [x15, #8]
    ldr x10, [x14, #0x10]
    cmp x9, x10
    b.ne hq_0040fd94
    ldr w9, [x15]
    cbnz w9, hq_0040fd94
    ldr w9, [x15, #4]
    cbnz w9, hq_0040fd94
    ldr w9, [x15, #0x5c]
    cmp w9, w16
    b.ne hq_0040fd94
    ldr w9, [x15, #0x40]
    cmp w9, w16
    b.ne hq_0040fd94
    ldr w9, [x19, #0x28]
    ldr w10, [x14]
    cmp w9, w10
    b.ne hq_0040fd94
    cmp w16, #2
    b.eq hq_0040fd8c
    mov x9, #0xabdc
    movk x9, #0x27, lsl #16
    ldr w10, [x9]
    sub w11, w10, #1
    cmp w11, #2
    b.ls hq_0040fd8c
    cbnz w10, hq_0040fd94
    ldr w9, [x14, #0xc]
    cbnz w9, hq_0040fd94
    mov x0, x21
    mov x1, x15
    ldr w2, [x14]
    bl hq_00409c00
    cbnz w0, hq_0040fd8c
    mov x0, x21
    mov x1, x15
    ldr w2, [x14]
    bl hq_00409cc0
    cbz w0, hq_0040fd94
hq_0040fd8c:
    b hq_00407f00
hq_0040fd90:
    str w9, [x19, #0x28]
hq_0040fd94:
    ldr x9, [sp, #0xa0]
    msr nzcv, x9
    ldr x30, [sp, #0x98]
    ldr x18, [sp, #0x90]
    ldp x16, x17, [sp, #0x80]
    ldp x14, x15, [sp, #0x70]
    ldp x12, x13, [sp, #0x60]
    ldp x10, x11, [sp, #0x50]
    ldp x8, x9, [sp, #0x40]
    ldp x6, x7, [sp, #0x30]
    ldp x4, x5, [sp, #0x20]
    ldp x2, x3, [sp, #0x10]
    ldp x0, x1, [sp]
    add sp, sp, #0xb0
hq_0040fdcc:
    ldr w0, [sp, #0x20]
    ldp x19, x20, [sp, #0x10]
    ldp x29, x30, [sp], #0x30
    ret
.org 0x1000
    b hq_00404000
    stp x30, x21, [sp, #0x50]
    stp x20, x19, [sp, #0x60]
    mov w8, #0x3400
    movk w8, #0x44, lsl #16
    ldr w9, [x8]
    cmp w9, #1
    b.ne hq_00410120
    ldr w8, [x8, #4]
    cmp w8, #0x37
    b.ne hq_00410120
    mov x19, x0
    mov w0, wzr
    cbz x19, hq_00410124
    mov x20, x1
    cbz x1, hq_00410124
    ldrb w8, [x19, #0x25f]
    add x21, x19, #0x24c
    cmp w8, #3
    b.eq hq_00410064
    cmp w8, #5
    b.ne hq_00410120
    mov w8, #0x4c00
    mov x0, x21
    b hq_00410090
hq_00410064:
    mov x8, xzr
    add x9, sp, #0xc
hq_0041006c:
    ldrb w10, [x21, x8]
    strb w10, [x9, x8]
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_0041006c
    mov w8, #5
    add x0, sp, #0xc
    strb w8, [sp, #0x1f]
    mov w8, #0x4c00
hq_00410090:
    movk w8, #0x44, lsl #16
    mov w1, #0x7f
    blr x8
    cbz w0, hq_00410124
    ldr w8, [x21]
    mov w9, #0x1770
    cmp w8, w9
    b.ne hq_00410120
    ldr w8, [x19, #0x250]
    mov w9, #0x176a
    cmp w8, w9
    b.ne hq_00410120
    ldr w8, [x19, #0x280]
    cbnz w8, hq_00410120
    ldr w8, [x19, #0x284]
    cmp w8, #5
    b.ne hq_00410120
    ldr w8, [x19, #0x90]
    cmp w8, #1
    b.ne hq_00410120
    ldr w8, [x20, #0x64]
    cmp w8, #0x37
    b.ne hq_00410120
    ldr w8, [x20, #4]
    cbnz w8, hq_00410120
    ldr w8, [x20, #0xc]
    cmp w8, #5
    b.ne hq_00410120
    ldr w8, [x20, #0x48]
    cbnz w8, hq_00410120
    ldr w8, [x20, #0x60]
    mov w9, #0x1770
    cmp w8, w9
    b.ne hq_00410120
    ldr w8, [x20, #0x6c]
    cbz w8, hq_00410134
hq_00410120:
    mov w0, wzr
hq_00410124:
    ldp x20, x19, [sp, #0x60]
    ldp x30, x21, [sp, #0x50]
    add sp, sp, #0x70
    ret
hq_00410134:
    ldrb w8, [x19, #0x25f]
    ldr w11, [x19, #0xff0]
    mov w9, #0xc
    cmp w8, #3
    mov w8, #0xf
    csel w9, w9, w8, eq
    cmp w11, #5
    b.hi hq_00410120
    mov w8, #1
    mov w13, #0x2a
    ldr w10, [x20, #0x1c]
    lsl w12, w8, w11
    ldr w8, [x20, #0x38]
    tst w12, w13
    b.eq hq_00410198
    add w12, w9, #1
    cmp w10, w12
    b.ne hq_00410184
    cmp w8, #1
    b.eq hq_004101d0
hq_00410184:
    cmp w11, #4
    b.eq hq_004101a4
    cmp w11, #2
    b.eq hq_004101a4
    b hq_00410120
hq_00410198:
    mov w11, #0x14
    tst w12, w11
    b.eq hq_004101c0
hq_004101a4:
    add w9, w9, #2
    mov w0, wzr
    cmp w10, w9
    b.ne hq_00410124
    cmp w8, #2
    b.eq hq_004101d0
    b hq_00410124
hq_004101c0:
    cmp w10, w9
    mov w0, wzr
    b.ne hq_00410124
    cbnz w8, hq_00410124
hq_004101d0:
    ldrb w8, [x19, #0xf57]
    mov w0, wzr
    cmp w8, #1
    b.hi hq_00410124
    ldrb w9, [x19, #0xf58]
    cmp w9, w8
    b.hi hq_00410124
    ldrb w8, [x19, #0xf54]
    cmp w8, #2
    b.hs hq_00410200
    mov w0, #0x72
    b hq_00410124
hq_00410200:
    sub w8, w8, #3
    cmp w8, #6
    b.hi hq_00410120
    and x8, x8, #0xff
    nop
    adr x9, hq_00410220
    ldr w0, [x9, x8, lsl #2]
    b hq_00410124

/* Gamma-to-family scalar lookup. */
hq_00410220:
    .long 0x00000054 /* data */
    .long 0x00000054 /* data */
.org 0x1234
    .long 0x00000054 /* data */
    .long 0x00000054 /* data */
.org 0x1400
    b hq_00404570
    movk w8, #0x44, lsl #16
    ldr w9, [x8]
    cmp w9, #1
    b.ne hq_0041050c
    ldr w8, [x8, #4]
    cmp w8, #0x37
    b.ne hq_0041050c
    mov w8, wzr
    cbz x0, hq_00410510
    cbz x1, hq_00410510
    orr w9, w1, w0
    and x9, x9, #3
    cbnz x9, hq_00410510
    mov w8, #0x1a00
    add x8, x0, x8
    cmp x8, x1
    b.ls hq_00410454
    add x8, x1, #0x398
    cmp x8, x0
    b.hi hq_0041050c
hq_00410454:
    ldr x8, [x0]
    mov w9, #0xc9f0
    movk w9, #0xe2dc, lsl #16
    cmp x8, x9
    b.ne hq_0041050c
    ldr w8, [x1, #0x338]
    cmp w8, #1
    b.ne hq_0041050c
    ldr w8, [x0, #0x19d8]
    cmp w8, #1
    b.ne hq_0041050c
    mov x11, xzr
    mov w10, wzr
    add x8, x1, #0x34
    add x9, x1, #0x2bc
    add x12, x0, #0x908
hq_00410494:
    ldrb w13, [x8, x11]
    ldrb w14, [x12, x11]
    add x11, x11, #1
    cmp x11, #0x44
    eor w13, w14, w13
    orr w10, w10, w13
    b.ne hq_00410494
    cbnz w10, hq_0041050c
    mov x11, xzr
    add x12, x0, #0x6f8
hq_004104bc:
    ldrb w13, [x9, x11]
    ldrb w14, [x12, x11]
    add x11, x11, #1
    cmp x11, #0x44
    eor w13, w14, w13
    orr w10, w10, w13
    b.ne hq_004104bc
    cbnz w10, hq_0041050c
    ldr w10, [x0, #0x8a0]
    mov w11, #0x1770
    cmp w10, w11
    b.ne hq_0041050c
    ldr w10, [x0, #0x8a4]
    mov w11, #0x176a
    cmp w10, w11
    b.ne hq_0041050c
    ldr w10, [x0, #0x8b4]
    mov w11, #-0x2002
    tst w10, w11
    b.eq hq_00410518
hq_0041050c:
    mov w8, wzr
hq_00410510:
    mov w0, w8
    ret
hq_00410518:
    ldrb w10, [x0, #0x8b3]
    cmp w10, #5
    b.eq hq_0041052c
    cmp w10, #3
    b.ne hq_0041050c
hq_0041052c:
    ldr w8, [x8]
    cmp w8, #1
    b.ne hq_0041050c
    ldr w8, [x1, #0x3c]
    cbnz w8, hq_0041050c
    ldr w8, [x1, #0x50]
    cmp w8, #5
    b.ne hq_0041050c
    ldr w8, [x1, #0x58]
    cbnz w8, hq_0041050c
    ldr w8, [x1, #0x60]
    cmp w8, #0x37
    b.ne hq_0041050c
    ldr w8, [x1, #0x54]
    cmp w10, #3
    b.ne hq_00410574
    sub w8, w8, #0xf
    b hq_00410578
hq_00410574:
    sub w8, w8, #0x12
hq_00410578:
    cmn w8, #3
    b.lo hq_0041050c
    ldrb w10, [x1, #0x2bf]
    mov w8, wzr
    cmp w10, #1
    b.hi hq_00410510
    ldrb w11, [x1, #0x2c0]
    cmp w11, w10
    b.hi hq_00410510
    ldrb w8, [x9]
    cmp w8, #2
    b.hs hq_004105b8
    mov w8, #0x72
hq_004105ac:
    str w8, [x1, #0x60]
    mov w8, #1
    b hq_00410510
hq_004105b8:
    sub w8, w8, #3
    cmp w8, #6
    b.hi hq_0041050c
    mov w9, #0x63
    lsr w8, w9, w8
    tbz w8, #0, hq_0041050c
    mov w8, #0x54
    b hq_004105ac
.org 0x1c00

.section .hq_support_3a000,"ax"
/* File 0x3a000..0x3b000; RAM 0x40d000. */
.org 0x0
hq_0040d000:
    b hq_00405b68
    str x30, [sp, #0x80]
    mov w8, #0x3400
    movk w8, #0x44, lsl #16
    ldr w9, [x8]
    cmp w9, #1
    b.ne hq_0040d1b8
    ldr w8, [x8, #4]
    cmp w8, #0x37
    b.ne hq_0040d1b8
    mov w8, wzr
    cbz x0, hq_0040d1bc
    cbz x1, hq_0040d1bc
    cbz x2, hq_0040d1bc
    cmp x1, x3
    b.ne hq_0040d1bc
    add x9, x0, #0x2a4
    cmp x9, x1
    b.ne hq_0040d1bc
    ldr x8, [x2, #8]
    mov w9, #0x62b8
    movk w9, #0xe0c4, lsl #16
    cmp x8, x9
    b.ne hq_0040d1b8
    ldr w8, [x1, #0x28]
    cmp w8, #0x1c
    b.ne hq_0040d1b8
    ldr w8, [x1, #0x2c]
    cbnz w8, hq_0040d1b8
    ldr w8, [x1, #0x30]
    cmp w8, #3
    b.ne hq_0040d1b8
    movi v0.2d, #0000000000000000
    mov w9, #0x1770
    mov w10, #5
    str w9, [sp, #0x58]
    mov w9, #3
    mov x8, xzr
    str w10, [sp, #0x7c]
    stur q0, [sp, #0x5c]
    stur q0, [sp, #0x6c]
    str w9, [sp, #0x60]
    add x9, sp, #0x58
hq_0040d0ac:
    ldr w10, [x1, w8, uxtw]
    ldr w11, [x9, x8]
    cmp w10, w11
    b.ne hq_0040d1b8
    add x8, x8, #4
    cmp w8, #0x28
    b.ne hq_0040d0ac
    ldr x10, [x2, #0x48]
    mov w9, #0x8dbb
    mov w8, wzr
    movk w9, #0xe0c5, lsl #16
    cmp x10, x9
    add x9, x0, #0x258
    b.gt hq_0040d130
    mov w11, #0x6440
    movk w11, #0xe0c4, lsl #16
    cmp x10, x11
    b.eq hq_0040d150
    mov w11, #0x8edc
    movk w11, #0xe0c4, lsl #16
    cmp x10, x11
    b.ne hq_0040d1bc
    ldr x8, [x2, #0x50]
    cmp x8, x9
    b.ne hq_0040d1b8
    ldr x10, [x2, #0x70]
    cbz x10, hq_0040d1b8
    ldr x11, [x10]
    cmp x11, x8
    b.ne hq_0040d1b8
    ldr w8, [x10, #0xc]
    cbnz w8, hq_0040d1b8
    b hq_0040d164
hq_0040d130:
    mov w11, #0x8dbc
    movk w11, #0xe0c5, lsl #16
    cmp x10, x11
    b.eq hq_0040d150
    mov w11, #0x8f98
    movk w11, #0xe0c5, lsl #16
    cmp x10, x11
    b.ne hq_0040d1bc
hq_0040d150:
    ldr x8, [x2, #0x50]
    cmp x8, x0
    b.ne hq_0040d1b8
    ldr w8, [x0, #0x3a0]
    cbnz w8, hq_0040d1b8
hq_0040d164:
    ldrb w8, [x0, #0x26b]
    cmp w8, #3
    b.ne hq_0040d1b8
    ldr w8, [x9]
    mov w9, #0x1770
    cmp w8, w9
    b.ne hq_0040d1b8
    ldr w8, [x0, #0x25c]
    mov w9, #0x176a
    str x1, [sp, #0x88]
    cmp w8, w9
    b.ne hq_0040d1b8
    ldr w8, [x0, #0x290]
    str x0, [sp, #8]
    cmp w8, #5
    b.ne hq_0040d1b8
    ldr x8, [sp, #8]
    mov w9, #-0x2002
    ldr w8, [x8, #0x28c]
    tst w8, w9
    b hq_00409a30
hq_0040d1b8:
    mov w8, wzr
hq_0040d1bc:
    ldr x30, [sp, #0x80]
    mov w0, w8
    add sp, sp, #0x90
    ret
hq_0040d1cc:
    ldr x10, [sp, #8]
    mov x8, xzr
    add x9, sp, #0x14
hq_0040d1d8:
    add x11, x10, x8
    ldrb w11, [x11, #0x258]
    strb w11, [x9, x8]
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_0040d1d8
    mov w8, #5
    add x0, sp, #0x14
    mov w1, #0x7f
    strb w8, [sp, #0x27]
    mov w8, #0x4c00
    movk w8, #0x44, lsl #16
    blr x8
    b hq_00409a50
hq_0040d210:
    mov w8, #0x3400
    ldr x0, [sp, #8]
    movk w8, #0x44, lsl #16
    add x8, x8, #0xc00
    blr x8
    cbz w0, hq_0040d1b8
    ldr x8, [sp, #0x88]
    mov w9, #0x37
    str w9, [x8, #0x28]
    mov w8, #1
    b hq_0040d1bc
.org 0x800
    mov x16, #0x3404
    movk x16, #0x44, lsl #16
    ldr w16, [x16]
    cmp w16, #0x37
    b.ne hq_0040d8bc
    ldr w16, [x0]
    cmp w16, #0x37
    b.ne hq_0040d8bc
    ldr w16, [x0, #4]
    cbnz w16, hq_0040d8bc
    ldr x17, [x0, #8]
    b hq_00407100
    cbnz w16, hq_0040d8bc
    ldr w16, [x17, #0x64]
    cmp w16, #0x37
    b.ne hq_0040d8bc
    ldr w16, [x17, #0x6c]
    cbnz w16, hq_0040d8bc
    ldr w16, [x17, #0x60]
    mov w17, #0x1770
    cmp w16, w17
    b.ne hq_0040d8bc
hq_0040d858:
    stp x29, x30, [sp, #-0x20]!
    str x0, [sp, #0x10]
    mov x29, sp
    bl hq_0040d8bc
    cmp w0, #0x5d
    b.ne hq_0040d8a8
    ldr x9, [sp, #0x10]
    ldr x9, [x9, #8]
    ldr w10, [x9, #0xc]
    cmp w10, #3
    b.ne hq_0040d8b4
    ldr w10, [x9, #0x1c]
    cmp w10, #0xc
    b.ne hq_0040d8b4
    ldr w10, [x9, #0x38]
    cbnz w10, hq_0040d8b4
    ldr w10, [x9, #0x48]
    cbnz w10, hq_0040d8b4
    mov w0, #0x43
    b hq_0040d8b4
hq_0040d8a8:
    cmp w0, #0x60
    b.ne hq_0040d8b4
    mov w0, #0x43
hq_0040d8b4:
    ldp x29, x30, [sp], #0x20
    ret
hq_0040d8bc:
    stp x29, x30, [sp, #-0x10]!
    mov x1, x0
    mov x29, sp
    mov x16, #0x81ec
    movk x16, #0xe0e4, lsl #16
    br x16
.org 0x1000

.section .hq_support_3b000,"ax"
/* File 0x3b000..0x3e000; RAM 0x40a000. */
.org 0x0
hq_0040a000:
    b hq_0040361c
    stp x30, x27, [sp, #0x50]
    stp x26, x25, [sp, #0x60]
    stp x24, x23, [sp, #0x70]
    stp x22, x21, [sp, #0x80]
    stp x20, x19, [sp, #0x90]
    mov x19, x0
    mov w0, wzr
    cbz x19, hq_0040a620
    mov x20, x1
    cbz x1, hq_0040a620
    add x8, x19, #0x2a4
    cmp x8, x20
    b.ne hq_0040a620
    mov w8, #0x3400
    movk w8, #0x44, lsl #16
    ldrb w9, [x8]
    ldrb w10, [x8, #1]
    ldrb w11, [x8, #2]
    ldrb w12, [x8, #3]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cmp w9, #1
    b.ne hq_0040a61c
    ldrb w9, [x8, #4]
    ldrb w10, [x8, #5]
    ldrb w11, [x8, #6]
    ldrb w8, [x8, #7]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w8, w9, w8, lsl #24
    cmp w8, #0x37
    b.ne hq_0040a61c
    bl hq_0040b504
    cbz w0, hq_0040a620
    mov w8, #0xabdc
    movk w8, #0x27, lsl #16
    ldrb w9, [x8]
    ldrb w10, [x8, #1]
    ldrb w11, [x8, #2]
    ldrb w8, [x8, #3]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w8, w9, w8, lsl #24
    cbz w8, hq_0040a0c4
    cmp w8, #3
    b.ls hq_0040a114
    b hq_0040a61c
hq_0040a0c4:
    mov w21, #0x9ca0
    mov w1, #0x6f00
    mov x0, x19
    movk w21, #0x40, lsl #16
    movk w1, #0x41, lsl #16
    blr x21
    cbnz w0, hq_0040a114
    ldrb w8, [x20, #0x28]
    ldrb w9, [x20, #0x29]
    mov w1, #0x6f00
    ldrb w10, [x20, #0x2a]
    ldrb w11, [x20, #0x2b]
    mov x0, x19
    orr w8, w8, w9, lsl #8
    movk w1, #0x41, lsl #16
    orr w8, w8, w10, lsl #16
    orr w2, w8, w11, lsl #24
    add x8, x21, #0x20
    blr x8
    cbz w0, hq_0040a620
hq_0040a114:
    ldrb w8, [x20, #0x30]
    ldrb w9, [x20, #0x31]
    ldrb w10, [x20, #0x32]
    ldrb w11, [x20, #0x33]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #3
    b.ne hq_0040a61c
    mov w23, #0x6f00
    mov w0, wzr
    movk w23, #0x41, lsl #16
    ldrb w10, [x23, #0x20]
    ldrb w11, [x23, #0x21]
    ldrb w12, [x23, #0x22]
    ldrb w13, [x23, #0x23]
    ldrb w8, [x23, #0x44]
    ldrb w9, [x23, #0x45]
    orr w10, w10, w11, lsl #8
    orr w10, w10, w12, lsl #16
    orr w27, w10, w13, lsl #24
    ldrb w10, [x23, #0x46]
    ldrb w11, [x23, #0x47]
    cmp w27, #1
    sub w12, w27, #3
    cset w26, ne
    cmn w12, #2
    b.lo hq_0040a620
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w24, w8, w11, lsl #24
    cmp w24, #1
    b.hi hq_0040a620
    cbz w24, hq_0040a2a4
    ldrb w8, [x23, #0x50]
    ldrb w9, [x23, #0x51]
    mov w0, wzr
    ldrb w10, [x23, #0x52]
    ldrb w11, [x23, #0x53]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #9
    b.hi hq_0040a620
    mov w9, #1
    mov w10, #0x31b
    lsl w9, w9, w8
    tst w9, w10
    b.eq hq_0040a620
    ldrb w9, [x23, #0x54]
    ldrb w10, [x23, #0x55]
    ldrb w11, [x23, #0x56]
    ldrb w12, [x23, #0x57]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cbnz w9, hq_0040a61c
    ldrb w9, [x23, #0x5c]
    ldrb w10, [x23, #0x5d]
    ldrb w11, [x23, #0x5e]
    ldrb w12, [x23, #0x5f]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cmp w9, #1
    b.ne hq_0040a61c
    ldrb w9, [x23, #0x58]
    ldrb w10, [x23, #0x59]
    cmp w8, #2
    ldrb w11, [x23, #0x5a]
    ldrb w12, [x23, #0x5b]
    orr w9, w9, w10, lsl #8
    mov w10, #0x1c
    orr w9, w9, w11, lsl #16
    mov w11, #0x70
    csel w10, w11, w10, lo
    orr w9, w9, w12, lsl #24
    cmp w9, w10
    b.ne hq_0040a61c
    ldrb w10, [x20, #0x20]
    ldrb w11, [x20, #0x21]
    cmp w8, #2
    ldrb w12, [x20, #0x22]
    ldrb w13, [x20, #0x23]
    orr w10, w10, w11, lsl #8
    orr w10, w10, w12, lsl #16
    orr w8, w10, w13, lsl #24
    cset w10, lo
    cmp w8, w10
    b.ne hq_0040a61c
    ldrb w8, [x20, #0x28]
    ldrb w10, [x20, #0x29]
    ldrb w11, [x20, #0x2a]
    ldrb w12, [x20, #0x2b]
    orr w8, w8, w10, lsl #8
    orr w8, w8, w11, lsl #16
    orr w8, w8, w12, lsl #24
    cmp w8, w9
    b.eq hq_0040a2e8
    b hq_0040a61c
hq_0040a2a4:
    ldrb w8, [x20, #0x20]
    ldrb w9, [x20, #0x21]
    ldrb w10, [x20, #0x22]
    ldrb w11, [x20, #0x23]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040a61c
    ldrb w8, [x20, #0x28]
    ldrb w9, [x20, #0x29]
    ldrb w10, [x20, #0x2a]
    ldrb w11, [x20, #0x2b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #0x1c
    b.ne hq_0040a61c
hq_0040a2e8:
    add x0, x23, #8
    bl hq_0040b59c
    mov x22, x0
    mov w0, wzr
    cbz x22, hq_0040a620
    tbnz w22, #0, hq_0040a620
    ldrb w9, [x23]
    ldrb w10, [x23, #1]
    ldrb w11, [x23, #2]
    ldrb w12, [x23, #3]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cbnz w9, hq_0040a61c
    ldrb w8, [x23, #4]
    ldrb w9, [x23, #5]
    ldrb w10, [x23, #6]
    ldrb w11, [x23, #7]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040a61c
    add x0, x23, #0x10
    bl hq_0040b59c
    cmp x0, x19
    b.ne hq_0040a61c
    add x0, x23, #0x18
    bl hq_0040b59c
    eor x8, x0, x19
    cmn x8, #1
    b.ne hq_0040a61c
    ldrb w8, [x23, #0x24]
    ldrb w9, [x23, #0x25]
    ldrb w10, [x23, #0x26]
    ldrb w11, [x23, #0x27]
    orr w8, w8, w9, lsl #8
    mov w9, #0x5332
    movk w9, #0x4549, lsl #16
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_0040a61c
    ldrb w8, [x23, #0x28]
    ldrb w9, [x23, #0x29]
    ldrb w10, [x23, #0x2a]
    ldrb w11, [x23, #0x2b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.eq hq_0040a3d8
    ldrb w8, [x23, #0x28]
    ldrb w9, [x23, #0x29]
    ldrb w10, [x23, #0x2a]
    ldrb w11, [x23, #0x2b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #2
    b.ne hq_0040a61c
hq_0040a3d8:
    ldrb w8, [x23, #0x40]
    ldrb w9, [x23, #0x41]
    ldrb w10, [x23, #0x42]
    ldrb w11, [x23, #0x43]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.ne hq_0040a61c
    ldrb w8, [x23, #0x44]
    ldrb w9, [x23, #0x45]
    ldrb w10, [x23, #0x46]
    ldrb w11, [x23, #0x47]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w24
    b.ne hq_0040a61c
    add x0, x23, #0x48
    bl hq_0040b59c
    mov x21, x0
    mov w0, wzr
    cbz x21, hq_0040a620
    and x8, x21, #3
    cbnz x8, hq_0040a620
    add x0, x23, #0x30
    bl hq_0040b59c
    mov x25, x0
    mov w0, #0xb450
    movk w0, #0x2d, lsl #16
    bl hq_0040b59c
    sub x9, x0, #1
    mov x8, x0
    mov w0, wzr
    cmp x9, x25
    b.hs hq_0040a620
    add x9, x8, #0xbf4
    cmp x9, x25
    b.ls hq_0040a620
    sub x9, x25, x8
    mov x8, #0xa0a1
    mov x11, #-0xcc
    movk x8, #0xa0a0, lsl #16
    mov w0, wzr
    movk x8, #0xa0a0, lsl #32
    movk x8, #0xa0a0, lsl #48
    umulh x8, x9, x8
    lsr x10, x8, #7
    mul x10, x10, x11
    cmn x10, x9
    b.ne hq_0040a620
    ubfx x8, x8, #7, #0x20
    cmp x8, #2
    b.ne hq_0040a620
    ldrb w8, [x25, #0x1c]
    ldrb w9, [x25, #0x1d]
    cmp w27, #1
    ldrb w10, [x25, #0x1e]
    ldrb w11, [x25, #0x1f]
    orr w8, w8, w9, lsl #8
    mov w9, #0xd
    cinc w9, w9, ne
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_0040a61c
    ldrb w8, [x25, #0x38]
    ldrb w9, [x25, #0x39]
    ldrb w10, [x25, #0x3a]
    ldrb w11, [x25, #0x3b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w27
    b.ne hq_0040a61c
    ldrb w8, [x25, #0x48]
    ldrb w9, [x25, #0x49]
    ldrb w10, [x25, #0x4a]
    ldrb w11, [x25, #0x4b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040a61c
    ldrb w8, [x25, #0x60]
    ldrb w9, [x25, #0x61]
    ldrb w10, [x25, #0x62]
    ldrb w11, [x25, #0x63]
    orr w8, w8, w9, lsl #8
    mov w9, #0x1770
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_0040a61c
    ldrb w8, [x25, #0x6c]
    ldrb w9, [x25, #0x6d]
    ldrb w10, [x25, #0x6e]
    ldrb w11, [x25, #0x6f]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040a61c
    ldrb w27, [x19, #0x28c]
    ldrb w11, [x19, #0x28d]
    ldrb w9, [x19, #0x28e]
    ldrb w10, [x19, #0x28f]
    ldrb w8, [x19, #0x258]
    ldrb w12, [x19, #0x259]
    ldrb w13, [x19, #0x25a]
    ldrb w14, [x19, #0x25b]
    orr w8, w8, w12, lsl #8
    mov w12, #0x1770
    orr w8, w8, w13, lsl #16
    orr w8, w8, w14, lsl #24
    cmp w8, w12
    b.ne hq_0040a61c
    add x8, x19, #0x258
    ldrb w12, [x8, #4]
    ldrb w13, [x8, #5]
    ldrb w14, [x8, #6]
    ldrb w15, [x8, #7]
    orr w12, w12, w13, lsl #8
    mov w13, #0x176a
    orr w12, w12, w14, lsl #16
    orr w12, w12, w15, lsl #24
    cmp w12, w13
    b.ne hq_0040a61c
    ldrb w12, [x8, #0x13]
    cmp w12, #3
    b.ne hq_0040a61c
    ldrb w12, [x8, #0x38]
    ldrb w13, [x8, #0x39]
    ldrb w14, [x8, #0x3a]
    ldrb w15, [x8, #0x3b]
    orr w12, w12, w13, lsl #8
    orr w12, w12, w14, lsl #16
    orr w12, w12, w15, lsl #24
    cmp w12, #5
    b.ne hq_0040a61c
    orr w11, w27, w11, lsl #8
    mov w12, #0xdffe
    and w11, w11, w12
    orr w9, w11, w9, lsl #16
    orr w9, w9, w10, lsl #24
    cbz w9, hq_0040a63c
    tbnz w27, #4, hq_0040a63c
hq_0040a61c:
    mov w0, wzr
hq_0040a620:
    ldp x20, x19, [sp, #0x90]
    ldp x22, x21, [sp, #0x80]
    ldp x24, x23, [sp, #0x70]
    ldp x26, x25, [sp, #0x60]
    ldp x30, x27, [sp, #0x50]
    add sp, sp, #0xa0
    ret
hq_0040a63c:
    add w26, w24, w26, lsl #1
    mov x10, xzr
    add x11, sp, #0xc
hq_0040a648:
    ldrb w12, [x8, x10]
    strb w12, [x11, x10]
    add x10, x10, #1
    cmp x10, #0x44
    b.ne hq_0040a648
    mov w8, #5
    strb w8, [sp, #0x1f]
    cbz w9, hq_0040a690
hq_0040a668:
    mov w0, wzr
    cbnz w24, hq_0040a620
    tbz w27, #4, hq_0040a620
    mov w8, #0x8010
    mov x0, x19
    mov x1, x20
    movk w8, #0x40, lsl #16
    blr x8
    cbnz w0, hq_0040a6a8
    b hq_0040a620
hq_0040a690:
    mov w8, #0x4c00
    add x0, sp, #0xc
    mov w1, #0x7f
    movk w8, #0x44, lsl #16
    blr x8
    cbz w0, hq_0040a668
hq_0040a6a8:
    add x0, x23, #8
    bl hq_0040b59c
    cmp x0, x22
    b.ne hq_0040a61c
    ldrb w8, [x23]
    ldrb w9, [x23, #1]
    ldrb w10, [x23, #2]
    ldrb w11, [x23, #3]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040a61c
    ldrb w8, [x23, #4]
    ldrb w9, [x23, #5]
    ldrb w10, [x23, #6]
    ldrb w11, [x23, #7]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040a61c
    ldrb w8, [x23, #0x40]
    ldrb w9, [x23, #0x41]
    ldrb w10, [x23, #0x42]
    ldrb w11, [x23, #0x43]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.ne hq_0040a61c
    ldrb w8, [x23, #0x44]
    ldrb w9, [x23, #0x45]
    ldrb w10, [x23, #0x46]
    ldrb w11, [x23, #0x47]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w24
    b.ne hq_0040a61c
    mov w8, #0xe410
    mov w10, #0x4e47
    movk w8, #0x41, lsl #16
    movk w10, #0x5249, lsl #16
    ldur w9, [x8, #-0x10]
    cmp w9, w10
    b.eq hq_0040a778
    mov w10, #0x4e47
    sub x9, x8, #0x10
    movk w10, #0x5249, lsl #16
hq_0040a768:
    ldaxr w11, [x9]
    cbnz w11, hq_0040a870
    stlxr w11, w10, [x9]
    cbnz w11, hq_0040a768
hq_0040a778:
    mov w10, wzr
hq_0040a77c:
    ldar x9, [x8]
    tbnz w9, #0, hq_0040a61c
    orr x11, x9, #1
hq_0040a788:
    ldaxr x12, [x8]
    cmp x12, x9
    b.ne hq_0040a7a0
    stlxr w12, x11, [x8]
    cbnz w12, hq_0040a788
    b hq_0040a7b8
hq_0040a7a0:
    add w10, w10, #1
    mov w0, wzr
    clrex
    cmp w10, #8
    b.ne hq_0040a77c
    b hq_0040a620
hq_0040a7b8:
    ldr w11, [x8, #0x30]
    mov w10, #0x4947
    movk w10, #0x4f52, lsl #16
    cmp w11, w10
    b.ne hq_0040a818
    ldr x11, [x8, #8]
    cmp x11, x25
    b.ne hq_0040a818
    ldr x11, [x8, #0x10]
    cmp x11, x19
    b.ne hq_0040a818
    ldr x11, [x8, #0x18]
    cmp x11, x21
    b.ne hq_0040a818
    ldr x11, [x8, #0x20]
    cmp x11, x22
    b.ne hq_0040a818
    ldr w11, [x8, #0x2c]
    cmp w11, w26
    b.ne hq_0040a818
    ldr w11, [x8, #0x28]
    cbz w11, hq_0040a818
    ldr w0, [x8, #0x28]
    b hq_0040a864
hq_0040a818:
    sub x12, x8, #8
    ldaxr w11, [x12]
    add w13, w11, #1
    stlxr w14, w13, [x12]
    cbnz w14, hq_0040a818
    adds w0, w11, #1
    b.lo hq_0040a83c
    mov w0, wzr
    b hq_0040a864
hq_0040a83c:
    mov w11, #0xe410
    movk w11, #0x41, lsl #16
    str wzr, [x11, #0x30]!
    stur x25, [x11, #-0x28]
    stur x19, [x11, #-0x20]
    stur x21, [x11, #-0x18]
    stur x22, [x11, #-0x10]
    stur w0, [x11, #-8]
    stur w26, [x11, #-4]
    stlr w10, [x11]
hq_0040a864:
    add x9, x9, #2
    stlr x9, [x8]
    b hq_0040a620
hq_0040a870:
    mov w0, wzr
    clrex
    b hq_0040a620
hq_0040a87c:
    b hq_0040370c
    sub sp, sp, #0x50
    stp x30, x23, [sp, #0x20]
    stp x22, x21, [sp, #0x30]
    stp x20, x19, [sp, #0x40]
    mov x21, x0
    mov w0, #0xb448
    mov x19, x2
    movk w0, #0x2d, lsl #16
    mov x20, x1
    str wzr, [x2, #0x34]
    bl hq_0040b59c
    sub x9, x0, #1
    mov x8, x0
    mov w0, wzr
    cmp x9, x21
    b.hs hq_0040ac24
    add x9, x8, #0x7f8
    cmp x9, x21
    b.ls hq_0040ac24
    sub x9, x21, x8
    mov x8, #0xa0a1
    mov x11, #-0xcc
    movk x8, #0xa0a0, lsl #16
    movk x8, #0xa0a0, lsl #32
    movk x8, #0xa0a0, lsl #48
    umulh x8, x9, x8
    lsr x10, x8, #7
    ubfx x8, x8, #7, #0x20
    mul x10, x10, x11
    cmn x10, x9
    mov w9, #-1
    ccmp x8, x9, #4, eq
    b.eq hq_0040ac20
    mov w22, #0xe43c
    mov w10, #0x4e47
    movk w22, #0x41, lsl #16
    movk w10, #0x5249, lsl #16
    ldur w9, [x22, #-0x3c]
    cmp w9, w10
    b.ne hq_0040ac20
    mov w9, #0x38
    mov w10, wzr
    umaddl x9, w8, w9, x22
    add x9, x9, #0xc
hq_0040a930:
    ldar x11, [x9]
    tbnz w11, #0, hq_0040ac20
    orr x12, x11, #1
hq_0040a93c:
    ldaxr x13, [x9]
    cmp x13, x11
    b.ne hq_0040a954
    stlxr w13, x12, [x9]
    cbnz w13, hq_0040a93c
    b hq_0040a974
hq_0040a954:
    add w10, w10, #1
    mov w0, wzr
    clrex
    cmp w10, #8
    b.ne hq_0040a930
    b hq_0040ac24
    mov w0, wzr
    ret
hq_0040a974:
    mov w10, #0x38
    mov w0, wzr
    umaddl x8, w8, w10, x22
    add x10, x11, #2
    add x8, x8, #0x40
    stlr wzr, [x8]
    sub x8, x22, #0x2c
    stlr x10, [x9]
    str x10, [x19, #0x40]
    ldar x9, [x8]
    cbz x9, hq_0040ac24
    tbnz w9, #0, hq_0040ac24
    add x10, x22, #4
    mov w11, #0x4947
    ldar w10, [x10]
    movk w11, #0x4f52, lsl #16
    cmp w10, w11
    b.ne hq_0040ac20
    ldur x10, [x22, #-0x24]
    cmp x10, x20
    b.ne hq_0040ac20
    mov w14, #0x3400
    mov w23, #0x6f08
    movk w14, #0x44, lsl #16
    movk w23, #0x41, lsl #16
    ldrb w10, [x23]
    ldrb w11, [x23, #1]
    ldrb w13, [x23, #2]
    ldrb w12, [x23, #3]
    ldrb w15, [x14]
    ldrb w16, [x14, #1]
    orr w15, w15, w16, lsl #8
    ldrb w16, [x14, #2]
    orr w15, w15, w16, lsl #16
    ldrb w16, [x14, #3]
    orr w15, w15, w16, lsl #24
    cmp w15, #1
    b.ne hq_0040ac20
    ldrb w15, [x14, #4]
    ldrb w16, [x14, #5]
    ldrb w17, [x14, #6]
    ldrb w14, [x14, #7]
    orr w15, w15, w16, lsl #8
    orr w15, w15, w17, lsl #16
    orr w14, w15, w14, lsl #24
    cmp w14, #0x37
    b.ne hq_0040ac20
    ldurb w14, [x23, #-8]
    ldurb w15, [x23, #-7]
    ldurb w16, [x23, #-6]
    ldurb w17, [x23, #-5]
    orr w14, w14, w15, lsl #8
    orr w14, w14, w16, lsl #16
    orr w14, w14, w17, lsl #24
    cbnz w14, hq_0040ac20
    ldurb w14, [x23, #-4]
    ldurb w15, [x23, #-3]
    ldurb w16, [x23, #-2]
    ldurb w17, [x23, #-1]
    orr w14, w14, w15, lsl #8
    orr w14, w14, w16, lsl #16
    orr w14, w14, w17, lsl #24
    cbnz w14, hq_0040ac20
    lsl w13, w13, #0x10
    orr w11, w13, w11, lsl #8
    orr w11, w11, w12, lsl #24
    ldur x12, [x22, #-0xc]
    orr w11, w11, w10
    cmp x12, w11, uxtw
    b.ne hq_0040ac20
    add x0, x23, #8
    stp w11, w10, [sp, #0x18]
    stp x9, x8, [sp, #8]
    bl hq_0040b59c
    ldur x8, [x22, #-0x1c]
    cmp x0, x8
    b.ne hq_0040ac20
    ldrb w8, [x23, #0x18]
    ldrb w9, [x23, #0x19]
    ldrb w10, [x23, #0x1a]
    ldrb w11, [x23, #0x1b]
    ldr w12, [x22]
    orr w8, w8, w9, lsl #8
    mov w9, #1
    cmp w12, #1
    orr w8, w8, w10, lsl #16
    cinc w9, w9, hi
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_0040ac20
    ldrb w8, [x23, #0x1c]
    ldrb w9, [x23, #0x1d]
    ldrb w10, [x23, #0x1e]
    ldrb w11, [x23, #0x1f]
    orr w8, w8, w9, lsl #8
    mov w9, #0x5332
    movk w9, #0x4549, lsl #16
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_0040ac20
    add x0, x23, #0x28
    bl hq_0040b59c
    cmp x0, x20
    b.ne hq_0040ac20
    add x0, x23, #0x40
    bl hq_0040b59c
    ldur x8, [x22, #-0x14]
    cmp x0, x8
    b.ne hq_0040ac20
    ldrb w8, [x23, #0x38]
    ldrb w9, [x23, #0x39]
    ldrb w10, [x23, #0x3a]
    ldrb w11, [x23, #0x3b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.ne hq_0040ac20
    ldrb w8, [x23, #0x3c]
    ldrb w9, [x23, #0x3d]
    ldrb w10, [x23, #0x3e]
    ldrb w11, [x23, #0x3f]
    orr w8, w8, w9, lsl #8
    ldr w9, [x22]
    orr w8, w8, w10, lsl #16
    and w9, w9, #1
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_0040ac20
    ldrb w8, [x23]
    ldrb w9, [x23, #1]
    mov w0, wzr
    ldrb w10, [x23, #2]
    ldrb w11, [x23, #3]
    ldr w12, [sp, #0x1c]
    tbnz w12, #0, hq_0040ac24
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w9, w8, w11, lsl #24
    ldr w8, [sp, #0x18]
    cmp w9, w8
    b.ne hq_0040ac24
    ldr w1, [x22]
    mov x0, x20
    bl hq_0040b63c
    cbz w0, hq_0040ac24
    stp x21, x20, [x19]
    mov x0, x20
    ldur x8, [x22, #-0x1c]
    str x8, [x19, #0x10]
    ldur x8, [x22, #-0x14]
    str x8, [x19, #0x18]
    ldur x8, [x22, #-0xc]
    str x8, [x19, #0x20]
    ldur w8, [x22, #-4]
    str w8, [x19, #0x28]
    ldr w8, [x22]
    str w8, [x19, #0x2c]
    bl hq_0040b5dc
    ldp x9, x8, [sp, #8]
    str w0, [x19, #0x30]
    str x9, [x19, #0x38]
    ldar x8, [x8]
    cmp x8, x9
    b.ne hq_0040ac20
    mov w8, #0x4947
    mov w0, #1
    movk w8, #0x4f52, lsl #16
    str w8, [x19, #0x34]
    b hq_0040ac24
hq_0040ac20:
    mov w0, wzr
hq_0040ac24:
    ldp x20, x19, [sp, #0x40]
    ldp x22, x21, [sp, #0x30]
    ldp x30, x23, [sp, #0x20]
    add sp, sp, #0x50
    ret
hq_0040ac38:
    b hq_00403ac8
    stp x30, x25, [sp, #-0x40]!
    stp x24, x23, [sp, #0x10]
    stp x22, x21, [sp, #0x20]
    stp x20, x19, [sp, #0x30]
    ldr w8, [x2, #0x34]
    mov w21, #0x4947
    mov x19, x2
    movk w21, #0x4f52, lsl #16
    cmp w8, w21
    b.ne hq_0040ad40
    ldr x8, [x19]
    mov x20, x0
    cmp x8, x0
    b.ne hq_0040ad40
    ldr x8, [x19, #8]
    cmp x8, x1
    b.ne hq_0040ad40
    mov w22, #0xe448
    movk w22, #0x41, lsl #16
    sub x0, x22, #0x143, lsl #12
    bl hq_0040b59c
    sub x9, x0, #1
    mov x8, x0
    mov w0, wzr
    cmp x9, x20
    b.hs hq_0040ad44
    add x9, x8, #0x7f8
    cmp x9, x20
    b.ls hq_0040ad44
    mov x9, #0xa0a1
    sub x8, x20, x8
    mov x11, #-0xcc
    movk x9, #0xa0a0, lsl #16
    movk x9, #0xa0a0, lsl #32
    movk x9, #0xa0a0, lsl #48
    umulh x9, x8, x9
    lsr x10, x9, #7
    ubfx x24, x9, #7, #0x20
    mul x10, x10, x11
    cmn x10, x8
    mov w8, #-1
    ccmp x24, x8, #4, eq
    b.eq hq_0040ad40
    mov w8, #0x38
    umaddl x23, w24, w8, x22
    ldar x8, [x23]
    ldr x9, [x19, #0x40]
    cmp x8, x9
    b.ne hq_0040ad40
    mov w8, wzr
hq_0040ad04:
    ldar x25, [x23]
    tbnz w25, #0, hq_0040ad40
    orr x9, x25, #1
hq_0040ad10:
    ldaxr x10, [x23]
    cmp x10, x25
    b.ne hq_0040ad28
    stlxr w10, x9, [x23]
    cbnz w10, hq_0040ad10
    b hq_0040ad60
hq_0040ad28:
    add w8, w8, #1
    mov w0, wzr
    clrex
    cmp w8, #8
    b.ne hq_0040ad04
    b hq_0040ad44
hq_0040ad40:
    mov w0, wzr
hq_0040ad44:
    ldp x20, x19, [sp, #0x30]
    ldp x22, x21, [sp, #0x20]
    ldp x24, x23, [sp, #0x10]
    ldp x30, x25, [sp], #0x40
    ret
    mov w0, wzr
    ret
hq_0040ad60:
    ldr x8, [x19, #0x40]
    cmp x25, x8
    b.ne hq_0040add8
    ldr w1, [x19, #0x2c]
    mov x0, x20
    bl hq_0040b63c
    cbz w0, hq_0040addc
    mov x0, x20
    bl hq_0040b5dc
    ldr w8, [x19, #0x30]
    cmp w0, w8
    b.ne hq_0040add8
    mov w8, #0x38
    umaddl x8, w24, w8, x22
    str wzr, [x8, #0x34]!
    stur x20, [x8, #-0x2c]
    ldr x9, [x19, #0x10]
    stur x9, [x8, #-0x24]
    ldr x9, [x19, #0x18]
    stur x9, [x8, #-0x1c]
    ldr x9, [x19, #0x20]
    stur x9, [x8, #-0x14]
    ldr w9, [x19, #0x28]
    stur w9, [x8, #-0xc]
    stur w0, [x8, #-8]
    mov w0, #1
    ldr w9, [x19, #0x2c]
    stur w9, [x8, #-4]
    stlr w21, [x8]
    b hq_0040addc
hq_0040add8:
    mov w0, wzr
hq_0040addc:
    add x8, x25, #2
    stlr x8, [x23]
    b hq_0040ad44
    b hq_004030ac
    stp x26, x25, [sp, #0x10]
    stp x24, x23, [sp, #0x20]
    stp x22, x21, [sp, #0x30]
    stp x20, x19, [sp, #0x40]
    mov x21, x0
    mov w0, wzr
    cbz x1, hq_0040b2c4
    cbz x21, hq_0040b2c4
    mov w19, w2
    cmp w2, #3
    b.hi hq_0040b2c4
    mov x20, x1
    tst x1, #3
    b.ne hq_0040b2c0
    mov w8, #0x3400
    movk w8, #0x44, lsl #16
    ldrb w9, [x8]
    ldrb w10, [x8, #1]
    ldrb w11, [x8, #2]
    ldrb w12, [x8, #3]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cmp w9, #1
    b.ne hq_0040b2c0
    ldrb w9, [x8, #4]
    ldrb w10, [x8, #5]
    ldrb w11, [x8, #6]
    ldrb w8, [x8, #7]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w8, w9, w8, lsl #24
    cmp w8, #0x37
    b.ne hq_0040b2c0
    bl hq_0040b504
    cbz w0, hq_0040b2c4
    mov w25, #0x6f08
    mov w0, wzr
    movk w25, #0x41, lsl #16
    ldrb w8, [x25]
    ldrb w9, [x25, #1]
    ldrb w11, [x25, #2]
    ldrb w10, [x25, #3]
    tbnz w8, #0, hq_0040b2c4
    lsl w11, w11, #0x10
    orr w9, w11, w9, lsl #8
    orr w9, w9, w10, lsl #24
    orr w24, w9, w8
    cbz w24, hq_0040b2c4
    ldurb w8, [x25, #-8]
    ldurb w9, [x25, #-7]
    ldurb w10, [x25, #-6]
    ldurb w11, [x25, #-5]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040b2c0
    ldurb w8, [x25, #-4]
    ldurb w9, [x25, #-3]
    ldurb w10, [x25, #-2]
    ldurb w11, [x25, #-1]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040b2c0
    add x0, x25, #8
    bl hq_0040b59c
    cmp x0, x21
    b.ne hq_0040b2c0
    ldrb w8, [x25, #0x18]
    ldrb w9, [x25, #0x19]
    cmp w19, #1
    ldrb w10, [x25, #0x1a]
    ldrb w11, [x25, #0x1b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w22, w8, w11, lsl #24
    mov w8, #1
    cinc w8, w8, hi
    cmp w22, w8
    b.ne hq_0040b2c0
    ldrb w8, [x25, #0x1c]
    ldrb w9, [x25, #0x1d]
    ldrb w10, [x25, #0x1e]
    ldrb w11, [x25, #0x1f]
    orr w8, w8, w9, lsl #8
    mov w9, #0x5332
    movk w9, #0x4549, lsl #16
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_0040b2c0
    ldrb w8, [x25, #0x20]
    ldrb w9, [x25, #0x21]
    ldrb w10, [x25, #0x22]
    ldrb w11, [x25, #0x23]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.eq hq_0040afa4
    ldrb w8, [x25, #0x20]
    ldrb w9, [x25, #0x21]
    ldrb w10, [x25, #0x22]
    ldrb w11, [x25, #0x23]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #2
    b.ne hq_0040b2c0
hq_0040afa4:
    ldrb w8, [x25, #0x38]
    ldrb w9, [x25, #0x39]
    ldrb w10, [x25, #0x3a]
    ldrb w11, [x25, #0x3b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.ne hq_0040b2c0
    ldrb w8, [x25, #0x3c]
    ldrb w9, [x25, #0x3d]
    ldrb w10, [x25, #0x3e]
    ldrb w11, [x25, #0x3f]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w26, w8, w11, lsl #24
    and w8, w19, #1
    cmp w26, w8
    b.ne hq_0040b2c0
    add x0, x25, #0x40
    bl hq_0040b59c
    cmp x0, x20
    b.ne hq_0040b2c0
    add x0, x25, #0x28
    bl hq_0040b59c
    mov x23, x0
    mov w0, #0xb450
    movk w0, #0x2d, lsl #16
    bl hq_0040b59c
    sub x9, x0, #1
    mov x8, x0
    mov w0, wzr
    cmp x9, x23
    b.hs hq_0040b2c4
    add x9, x8, #0xbf4
    cmp x9, x23
    b.ls hq_0040b2c4
    sub x9, x23, x8
    mov x8, #0xa0a1
    mov x11, #-0xcc
    movk x8, #0xa0a0, lsl #16
    mov w0, wzr
    movk x8, #0xa0a0, lsl #32
    movk x8, #0xa0a0, lsl #48
    umulh x8, x9, x8
    lsr x10, x8, #7
    mul x10, x10, x11
    cmn x10, x9
    b.ne hq_0040b2c4
    ubfx x8, x8, #7, #0x20
    cmp x8, #2
    b.ne hq_0040b2c4
    ldrb w8, [x20, #0x90]
    ldrb w9, [x20, #0x91]
    ldrb w10, [x20, #0x92]
    ldrb w11, [x20, #0x93]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w26
    b.ne hq_0040b2c0
    ldrb w8, [x20, #0xff0]
    ldrb w9, [x20, #0xff1]
    cmp w19, #2
    ldrb w10, [x20, #0xff2]
    ldrb w11, [x20, #0xff3]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    b.lo hq_0040b0f0
    cmp w8, #2
    b.eq hq_0040b0e8
    ldrb w8, [x20, #0xff0]
    ldrb w9, [x20, #0xff1]
    ldrb w10, [x20, #0xff2]
    ldrb w11, [x20, #0xff3]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #4
    b.ne hq_0040b2c0
hq_0040b0e8:
    mov w8, #0x11
    b hq_0040b144
hq_0040b0f0:
    cmp w8, #1
    b.eq hq_0040b140
    ldrb w8, [x20, #0xff0]
    ldrb w9, [x20, #0xff1]
    ldrb w10, [x20, #0xff2]
    ldrb w11, [x20, #0xff3]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #3
    b.eq hq_0040b140
    ldrb w8, [x20, #0xff0]
    ldrb w9, [x20, #0xff1]
    ldrb w10, [x20, #0xff2]
    ldrb w11, [x20, #0xff3]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #5
    b.ne hq_0040b2c0
hq_0040b140:
    mov w8, #0x10
hq_0040b144:
    ldrb w9, [x23, #0x1c]
    ldrb w10, [x23, #0x1d]
    ldrb w11, [x23, #0x1e]
    ldrb w12, [x23, #0x1f]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cmp w9, w8
    b.ne hq_0040b2c0
    ldrb w8, [x23, #0x38]
    ldrb w9, [x23, #0x39]
    ldrb w10, [x23, #0x3a]
    ldrb w11, [x23, #0x3b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w22
    b.ne hq_0040b2c0
    cbz w26, hq_0040b1bc
    cmp w19, #1
    mov w8, #3
    add x0, x20, #0x24c
    cinc w3, w8, hi
    add x8, x25, #0x2b8
    add x2, x20, #0xf54
    mov w1, #1
    mov w4, w22
    blr x8
    cbnz w0, hq_0040b1f0
    b hq_0040b2c4
hq_0040b1bc:
    mov w8, #0x4c00
    add x0, x20, #0x24c
    mov w1, #0x7f
    movk w8, #0x44, lsl #16
    blr x8
    cbnz w0, hq_0040b1f0
    mov w8, #0x8020
    mov x0, x20
    mov x1, x23
    movk w8, #0x40, lsl #16
    mov x2, x21
    blr x8
    cbz w0, hq_0040b2c4
hq_0040b1f0:
    ldrb w8, [x25]
    ldrb w9, [x25, #1]
    ldrb w10, [x25, #2]
    ldrb w11, [x25, #3]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w24, w8
    b.ne hq_0040b2c0
    add x0, x25, #0x28
    bl hq_0040b59c
    cmp x0, x23
    b.ne hq_0040b2c0
    ldrb w8, [x25, #0x38]
    ldrb w9, [x25, #0x39]
    ldrb w10, [x25, #0x3a]
    ldrb w11, [x25, #0x3b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #1
    b.ne hq_0040b2c0
    mov w8, #0xe410
    mov w10, #0x4e47
    movk w8, #0x41, lsl #16
    movk w10, #0x5249, lsl #16
    ldur w9, [x8, #-0x10]
    cmp w9, w10
    b.eq hq_0040b280
    mov w10, #0x4e47
    sub x9, x8, #0x10
    movk w10, #0x5249, lsl #16
hq_0040b270:
    ldaxr w11, [x9]
    cbnz w11, hq_0040b33c
    stlxr w11, w10, [x9]
    cbnz w11, hq_0040b270
hq_0040b280:
    mov w10, wzr
hq_0040b284:
    ldar x9, [x8]
    tbnz w9, #0, hq_0040b2c0
    orr x11, x9, #1
hq_0040b290:
    ldaxr x12, [x8]
    cmp x12, x9
    b.ne hq_0040b2a8
    stlxr w12, x11, [x8]
    cbnz w12, hq_0040b290
    b hq_0040b2dc
hq_0040b2a8:
    add w10, w10, #1
    mov w0, wzr
    clrex
    cmp w10, #8
    b.ne hq_0040b284
    b hq_0040b2c4
hq_0040b2c0:
    mov w0, wzr
hq_0040b2c4:
    ldp x20, x19, [sp, #0x40]
    ldp x22, x21, [sp, #0x30]
    ldp x24, x23, [sp, #0x20]
    ldp x26, x25, [sp, #0x10]
    ldr x30, [sp], #0x50
    ret
hq_0040b2dc:
    sub x10, x8, #8
hq_0040b2e0:
    ldaxr w11, [x10]
    add w12, w11, #1
    stlxr w13, w12, [x10]
    cbnz w13, hq_0040b2e0
    adds w0, w11, #1
    b.lo hq_0040b300
    mov w0, wzr
    b hq_0040b330
hq_0040b300:
    mov w10, #0xe410
    mov w11, #0x4947
    movk w10, #0x41, lsl #16
    movk w11, #0x4f52, lsl #16
    str wzr, [x10, #0x30]!
    stur x23, [x10, #-0x28]
    stur x21, [x10, #-0x20]
    stur x20, [x10, #-0x18]
    stur x24, [x10, #-0x10]
    stur w0, [x10, #-8]
    stur w19, [x10, #-4]
    stlr w11, [x10]
hq_0040b330:
    add x9, x9, #2
    stlr x9, [x8]
    b hq_0040b2c4
hq_0040b33c:
    mov w0, wzr
    clrex
    b hq_0040b2c4
hq_0040b348:
    b hq_00403c78
    stp x26, x25, [sp, #0x10]
    stp x24, x23, [sp, #0x20]
    stp x22, x21, [sp, #0x30]
    stp x20, x19, [sp, #0x40]
    mov w22, #0xe448
    mov x20, x0
    cmp w1, #3
    movk w22, #0x41, lsl #16
    mov w0, wzr
    ldur w8, [x22, #-0x48]
    b.hi hq_0040b4ec
    mov w9, #0x4e47
    movk w9, #0x5249, lsl #16
    cmp w8, w9
    b.ne hq_0040b4ec
    mov w0, #0xb448
    mov w19, w1
    movk w0, #0x2d, lsl #16
    bl hq_0040b59c
    sub x9, x0, #1
    mov x8, x0
    mov w0, wzr
    cmp x9, x20
    b.hs hq_0040b4ec
    add x9, x8, #0x7f8
    cmp x9, x20
    b.ls hq_0040b4ec
    mov x9, #0xa0a1
    sub x8, x20, x8
    mov x11, #-0xcc
    movk x9, #0xa0a0, lsl #16
    movk x9, #0xa0a0, lsl #32
    movk x9, #0xa0a0, lsl #48
    umulh x9, x8, x9
    lsr x10, x9, #7
    ubfx x23, x9, #7, #0x20
    mul x10, x10, x11
    cmn x10, x8
    mov w8, #-1
    ccmp x23, x8, #4, eq
    b.eq hq_0040b4e8
    mov w8, #0x38
    umaddl x24, w23, w8, x22
    ldar x25, [x24]
    and x8, x25, #1
    cmp x25, #0
    ccmp x8, #0, #0, ne
    b.ne hq_0040b4e8
    mov w8, #0x38
    mov w27, #0x4947
    umaddl x8, w23, w8, x22
    movk w27, #0x4f52, lsl #16
    add x26, x8, #0x34
    ldar w8, [x26]
    cmp w8, w27
    b.ne hq_0040b4e8
    mov w8, #0x38
    umaddl x8, w23, w8, x22
    ldr x8, [x8, #8]
    cmp x8, x20
    b.ne hq_0040b4e8
    mov w8, #0x38
    umaddl x8, w23, w8, x22
    ldr w8, [x8, #0x30]
    cmp w8, w19
    b.ne hq_0040b4e8
    mov w8, #0x38
    umaddl x8, w23, w8, x22
    ldr w8, [x8, #0x28]
    cbz w8, hq_0040b4e8
    mov w8, #0x38
    umaddl x8, w23, w8, x22
    ldr x8, [x8, #0x10]
    cbz x8, hq_0040b4e8
    mov w8, #0x38
    umaddl x8, w23, w8, x22
    ldr x8, [x8, #0x18]
    cbz x8, hq_0040b4e8
    mov w8, #0x38
    umaddl x8, w23, w8, x22
    ldr x9, [x8, #0x20]!
    cbz x9, hq_0040b4e8
    ldr x8, [x8]
    tbnz w8, #0, hq_0040b4e8
    mov x0, x20
    bl hq_0040b5dc
    mov w21, w0
    mov x0, x20
    mov w1, w19
    bl hq_0040b63c
    cbz w0, hq_0040b4ec
    mov w8, #0x38
    umaddl x8, w23, w8, x22
    ldr w8, [x8, #0x2c]
    cmp w21, w8
    b.ne hq_0040b4e8
    ldar w8, [x26]
    cmp w8, w27
    b.ne hq_0040b4e8
    ldar x8, [x24]
    cmp x8, x25
    cset w0, eq
    b hq_0040b4ec
hq_0040b4e8:
    mov w0, wzr
hq_0040b4ec:
    ldp x20, x19, [sp, #0x40]
    ldp x22, x21, [sp, #0x30]
    ldp x24, x23, [sp, #0x20]
    ldp x26, x25, [sp, #0x10]
    ldp x30, x27, [sp], #0x50
    ret
hq_0040b504:
    b hq_00403014
    movk w8, #0xe141, lsl #16
    ldrb w9, [x8]
    ldrb w10, [x8, #1]
    ldrb w11, [x8, #2]
    ldrb w12, [x8, #3]
    orr w9, w9, w10, lsl #8
    mov w10, #0xe010
    movk w10, #0xd29c, lsl #16
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cmp w9, w10
    b.ne hq_0040b594
    ldrb w9, [x8, #4]
    ldrb w10, [x8, #5]
    ldrb w11, [x8, #6]
    ldrb w12, [x8, #7]
    orr w9, w9, w10, lsl #8
    mov w10, #0x830
    movk w10, #0xf2a0, lsl #16
    orr w9, w9, w11, lsl #16
    orr w9, w9, w12, lsl #24
    cmp w9, w10
    b.ne hq_0040b594
    ldrb w9, [x8, #8]
    ldrb w10, [x8, #9]
    ldrb w11, [x8, #0xa]
    ldrb w8, [x8, #0xb]
    orr w9, w9, w10, lsl #8
    orr w9, w9, w11, lsl #16
    orr w8, w9, w8, lsl #24
    mov w9, #0x200
    movk w9, #0xd61f, lsl #16
    cmp w8, w9
    cset w0, eq
    ret
hq_0040b594:
    mov w0, wzr
    ret
hq_0040b59c:
    ldrb w8, [x0]
    ldrb w9, [x0, #1]
    ldrb w10, [x0, #2]
    ldrb w11, [x0, #3]
    ldrb w12, [x0, #4]
    ldrb w13, [x0, #5]
    orr x8, x8, x9, lsl #8
    ldrb w9, [x0, #6]
    orr x8, x8, x10, lsl #16
    ldrb w10, [x0, #7]
    orr x8, x8, x11, lsl #24
    orr x8, x8, x12, lsl #32
    orr x8, x8, x13, lsl #40
    orr x8, x8, x9, lsl #48
    orr x0, x8, x10, lsl #56
    ret
hq_0040b5dc:
    mov w8, #0x9dc5
    mov w11, #0x193
    mov x9, xzr
    movk w8, #0x811c, lsl #16
    nop
    adr x10, hq_0040b7ac
    movk w11, #0x100, lsl #16
hq_0040b5f8:
    ldrb w12, [x10, x9]
    add x9, x9, #1
    cmp x9, #8
    add x12, x0, x12
    ldrb w13, [x12]
    ldrb w14, [x12, #1]
    ldrb w15, [x12, #2]
    ldrb w12, [x12, #3]
    orr w13, w13, w14, lsl #8
    orr w13, w13, w15, lsl #16
    orr w12, w13, w12, lsl #24
    eor w8, w12, w8
    mul w8, w8, w11
    b.ne hq_0040b5f8
    cmp w8, #1
    csinc w0, w8, wzr, hi
    ret
hq_0040b63c:
    ldrb w8, [x0, #0xc]
    ldrb w9, [x0, #0xd]
    cmp w1, #3
    ldrb w10, [x0, #0xe]
    ldrb w11, [x0, #0xf]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w10, w8, w11, lsl #24
    b.hi hq_0040b678
    cmp w10, #3
    b.ne hq_0040b678
    cmp w1, #1
    mov w8, #0xd
    cinc w9, w8, hi
    b hq_0040b698
hq_0040b678:
    cmp w1, #1
    mov w8, #0x10
    cinc w9, w8, hi
    cmp w1, #3
    mov w8, wzr
    b.hi hq_0040b7a4
    cmp w10, #5
    b.ne hq_0040b7a4
hq_0040b698:
    ldrb w8, [x0, #4]
    ldrb w10, [x0, #5]
    ldrb w11, [x0, #6]
    ldrb w12, [x0, #7]
    orr w8, w8, w10, lsl #8
    orr w8, w8, w11, lsl #16
    orr w8, w8, w12, lsl #24
    cbnz w8, hq_0040b7a0
    ldrb w8, [x0, #0x1c]
    ldrb w10, [x0, #0x1d]
    ldrb w11, [x0, #0x1e]
    ldrb w12, [x0, #0x1f]
    orr w8, w8, w10, lsl #8
    orr w8, w8, w11, lsl #16
    orr w8, w8, w12, lsl #24
    cmp w8, w9
    b.ne hq_0040b7a0
    ldrb w8, [x0, #0x38]
    ldrb w9, [x0, #0x39]
    cmp w1, #1
    ldrb w10, [x0, #0x3a]
    ldrb w11, [x0, #0x3b]
    orr w8, w8, w9, lsl #8
    mov w9, #1
    cinc w9, w9, hi
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_0040b7a0
    ldrb w8, [x0, #0x48]
    ldrb w9, [x0, #0x49]
    ldrb w10, [x0, #0x4a]
    ldrb w11, [x0, #0x4b]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cbnz w8, hq_0040b7a0
    ldrb w8, [x0, #0x60]
    ldrb w9, [x0, #0x61]
    ldrb w10, [x0, #0x62]
    ldrb w11, [x0, #0x63]
    orr w8, w8, w9, lsl #8
    mov w9, #0x1770
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w9
    b.ne hq_0040b7a0
    ldrb w8, [x0, #0x64]
    ldrb w9, [x0, #0x65]
    ldrb w10, [x0, #0x66]
    ldrb w11, [x0, #0x67]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #0x37
    b.ne hq_0040b7a0
    ldrb w8, [x0, #0x6c]
    ldrb w9, [x0, #0x6d]
    ldrb w10, [x0, #0x6e]
    ldrb w11, [x0, #0x6f]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, #0
    cset w8, eq
    b hq_0040b7a4
hq_0040b7a0:
    mov w8, wzr
hq_0040b7a4:
    mov w0, w8
    ret

/* Movie/context field offset list. */
hq_0040b7ac:
    .long 0x381c0c04 /* data */
    .long 0x6c646048 /* data */
.org 0x1800
hq_0040b800:
    b hq_00404af0
    stp x30, x23, [sp, #0x70]
    stp x22, x21, [sp, #0x80]
    stp x20, x19, [sp, #0x90]
    mov x20, x0
    mov w0, wzr
    cbz x20, hq_0040b9dc
    mov x19, x1
    cbz x1, hq_0040b9dc
    mov x21, x2
    cbz x2, hq_0040b9dc
    cmp x19, x3
    b.ne hq_0040b9dc
    add x8, x20, #0x2a4
    cmp x8, x19
    b.ne hq_0040b9dc
    mov w8, #0x3400
    movk w8, #0x44, lsl #16
    ldr w9, [x8]
    cmp w9, #1
    b.ne hq_0040b9d8
    ldr w8, [x8, #4]
    cmp w8, #0x37
    b.ne hq_0040b9d8
    ldr w8, [x21, #0x20]
    cbnz w8, hq_0040b9d8
    ldr x8, [x21, #8]
    mov w9, #0x62b8
    movk w9, #0xe0c4, lsl #16
    cmp x8, x9
    b.ne hq_0040b9d8
    ldr w8, [x19, #0x20]
    cbnz w8, hq_0040b9d8
    ldr w8, [x19, #0x28]
    cmp w8, #0x1c
    b.ne hq_0040b9d8
    ldr w8, [x19, #0x2c]
    cbnz w8, hq_0040b9d8
    ldr w8, [x19, #0x30]
    cmp w8, #3
    b.ne hq_0040b9d8
    movi v0.2d, #0000000000000000
    mov w9, #0x1770
    mov w10, #5
    str w9, [sp, #0x48]
    mov w9, #3
    mov x8, xzr
    str w10, [sp, #0x6c]
    stur q0, [sp, #0x4c]
    stur q0, [sp, #0x5c]
    str w9, [sp, #0x50]
    add x9, sp, #0x48
hq_0040b8d0:
    ldr w10, [x19, x8]
    ldr w11, [x9, x8]
    cmp w10, w11
    b.ne hq_0040b9d8
    add x8, x8, #4
    cmp x8, #0x28
    b.ne hq_0040b8d0
    mov w8, #0xabdc
    movk w8, #0x27, lsl #16
    ldr w8, [x8]
    cbz w8, hq_0040b908
    cmp w8, #3
    b.ls hq_0040b940
    b hq_0040b9d8
hq_0040b908:
    mov w22, #0x9ca0
    mov w1, #0x6f00
    mov x0, x20
    movk w22, #0x40, lsl #16
    movk w1, #0x41, lsl #16
    blr x22
    cbnz w0, hq_0040b940
    ldr w2, [x19, #0x28]
    mov w1, #0x6f00
    add x8, x22, #0x20
    mov x0, x20
    movk w1, #0x41, lsl #16
    blr x8
    cbz w0, hq_0040b9dc
hq_0040b940:
    ldr x9, [x21, #0x48]
    mov w8, #0x8dbb
    mov w0, wzr
    movk w8, #0xe0c5, lsl #16
    cmp x9, x8
    add x8, x20, #0x258
    b.gt hq_0040b98c
    mov w10, #0x6440
    movk w10, #0xe0c4, lsl #16
    cmp x9, x10
    b.eq hq_0040b9ac
    mov w10, #0x8edc
    movk w10, #0xe0c4, lsl #16
    cmp x9, x10
    b.ne hq_0040b9dc
    ldr x9, [x21, #0x50]
    cmp x9, x8
    b.eq hq_0040b9c0
    b hq_0040b9d8
hq_0040b98c:
    mov w10, #0x8dbc
    movk w10, #0xe0c5, lsl #16
    cmp x9, x10
    b.eq hq_0040b9ac
    mov w10, #0x8f98
    movk w10, #0xe0c5, lsl #16
    cmp x9, x10
    b.ne hq_0040b9dc
hq_0040b9ac:
    ldr x9, [x21, #0x50]
    cmp x9, x20
    b.ne hq_0040b9d8
    ldr w9, [x20, #0x3a0]
    cbnz w9, hq_0040b9d8
hq_0040b9c0:
    mov w21, #0x6f00
    movk w21, #0x41, lsl #16
    ldr w9, [x21]
    cbnz w9, hq_0040b9d8
    ldr w9, [x21, #4]
    cbz w9, hq_0040b9f0
hq_0040b9d8:
    mov w0, wzr
hq_0040b9dc:
    ldp x20, x19, [sp, #0x90]
    ldp x22, x21, [sp, #0x80]
    ldp x30, x23, [sp, #0x70]
    add sp, sp, #0xa0
    ret
hq_0040b9f0:
    ldr x22, [x21, #8]
    mov w0, wzr
    cbz x22, hq_0040b9dc
    tbnz w22, #0, hq_0040b9dc
    ldr x9, [x21, #0x10]
    cmp x9, x20
    b.ne hq_0040b9d8
    ldr x9, [x21, #0x18]
    eor x9, x9, x20
    cmn x9, #1
    b.ne hq_0040b9d8
    ldr w9, [x21, #0x24]
    mov w10, #0x5332
    movk w10, #0x4549, lsl #16
    cmp w9, w10
    b.ne hq_0040b9d8
    ldr w9, [x21, #0x28]
    cmp w9, #1
    b.eq hq_0040ba48
    ldr w9, [x21, #0x28]
    cmp w9, #2
    b.ne hq_0040b9d8
hq_0040ba48:
    ldr w9, [x21, #0x40]
    cmp w9, #1
    b.ne hq_0040b9d8
    ldr w9, [x21, #0x44]
    cbnz w9, hq_0040b9d8
    ldr x9, [x21, #0x48]
    cbz x9, hq_0040b9d8
    ldr w10, [x21, #0x20]
    sub w9, w10, #3
    cmn w9, #2
    b.lo hq_0040b9d8
    mov w11, #0xb450
    ldr x9, [x21, #0x30]
    mov w0, wzr
    movk w11, #0x2d, lsl #16
    ldr x11, [x11]
    cbz x11, hq_0040b9dc
    add x11, x11, #0x198
    cmp x9, x11
    b.ne hq_0040b9dc
    ldr w11, [x9, #0x1c]
    cmp w10, #1
    mov w12, #0xd
    cinc w12, w12, ne
    cmp w11, w12
    b.ne hq_0040b9d8
    ldr w11, [x9, #0x38]
    cmp w11, w10
    b.ne hq_0040b9d8
    ldr w10, [x9, #0x48]
    cbnz w10, hq_0040b9d8
    ldr w10, [x9, #0x60]
    mov w11, #0x1770
    cmp w10, w11
    b.ne hq_0040b9d8
    ldr w9, [x9, #0x6c]
    cbnz w9, hq_0040b9d8
    ldr w23, [x20, #0x28c]
    ldr w9, [x20, #0x258]
    mov w10, #0x1770
    cmp w9, w10
    b.ne hq_0040b9d8
    ldr w9, [x20, #0x25c]
    mov w10, #0x176a
    cmp w9, w10
    b.ne hq_0040b9d8
    ldrb w9, [x20, #0x26b]
    cmp w9, #3
    b.ne hq_0040b9d8
    ldr w9, [x20, #0x290]
    cmp w9, #5
    b.ne hq_0040b9d8
    mov w9, #-0x2002
    and w9, w23, w9
    cbz w9, hq_0040bb28
    tbz w23, #4, hq_0040b9d8
hq_0040bb28:
    mov x10, xzr
    add x11, sp, #4
hq_0040bb30:
    ldrb w12, [x8, x10]
    strb w12, [x11, x10]
    add x10, x10, #1
    cmp x10, #0x44
    b.ne hq_0040bb30
    mov w8, #5
    strb w8, [sp, #0x17]
    cbz w9, hq_0040bb70
hq_0040bb50:
    tbz w23, #4, hq_0040b9d8
    mov w8, #0x8010
    mov x0, x20
    mov x1, x19
    movk w8, #0x40, lsl #16
    blr x8
    cbnz w0, hq_0040bb88
    b hq_0040b9dc
hq_0040bb70:
    mov w8, #0x4c00
    add x0, sp, #4
    mov w1, #0x7f
    movk w8, #0x44, lsl #16
    blr x8
    cbz w0, hq_0040bb50
hq_0040bb88:
    mov w8, #0x9ca0
    mov x0, x20
    mov x1, x19
    movk w8, #0x40, lsl #16
    add x8, x8, #0x360
    blr x8
    cbz w0, hq_0040b9dc
    ldr x8, [x21, #8]
    cmp x8, x22
    b.ne hq_0040b9d8
    ldr w8, [x21]
    cbnz w8, hq_0040b9d8
    ldr w8, [x21, #4]
    cbnz w8, hq_0040b9d8
    ldr x8, [x21, #0x10]
    cmp x8, x20
    b.ne hq_0040b9d8
    ldr w8, [x21, #0x40]
    cmp w8, #1
    b.ne hq_0040b9d8
    ldr w8, [x21, #0x44]
    cbnz w8, hq_0040b9d8
    mov w8, #0x37
    mov w0, #1
    str w8, [x19, #0x28]
    b hq_0040b9dc
.org 0x1c00
hq_0040bc00:
    b hq_0040485c
    stp x20, x19, [sp, #0x10]
    cbz x0, hq_0040bc3c
    mov w1, #1
    mov x19, x0
    bl hq_0040bce8
    cbz w0, hq_0040bc64
    mov w21, #0xb348
    mov x0, x19
    mov w1, wzr
    movk w21, #0x40, lsl #16
    blr x21
    cbz w0, hq_0040bc50
    mov w20, #1
    b hq_0040bc40
hq_0040bc3c:
    mov w20, wzr
hq_0040bc40:
    mov w0, w20
    ldp x20, x19, [sp, #0x10]
    ldp x30, x21, [sp], #0x20
    ret
hq_0040bc50:
    mov x0, x19
    mov w1, #1
    mov w20, #1
    blr x21
    cbnz w0, hq_0040bc40
hq_0040bc64:
    mov x0, x19
    ldp x20, x19, [sp, #0x10]
    mov w1, #0x6004
    movk w1, #0x41, lsl #16
    ldp x30, x21, [sp], #0x20
    br x1
hq_0040bc7c:
    b hq_004048d8
    stp x20, x19, [sp, #0x10]
    cbz x0, hq_0040bcc4
    mov w1, #2
    mov x19, x0
    bl hq_0040bce8
    cbz w0, hq_0040bcd0
    mov w20, #0xb348
    mov x0, x19
    mov w1, #2
    movk w20, #0x40, lsl #16
    blr x20
    cbnz w0, hq_0040bcc0
    mov x0, x19
    mov w1, #3
    blr x20
    cbz w0, hq_0040bcd0
hq_0040bcc0:
    mov w0, #1
hq_0040bcc4:
    ldp x20, x19, [sp, #0x10]
    ldr x30, [sp], #0x20
    ret
hq_0040bcd0:
    mov x0, x19
    ldp x20, x19, [sp, #0x10]
    mov w1, #0x5204
    movk w1, #0x44, lsl #16
    ldr x30, [sp], #0x20
    br x1
hq_0040bce8:
    tst x0, #3
    b.ne hq_0040bd5c
    ldr w8, [x0, #4]
    cbnz w8, hq_0040bd5c
    ldr w8, [x0, #0xc]
    cmp w8, #3
    b.ne hq_0040bd5c
    ldr w8, [x0, #0x1c]
    cmp w1, #1
    mov w9, #0xd
    cinc w9, w9, ne
    cmp w8, w9
    b.ne hq_0040bd5c
    ldr w8, [x0, #0x38]
    cmp w8, w1
    b.ne hq_0040bd5c
    ldr w8, [x0, #0x48]
    cbnz w8, hq_0040bd5c
    ldr w8, [x0, #0x60]
    mov w9, #0x1770
    cmp w8, w9
    b.ne hq_0040bd5c
    ldr w8, [x0, #0x64]
    cmp w8, #0x37
    b.ne hq_0040bd5c
    ldr w8, [x0, #0x6c]
    cmp w8, #0
    cset w0, eq
    ret
hq_0040bd5c:
    mov w0, wzr
    ret
.org 0x2000
hq_0040c000:
    stp x29, x30, [sp, #-0x80]!
    b hq_00407c00
hq_0040c008:
    cbz x19, hq_0040c110
    cbz x20, hq_0040c110
    tst x20, #3
    b.ne hq_0040c110
    ldr w9, [x19, #0x90]
    cbnz w9, hq_0040c110
    ldr w9, [x19, #0xff0]
    bl hq_00409f20
    b.hi hq_0040c110
    mov x10, #0x3150
    movk x10, #0xe183, lsl #16
    ldr w11, [x10, w9, uxtw #2]
    ldr w9, [x20, #0x38]
    cmp w9, #1
    b.eq hq_0040c064
    cmp w9, #2
    b.ne hq_0040c110
    cmp w11, #2
    b.ne hq_0040c110
    ldr w9, [x20, #0x1c]
    cmp w9, #0xe
    b.ne hq_0040c110
    b hq_0040c078
hq_0040c064:
    cmp w11, #1
    b.ne hq_0040c110
    ldr w9, [x20, #0x1c]
    cmp w9, #0xd
    b.ne hq_0040c110
hq_0040c078:
    ldr w9, [x20, #0x48]
    cbnz w9, hq_0040c110
    ldr w9, [x20, #0x6c]
    cbnz w9, hq_0040c110
    add x10, x19, #0x24c
    b hq_00407a00
    mov w11, #0x1770
    cmp w9, w11
    b.ne hq_0040c110
    ldr w9, [x10, #4]
    mov w11, #0x176a
    cmp w9, w11
    b.ne hq_0040c110
hq_0040c0ac:
    ldrb w9, [x10, #0x13]
    cmp w9, #3
    b.ne hq_0040c110
    ldr w9, [x10, #0x38]
    cmp w9, #5
    b.ne hq_0040c110
    ldr w9, [x10, #0x34]
    mov w11, #0xdffe
    movk w11, #0xffff, lsl #16
    tst w9, w11
    b hq_00409a80
hq_0040c0d8:
    add x11, sp, #0x20
    mov w12, #0x44
hq_0040c0e0:
    ldr w13, [x10], #4
    str w13, [x11], #4
    subs w12, w12, #4
    b.ne hq_0040c0e0
    mov w9, #5
    strb w9, [sp, #0x33]
    add x0, sp, #0x20
    mov w1, #0x7f
    bl hq_00444c00
    cbz w0, hq_0040c110
    mov w0, #1
hq_0040c10c:
    b hq_0040c11c
hq_0040c110:
    mov w0, #0
    ldr w9, [x19, #0xff0]
    bl hq_00408d00
hq_0040c11c:
    b hq_00407c40
    ret
.org 0x2200
hq_0040c200:
    mov x16, #0x3404
    movk x16, #0x44, lsl #16
    ldr w16, [x16]
    cmp w16, #0x37
    b.ne hq_0040c348
    ldr w16, [x0]
    cmp w16, #0x37
    b.ne hq_0040c348
    ldr w16, [x0, #4]
    cbnz w16, hq_0040c348
    ldr x17, [x0, #8]
    b hq_00407000
    cbnz w16, hq_0040c348
    ldr w16, [x17, #0x64]
    cmp w16, #0x37
    b.ne hq_0040c348
    ldr w16, [x17, #0x6c]
    cbnz w16, hq_0040c348
    ldr w16, [x17, #0x60]
    mov w17, #0x1770
    cmp w16, w17
    b.ne hq_0040c348
hq_0040c258:
    stp x29, x30, [sp, #-0x20]!
    str x0, [sp, #0x10]
    mov x29, sp
    bl hq_0040c348
    cmp w0, #0x5d
    b.ne hq_0040c2a8
    ldr x9, [sp, #0x10]
    ldr x9, [x9, #8]
    ldr w10, [x9, #0xc]
    cmp w10, #3
    b.ne hq_0040c340
    ldr w10, [x9, #0x1c]
    cmp w10, #0xc
    b.ne hq_0040c340
    ldr w10, [x9, #0x38]
    cbnz w10, hq_0040c340
    ldr w10, [x9, #0x48]
    cbnz w10, hq_0040c340
    mov w0, #0x43
    b hq_0040c340
hq_0040c2a8:
    cmp w0, #0x5e
    b.eq hq_0040c2bc
    cmp w0, #0x5f
    b.eq hq_0040c2f8
    b hq_0040c334
hq_0040c2bc:
    ldr x9, [sp, #0x10]
    ldr x9, [x9, #8]
    ldr w10, [x9, #0xc]
    cmp w10, #3
    b.ne hq_0040c340
    ldr w10, [x9, #0x1c]
    cmp w10, #0xd
    b.ne hq_0040c340
    ldr w10, [x9, #0x38]
    cmp w10, #1
    b.ne hq_0040c340
    ldr w10, [x9, #0x48]
    cbnz w10, hq_0040c340
    mov w0, #0x44
    b hq_0040c340
hq_0040c2f8:
    ldr x9, [sp, #0x10]
    ldr x9, [x9, #8]
    ldr w10, [x9, #0xc]
    cmp w10, #3
    b.ne hq_0040c340
    ldr w10, [x9, #0x1c]
    cmp w10, #0xe
    b.ne hq_0040c340
    ldr w10, [x9, #0x38]
    cmp w10, #2
    b.ne hq_0040c340
    ldr w10, [x9, #0x48]
    cbnz w10, hq_0040c340
    mov w0, #0x45
    b hq_0040c340
hq_0040c334:
    cmp w0, #0x60
    b.ne hq_0040c340
    mov w0, #0x43
hq_0040c340:
    ldp x29, x30, [sp], #0x20
    ret
hq_0040c348:
    stp x29, x30, [sp, #-0x10]!
    mov x1, x0
    mov x29, sp
    mov x16, #0x81ec
    movk x16, #0xe0e4, lsl #16
    br x16
.org 0x2400
hq_0040c400:
    cbz x0, hq_0040c434
    ldr x16, [x0, #8]
    cbz x16, hq_0040c434
    ldr w17, [x16, #0xc]
    cmp w17, #3
    b.ne hq_0040c434
    ldr w17, [x16, #0x1c]
    cmp w17, #0xd
    b.ne hq_0040c434
    ldr w17, [x16, #0x38]
    cmp w17, #1
    b.ne hq_0040c434
    b hq_0040c200
hq_0040c434:
    b hq_00415400
.org 0x2500
hq_0040c500:
    cbz x0, hq_0040c534
    ldr x16, [x0, #8]
    cbz x16, hq_0040c534
    ldr w17, [x16, #0xc]
    cmp w17, #3
    b.ne hq_0040c534
    ldr w17, [x16, #0x1c]
    cmp w17, #0xe
    b.ne hq_0040c534
    ldr w17, [x16, #0x38]
    cmp w17, #2
    b.ne hq_0040c534
    b hq_0040c200
hq_0040c534:
    b hq_00445400
.org 0x2600
hq_0040c600:
    b hq_00404410
    cbz x0, hq_0040c700
    cbz x1, hq_0040c700
    and x9, x1, #3
    cbnz x9, hq_0040c700
    ldr w8, [x0, #0x90]
    cmp w8, #1
    b.ne hq_0040c6fc
    ldr w9, [x0, #0xff0]
    cmp w9, #5
    b.hi hq_0040c6fc
    nop
    adr x8, hq_0040c784
    ldr w10, [x1, #0x1c]
    ldr w8, [x8, x9, lsl #2]
    cmp w10, w8
    b.ne hq_0040c6fc
    nop
    adr x8, hq_0040c79c
    ldr w10, [x1, #0x38]
    ldr w8, [x8, x9, lsl #2]
    cmp w10, w8
    b.ne hq_0040c6fc
    ldr w8, [x1, #0x48]
    cbnz w8, hq_0040c6fc
    ldr w8, [x1, #0x6c]
    cbnz w8, hq_0040c6fc
    ldrb w10, [x0, #0xf54]
    ldrb w8, [x0, #0xf98]
    cmp w10, w8
    b.ne hq_0040c6fc
    cmp w10, #9
    mov w8, wzr
    b.hi hq_0040c700
    mov w11, #1
    lsl w10, w11, w10
    mov w11, #0x31b
    tst w10, w11
    b.eq hq_0040c700
    ldrb w8, [x0, #0xf57]
    cmp w8, #1
    b.hi hq_0040c6fc
    ldrb w10, [x0, #0xf58]
    cmp w10, w8
    b.hi hq_0040c6fc
    ldr w8, [x0, #0x24c]
    mov w10, #0x1770
    cmp w8, w10
    b.ne hq_0040c6fc
    ldr w8, [x0, #0x250]
    mov w10, #0x176a
    cmp w8, w10
    b.ne hq_0040c6fc
    ldrb w8, [x0, #0x25f]
    cmp w8, #3
    b.ne hq_0040c6fc
    ldr w8, [x0, #0x284]
    cmp w8, #5
    b.ne hq_0040c6fc
    ldr w8, [x0, #0x280]
    mov w10, #-0x2002
    tst w8, w10
    b.eq hq_0040c708
hq_0040c6fc:
    mov w8, wzr
hq_0040c700:
    mov w0, w8
    ret
hq_0040c708:
    sub sp, sp, #0x60
    stp x30, x19, [sp, #0x50]
    nop
    adr x10, hq_0040c76c
    mov x8, xzr
    ldr w19, [x10, x9, lsl #2]
    add x9, x0, #0x24c
    add x10, sp, #0xc
hq_0040c728:
    ldrb w11, [x9, x8]
    strb w11, [x10, x8]
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_0040c728
    mov w8, #5
    add x0, sp, #0xc
    mov w1, #0x7f
    strb w8, [sp, #0x1f]
    mov w8, #0x4c00
    movk w8, #0x44, lsl #16
    blr x8
    cmp w0, #0
    csel w8, wzr, w19, eq
    ldp x30, x19, [sp, #0x50]
    add sp, sp, #0x60
    b hq_0040c700

/* CP selector, type and applied-state lookup tables. */
hq_0040c76c:
    .long 0x00000002 /* data */
    .long 0x00000001 /* data */
    .long 0x00000001 /* data */
    .long 0x00000001 /* data */
    .long 0x00000001 /* data */
    .long 0x00000001 /* data */
hq_0040c784:
    .long 0x0000000c /* data */
    .long 0x0000000d /* data */
    .long 0x0000000e /* data */
    .long 0x0000000d /* data */
    .long 0x0000000e /* data */
    .long 0x0000000d /* data */
hq_0040c79c:
    .long 0x00000000 /* data */
    .long 0x00000001 /* data */
    .long 0x00000002 /* data */
    .long 0x00000001 /* data */
    .long 0x00000002 /* data */
    .long 0x00000001 /* data */
.org 0x2a00
hq_0040ca00:
    b hq_00406420
    mov w0, wzr
    cbz x8, hq_0040cb84
    cbz x1, hq_0040cb84
    cbz x2, hq_0040cb84
    cmp x1, x3
    b.ne hq_0040cb84
    add x9, x8, #0x2a4
    cmp x9, x1
    b.ne hq_0040cb84
    mov w9, #0x3400
    movk w9, #0x44, lsl #16
    ldr w10, [x9]
    cmp w10, #1
    b.ne hq_0040cb24
    ldr w9, [x9, #4]
    cmp w9, #0x37
    b.ne hq_0040cb24
    ldr w9, [x2, #0x20]
    cbnz w9, hq_0040cb24
    ldr x9, [x2, #8]
    mov w10, #0x62b8
    movk w10, #0xe0c4, lsl #16
    cmp x9, x10
    b.ne hq_0040cb24
    ldr w9, [x1, #0x2c]
    cbnz w9, hq_0040cb24
    ldr w9, [x1, #0x30]
    cmp w9, #3
    b.ne hq_0040cb24
    sub sp, sp, #0xb0
    str x30, [sp, #0x80]
    stp x22, x21, [sp, #0x90]
    stp x20, x19, [sp, #0xa0]
    movi v0.2d, #0000000000000000
    mov w10, #0x1770
    mov x9, xzr
    str w10, [sp, #0x58]
    mov w10, #3
    mov w11, #5
    str w11, [sp, #0x7c]
    stur q0, [sp, #0x5c]
    str w10, [sp, #0x60]
    add x10, sp, #0x58
    stur q0, [sp, #0x6c]
hq_0040cab4:
    cmp x9, #0x20
    b.eq hq_0040cacc
    ldr w11, [x1, x9]
    ldr w12, [x10, x9]
    cmp w11, w12
    b.ne hq_0040cb70
hq_0040cacc:
    add x9, x9, #4
    cmp x9, #0x28
    b.ne hq_0040cab4
    ldr x9, [x2, #0x48]
    mov w10, #0x8dbb
    mov w0, wzr
    movk w10, #0xe0c5, lsl #16
    add x19, x8, #0x258
    cmp x9, x10
    b.gt hq_0040cb2c
    mov w10, #0x6440
    movk w10, #0xe0c4, lsl #16
    cmp x9, x10
    b.eq hq_0040cb4c
    mov w10, #0x8edc
    movk w10, #0xe0c4, lsl #16
    cmp x9, x10
    b.ne hq_0040cb74
    ldr x9, [x2, #0x50]
    cmp x9, x19
    b.eq hq_0040cb58
    b hq_0040cb70
hq_0040cb24:
    mov w0, wzr
    ret
hq_0040cb2c:
    mov w10, #0x8dbc
    movk w10, #0xe0c5, lsl #16
    cmp x9, x10
    b.eq hq_0040cb4c
    mov w10, #0x8f98
    movk w10, #0xe0c5, lsl #16
    cmp x9, x10
    b.ne hq_0040cb74
hq_0040cb4c:
    ldr x9, [x2, #0x50]
    cmp x9, x8
    b.ne hq_0040cb70
hq_0040cb58:
    mov w10, #0x6f00
    movk w10, #0x41, lsl #16
    ldr w9, [x10]
    cbnz w9, hq_0040cb70
    ldr w9, [x10, #4]
    cbz w9, hq_0040cb88
hq_0040cb70:
    mov w0, wzr
hq_0040cb74:
    ldp x20, x19, [sp, #0xa0]
    ldr x30, [sp, #0x80]
    ldp x22, x21, [sp, #0x90]
    add sp, sp, #0xb0
hq_0040cb84:
    ret
hq_0040cb88:
    ldr x9, [x10, #8]
    mov w0, wzr
    cbz x9, hq_0040cb74
    tbnz w9, #0, hq_0040cb74
    str x9, [sp, #8]
    str x1, [sp, #0x88]
    ldr x9, [x10, #0x10]
    cmp x9, x8
    b.ne hq_0040cb70
    ldr x10, [x10, #0x18]
    mov w9, #0x6f00
    str x8, [sp]
    movk w9, #0x41, lsl #16
    eor x8, x10, x8
    cmn x8, #1
    b.ne hq_0040cb70
    ldr w8, [x9, #0x24]
    mov w10, #0x5332
    movk w10, #0x4549, lsl #16
    cmp w8, w10
    b.ne hq_0040cb70
    ldr w8, [x9, #0x28]
    cmp w8, #1
    b.eq hq_0040cbf4
    ldr w8, [x9, #0x28]
    cmp w8, #2
    b.ne hq_0040cb70
hq_0040cbf4:
    ldr w8, [x9, #0x44]
    cmp w8, #1
    b.ne hq_0040cb70
    ldr x8, [x9, #0x48]
    cbz x8, hq_0040cb70
    mov w9, #0x6f00
    mov w8, #0x6f00
    movk w9, #0x41, lsl #16
    movk w8, #0x41, lsl #16
    ldr w21, [x9, #0x20]
    ldr w20, [x9, #0x40]
    cmp w21, #2
    b.hi hq_0040cb70
    cmp w21, #0
    mov w9, #1
    cinc w9, w9, eq
    cmp w20, w9
    b.ne hq_0040cb70
    ldr w9, [x8, #0x5c]
    cmp w9, w20
    b.ne hq_0040cb70
    ldr w9, [x8, #0x54]
    cbnz w9, hq_0040cb70
    ldr w8, [x8, #0x50]
    mov w0, wzr
    cmp w8, #9
    b.hi hq_0040cb74
    mov w9, #1
    mov w10, #0x31b
    lsl w9, w9, w8
    tst w9, w10
    mov w9, #0x6f00
    movk w9, #0x41, lsl #16
    b.eq hq_0040cb74
    cmp w8, #2
    mov w10, #0x1c
    mov w11, #0x70
    ldr w12, [x9, #0x58]
    csel w9, w11, w10, lo
    cmp w12, w9
    b.ne hq_0040cb70
    cmp w8, #2
    ldr x8, [sp, #0x88]
    cset w10, lo
    ldr w8, [x8, #0x20]
    cmp w8, w10
    b.ne hq_0040cb70
    ldr x8, [sp, #0x88]
    ldr w8, [x8, #0x28]
    cmp w8, w9
    b.ne hq_0040cb70
    mov w8, #0xabdc
    movk w8, #0x27, lsl #16
    ldr w8, [x8]
    cbz w21, hq_0040cd1c
    cbz w8, hq_0040cce0
    cmp w8, #3
    b.hi hq_0040cb70
    b hq_0040cd1c
hq_0040cce0:
    mov w22, #0x9ca0
    ldr x0, [sp]
    mov w1, #0x6f00
    movk w22, #0x40, lsl #16
    movk w1, #0x41, lsl #16
    blr x22
    cbnz w0, hq_0040cd1c
    ldr x8, [sp, #0x88]
    mov w1, #0x6f00
    movk w1, #0x41, lsl #16
    ldr w2, [x8, #0x28]
    ldr x0, [sp]
    add x8, x22, #0x20
    blr x8
    cbz w0, hq_0040cb74
hq_0040cd1c:
    mov w9, #0xb450
    mov w8, #0x6f00
    mov w0, wzr
    movk w9, #0x2d, lsl #16
    movk w8, #0x41, lsl #16
    ldr x8, [x8, #0x30]
    ldr x9, [x9]
    cbz x9, hq_0040cb74
    add x9, x9, #0x198
    cmp x8, x9
    b.ne hq_0040cb74
    ldr w9, [x8, #0x1c]
    orr w10, w21, #0xc
    cmp w9, w10
    b.ne hq_0040cb70
    ldr w9, [x8, #0x38]
    cmp w9, w21
    b.ne hq_0040cb70
    ldr w9, [x8, #0x48]
    cbnz w9, hq_0040cb70
    ldr w9, [x8, #0x60]
    mov w10, #0x1770
    cmp w9, w10
    b.ne hq_0040cb70
    ldr w8, [x8, #0x6c]
    cbnz w8, hq_0040cb70
    ldr w8, [x19]
    mov w9, #0x1770
    cmp w8, w9
    b.ne hq_0040cb70
    ldr x8, [sp]
    mov w9, #0x176a
    ldr w8, [x8, #0x25c]
    cmp w8, w9
    b.ne hq_0040cb70
    ldr x8, [sp]
    ldrb w8, [x8, #0x26b]
    cmp w8, #3
    b.ne hq_0040cb70
    ldr x8, [sp]
    ldr w8, [x8, #0x290]
    cmp w8, #5
    b.ne hq_0040cb70
    ldr x8, [sp]
    mov w9, #-0x2002
    ldr w8, [x8, #0x28c]
    tst w8, w9
    b.ne hq_0040cb70
    mov x8, xzr
    add x9, sp, #0x14
hq_0040cde4:
    ldrb w10, [x19, x8]
    strb w10, [x9, x8]
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_0040cde4
    mov w8, #5
    add x0, sp, #0x14
    mov w1, #0x7f
    strb w8, [sp, #0x27]
    mov w8, #0x4c00
    movk w8, #0x44, lsl #16
    blr x8
    cbz w0, hq_0040cb74
    cbz w21, hq_0040ce38
    mov w8, #0x9ca0
    ldr x0, [sp]
    ldr x1, [sp, #0x88]
    movk w8, #0x40, lsl #16
    add x8, x8, #0x360
    blr x8
    cbz w0, hq_0040cb74
hq_0040ce38:
    mov w8, #0x6f00
    movk w8, #0x41, lsl #16
    ldr x9, [x8, #8]
    ldr x8, [sp, #8]
    cmp x9, x8
    b.ne hq_0040cb70
    mov w8, #0x6f00
    movk w8, #0x41, lsl #16
    ldr w8, [x8]
    cbnz w8, hq_0040cb70
    mov w8, #0x6f00
    movk w8, #0x41, lsl #16
    ldr w8, [x8, #4]
    cbnz w8, hq_0040cb70
    mov w8, #0x6f00
    movk w8, #0x41, lsl #16
    ldr x9, [x8, #0x10]
    ldr x8, [sp]
    cmp x9, x8
    b.ne hq_0040cb70
    mov w8, #0x6f00
    movk w8, #0x41, lsl #16
    ldr w8, [x8, #0x40]
    cmp w8, w20
    b.ne hq_0040cb70
    mov w8, #0x6f00
    movk w8, #0x41, lsl #16
    ldr w8, [x8, #0x44]
    cmp w8, #1
    b.ne hq_0040cb70
    mov w8, #0x6f00
    movk w8, #0x41, lsl #16
    ldr w8, [x8, #0x5c]
    cmp w8, w20
    b.ne hq_0040cb70
    ldr x8, [sp, #0x88]
    mov w9, #0x37
    mov w0, #1
    str w9, [x8, #0x28]
    b hq_0040cb74
.org 0x3000

.section .hq_support_3e000,"ax"
/* File 0x3e000..0x3f000; RAM 0x409000. */
.org 0x0
hq_00409000:
    mov w8, wzr
    cbz x0, hq_004090c4
    and x9, x0, #3
    cbnz x9, hq_004090c4
    ldr w8, [x0, #0x34]
    sub w9, w8, #0x12
    cmn w9, #2
    b.lo hq_004090c0
    ldr w9, [x0]
    mov w10, #0x1770
    cmp w9, w10
    b.ne hq_004090c0
    ldr w9, [x0, #4]
    mov w10, #0x176a
    cmp w9, w10
    b.ne hq_004090c0
    ldrb w9, [x0, #0x13]
    cmp w9, #3
    b.ne hq_004090c0
    ldr w9, [x0, #0x38]
    cmp w9, #5
    b.ne hq_004090c0
    sub sp, sp, #0x60
    str x30, [sp, #0x50]
    mov x9, xzr
    add x10, sp, #0xc
hq_00409068:
    ldrb w11, [x0, x9]
    strb w11, [x10, x9]
    add x9, x9, #1
    cmp x9, #0x44
    b.ne hq_00409068
    and w8, w8, #1
    mov w9, #5
    add x0, sp, #0xc
    str w8, [sp, #0x40]
    mov w8, #0x4c00
    mov w1, #0x3f
    movk w8, #0x44, lsl #16
    strb w9, [sp, #0x1f]
    blr x8
    sub w8, w0, #1
    cmp w0, #0x21
    ldr x30, [sp, #0x50]
    eor w9, w0, w8
    ccmp w9, w8, #0, lo
    cset w8, hi
    add sp, sp, #0x60
    b hq_004090c4
hq_004090c0:
    mov w8, wzr
hq_004090c4:
    mov w0, w8
    ret
hq_004090cc:
    tst x0, #3
    b.ne hq_004090ec
    mov w10, #0x6f00
    movk w10, #0x41, lsl #16
    ldr w9, [x10]
    cbnz w9, hq_004090ec
    ldr w9, [x10, #4]
    cbz w9, hq_004090f4
hq_004090ec:
    mov w0, wzr
hq_004090f0:
    ret
hq_004090f4:
    ldr x9, [x10, #8]
    mov x8, x0
    mov w0, wzr
    cbz x9, hq_004090f0
    tbnz w9, #0, hq_004090f0
    ldr x11, [x10, #0x10]
    cmp x11, x8
    b.ne hq_004090ec
    ldr x11, [x10, #0x18]
    eor x8, x11, x8
    cmn x8, #1
    b.ne hq_004090ec
    ldr w8, [x10, #0x24]
    mov w11, #0x5332
    movk w11, #0x4549, lsl #16
    cmp w8, w11
    b.ne hq_004090ec
    ldr w8, [x10, #0x20]
    cmp w8, #2
    b.hi hq_004090ec
    mov w11, #0xb450
    ldr x10, [x10, #0x30]
    mov w0, wzr
    movk w11, #0x2d, lsl #16
    ldr x11, [x11]
    cbz x11, hq_004090f0
    add x11, x11, #0x198
    cmp x10, x11
    b.ne hq_004090f0
    and x11, x10, #3
    cbnz x11, hq_004090f0
    ldr w11, [x10, #0x1c]
    orr w12, w8, #0xc
    cmp w11, w12
    b.ne hq_004090ec
    ldr w11, [x10, #0x38]
    cmp w11, w8
    b.ne hq_004090ec
    ldr w11, [x10, #0x48]
    cbnz w11, hq_004090ec
    ldr w11, [x10, #0x60]
    mov w12, #0x1770
    cmp w11, w12
    b.ne hq_004090ec
    ldr w11, [x10, #0x6c]
    cbnz w11, hq_004090ec
    ldr w11, [x10, #0x70]
    cmp w11, #1
    b.ne hq_004090ec
    mov w0, #1
    str x9, [x1]
    str x10, [x2]
    str w8, [x3]
    ret
hq_004091cc:
    mov x8, x0
    mov w0, wzr
    cbz x1, hq_00409200
    cbz x2, hq_00409200
    tst x8, #3
    b.ne hq_004091fc
    mov w10, #0x6f00
    movk w10, #0x41, lsl #16
    ldr w9, [x10]
    cbnz w9, hq_004091fc
    ldr w9, [x10, #4]
    cbz w9, hq_00409204
hq_004091fc:
    mov w0, wzr
hq_00409200:
    ret
hq_00409204:
    ldr x9, [x10, #8]
    mov w0, wzr
    cbz x9, hq_00409200
    tbnz w9, #0, hq_00409200
    ldr x11, [x10, #0x10]
    cmp x11, x8
    b.ne hq_004091fc
    ldr x11, [x10, #0x18]
    eor x8, x11, x8
    cmn x8, #1
    b.ne hq_004091fc
    ldr w8, [x10, #0x20]
    cbnz w8, hq_004091fc
    ldr w8, [x10, #0x24]
    mov w11, #0x5332
    movk w11, #0x4549, lsl #16
    cmp w8, w11
    b.ne hq_004091fc
    ldr w8, [x10, #0x44]
    cbnz w8, hq_004091fc
    mov w11, #0xb450
    ldr x8, [x10, #0x30]
    mov w0, wzr
    movk w11, #0x2d, lsl #16
    ldr x10, [x11]
    cbz x10, hq_00409200
    add x10, x10, #0x198
    cmp x8, x10
    b.ne hq_00409200
    and x10, x8, #3
    cbnz x10, hq_00409200
    ldr w10, [x8, #0x1c]
    cmp w10, #0xf
    b.ne hq_004091fc
    ldr w10, [x8, #0x38]
    cbnz w10, hq_004091fc
    ldr w10, [x8, #0x48]
    cbnz w10, hq_004091fc
    ldr w10, [x8, #0x60]
    mov w11, #0x1770
    cmp w10, w11
    b.ne hq_004091fc
    ldr w10, [x8, #0x6c]
    cbnz w10, hq_004091fc
    ldr w10, [x8, #0x70]
    cmp w10, #1
    b.ne hq_004091fc
    mov w0, #1
    str x9, [x1]
    str x8, [x2]
    ret
hq_004092d0:
    tst x0, #3
    b.ne hq_00409380
    ldr w8, [x0, #0x34]
    sub w9, w8, #0x12
    cmn w9, #2
    b.lo hq_00409380
    ldr w9, [x0]
    mov w10, #0x1770
    cmp w9, w10
    b.ne hq_00409380
    ldr w9, [x0, #4]
    mov w10, #0x176a
    cmp w9, w10
    b.ne hq_00409380
    ldrb w9, [x0, #0x13]
    cmp w9, #5
    b.ne hq_00409380
    ldr w9, [x0, #0x38]
    cmp w9, #5
    b.ne hq_00409380
    sub sp, sp, #0x60
    str x30, [sp, #0x50]
    mov x9, xzr
    add x10, sp, #0xc
hq_00409330:
    ldrb w11, [x0, x9]
    strb w11, [x10, x9]
    add x9, x9, #1
    cmp x9, #0x44
    b.ne hq_00409330
    and w8, w8, #1
    add x0, sp, #0xc
    mov w1, #0x3f
    str w8, [sp, #0x40]
    mov w8, #0x4c00
    movk w8, #0x44, lsl #16
    blr x8
    sub w8, w0, #1
    cmp w0, #0x21
    ldr x30, [sp, #0x50]
    eor w9, w0, w8
    ccmp w9, w8, #0, lo
    cset w0, hi
    add sp, sp, #0x60
    ret
hq_00409380:
    mov w0, wzr
    ret
hq_00409388:
    b hq_004005e0
    movk w8, #0x40, lsl #16
    sub x9, x8, #8
    stlr wzr, [x9]
hq_00409398:
    ldaxr w9, [x8]
    add w9, w9, #1
    stlxr w10, w9, [x8]
    cbnz w10, hq_00409398
    ret
hq_004093ac:
    b hq_00400604
    stp x20, x19, [sp, #0x10]
    mov x19, x0
    mov w0, wzr
    cbz x19, hq_004093e0
    mov x20, x1
    cbz x1, hq_004093e0
    orr w8, w20, w19
    and x8, x8, #3
    cbnz x8, hq_004093e0
    ldr w8, [x19, #0x90]
    cbz w8, hq_004093ec
hq_004093dc:
    mov w0, wzr
hq_004093e0:
    ldp x20, x19, [sp, #0x10]
    ldp x30, x21, [sp], #0x20
    ret
hq_004093ec:
    ldr w9, [x19, #0xff0]
    ldr w8, [x20, #0x38]
    mov x21, x2
    and w10, w9, #0xfffffffd
    cmp w10, #1
    ccmp w9, #5, #4, ne
    b.ne hq_00409410
    cmp w8, #1
    b.eq hq_00409428
hq_00409410:
    cmp w9, #4
    mov w0, wzr
    ccmp w9, #2, #4, ne
    b.ne hq_004093e0
    cmp w8, #2
    b.ne hq_004093e0
hq_00409428:
    ldr w9, [x20, #0x1c]
    add w8, w8, #0xc
    cmp w9, w8
    b.ne hq_004093dc
    ldr w8, [x20, #0x48]
    cbnz w8, hq_004093dc
    ldr w8, [x20, #0x6c]
    cbnz w8, hq_004093dc
    add x0, x19, #0x24c
    bl hq_00409000
    cbz w0, hq_004093e0
    mov x0, x21
    mov x1, x20
    mov x2, x19
    bl hq_00408100
    cmp w0, #0
    cset w0, ne
    b hq_004093e0
hq_00409470:
    b hq_004006c8
    sub sp, sp, #0x40
    str x30, [sp, #0x10]
    stp x22, x21, [sp, #0x20]
    stp x20, x19, [sp, #0x30]
    ldrb w8, [x0, #0x26b]
    mov x19, x0
    cmp w8, #3
    b.ne hq_00409508
    mov x0, x19
    mov x20, x1
    bl hq_00408248
    mov w21, w0
    bl hq_00409388
    add x8, x19, #0x2a4
    mov w0, wzr
    cmp x8, x20
    b.ne hq_0040950c
    cbz w21, hq_0040950c
    add x1, sp, #0x18
    add x2, sp, #8
    add x3, sp, #4
    mov x0, x19
    bl hq_004090cc
    cbz w0, hq_0040950c
    mov w22, #0x6f48
    mov w0, wzr
    movk w22, #0x41, lsl #16
    ldr x21, [x22]
    cbz x21, hq_0040950c
    and x8, x21, #3
    cbnz x8, hq_0040950c
    ldr w8, [x21, #0xff0]
    ldr w9, [x21, #0x90]
    cbnz w9, hq_00409508
    ldr w9, [sp, #4]
    cbnz w9, hq_00409520
    cbz w8, hq_00409520
hq_00409508:
    mov w0, wzr
hq_0040950c:
    ldp x20, x19, [sp, #0x30]
    ldr x30, [sp, #0x10]
    ldp x22, x21, [sp, #0x20]
    add sp, sp, #0x40
    ret
hq_00409520:
    cmp w9, #2
    b.eq hq_00409554
    cmp w9, #1
    b.ne hq_00409564
    cmp w8, #5
    mov w0, wzr
    b.hi hq_0040950c
    mov w9, #1
    lsl w8, w9, w8
    mov w9, #0x2a
    tst w8, w9
    b.ne hq_00409564
    b hq_0040950c
hq_00409554:
    cmp w8, #4
    b.eq hq_00409564
    cmp w8, #2
    b.ne hq_00409508
hq_00409564:
    mov x8, xzr
    add x20, x19, #0x258
    add x9, x21, #0x24c
hq_00409570:
    ldrb w10, [x9, x8]
    ldrb w11, [x20, x8]
    cmp w10, w11
    b.ne hq_00409508
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_00409570
    mov x0, x20
    bl hq_00409000
    cbz w0, hq_0040950c
    ldur x8, [x22, #-0x40]
    ldr x9, [sp, #0x18]
    cmp x8, x9
    b.ne hq_00409508
    ldur w9, [x22, #-0x48]
    cbnz w9, hq_00409508
    ldur w9, [x22, #-0x44]
    cbnz w9, hq_00409508
    ldur x9, [x22, #-0x18]
    ldr x10, [sp, #8]
    cmp x9, x10
    b.ne hq_00409508
    ldr x10, [x22]
    cmp x10, x21
    b.ne hq_00409508
    mov w10, #0x9e00
    mov w0, #1
    movk w10, #0x40, lsl #16
    str x19, [x10]
    str x8, [x10, #8]
    str x9, [x10, #0x10]
    mov w9, #0x5248
    str x20, [x10, #0x18]
    movk w9, #0x3144, lsl #16
    ldr w8, [x19, #0x28c]
    str w8, [x10, #0x24]
    orr x8, x10, #0x20
    str x21, [x10, #0x30]
    stlr w9, [x8]
    b hq_0040950c
hq_00409610:
    b hq_00400948
    stp x30, x23, [sp, #0x20]
    stp x22, x21, [sp, #0x30]
    stp x20, x19, [sp, #0x40]
    mov x19, x0
    mov w0, wzr
    cbz x19, hq_0040972c
    add x8, x19, #0x2a4
    cmp x8, x1
    b.ne hq_0040972c
    mov x0, x19
    bl hq_00408248
    cbz w0, hq_0040972c
    mov w21, #0x9e20
    mov w22, #0x5248
    movk w21, #0x40, lsl #16
    movk w22, #0x3144, lsl #16
    ldr w23, [x21, #8]
    ldar w8, [x21]
    cmp w8, w22
    b.ne hq_00409728
    ldur x8, [x21, #-0x20]
    cmp x8, x19
    b.ne hq_00409728
    ldur x8, [x21, #-8]
    add x20, x19, #0x258
    cmp x8, x20
    b.ne hq_00409728
    add x1, sp, #0x18
    add x2, sp, #0x10
    add x3, sp, #0xc
    mov x0, x19
    bl hq_004090cc
    cbz w0, hq_0040972c
    ldur x8, [x21, #-0x18]
    ldr x9, [sp, #0x18]
    cmp x8, x9
    b.ne hq_00409728
    ldur x8, [x21, #-0x10]
    ldr x9, [sp, #0x10]
    cmp x8, x9
    b.ne hq_00409728
    ldr w8, [x21, #4]
    ldr w9, [x19, #0x28c]
    cmp w8, w9
    b.ne hq_00409728
    mov w19, #0x6f08
    ldr x8, [x21, #0x10]
    movk w19, #0x41, lsl #16
    ldr x9, [x19, #0x40]
    cmp x8, x9
    b.ne hq_00409728
    mov x0, x20
    bl hq_00409000
    cbz w0, hq_0040972c
    ldr w8, [x21, #8]
    cmp w8, w23
    b.ne hq_00409728
    ldar w8, [x21]
    cmp w8, w22
    b.ne hq_00409728
    ldr x8, [x19]
    ldr x9, [sp, #0x18]
    cmp x8, x9
    b.ne hq_00409728
    ldr x8, [x19, #0x28]
    ldr x9, [sp, #0x10]
    cmp x8, x9
    cset w0, eq
    b hq_0040972c
hq_00409728:
    mov w0, wzr
hq_0040972c:
    ldp x20, x19, [sp, #0x40]
    ldp x22, x21, [sp, #0x30]
    ldp x30, x23, [sp, #0x20]
    add sp, sp, #0x50
    ret
hq_00409740:
    b hq_00400b58
    str x30, [sp, #0x10]
    stp x22, x21, [sp, #0x20]
    stp x20, x19, [sp, #0x30]
    mov x22, x0
    mov x0, x2
    mov x20, x2
    mov x19, x1
    bl hq_00408248
    mov w21, w0
    bl hq_00409388
    mov w0, wzr
    cbz x22, hq_004097fc
    cbz x19, hq_004097fc
    cbz x20, hq_004097fc
    add x8, x20, #0x2a4
    cmp x8, x22
    b.ne hq_004097fc
    add x8, x20, #0x258
    mov w0, wzr
    cmp x8, x19
    b.ne hq_004097fc
    cbz w21, hq_004097fc
    add x1, sp, #0x18
    add x2, sp, #8
    mov x0, x20
    bl hq_004091cc
    cbz w0, hq_004097fc
    ldr x8, [sp, #8]
    ldr w9, [x8, #0x64]
    cmp w9, #0x1c
    b.eq hq_004097cc
    ldr w8, [x8, #0x64]
    cmp w8, #0x37
    b.ne hq_004097f8
hq_004097cc:
    mov w22, #0x6f48
    mov w0, wzr
    movk w22, #0x41, lsl #16
    ldr x21, [x22]
    cbz x21, hq_004097fc
    and x8, x21, #3
    cbnz x8, hq_004097fc
    ldr w8, [x21, #0x90]
    cbnz w8, hq_004097f8
    ldr w8, [x21, #0xff0]
    cbz w8, hq_00409810
hq_004097f8:
    mov w0, wzr
hq_004097fc:
    ldp x20, x19, [sp, #0x30]
    ldr x30, [sp, #0x10]
    ldp x22, x21, [sp, #0x20]
    add sp, sp, #0x40
    ret
hq_00409810:
    mov x8, xzr
    add x9, x21, #0x24c
hq_00409818:
    ldrb w10, [x9, x8]
    ldrb w11, [x19, x8]
    cmp w10, w11
    b.ne hq_004097f8
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_00409818
    mov x0, x19
    bl hq_004092d0
    cbz w0, hq_004097fc
    ldur x8, [x22, #-0x40]
    ldr x9, [sp, #0x18]
    cmp x8, x9
    b.ne hq_004097f8
    ldur w8, [x22, #-0x48]
    cbnz w8, hq_004097f8
    ldur w8, [x22, #-0x44]
    cbnz w8, hq_004097f8
    ldr x8, [x22]
    cmp x8, x21
    b.ne hq_004097f8
    ldur x8, [x22, #-0x18]
    ldr x9, [sp, #8]
    cmp x8, x9
    b.ne hq_004097f8
    mov w9, #0x9e00
    mov w0, #1
    movk w9, #0x40, lsl #16
    str x20, [x9]
    ldr x10, [sp, #0x18]
    str x10, [x9, #8]
    orr x10, x9, #0x20
    str x8, [x9, #0x10]
    str x19, [x9, #0x18]
    ldr w8, [x19, #0x34]
    str w8, [x9, #0x24]
    mov w8, #0x5248
    movk w8, #0x3144, lsl #16
    str x21, [x9, #0x30]
    stlr w8, [x10]
    b hq_004097fc
hq_004098bc:
    b hq_00400db4
    stp x30, x25, [sp, #0x10]
    stp x24, x23, [sp, #0x20]
    stp x22, x21, [sp, #0x30]
    stp x20, x19, [sp, #0x40]
    mov x20, x0
    mov w0, wzr
    cbz x20, hq_004099f4
    cbz x1, hq_004099f4
    mov x19, x2
    cbz x2, hq_004099f4
    add x8, x20, #0x2a4
    cmp x8, x1
    b.ne hq_004099f4
    add x8, x20, #0x258
    cmp x8, x19
    b.ne hq_004099f4
    mov x0, x20
    bl hq_00408248
    cbz w0, hq_004099f4
    mov w21, #0x9e00
    mov w23, #0x5248
    movk w21, #0x40, lsl #16
    movk w23, #0x3144, lsl #16
    orr x8, x21, #0x20
    ldr w25, [x21, #0x28]
    ldar w8, [x8]
    cmp w8, w23
    b.ne hq_004099f0
    ldr x24, [x21]
    cmp x24, x20
    b.ne hq_004099f0
    ldr x22, [x21, #0x18]
    cmp x22, x19
    b.ne hq_004099f0
    ldr w8, [x21, #0x24]
    ldr w9, [x19, #0x34]
    cmp w8, w9
    b.ne hq_004099f0
    add x1, sp, #8
    mov x2, sp
    mov x0, x20
    bl hq_004091cc
    cbz w0, hq_004099f4
    mov x0, x19
    bl hq_004092d0
    cbz w0, hq_004099f4
    ldr w8, [x21, #0x28]
    cmp w8, w25
    b.ne hq_004099f0
    add x8, x21, #0x20
    ldar w8, [x8]
    cmp w8, w23
    b.ne hq_004099f0
    ldr x8, [x21]
    cmp x8, x24
    b.ne hq_004099f0
    ldr x9, [x21, #8]
    ldr x8, [sp, #8]
    cmp x9, x8
    b.ne hq_004099f0
    ldr x8, [x21, #0x10]
    ldr x10, [sp]
    cmp x8, x10
    b.ne hq_004099f0
    ldr x10, [x21, #0x18]
    cmp x10, x22
    b.ne hq_004099f0
    mov w10, #0x6f00
    movk w10, #0x41, lsl #16
    ldr x11, [x10, #8]
    cmp x11, x9
    b.ne hq_004099f0
    ldr w9, [x10]
    cbnz w9, hq_004099f0
    ldr w9, [x10, #4]
    cbz w9, hq_00409a0c
hq_004099f0:
    mov w0, wzr
hq_004099f4:
    ldp x20, x19, [sp, #0x40]
    ldp x22, x21, [sp, #0x30]
    ldp x24, x23, [sp, #0x20]
    ldp x30, x25, [sp, #0x10]
    add sp, sp, #0x50
    ret
hq_00409a0c:
    ldr x9, [x10, #0x30]
    cmp x9, x8
    cset w0, eq
    b hq_004099f4

/* HDR class admission lookup. */
hq_00409a1c:
    .long 0x00000001 /* data */
.org 0xa24
    .long 0x00000001 /* data */
.org 0xa2c
    .long 0x00000001 /* data */
hq_00409a30:
    b.eq hq_0040d1cc
    ldr x0, [sp, #8]
    ldr x1, [sp, #0x88]
    bl hq_00409470
    cbz w0, hq_00409a48
    b hq_0040d1cc
hq_00409a48:
    b hq_0040d1b8
.org 0xa50
hq_00409a50:
    cbnz w0, hq_00409a68
    ldr x0, [sp, #8]
    ldr x1, [sp, #0x88]
    bl hq_00409470
    cbz w0, hq_00409a70
    b hq_0040d210
hq_00409a68:
    bl hq_00409388
    b hq_0040d210
hq_00409a70:
    b hq_0040d1b8
.org 0xa80
hq_00409a80:
    b.eq hq_0040c0d8
    ldr x2, [sp, #0x80]
    str x1, [sp, #-0x10]!
    mov x0, x19
    mov x1, x20
    bl hq_004093ac
    ldr x1, [sp], #0x10
    cbz w0, hq_00409aa8
    mov w0, #1
    b hq_0040c10c
hq_00409aa8:
    b hq_0040c110
.org 0xc00
hq_00409c00:
    cbz x0, hq_00409c7c
    cbz x1, hq_00409c7c
    cmp w2, #0x1c
    b.eq hq_00409c18
    cmp w2, #0x70
    b.ne hq_00409c7c
hq_00409c18:
    ldr w9, [x0, #0x2e0]
    cbnz w9, hq_00409c7c
    ldr w9, [x0, #0x2e4]
    cbnz w9, hq_00409c7c
    mov w11, w2
    ldr w9, [x0, #0x154]
    cmp w9, w11
    b.ne hq_00409c7c
    ldr x9, [x1, #0x30]
    cbz x9, hq_00409c7c
    ldr w9, [x9, #0x64]
    cmp w9, w11
    b.ne hq_00409c7c
    mov x9, #0x3f94
    movk x9, #0x17, lsl #16
    ldr w9, [x9]
    cmp w9, w11
    b.ne hq_00409c7c
    mov x9, #0xe608
    movk x9, #0x21, lsl #16
    ldr w9, [x9]
    cmp w9, #1
    b.ne hq_00409c7c
    mov w0, #1
    ret
hq_00409c7c:
    mov w0, #0
    ret
.org 0xca0
hq_00409ca0:
    cbz x0, hq_00409cac
    ldr w2, [x0, #0x2cc]
    b hq_00409c00
hq_00409cac:
    mov w0, #0
    ret
.org 0xcc0
hq_00409cc0:
    cbz x0, hq_00409de0
    cbz x1, hq_00409de0
    mov x9, #0xabdc
    movk x9, #0x27, lsl #16
    ldr w10, [x9]
    cbnz w10, hq_00409de0
    ldr w10, [x0, #0x2e0]
    cbnz w10, hq_00409de0
    ldr w10, [x0, #0x2e4]
    cbnz w10, hq_00409de0
    ldr w10, [x0, #0x154]
    cmp w10, #0x37
    b.ne hq_00409de0
    ldr x9, [x1, #0x30]
    cbz x9, hq_00409de0
    ldr w10, [x9, #0x64]
    cmp w10, #0x37
    b.ne hq_00409de0
    mov x10, #0x3f94
    movk x10, #0x17, lsl #16
    ldr w10, [x10]
    cmp w10, #0x37
    b.ne hq_00409de0
    mov x10, #0xe608
    movk x10, #0x21, lsl #16
    ldr w10, [x10]
    cmp w10, #1
    b.ne hq_00409de0
    ldr x12, [x1, #8]
    cbz x12, hq_00409de0
    tbnz w12, #0, hq_00409de0
    ldr x10, [x1, #0x10]
    cmp x10, x0
    b.ne hq_00409de0
    ldr x10, [x1, #0x48]
    cbz x10, hq_00409de0
    mov x11, #0xe400
    movk x11, #0x41, lsl #16
    ldr w2, [x11, #0x40]
    mov w10, #0x4947
    movk w10, #0x4f52, lsl #16
    cmp w2, w10
    b.ne hq_00409de0
    ldr x10, [x11, #0x18]
    cmp x10, x9
    b.ne hq_00409de0
    ldr x10, [x11, #0x20]
    cmp x10, x0
    b.ne hq_00409de0
    ldr x10, [x11, #0x28]
    ldr x2, [x1, #0x48]
    cmp x10, x2
    b.ne hq_00409de0
    ldr x10, [x11, #0x30]
    cmp x10, x12
    b.ne hq_00409de0
    ldr w10, [x11, #0x38]
    cbz w10, hq_00409de0
    ldr w12, [x1, #0x20]
    sub w12, w12, #1
    cmp w12, #1
    b.hi hq_00409de0
    lsl w12, w12, #1
    ldr w10, [x1, #0x44]
    cmp w10, #1
    b.hi hq_00409de0
    add w12, w12, w10
    ldr w10, [x11, #0x3c]
    cmp w10, w12
    b.ne hq_00409de0
    mov w0, #1
    ret
hq_00409de0:
    mov w0, #0
    ret
.org 0xf00
    sub w10, w9, #1
    cmp w10, #1
    add w10, w9, #2
    csel w9, w10, w9, ls
    cmp w9, #3
    ret
.org 0xf20
hq_00409f20:
    cmp w9, #1
    b.eq hq_00409f54
    cmp w9, #2
    b.eq hq_00409f54
    cmp w9, #3
    b.eq hq_00409f54
    cmp w9, #4
    b.eq hq_00409f54
    cmp w9, #5
    b.eq hq_00409f54
    mov w10, #0xb
    cmp w10, #0xa
    ret
hq_00409f54:
    cmp w9, #0xa
    ret
.org 0x1000

.section .hq_support_3f000,"ax"
/* File 0x3f000..0x40000; RAM 0x408000. */
.org 0x0
hq_00408000:
    b hq_00409470
.org 0x10
    b hq_00409610
.org 0x20
    b hq_004093ac
.org 0x30
    b hq_00409388
.org 0x40
hq_00408040:
    b hq_00408990
.org 0x50
    b hq_00408b94
.org 0x100
hq_00408100:
    mov w8, #0x3400
    mov w9, #0xabdc
    movk w8, #0x44, lsl #16
    movk w9, #0x27, lsl #16
    ldr w9, [x9]
    ldr w10, [x8]
    cmp w10, #1
    b.ne hq_00408154
    ldr w8, [x8, #4]
    cmp w8, #0x37
    b.ne hq_00408154
    sub w8, w9, #1
    cmp w8, #3
    b.hs hq_00408140
hq_00408138:
    mov w8, #1
    b hq_00408158
hq_00408140:
    mov w8, wzr
    cbz x0, hq_00408158
    cbnz w9, hq_00408158
    tst x0, #3
    b.eq hq_00408160
hq_00408154:
    mov w8, wzr
hq_00408158:
    mov w0, w8
    ret
hq_00408160:
    mov x8, xzr
    add x9, x2, #0x24c
    add x10, x0, #0x258
hq_0040816c:
    ldrb w11, [x9, x8]
    ldrb w12, [x10, x8]
    cmp w11, w12
    b.ne hq_00408154
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_0040816c
    ldr w8, [x0, #0x2e0]
    cbnz w8, hq_00408154
    ldr w8, [x0, #0x2e4]
    cbnz w8, hq_00408154
    mov w8, #0xe608
    movk w8, #0x21, lsl #16
    ldr w8, [x8]
    cmp w8, #1
    b.ne hq_00408154
    ldr w8, [x0, #0x154]
    cmp w8, #0x1c
    b.ne hq_004081d8
    ldr w8, [x1, #0x64]
    cmp w8, #0x1c
    b.ne hq_004081d8
    mov w8, #0x3f94
    movk w8, #0x17, lsl #16
    ldr w8, [x8]
    cmp w8, #0x1c
    b.eq hq_00408138
hq_004081d8:
    mov w3, #0x9cc0
    mov w9, #0x5248
    movk w3, #0x40, lsl #16
    movk w9, #0x3144, lsl #16
    add x8, x3, #0x160
    ldar w8, [x8]
    cmp w8, w9
    b.ne hq_00408154
    ldr x8, [x3, #0x140]
    cmp x8, x0
    b.ne hq_00408154
    ldr x8, [x3, #0x150]
    cmp x8, x1
    b.ne hq_00408154
    mov w8, #0x6f00
    ldr x9, [x3, #0x148]
    movk w8, #0x41, lsl #16
    ldr x10, [x8, #8]
    cmp x9, x10
    b.ne hq_00408154
    ldr x9, [x3, #0x170]
    ldr x8, [x8, #0x48]
    cmp x9, x8
    b.ne hq_00408154
    mov w1, #0x6f00
    mov w2, wzr
    movk w1, #0x41, lsl #16
    br x3
hq_00408248:
    stp x30, x21, [sp, #-0x20]!
    stp x20, x19, [sp, #0x10]
    mov w9, #0x3400
    mov w8, #0xabdc
    movk w9, #0x44, lsl #16
    movk w8, #0x27, lsl #16
    ldr w8, [x8]
    ldr w10, [x9]
    cmp w10, #1
    b.ne hq_00408324
    ldr w9, [x9, #4]
    cmp w9, #0x37
    b.ne hq_00408324
    sub w9, w8, #1
    cmp w9, #3
    b.lo hq_004082e0
    mov x19, x0
    mov w0, wzr
    cbz x19, hq_00408328
    cbnz w8, hq_00408328
    mov w21, #0x9e20
    mov w1, #0x6f00
    mov w20, #0x6f00
    movk w21, #0x40, lsl #16
    mov x0, x19
    movk w1, #0x41, lsl #16
    sub x8, x21, #0x220
    mov w2, #0x1c
    movk w20, #0x41, lsl #16
    blr x8
    cbnz w0, hq_004082e0
    mov w1, #0x6f00
    sub x8, x21, #0x160
    mov x0, x19
    movk w1, #0x41, lsl #16
    mov w2, wzr
    blr x8
    cbz w0, hq_004082e8
hq_004082e0:
    mov w0, #1
    b hq_00408328
hq_004082e8:
    ldar w9, [x21]
    mov w8, #0x5248
    movk w8, #0x3144, lsl #16
    cmp w9, w8
    b.ne hq_00408324
    ldr w9, [x20]
    cbnz w9, hq_00408324
    ldr w9, [x20, #4]
    cbnz w9, hq_00408324
    ldr w9, [x20, #0x20]
    cbnz w9, hq_00408324
    ldr w9, [x20, #0x40]
    cbnz w9, hq_00408324
    ldr w9, [x20, #0x44]
    cbz w9, hq_00408334
hq_00408324:
    mov w0, wzr
hq_00408328:
    ldp x20, x19, [sp, #0x10]
    ldp x30, x21, [sp], #0x20
    ret
hq_00408334:
    ldr x9, [x20, #8]
    ldr x10, [x20, #0x30]
    mov w0, wzr
    cbz x9, hq_00408328
    tbnz w9, #0, hq_00408328
    ldur x11, [x21, #-0x20]
    cmp x11, x19
    b.ne hq_00408324
    ldur x11, [x21, #-0x18]
    cmp x11, x9
    b.ne hq_00408324
    ldur x11, [x21, #-0x10]
    cmp x11, x10
    b.ne hq_00408324
    ldur x11, [x21, #-8]
    add x12, x19, #0x258
    cmp x11, x12
    b.ne hq_00408324
    ldr x11, [x21, #0x10]
    ldr x12, [x20, #0x48]
    cmp x11, x12
    b.ne hq_00408324
    ldr w11, [x21, #4]
    ldr w12, [x19, #0x28c]
    cmp w11, w12
    b.ne hq_00408324
    ldr x11, [x20, #0x10]
    cmp x11, x19
    b.ne hq_00408324
    ldr x11, [x20, #0x18]
    eor x11, x11, x19
    cmn x11, #1
    b.ne hq_00408324
    ldr w11, [x19, #0x2e0]
    cbnz w11, hq_00408324
    ldr w11, [x19, #0x2e4]
    cbnz w11, hq_00408324
    mov w11, #0xe608
    movk w11, #0x21, lsl #16
    ldr w11, [x11]
    cmp w11, #1
    b.ne hq_00408324
    ldr w11, [x19, #0x154]
    cmp w11, #0x37
    b.ne hq_00408324
    mov w11, #0x3f94
    mov w0, wzr
    movk w11, #0x17, lsl #16
    ldr w11, [x11]
    cmp w11, #0x37
    b.ne hq_00408328
    cbz x10, hq_00408328
    ldr w10, [x10, #0x64]
    cmp w10, #0x37
    b.ne hq_00408324
    ldar w10, [x21]
    cmp w10, w8
    b.ne hq_00408324
    ldr x8, [x20, #8]
    cmp x8, x9
    cset w0, eq
    b hq_00408328
hq_0040842c:
    b hq_00401450
    stp x22, x21, [sp, #0x10]
    stp x20, x19, [sp, #0x20]
    mov x20, x0
    mov w0, wzr
    cbz x20, hq_00408464
    mov x21, x1
    cbz x1, hq_00408464
    orr w8, w21, w20
    and x8, x8, #3
    cbnz x8, hq_00408464
    ldr w8, [x20, #0x90]
    cbz w8, hq_00408474
hq_00408460:
    mov w0, wzr
hq_00408464:
    ldp x20, x19, [sp, #0x20]
    ldp x22, x21, [sp, #0x10]
    ldp x30, x23, [sp], #0x30
    ret
hq_00408474:
    ldr w0, [x20, #0xff0]
    ldr w23, [x21, #0x38]
    mov x19, x3
    mov x22, x2
    mov w1, w23
    bl hq_004084dc
    cbz w0, hq_00408464
    ldr w8, [x21, #0x1c]
    add w9, w23, #0xf
    cmp w8, w9
    b.ne hq_00408460
    ldr w8, [x21, #0x48]
    cbnz w8, hq_00408460
    ldr w8, [x21, #0x6c]
    cbnz w8, hq_00408460
    add x0, x20, #0x24c
    bl hq_00408520
    cbz w0, hq_00408464
    mov x0, x22
    mov x1, x21
    mov x2, x20
    mov x3, x19
    bl hq_004085d0
    cmp w0, #0
    cset w0, ne
    b hq_00408464
hq_004084dc:
    cmp w1, #2
    b.eq hq_00408510
    cmp w1, #1
    b.ne hq_00408508
    sub w8, w0, #1
    cmp w8, #5
    b.hs hq_00408508
    nop
    adr x9, hq_00409a1c
    ldr w0, [x9, w8, uxtw #2]
    ret
hq_00408508:
    mov w0, wzr
    ret
hq_00408510:
    cmp w0, #2
    ccmp w0, #4, #4, ne
    cset w0, eq
    ret
hq_00408520:
    ldr w8, [x0, #0x34]
    sub w9, w8, #0x12
    cmn w9, #2
    b.lo hq_004085c8
    ldr w9, [x0]
    mov w10, #0x1770
    cmp w9, w10
    b.ne hq_004085c8
    ldr w9, [x0, #4]
    mov w10, #0x176a
    cmp w9, w10
    b.ne hq_004085c8
    ldrb w9, [x0, #0x13]
    cmp w9, #5
    b.ne hq_004085c8
    ldr w9, [x0, #0x38]
    cmp w9, #5
    b.ne hq_004085c8
    sub sp, sp, #0x60
    str x30, [sp, #0x50]
    mov x9, xzr
    add x10, sp, #0xc
hq_00408578:
    ldrb w11, [x0, x9]
    strb w11, [x10, x9]
    add x9, x9, #1
    cmp x9, #0x44
    b.ne hq_00408578
    and w8, w8, #1
    add x0, sp, #0xc
    mov w1, #0x3f
    str w8, [sp, #0x40]
    mov w8, #0x4c00
    movk w8, #0x44, lsl #16
    blr x8
    sub w8, w0, #1
    cmp w0, #0x21
    ldr x30, [sp, #0x50]
    eor w9, w0, w8
    ccmp w9, w8, #0, lo
    cset w0, hi
    add sp, sp, #0x60
    ret
hq_004085c8:
    mov w0, wzr
    ret
hq_004085d0:
    mov w8, #0x3400
    mov w9, #0xabdc
    movk w8, #0x44, lsl #16
    movk w9, #0x27, lsl #16
    ldr w9, [x9]
    ldr w10, [x8]
    cmp w10, #1
    b.ne hq_00408634
    ldr w8, [x8, #4]
    cmp w8, #0x37
    b.ne hq_00408634
    sub w8, w9, #1
    cmp w8, #3
    b.hs hq_00408610
hq_00408608:
    mov w8, #1
    b hq_00408638
hq_00408610:
    mov w8, wzr
    cbz x0, hq_00408638
    mov w10, #0x4260
    movk w10, #0x41, lsl #16
    cmp x3, x10
    b.ne hq_00408638
    cbnz w9, hq_00408638
    tst x0, #3
    b.eq hq_00408640
hq_00408634:
    mov w8, wzr
hq_00408638:
    mov w0, w8
    ret
hq_00408640:
    mov x8, xzr
    add x9, x2, #0x24c
    add x10, x0, #0x258
hq_0040864c:
    ldrb w11, [x9, x8]
    ldrb w12, [x10, x8]
    cmp w11, w12
    b.ne hq_00408634
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_0040864c
    ldr w8, [x0, #0x2e0]
    cbnz w8, hq_00408634
    ldr w8, [x0, #0x2e4]
    cbnz w8, hq_00408634
    mov w8, #0xe608
    movk w8, #0x21, lsl #16
    ldr w8, [x8]
    cmp w8, #1
    b.ne hq_00408634
    ldr w8, [x0, #0x154]
    cmp w8, #0x1c
    b.ne hq_004086b8
    ldr w8, [x1, #0x64]
    cmp w8, #0x1c
    b.ne hq_004086b8
    mov w8, #0x3f94
    movk w8, #0x17, lsl #16
    ldr w8, [x8]
    cmp w8, #0x1c
    b.eq hq_00408608
hq_004086b8:
    mov w3, #0x9cc0
    mov w9, #0x5248
    movk w3, #0x40, lsl #16
    movk w9, #0x3144, lsl #16
    add x8, x3, #0x160
    ldar w8, [x8]
    cmp w8, w9
    b.ne hq_00408634
    ldr x8, [x3, #0x140]
    cmp x8, x0
    b.ne hq_00408634
    ldr x8, [x3, #0x150]
    cmp x8, x1
    b.ne hq_00408634
    mov w8, #0x6f00
    ldr x9, [x3, #0x170]
    movk w8, #0x41, lsl #16
    ldr x10, [x8, #0x48]
    cmp x9, x10
    b.ne hq_00408634
    ldr x9, [x3, #0x148]
    ldr x8, [x8, #8]
    cmp x9, x8
    b.ne hq_00408634
    mov w1, #0x6f00
    mov w2, wzr
    movk w1, #0x41, lsl #16
    br x3
hq_00408728:
    cbz x0, hq_00408784
    str x30, [sp, #-0x20]!
    stp x20, x19, [sp, #0x10]
    mov w9, #0x3400
    mov w8, #0xabdc
    movk w9, #0x44, lsl #16
    movk w8, #0x27, lsl #16
    ldr w8, [x8]
    ldr w10, [x9]
    cmp w10, #1
    b.ne hq_00408778
    ldr w9, [x9, #4]
    cmp w9, #0x37
    b.ne hq_00408778
    sub w9, w8, #1
    cmp w9, #3
    b.hs hq_00408774
hq_0040876c:
    mov w0, #1
    b hq_0040877c
hq_00408774:
    cbz w8, hq_00408788
hq_00408778:
    mov w0, wzr
hq_0040877c:
    ldp x20, x19, [sp, #0x10]
    ldr x30, [sp], #0x20
hq_00408784:
    ret
hq_00408788:
    mov w20, #0x9c00
    mov w1, #0x6f00
    mov w2, #0x1c
    movk w20, #0x40, lsl #16
    movk w1, #0x41, lsl #16
    mov x19, x0
    blr x20
    cbnz w0, hq_0040876c
    mov w1, #0x6f00
    add x8, x20, #0xc0
    mov x0, x19
    movk w1, #0x41, lsl #16
    mov w2, wzr
    blr x8
    cmp w0, #0
    cset w0, ne
    b hq_0040877c
hq_004087cc:
    b hq_0040184c
    stp x30, x21, [sp, #0x10]
    stp x20, x19, [sp, #0x20]
    mov x19, x1
    mov x20, x0
    bl hq_00408728
    mov w21, w0
    bl hq_00409388
    cbz x20, hq_004087fc
    cbz x19, hq_004087fc
    tst x20, #3
    b.eq hq_0040880c
hq_004087fc:
    ldp x20, x19, [sp, #0x20]
    ldp x30, x21, [sp, #0x10]
    add sp, sp, #0x30
    ret
hq_0040880c:
    tst x19, #3
    b.ne hq_004087fc
    cbz w21, hq_004087fc
    mov w9, #0x6f08
    movk w9, #0x41, lsl #16
    ldur w8, [x9, #-8]
    cbnz w8, hq_004087fc
    ldur w8, [x9, #-4]
    cbnz w8, hq_004087fc
    ldr x8, [x9]
    cbz x8, hq_004087fc
    tbnz w8, #0, hq_004087fc
    ldr x10, [x9, #8]
    cmp x10, x20
    b.ne hq_004087fc
    ldr x10, [x9, #0x10]
    eor x10, x10, x20
    cmn x10, #1
    b.ne hq_004087fc
    ldr w10, [x9, #0x1c]
    mov w11, #0x5332
    movk w11, #0x4549, lsl #16
    cmp w10, w11
    b.ne hq_004087fc
    ldr x10, [x9, #0x40]
    cmp x10, x19
    b.ne hq_004087fc
    ldr w10, [x9, #0x38]
    cmp w10, #1
    b.ne hq_004087fc
    ldr w10, [x9, #0x3c]
    cbnz w10, hq_004087fc
    ldr w1, [x9, #0x18]
    sub w10, w1, #3
    cmn w10, #2
    b.lo hq_004087fc
    mov w10, #0xb450
    ldr x9, [x9, #0x28]
    movk w10, #0x2d, lsl #16
    ldr x10, [x10]
    cbz x10, hq_004087fc
    add x10, x10, #0x198
    cmp x9, x10
    b.ne hq_004087fc
    ldr w10, [x9, #0x1c]
    add w11, w1, #0xf
    cmp w10, w11
    b.ne hq_004087fc
    ldr w10, [x9, #0x38]
    cmp w10, w1
    b.ne hq_004087fc
    ldr w10, [x9, #0x48]
    cbnz w10, hq_004087fc
    ldr w10, [x9, #0x6c]
    cbnz w10, hq_004087fc
    ldr w10, [x19, #0x90]
    cbnz w10, hq_004087fc
    ldr w0, [x19, #0xff0]
    stp x9, x8, [sp]
    bl hq_004084dc
    cbz w0, hq_004087fc
    mov x8, xzr
    add x21, x20, #0x258
    add x9, x19, #0x24c
hq_0040890c:
    ldrb w10, [x9, x8]
    ldrb w11, [x21, x8]
    cmp w10, w11
    b.ne hq_004087fc
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_0040890c
    mov x0, x21
    bl hq_00408520
    ldp x8, x9, [sp]
    mov w10, #0x6f08
    movk w10, #0x41, lsl #16
    cbz w0, hq_004087fc
    ldr x11, [x10]
    cmp x11, x9
    b.ne hq_004087fc
    ldr x10, [x10, #0x40]
    cmp x10, x19
    b.ne hq_004087fc
    mov w10, #0x9e00
    movk w10, #0x40, lsl #16
    str x20, [x10]
    str x9, [x10, #8]
    mov w9, #0x5248
    str x8, [x10, #0x10]
    movk w9, #0x3144, lsl #16
    str x21, [x10, #0x18]
    ldr w8, [x20, #0x28c]
    str w8, [x10, #0x24]
    orr x8, x10, #0x20
    str x19, [x10, #0x30]
    stlr w9, [x8]
    b hq_004087fc
hq_00408990:
    b hq_00401a10
    cbz x0, hq_00408acc
    add x10, x0, #0x2a4
    mov x9, x0
    cmp x10, x1
    b.ne hq_00408acc
    sub sp, sp, #0x20
    str x30, [sp, #0x10]
    mov w11, #0x9e20
    mov w10, #0x5248
    movk w11, #0x40, lsl #16
    movk w10, #0x3144, lsl #16
    ldr w12, [x11, #8]
    ldar w8, [x11]
    cmp w8, w10
    b.ne hq_00408ac0
    ldur x14, [x11, #-0x20]
    cmp x14, x9
    b.ne hq_00408ac0
    ldur x8, [x11, #-8]
    add x0, x9, #0x258
    cmp x8, x0
    b.ne hq_00408ac0
    ldr w8, [x11, #4]
    ldr w10, [x9, #0x28c]
    cmp w8, w10
    b.ne hq_00408ac0
    mov w15, #0x6f08
    mov w8, wzr
    movk w15, #0x41, lsl #16
    ldr x13, [x15]
    ldr x10, [x15, #0x28]
    cbz x13, hq_00408ac4
    tbnz w13, #0, hq_00408ac4
    ldur w8, [x15, #-8]
    cbnz w8, hq_00408ac0
    ldur w8, [x15, #-4]
    cbnz w8, hq_00408ac0
    ldr x8, [x15, #8]
    cmp x8, x14
    b.ne hq_00408ac0
    ldr x8, [x15, #0x10]
    eor x8, x8, x14
    cmn x8, #1
    b.ne hq_00408ac0
    ldr w8, [x15, #0x1c]
    mov w14, #0x5332
    movk w14, #0x4549, lsl #16
    cmp w8, w14
    b.ne hq_00408ac0
    ldr w8, [x15, #0x38]
    cmp w8, #1
    b.ne hq_00408ac0
    str w12, [sp, #0xc]
    mov w8, #0x6f08
    str x9, [sp, #0x18]
    movk w8, #0x41, lsl #16
    ldr w9, [x15, #0x3c]
    cbnz w9, hq_00408ac0
    ldur x11, [x11, #-0x18]
    mov w9, #0x9e20
    str x13, [sp]
    movk w9, #0x40, lsl #16
    cmp x11, x13
    b.ne hq_00408ac0
    ldur x11, [x9, #-0x10]
    cmp x11, x10
    b.ne hq_00408ac0
    ldr x9, [x9, #0x10]
    ldr x11, [x8, #0x40]
    cmp x9, x11
    b.ne hq_00408ac0
    ldr w9, [x8, #0x18]
    sub w8, w9, #3
    cmn w8, #2
    b.hs hq_00408ad4
hq_00408ac0:
    mov w8, wzr
hq_00408ac4:
    ldr x30, [sp, #0x10]
    add sp, sp, #0x20
hq_00408acc:
    mov w0, w8
    ret
hq_00408ad4:
    mov w8, #0xb450
    movk w8, #0x2d, lsl #16
    ldr x11, [x8]
    mov w8, wzr
    cbz x11, hq_00408ac4
    add x11, x11, #0x198
    cmp x10, x11
    b.ne hq_00408ac4
    ldr w8, [x10, #0x1c]
    add w11, w9, #0xf
    cmp w8, w11
    b.ne hq_00408ac0
    ldr w8, [x10, #0x38]
    cmp w8, w9
    b.ne hq_00408ac0
    ldr w8, [x10, #0x48]
    cbnz w8, hq_00408ac0
    ldr w8, [x10, #0x60]
    mov w9, #0x1770
    cmp w8, w9
    b.ne hq_00408ac0
    ldr w8, [x10, #0x6c]
    cbnz w8, hq_00408ac0
    bl hq_00408520
    cbz w0, hq_00408ac0
    ldr x0, [sp, #0x18]
    bl hq_00408728
    cbz w0, hq_00408ac0
    mov w8, #0x9e20
    movk w8, #0x40, lsl #16
    ldr w9, [x8, #8]
    ldr w8, [sp, #0xc]
    cmp w9, w8
    b.ne hq_00408ac0
    mov w8, #0x9e20
    movk w8, #0x40, lsl #16
    ldar w9, [x8]
    mov w8, #0x5248
    movk w8, #0x3144, lsl #16
    cmp w9, w8
    b.ne hq_00408ac0
    mov w8, #0x6f08
    movk w8, #0x41, lsl #16
    ldr x9, [x8]
    ldr x8, [sp]
    cmp x9, x8
    cset w8, eq
    b hq_00408ac4
hq_00408b94:
    b hq_00401c2c
    mov w8, #0x9e30
    movk w8, #0x40, lsl #16
    ldr x8, [x8]
    cmp x8, x1
    b.ne hq_00408bb4
    add x1, x0, #0x2a4
    b hq_00408990
hq_00408bb4:
    mov w0, wzr
    ret
.org 0xbc0
hq_00408bc0:
    cbnz w0, hq_00408be4
    ldr x2, [sp]
    ldr x3, [sp, #8]
    str x1, [sp, #-0x10]!
    mov x0, x19
    mov x1, x20
    bl hq_0040842c
    ldr x1, [sp], #0x10
    b hq_004165c8
hq_00408be4:
    mov w0, #1
    b hq_004165c8
.org 0xbf0
hq_00408bf0:
    sub sp, sp, #0xb0
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    mrs x9, nzcv
    stp x18, x9, [sp, #0x90]
    mov x0, x19
    mov x1, x22
    bl hq_004087cc
    ldp x18, x9, [sp, #0x90]
    msr nzcv, x9
    ldp x16, x17, [sp, #0x80]
    ldp x14, x15, [sp, #0x70]
    ldp x12, x13, [sp, #0x60]
    ldp x10, x11, [sp, #0x50]
    ldp x8, x9, [sp, #0x40]
    ldp x6, x7, [sp, #0x30]
    ldp x4, x5, [sp, #0x20]
    ldp x2, x3, [sp, #0x10]
    ldp x0, x1, [sp]
    add sp, sp, #0xb0
    ldr x30, [sp, #0x20]
    b hq_004143cc
.org 0xc70
    str x1, [sp, #-0x10]!
    mov x0, x21
    mov x1, x19
    bl hq_00408990
    ldr x1, [sp], #0x10
    cbz w0, hq_00408c8c
    b hq_004150f8
hq_00408c8c:
    b hq_00415144
hq_00408c90:
    str x1, [sp, #-0x10]!
    mov x0, x21
    mov x1, x20
    bl hq_00408b94
    ldr x1, [sp], #0x10
    cbz w0, hq_00408cac
    b hq_004189cc
hq_00408cac:
    b hq_00418aa0
hq_00408cb0:
    sub w9, w8, #2
    cmp w3, w9
    b.eq hq_0041893c
    cmp w8, #3
    b.ne hq_00418a9c
    cmp w3, #5
    b.eq hq_0041893c
    b hq_00418a9c
.org 0xd00
hq_00408d00:
    sub w10, w9, #1
    cmp w10, #1
    add w10, w9, #2
    csel w9, w10, w9, ls
    cmp w9, #5
    mov w10, #3
    csel w9, w10, w9, eq
    cmp w9, #3
    ret
.org 0x1000

.section .hq_support_40000,"ax"
/* File 0x40000..0x42000; RAM 0x400000. */
.org 0x0
hq_00400000:
    mov w8, wzr
    cbz x0, hq_0040011c
    and x9, x0, #3
    cbnz x9, hq_0040011c
    ldr w9, [x0, #0x34]
    sub w8, w9, #0x12
    cmn w8, #2
    b.lo hq_00400118
    ldrb w8, [x0]
    ldrb w10, [x0, #1]
    ldrb w11, [x0, #2]
    ldrb w12, [x0, #3]
    ldrb w13, [x0, #4]
    ldrb w14, [x0, #5]
    orr w8, w8, w10, lsl #8
    orr w10, w13, w14, lsl #8
    ldrb w13, [x0, #6]
    orr w11, w8, w11, lsl #16
    orr w10, w10, w13, lsl #16
    ldrb w13, [x0, #7]
    ldrb w8, [x0, #0x3c]
    orr w11, w11, w12, lsl #24
    orr w10, w10, w13, lsl #24
    cbnz w8, hq_00400078
    mov w12, #0x1770
    cmp w11, w12
    b.ne hq_00400078
    mov w12, #0x176a
    cmp w10, w12
    b.eq hq_00400098
hq_00400078:
    cmp w8, #1
    mov w8, wzr
    b.ne hq_0040011c
    mov w12, #0x1388
    cmp w11, w12
    b.ne hq_0040011c
    cmp w10, w12
    b.ne hq_0040011c
hq_00400098:
    ldrb w8, [x0, #0x13]
    cmp w8, #3
    b.ne hq_00400118
    ldr w8, [x0, #0x38]
    cmp w8, #5
    b.ne hq_00400118
    sub sp, sp, #0x60
    str x30, [sp, #0x50]
    mov x8, xzr
    add x10, sp, #0xc
hq_004000c0:
    ldrb w11, [x0, x8]
    strb w11, [x10, x8]
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_004000c0
    mov w8, #5
    and w9, w9, #1
    add x0, sp, #0xc
    strb w8, [sp, #0x1f]
    mov w8, #0x4c00
    mov w1, #0x3f
    movk w8, #0x44, lsl #16
    str w9, [sp, #0x40]
    blr x8
    sub w8, w0, #1
    cmp w0, #0x21
    ldr x30, [sp, #0x50]
    eor w9, w0, w8
    ccmp w9, w8, #0, lo
    cset w8, hi
    add sp, sp, #0x60
    b hq_0040011c
hq_00400118:
    mov w8, wzr
hq_0040011c:
    mov w0, w8
    ret
hq_00400124:
    tst x0, #3
    b.eq hq_00400134
    mov w8, wzr
    b hq_00400160
hq_00400134:
    sub sp, sp, #0x40
    str x30, [sp, #0x30]
    mov w9, #0x6f00
    movk w9, #0x41, lsl #16
    ldr w8, [x9]
    cbnz w8, hq_00400154
    ldr w8, [x9, #4]
    cbz w8, hq_00400168
hq_00400154:
    mov w8, wzr
hq_00400158:
    ldr x30, [sp, #0x30]
    add sp, sp, #0x40
hq_00400160:
    mov w0, w8
    ret
hq_00400168:
    ldr x10, [x9, #8]
    cbz x10, hq_00400158
    tbnz w10, #0, hq_00400158
    ldr x8, [x9, #0x10]
    cmp x8, x0
    b.ne hq_00400154
    ldr x8, [x9, #0x18]
    eor x8, x8, x0
    cmn x8, #1
    b.ne hq_00400154
    ldr w8, [x9, #0x24]
    mov w11, #0x5332
    movk w11, #0x4549, lsl #16
    cmp w8, w11
    b.ne hq_00400154
    ldr w11, [x9, #0x20]
    cmp w11, #2
    b.hi hq_00400154
    mov w8, #0xb450
    ldr x9, [x9, #0x30]
    movk w8, #0x2d, lsl #16
    ldr x12, [x8]
    mov w8, wzr
    cbz x12, hq_00400158
    add x12, x12, #0x198
    cmp x9, x12
    b.ne hq_00400158
    and x12, x9, #3
    cbnz x12, hq_00400158
    ldr w8, [x9, #0x1c]
    orr w12, w11, #0xc
    cmp w8, w12
    b.ne hq_00400154
    ldr w8, [x9, #0x38]
    cmp w8, w11
    b.ne hq_00400154
    str w11, [sp, #0x3c]
    stp x1, x10, [sp, #0x10]
    stp x2, x3, [sp, #0x20]
    ldr w8, [x9, #0x48]
    cbnz w8, hq_00400154
    add x1, x0, #0x258
    mov x0, x9
    str x9, [sp, #8]
    bl hq_004004b0
    cbz w0, hq_00400154
    ldr x8, [sp, #8]
    ldr w8, [x8, #0x6c]
    cbnz w8, hq_00400154
    ldr x8, [sp, #8]
    ldr w8, [x8, #0x70]
    cmp w8, #1
    b.ne hq_00400154
    ldp x9, x8, [sp, #0x10]
    str x8, [x9]
    ldp x8, x10, [sp, #0x20]
    ldr x9, [sp, #8]
    str x9, [x8]
    ldr w9, [sp, #0x3c]
    mov w8, #1
    str w9, [x10]
    b hq_00400158
hq_00400260:
    mov w8, wzr
    cbz x1, hq_004002a8
    cbz x2, hq_004002a8
    tst x0, #3
    b.eq hq_0040027c
    mov w8, wzr
    b hq_004002a8
hq_0040027c:
    sub sp, sp, #0x30
    str x30, [sp, #0x20]
    mov w10, #0x6f00
    movk w10, #0x41, lsl #16
    ldr w8, [x10]
    cbnz w8, hq_0040029c
    ldr w8, [x10, #4]
    cbz w8, hq_004002b0
hq_0040029c:
    mov w8, wzr
hq_004002a0:
    ldr x30, [sp, #0x20]
    add sp, sp, #0x30
hq_004002a8:
    mov w0, w8
    ret
hq_004002b0:
    ldr x9, [x10, #8]
    cbz x9, hq_004002a0
    tbnz w9, #0, hq_004002a0
    ldr x8, [x10, #0x10]
    cmp x8, x0
    b.ne hq_0040029c
    ldr x8, [x10, #0x18]
    eor x8, x8, x0
    cmn x8, #1
    b.ne hq_0040029c
    ldr w8, [x10, #0x20]
    cbnz w8, hq_0040029c
    ldr w8, [x10, #0x24]
    mov w11, #0x5332
    movk w11, #0x4549, lsl #16
    cmp w8, w11
    b.ne hq_0040029c
    ldr w8, [x10, #0x44]
    cbnz w8, hq_0040029c
    mov w8, #0xb450
    ldr x10, [x10, #0x30]
    movk w8, #0x2d, lsl #16
    ldr x11, [x8]
    mov w8, wzr
    cbz x11, hq_004002a0
    add x11, x11, #0x198
    cmp x10, x11
    b.ne hq_004002a0
    and x11, x10, #3
    cbnz x11, hq_004002a0
    stp x9, x1, [sp, #0x10]
    str x2, [sp, #0x28]
    ldr w8, [x10, #0x1c]
    cmp w8, #0xf
    b.ne hq_0040029c
    str x10, [sp, #8]
    ldr w8, [x10, #0x38]
    cbnz w8, hq_0040029c
    ldr x8, [sp, #8]
    ldr w8, [x8, #0x48]
    cbnz w8, hq_0040029c
    add x1, x0, #0x258
    ldr x0, [sp, #8]
    bl hq_004004b0
    cbz w0, hq_0040029c
    ldr x8, [sp, #8]
    ldr w8, [x8, #0x6c]
    cbnz w8, hq_0040029c
    ldr x8, [sp, #8]
    ldr w8, [x8, #0x70]
    cmp w8, #1
    b.ne hq_0040029c
    ldp x9, x8, [sp, #0x10]
    ldr x10, [sp, #0x28]
    str x9, [x8]
    ldr x9, [sp, #8]
    mov w8, #1
    str x9, [x10]
    b hq_004002a0
hq_0040039c:
    tst x0, #3
    b.ne hq_004004a4
    ldr w9, [x0, #0x34]
    sub w8, w9, #0x12
    cmn w8, #2
    b.lo hq_004004a4
    ldrb w8, [x0]
    ldrb w10, [x0, #1]
    ldrb w11, [x0, #2]
    ldrb w12, [x0, #3]
    ldrb w13, [x0, #4]
    ldrb w14, [x0, #5]
    orr w8, w8, w10, lsl #8
    orr w10, w13, w14, lsl #8
    ldrb w13, [x0, #6]
    orr w11, w8, w11, lsl #16
    orr w10, w10, w13, lsl #16
    ldrb w13, [x0, #7]
    ldrb w8, [x0, #0x3c]
    orr w11, w11, w12, lsl #24
    orr w10, w10, w13, lsl #24
    cbnz w8, hq_0040040c
    mov w12, #0x1770
    cmp w11, w12
    b.ne hq_0040040c
    mov w12, #0x176a
    cmp w10, w12
    b.eq hq_0040042c
hq_0040040c:
    cmp w8, #1
    mov w8, wzr
    b.ne hq_004004a8
    mov w12, #0x1388
    cmp w11, w12
    b.ne hq_004004a8
    cmp w10, w12
    b.ne hq_004004a8
hq_0040042c:
    ldrb w8, [x0, #0x13]
    cmp w8, #5
    b.ne hq_004004a4
    ldr w8, [x0, #0x38]
    cmp w8, #5
    b.ne hq_004004a4
    sub sp, sp, #0x60
    str x30, [sp, #0x50]
    mov x8, xzr
    add x10, sp, #0xc
hq_00400454:
    ldrb w11, [x0, x8]
    strb w11, [x10, x8]
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_00400454
    and w8, w9, #1
    add x0, sp, #0xc
    mov w1, #0x3f
    str w8, [sp, #0x40]
    mov w8, #0x4c00
    movk w8, #0x44, lsl #16
    blr x8
    sub w8, w0, #1
    cmp w0, #0x21
    ldr x30, [sp, #0x50]
    eor w9, w0, w8
    ccmp w9, w8, #0, lo
    cset w8, hi
    add sp, sp, #0x60
    b hq_004004a8
hq_004004a4:
    mov w8, wzr
hq_004004a8:
    mov w0, w8
    ret
hq_004004b0:
    cbz x1, hq_00400580
    ldrb w8, [x1]
    ldrb w9, [x1, #1]
    ldrb w10, [x1, #2]
    ldrb w11, [x1, #3]
    ldrb w12, [x1, #4]
    ldrb w13, [x1, #5]
    orr w8, w8, w9, lsl #8
    orr w9, w12, w13, lsl #8
    ldrb w12, [x1, #6]
    orr w10, w8, w10, lsl #16
    orr w9, w9, w12, lsl #16
    ldrb w12, [x1, #7]
    ldrb w8, [x1, #0x3c]
    orr w10, w10, w11, lsl #24
    orr w9, w9, w12, lsl #24
    cbnz w8, hq_00400588
    mov w11, #0x1770
    cmp w10, w11
    mov w11, #0x176a
    ccmp w9, w11, #0, eq
    b.ne hq_00400588
    mov w8, #1
    cbz x0, hq_004005b0
hq_00400510:
    ldrb w9, [x0, #4]
    ldrb w10, [x0, #5]
    ldrb w11, [x0, #6]
    ldrb w12, [x0, #7]
    ldrb w13, [x0, #0x28]
    ldrb w14, [x0, #0x29]
    orr w9, w9, w10, lsl #8
    ldrb w15, [x0, #0x2a]
    ldrb w16, [x0, #0x2b]
    orr w10, w13, w14, lsl #8
    ldrb w17, [x0, #0x60]
    ldrb w1, [x0, #0x61]
    orr w11, w9, w11, lsl #16
    ldrb w2, [x0, #0x62]
    ldrb w14, [x0, #0x63]
    orr w17, w17, w1, lsl #8
    orr w15, w10, w15, lsl #16
    orr w10, w11, w12, lsl #24
    orr w13, w17, w2, lsl #16
    orr w11, w15, w16, lsl #24
    orr w9, w13, w14, lsl #24
    mov w13, #0x1770
    cmp w9, w13
    b.ne hq_004005b8
    cbnz w10, hq_004005b8
    cbnz w11, hq_004005b8
    mov w9, #1
    b hq_004005d0
hq_00400580:
    mov w8, wzr
    b hq_004005d8
hq_00400588:
    cmp w8, #1
    mov w8, wzr
    b.ne hq_004005d8
    mov w11, #0x1388
    cmp w10, w11
    b.ne hq_004005d8
    cmp w9, w11
    b.ne hq_004005d8
    mov w8, #2
    cbnz x0, hq_00400510
hq_004005b0:
    mov w9, wzr
    b hq_004005d0
hq_004005b8:
    cmp w11, #1
    ccmp w10, #1, #0, eq
    mov w10, #0x1388
    ccmp w9, w10, #0, eq
    mov w9, #2
    csel w9, w9, wzr, eq
hq_004005d0:
    cmp w8, w9
    cset w8, eq
hq_004005d8:
    mov w0, w8
    ret
hq_004005e0:
    mov w8, #0x9e28
    movk w8, #0x40, lsl #16
    sub x9, x8, #8
    stlr wzr, [x9]
hq_004005f0:
    ldaxr w9, [x8]
    add w9, w9, #1
    stlxr w10, w9, [x8]
    cbnz w10, hq_004005f0
    ret
hq_00400604:
    stp x30, x21, [sp, #-0x20]!
    stp x20, x19, [sp, #0x10]
    mov x19, x0
    mov w0, wzr
    cbz x19, hq_00400638
    mov x20, x1
    cbz x1, hq_00400638
    orr w8, w20, w19
    and x8, x8, #3
    cbnz x8, hq_00400638
    ldr w8, [x19, #0x90]
    cbz w8, hq_00400644
hq_00400634:
    mov w0, wzr
hq_00400638:
    ldp x20, x19, [sp, #0x10]
    ldp x30, x21, [sp], #0x20
    ret
hq_00400644:
    ldr w9, [x19, #0xff0]
    ldr w8, [x20, #0x38]
    mov x21, x2
    and w10, w9, #0xfffffffd
    cmp w10, #1
    ccmp w9, #5, #4, ne
    b.ne hq_00400668
    cmp w8, #1
    b.eq hq_00400680
hq_00400668:
    cmp w9, #4
    mov w0, wzr
    ccmp w9, #2, #4, ne
    b.ne hq_00400638
    cmp w8, #2
    b.ne hq_00400638
hq_00400680:
    ldr w9, [x20, #0x1c]
    add w8, w8, #0xc
    cmp w9, w8
    b.ne hq_00400634
    ldr w8, [x20, #0x48]
    cbnz w8, hq_00400634
    ldr w8, [x20, #0x6c]
    cbnz w8, hq_00400634
    add x0, x19, #0x24c
    bl hq_00400000
    cbz w0, hq_00400638
    mov x0, x21
    mov x1, x20
    mov x2, x19
    bl hq_00401124
    cmp w0, #0
    cset w0, ne
    b hq_00400638
hq_004006c8:
    cbz x0, hq_00400854
    sub sp, sp, #0x40
    str x30, [sp, #0x10]
    stp x22, x21, [sp, #0x20]
    stp x20, x19, [sp, #0x30]
    ldrb w8, [x0, #0x26b]
    mov x19, x0
    cmp w8, #3
    b.ne hq_00400840
    mov x0, x19
    mov x20, x1
    bl hq_0040126c
    mov w21, w0
    bl hq_004005e0
    add x8, x19, #0x2a4
    mov w0, wzr
    cmp x8, x20
    b.ne hq_00400844
    cbz w21, hq_00400844
    ldrb w8, [x19, #0x258]
    ldrb w9, [x19, #0x259]
    ldrb w10, [x19, #0x25a]
    ldrb w11, [x19, #0x25b]
    ldrb w12, [x19, #0x25c]
    ldrb w13, [x19, #0x25d]
    orr w8, w8, w9, lsl #8
    orr w9, w12, w13, lsl #8
    ldrb w12, [x19, #0x25e]
    ldrb w13, [x19, #0x25f]
    orr w8, w8, w10, lsl #16
    ldrb w10, [x19, #0x294]
    orr w12, w9, w12, lsl #16
    orr w9, w8, w11, lsl #24
    orr w8, w12, w13, lsl #24
    cbnz w10, hq_0040076c
    mov w11, #0x1770
    cmp w9, w11
    b.ne hq_0040076c
    mov w11, #0x176a
    cmp w8, w11
    b.eq hq_0040078c
hq_0040076c:
    cmp w10, #1
    mov w0, wzr
    b.ne hq_00400844
    mov w10, #0x1388
    cmp w9, w10
    b.ne hq_00400844
    cmp w8, w10
    b.ne hq_00400844
hq_0040078c:
    ldrb w8, [x20]
    ldrb w9, [x20, #1]
    ldrb w10, [x20, #2]
    ldrb w11, [x20, #3]
    ldrb w12, [x19, #0x258]
    ldrb w13, [x19, #0x259]
    orr w8, w8, w9, lsl #8
    orr w9, w12, w13, lsl #8
    ldrb w12, [x19, #0x25a]
    orr w8, w8, w10, lsl #16
    ldrb w10, [x19, #0x25b]
    orr w9, w9, w12, lsl #16
    orr w8, w8, w11, lsl #24
    orr w9, w9, w10, lsl #24
    cmp w8, w9
    b.ne hq_00400840
    ldrb w8, [x20, #4]
    ldrb w9, [x20, #5]
    ldrb w10, [x20, #6]
    ldrb w11, [x20, #7]
    ldrb w12, [x19, #0x294]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w12
    b.ne hq_00400840
    add x1, sp, #0x18
    add x2, sp, #8
    add x3, sp, #4
    mov x0, x19
    bl hq_00400124
    cbz w0, hq_00400844
    mov w22, #0x6f48
    mov w0, wzr
    movk w22, #0x41, lsl #16
    ldr x21, [x22]
    cbz x21, hq_00400844
    and x8, x21, #3
    cbnz x8, hq_00400844
    ldr w8, [x21, #0xff0]
    ldr w9, [x21, #0x90]
    cbnz w9, hq_00400840
    ldr w9, [sp, #4]
    cbnz w9, hq_00400858
    cbz w8, hq_00400858
hq_00400840:
    mov w0, wzr
hq_00400844:
    ldp x20, x19, [sp, #0x30]
    ldr x30, [sp, #0x10]
    ldp x22, x21, [sp, #0x20]
    add sp, sp, #0x40
hq_00400854:
    ret
hq_00400858:
    cmp w9, #2
    b.eq hq_0040088c
    cmp w9, #1
    b.ne hq_0040089c
    cmp w8, #5
    mov w0, wzr
    b.hi hq_00400844
    mov w9, #1
    lsl w8, w9, w8
    mov w9, #0x2a
    tst w8, w9
    b.ne hq_0040089c
    b hq_00400844
hq_0040088c:
    cmp w8, #4
    b.eq hq_0040089c
    cmp w8, #2
    b.ne hq_00400840
hq_0040089c:
    mov x8, xzr
    add x20, x19, #0x258
    add x9, x21, #0x24c
hq_004008a8:
    ldrb w10, [x9, x8]
    ldrb w11, [x20, x8]
    cmp w10, w11
    b.ne hq_00400840
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_004008a8
    mov x0, x20
    bl hq_00400000
    cbz w0, hq_00400844
    ldur x8, [x22, #-0x40]
    ldr x9, [sp, #0x18]
    cmp x8, x9
    b.ne hq_00400840
    ldur w9, [x22, #-0x48]
    cbnz w9, hq_00400840
    ldur w9, [x22, #-0x44]
    cbnz w9, hq_00400840
    ldur x9, [x22, #-0x18]
    ldr x10, [sp, #8]
    cmp x9, x10
    b.ne hq_00400840
    ldr x10, [x22]
    cmp x10, x21
    b.ne hq_00400840
    mov w10, #0x9e00
    mov w0, #1
    movk w10, #0x40, lsl #16
    str x19, [x10]
    str x8, [x10, #8]
    str x9, [x10, #0x10]
    mov w9, #0x5248
    str x20, [x10, #0x18]
    movk w9, #0x3144, lsl #16
    ldr w8, [x19, #0x28c]
    str w8, [x10, #0x24]
    orr x8, x10, #0x20
    str x21, [x10, #0x30]
    stlr w9, [x8]
    b hq_00400844
hq_00400948:
    sub sp, sp, #0x50
    stp x30, x23, [sp, #0x20]
    stp x22, x21, [sp, #0x30]
    stp x20, x19, [sp, #0x40]
    mov x19, x0
    mov w0, wzr
    cbz x19, hq_00400b44
    add x8, x19, #0x2a4
    cmp x8, x1
    b.ne hq_00400b44
    ldrb w8, [x19, #0x258]
    ldrb w9, [x19, #0x259]
    ldrb w10, [x19, #0x25a]
    ldrb w11, [x19, #0x25b]
    ldrb w12, [x19, #0x25c]
    ldrb w13, [x19, #0x25d]
    orr w8, w8, w9, lsl #8
    orr w9, w12, w13, lsl #8
    ldrb w12, [x19, #0x25e]
    ldrb w13, [x19, #0x25f]
    orr w8, w8, w10, lsl #16
    ldrb w10, [x19, #0x294]
    orr w12, w9, w12, lsl #16
    orr w9, w8, w11, lsl #24
    orr w8, w12, w13, lsl #24
    cbnz w10, hq_004009c8
    mov w11, #0x1770
    cmp w9, w11
    b.ne hq_004009c8
    mov w11, #0x176a
    cmp w8, w11
    b.eq hq_004009e8
hq_004009c8:
    cmp w10, #1
    mov w0, wzr
    b.ne hq_00400b44
    mov w10, #0x1388
    cmp w9, w10
    b.ne hq_00400b44
    cmp w8, w10
    b.ne hq_00400b44
hq_004009e8:
    ldrb w8, [x1]
    ldrb w9, [x1, #1]
    ldrb w10, [x1, #2]
    ldrb w11, [x1, #3]
    ldrb w12, [x19, #0x258]
    ldrb w13, [x19, #0x259]
    orr w8, w8, w9, lsl #8
    orr w9, w12, w13, lsl #8
    ldrb w12, [x19, #0x25a]
    orr w8, w8, w10, lsl #16
    ldrb w10, [x19, #0x25b]
    orr w9, w9, w12, lsl #16
    orr w8, w8, w11, lsl #24
    orr w9, w9, w10, lsl #24
    cmp w8, w9
    b.ne hq_00400b40
    ldrb w8, [x1, #4]
    ldrb w9, [x1, #5]
    ldrb w10, [x1, #6]
    ldrb w11, [x1, #7]
    ldrb w12, [x19, #0x294]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w12
    b.ne hq_00400b40
    mov x0, x19
    bl hq_0040126c
    cbz w0, hq_00400b44
    mov w21, #0x9e20
    mov w22, #0x5248
    movk w21, #0x40, lsl #16
    movk w22, #0x3144, lsl #16
    ldr w23, [x21, #8]
    ldar w8, [x21]
    cmp w8, w22
    b.ne hq_00400b40
    ldur x8, [x21, #-0x20]
    cmp x8, x19
    b.ne hq_00400b40
    ldur x8, [x21, #-8]
    add x20, x19, #0x258
    cmp x8, x20
    b.ne hq_00400b40
    add x1, sp, #0x18
    add x2, sp, #0x10
    add x3, sp, #0xc
    mov x0, x19
    bl hq_00400124
    cbz w0, hq_00400b44
    ldur x8, [x21, #-0x18]
    ldr x9, [sp, #0x18]
    cmp x8, x9
    b.ne hq_00400b40
    ldur x8, [x21, #-0x10]
    ldr x9, [sp, #0x10]
    cmp x8, x9
    b.ne hq_00400b40
    ldr w8, [x21, #4]
    ldr w9, [x19, #0x28c]
    cmp w8, w9
    b.ne hq_00400b40
    mov w19, #0x6f08
    ldr x8, [x21, #0x10]
    movk w19, #0x41, lsl #16
    ldr x9, [x19, #0x40]
    cmp x8, x9
    b.ne hq_00400b40
    mov x0, x20
    bl hq_00400000
    cbz w0, hq_00400b44
    ldr w8, [x21, #8]
    cmp w8, w23
    b.ne hq_00400b40
    ldar w8, [x21]
    cmp w8, w22
    b.ne hq_00400b40
    ldr x8, [x19]
    ldr x9, [sp, #0x18]
    cmp x8, x9
    b.ne hq_00400b40
    ldr x8, [x19, #0x28]
    ldr x9, [sp, #0x10]
    cmp x8, x9
    cset w0, eq
    b hq_00400b44
hq_00400b40:
    mov w0, wzr
hq_00400b44:
    ldp x20, x19, [sp, #0x40]
    ldp x22, x21, [sp, #0x30]
    ldp x30, x23, [sp, #0x20]
    add sp, sp, #0x50
    ret
hq_00400b58:
    sub sp, sp, #0x40
    str x30, [sp, #0x10]
    stp x22, x21, [sp, #0x20]
    stp x20, x19, [sp, #0x30]
    mov x21, x0
    mov x0, x2
    mov x20, x2
    mov x19, x1
    bl hq_0040126c
    mov w22, w0
    bl hq_004005e0
    mov w0, wzr
    cbz x21, hq_00400cf4
    cbz x19, hq_00400cf4
    cbz x20, hq_00400cf4
    add x8, x20, #0x2a4
    cmp x8, x21
    b.ne hq_00400cf4
    add x8, x20, #0x258
    mov w0, wzr
    cmp x8, x19
    b.ne hq_00400cf4
    cbz w22, hq_00400cf4
    ldrb w8, [x19]
    ldrb w9, [x19, #1]
    ldrb w10, [x19, #2]
    ldrb w11, [x19, #3]
    ldrb w12, [x19, #4]
    ldrb w13, [x19, #5]
    orr w8, w8, w9, lsl #8
    orr w9, w12, w13, lsl #8
    ldrb w12, [x19, #6]
    ldrb w13, [x19, #7]
    orr w8, w8, w10, lsl #16
    ldrb w10, [x19, #0x3c]
    orr w12, w9, w12, lsl #16
    orr w9, w8, w11, lsl #24
    orr w8, w12, w13, lsl #24
    cbnz w10, hq_00400c0c
    mov w11, #0x1770
    cmp w9, w11
    b.ne hq_00400c0c
    mov w11, #0x176a
    cmp w8, w11
    b.eq hq_00400c2c
hq_00400c0c:
    cmp w10, #1
    mov w0, wzr
    b.ne hq_00400cf4
    mov w10, #0x1388
    cmp w9, w10
    b.ne hq_00400cf4
    cmp w8, w10
    b.ne hq_00400cf4
hq_00400c2c:
    ldrb w8, [x21]
    ldrb w9, [x21, #1]
    ldrb w10, [x21, #2]
    ldrb w11, [x21, #3]
    ldrb w12, [x19]
    ldrb w13, [x19, #1]
    orr w8, w8, w9, lsl #8
    orr w9, w12, w13, lsl #8
    ldrb w12, [x19, #2]
    orr w8, w8, w10, lsl #16
    ldrb w10, [x19, #3]
    orr w9, w9, w12, lsl #16
    orr w8, w8, w11, lsl #24
    orr w9, w9, w10, lsl #24
    cmp w8, w9
    b.ne hq_00400cf0
    ldrb w8, [x21, #4]
    ldrb w9, [x21, #5]
    ldrb w10, [x21, #6]
    ldrb w11, [x21, #7]
    ldrb w12, [x19, #0x3c]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w12
    b.ne hq_00400cf0
    add x1, sp, #0x18
    add x2, sp, #8
    mov x0, x20
    bl hq_00400260
    cbz w0, hq_00400cf4
    ldr x8, [sp, #8]
    ldr w9, [x8, #0x64]
    cmp w9, #0x1c
    b.eq hq_00400cc4
    ldr w8, [x8, #0x64]
    cmp w8, #0x37
    b.ne hq_00400cf0
hq_00400cc4:
    mov w22, #0x6f48
    mov w0, wzr
    movk w22, #0x41, lsl #16
    ldr x21, [x22]
    cbz x21, hq_00400cf4
    and x8, x21, #3
    cbnz x8, hq_00400cf4
    ldr w8, [x21, #0x90]
    cbnz w8, hq_00400cf0
    ldr w8, [x21, #0xff0]
    cbz w8, hq_00400d08
hq_00400cf0:
    mov w0, wzr
hq_00400cf4:
    ldp x20, x19, [sp, #0x30]
    ldr x30, [sp, #0x10]
    ldp x22, x21, [sp, #0x20]
    add sp, sp, #0x40
    ret
hq_00400d08:
    mov x8, xzr
    add x9, x21, #0x24c
hq_00400d10:
    ldrb w10, [x9, x8]
    ldrb w11, [x19, x8]
    cmp w10, w11
    b.ne hq_00400cf0
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_00400d10
    mov x0, x19
    bl hq_0040039c
    cbz w0, hq_00400cf4
    ldur x8, [x22, #-0x40]
    ldr x9, [sp, #0x18]
    cmp x8, x9
    b.ne hq_00400cf0
    ldur w8, [x22, #-0x48]
    cbnz w8, hq_00400cf0
    ldur w8, [x22, #-0x44]
    cbnz w8, hq_00400cf0
    ldr x8, [x22]
    cmp x8, x21
    b.ne hq_00400cf0
    ldur x8, [x22, #-0x18]
    ldr x9, [sp, #8]
    cmp x8, x9
    b.ne hq_00400cf0
    mov w9, #0x9e00
    mov w0, #1
    movk w9, #0x40, lsl #16
    str x20, [x9]
    ldr x10, [sp, #0x18]
    str x10, [x9, #8]
    orr x10, x9, #0x20
    str x8, [x9, #0x10]
    str x19, [x9, #0x18]
    ldr w8, [x19, #0x34]
    str w8, [x9, #0x24]
    mov w8, #0x5248
    movk w8, #0x3144, lsl #16
    str x21, [x9, #0x30]
    stlr w8, [x10]
    b hq_00400cf4
hq_00400db4:
    sub sp, sp, #0x50
    stp x30, x25, [sp, #0x10]
    stp x24, x23, [sp, #0x20]
    stp x22, x21, [sp, #0x30]
    stp x20, x19, [sp, #0x40]
    mov x20, x0
    mov w0, wzr
    cbz x20, hq_00400fcc
    cbz x1, hq_00400fcc
    mov x19, x2
    cbz x2, hq_00400fcc
    add x8, x20, #0x2a4
    cmp x8, x1
    b.ne hq_00400fcc
    add x8, x20, #0x258
    cmp x8, x19
    b.ne hq_00400fcc
    ldrb w8, [x19]
    ldrb w9, [x19, #1]
    ldrb w10, [x19, #2]
    ldrb w11, [x19, #3]
    ldrb w12, [x19, #4]
    ldrb w13, [x19, #5]
    orr w8, w8, w9, lsl #8
    orr w9, w12, w13, lsl #8
    ldrb w12, [x19, #6]
    ldrb w13, [x19, #7]
    orr w8, w8, w10, lsl #16
    ldrb w10, [x19, #0x3c]
    orr w12, w9, w12, lsl #16
    orr w9, w8, w11, lsl #24
    orr w8, w12, w13, lsl #24
    cbnz w10, hq_00400e50
    mov w11, #0x1770
    cmp w9, w11
    b.ne hq_00400e50
    mov w11, #0x176a
    cmp w8, w11
    b.eq hq_00400e70
hq_00400e50:
    cmp w10, #1
    mov w0, wzr
    b.ne hq_00400fcc
    mov w10, #0x1388
    cmp w9, w10
    b.ne hq_00400fcc
    cmp w8, w10
    b.ne hq_00400fcc
hq_00400e70:
    ldrb w8, [x1]
    ldrb w9, [x1, #1]
    ldrb w10, [x1, #2]
    ldrb w11, [x1, #3]
    ldrb w12, [x19]
    ldrb w13, [x19, #1]
    orr w8, w8, w9, lsl #8
    orr w9, w12, w13, lsl #8
    ldrb w12, [x19, #2]
    orr w8, w8, w10, lsl #16
    ldrb w10, [x19, #3]
    orr w9, w9, w12, lsl #16
    orr w8, w8, w11, lsl #24
    orr w9, w9, w10, lsl #24
    cmp w8, w9
    b.ne hq_00400fc8
    ldrb w8, [x1, #4]
    ldrb w9, [x1, #5]
    ldrb w10, [x1, #6]
    ldrb w11, [x1, #7]
    ldrb w12, [x19, #0x3c]
    orr w8, w8, w9, lsl #8
    orr w8, w8, w10, lsl #16
    orr w8, w8, w11, lsl #24
    cmp w8, w12
    b.ne hq_00400fc8
    mov x0, x20
    bl hq_0040126c
    cbz w0, hq_00400fcc
    mov w21, #0x9e00
    mov w23, #0x5248
    movk w21, #0x40, lsl #16
    movk w23, #0x3144, lsl #16
    orr x8, x21, #0x20
    ldr w25, [x21, #0x28]
    ldar w8, [x8]
    cmp w8, w23
    b.ne hq_00400fc8
    ldr x24, [x21]
    cmp x24, x20
    b.ne hq_00400fc8
    ldr x22, [x21, #0x18]
    cmp x22, x19
    b.ne hq_00400fc8
    ldr w8, [x21, #0x24]
    ldr w9, [x19, #0x34]
    cmp w8, w9
    b.ne hq_00400fc8
    add x1, sp, #8
    mov x2, sp
    mov x0, x20
    bl hq_00400260
    cbz w0, hq_00400fcc
    mov x0, x19
    bl hq_0040039c
    cbz w0, hq_00400fcc
    ldr w8, [x21, #0x28]
    cmp w8, w25
    b.ne hq_00400fc8
    add x8, x21, #0x20
    ldar w8, [x8]
    cmp w8, w23
    b.ne hq_00400fc8
    ldr x8, [x21]
    cmp x8, x24
    b.ne hq_00400fc8
    ldr x9, [x21, #8]
    ldr x8, [sp, #8]
    cmp x9, x8
    b.ne hq_00400fc8
    ldr x8, [x21, #0x10]
    ldr x10, [sp]
    cmp x8, x10
    b.ne hq_00400fc8
    ldr x10, [x21, #0x18]
    cmp x10, x22
    b.ne hq_00400fc8
    mov w10, #0x6f00
    movk w10, #0x41, lsl #16
    ldr x11, [x10, #8]
    cmp x11, x9
    b.ne hq_00400fc8
    ldr w9, [x10]
    cbnz w9, hq_00400fc8
    ldr w9, [x10, #4]
    cbz w9, hq_00400fe4
hq_00400fc8:
    mov w0, wzr
hq_00400fcc:
    ldp x20, x19, [sp, #0x40]
    ldp x22, x21, [sp, #0x30]
    ldp x24, x23, [sp, #0x20]
    ldp x30, x25, [sp, #0x10]
    add sp, sp, #0x50
    ret
hq_00400fe4:
    ldr x9, [x10, #0x30]
    cmp x9, x8
    cset w0, eq
    b hq_00400fcc
hq_00400ff4:
    cbz x1, hq_004010c4
    ldrb w8, [x1]
    ldrb w9, [x1, #1]
    ldrb w10, [x1, #2]
    ldrb w11, [x1, #3]
    ldrb w12, [x1, #4]
    ldrb w13, [x1, #5]
    orr w8, w8, w9, lsl #8
    orr w9, w12, w13, lsl #8
    ldrb w12, [x1, #6]
    orr w10, w8, w10, lsl #16
    orr w9, w9, w12, lsl #16
    ldrb w12, [x1, #7]
    ldrb w8, [x1, #0x3c]
    orr w10, w10, w11, lsl #24
    orr w9, w9, w12, lsl #24
    cbnz w8, hq_004010cc
    mov w11, #0x1770
    cmp w10, w11
    mov w11, #0x176a
    ccmp w9, w11, #0, eq
    b.ne hq_004010cc
    mov w8, #1
    cbz x0, hq_004010f4
hq_00401054:
    ldrb w9, [x0, #4]
    ldrb w10, [x0, #5]
    ldrb w11, [x0, #6]
    ldrb w12, [x0, #7]
    ldrb w13, [x0, #0x28]
    ldrb w14, [x0, #0x29]
    orr w9, w9, w10, lsl #8
    ldrb w15, [x0, #0x2a]
    ldrb w16, [x0, #0x2b]
    orr w10, w13, w14, lsl #8
    ldrb w17, [x0, #0x60]
    ldrb w1, [x0, #0x61]
    orr w11, w9, w11, lsl #16
    ldrb w2, [x0, #0x62]
    ldrb w14, [x0, #0x63]
    orr w17, w17, w1, lsl #8
    orr w15, w10, w15, lsl #16
    orr w10, w11, w12, lsl #24
    orr w13, w17, w2, lsl #16
    orr w11, w15, w16, lsl #24
    orr w9, w13, w14, lsl #24
    mov w13, #0x1770
    cmp w9, w13
    b.ne hq_004010fc
    cbnz w10, hq_004010fc
    cbnz w11, hq_004010fc
    mov w9, #1
    b hq_00401114
hq_004010c4:
    mov w8, wzr
    b hq_0040111c
hq_004010cc:
    cmp w8, #1
    mov w8, wzr
    b.ne hq_0040111c
    mov w11, #0x1388
    cmp w10, w11
    b.ne hq_0040111c
    cmp w9, w11
    b.ne hq_0040111c
    mov w8, #2
    cbnz x0, hq_00401054
hq_004010f4:
    mov w9, wzr
    b hq_00401114
hq_004010fc:
    cmp w11, #1
    ccmp w10, #1, #0, eq
    mov w10, #0x1388
    ccmp w9, w10, #0, eq
    mov w9, #2
    csel w9, w9, wzr, eq
hq_00401114:
    cmp w8, w9
    cset w8, eq
hq_0040111c:
    mov w0, w8
    ret
hq_00401124:
    mov w8, #0x3400
    mov w9, #0xabdc
    movk w8, #0x44, lsl #16
    movk w9, #0x27, lsl #16
    ldr w9, [x9]
    ldr w10, [x8]
    cmp w10, #1
    b.ne hq_00401178
    ldr w8, [x8, #4]
    cmp w8, #0x37
    b.ne hq_00401178
    sub w8, w9, #1
    cmp w8, #3
    b.hs hq_00401164
hq_0040115c:
    mov w8, #1
    b hq_0040117c
hq_00401164:
    mov w8, wzr
    cbz x0, hq_0040117c
    cbnz w9, hq_0040117c
    tst x0, #3
    b.eq hq_00401184
hq_00401178:
    mov w8, wzr
hq_0040117c:
    mov w0, w8
    ret
hq_00401184:
    mov x8, xzr
    add x9, x2, #0x24c
    add x10, x0, #0x258
hq_00401190:
    ldrb w11, [x9, x8]
    ldrb w12, [x10, x8]
    cmp w11, w12
    b.ne hq_00401178
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_00401190
    ldr w8, [x0, #0x2e0]
    cbnz w8, hq_00401178
    ldr w8, [x0, #0x2e4]
    cbnz w8, hq_00401178
    mov w8, #0xe608
    movk w8, #0x21, lsl #16
    ldr w8, [x8]
    cmp w8, #1
    b.ne hq_00401178
    ldr w8, [x0, #0x154]
    cmp w8, #0x1c
    b.ne hq_004011fc
    ldr w8, [x1, #0x64]
    cmp w8, #0x1c
    b.ne hq_004011fc
    mov w8, #0x3f94
    movk w8, #0x17, lsl #16
    ldr w8, [x8]
    cmp w8, #0x1c
    b.eq hq_0040115c
hq_004011fc:
    mov w3, #0x9cc0
    mov w9, #0x5248
    movk w3, #0x40, lsl #16
    movk w9, #0x3144, lsl #16
    add x8, x3, #0x160
    ldar w8, [x8]
    cmp w8, w9
    b.ne hq_00401178
    ldr x8, [x3, #0x140]
    cmp x8, x0
    b.ne hq_00401178
    ldr x8, [x3, #0x150]
    cmp x8, x1
    b.ne hq_00401178
    mov w8, #0x6f00
    ldr x9, [x3, #0x148]
    movk w8, #0x41, lsl #16
    ldr x10, [x8, #8]
    cmp x9, x10
    b.ne hq_00401178
    ldr x9, [x3, #0x170]
    ldr x8, [x8, #0x48]
    cmp x9, x8
    b.ne hq_00401178
    mov w1, #0x6f00
    mov w2, wzr
    movk w1, #0x41, lsl #16
    br x3
hq_0040126c:
    stp x30, x21, [sp, #-0x20]!
    stp x20, x19, [sp, #0x10]
    mov w9, #0x3400
    mov w8, #0xabdc
    movk w9, #0x44, lsl #16
    movk w8, #0x27, lsl #16
    ldr w8, [x8]
    ldr w10, [x9]
    cmp w10, #1
    b.ne hq_00401348
    ldr w9, [x9, #4]
    cmp w9, #0x37
    b.ne hq_00401348
    sub w9, w8, #1
    cmp w9, #3
    b.lo hq_00401304
    mov x19, x0
    mov w0, wzr
    cbz x19, hq_0040134c
    cbnz w8, hq_0040134c
    mov w21, #0x9e20
    mov w1, #0x6f00
    mov w20, #0x6f00
    movk w21, #0x40, lsl #16
    mov x0, x19
    movk w1, #0x41, lsl #16
    sub x8, x21, #0x220
    mov w2, #0x1c
    movk w20, #0x41, lsl #16
    blr x8
    cbnz w0, hq_00401304
    mov w1, #0x6f00
    sub x8, x21, #0x160
    mov x0, x19
    movk w1, #0x41, lsl #16
    mov w2, wzr
    blr x8
    cbz w0, hq_0040130c
hq_00401304:
    mov w0, #1
    b hq_0040134c
hq_0040130c:
    ldar w9, [x21]
    mov w8, #0x5248
    movk w8, #0x3144, lsl #16
    cmp w9, w8
    b.ne hq_00401348
    ldr w9, [x20]
    cbnz w9, hq_00401348
    ldr w9, [x20, #4]
    cbnz w9, hq_00401348
    ldr w9, [x20, #0x20]
    cbnz w9, hq_00401348
    ldr w9, [x20, #0x40]
    cbnz w9, hq_00401348
    ldr w9, [x20, #0x44]
    cbz w9, hq_00401358
hq_00401348:
    mov w0, wzr
hq_0040134c:
    ldp x20, x19, [sp, #0x10]
    ldp x30, x21, [sp], #0x20
    ret
hq_00401358:
    ldr x9, [x20, #8]
    ldr x10, [x20, #0x30]
    mov w0, wzr
    cbz x9, hq_0040134c
    tbnz w9, #0, hq_0040134c
    ldur x11, [x21, #-0x20]
    cmp x11, x19
    b.ne hq_00401348
    ldur x11, [x21, #-0x18]
    cmp x11, x9
    b.ne hq_00401348
    ldur x11, [x21, #-0x10]
    cmp x11, x10
    b.ne hq_00401348
    ldur x11, [x21, #-8]
    add x12, x19, #0x258
    cmp x11, x12
    b.ne hq_00401348
    ldr x11, [x21, #0x10]
    ldr x12, [x20, #0x48]
    cmp x11, x12
    b.ne hq_00401348
    ldr w11, [x21, #4]
    ldr w12, [x19, #0x28c]
    cmp w11, w12
    b.ne hq_00401348
    ldr x11, [x20, #0x10]
    cmp x11, x19
    b.ne hq_00401348
    ldr x11, [x20, #0x18]
    eor x11, x11, x19
    cmn x11, #1
    b.ne hq_00401348
    ldr w11, [x19, #0x2e0]
    cbnz w11, hq_00401348
    ldr w11, [x19, #0x2e4]
    cbnz w11, hq_00401348
    mov w11, #0xe608
    movk w11, #0x21, lsl #16
    ldr w11, [x11]
    cmp w11, #1
    b.ne hq_00401348
    ldr w11, [x19, #0x154]
    cmp w11, #0x37
    b.ne hq_00401348
    mov w11, #0x3f94
    mov w0, wzr
    movk w11, #0x17, lsl #16
    ldr w11, [x11]
    cmp w11, #0x37
    b.ne hq_0040134c
    cbz x10, hq_0040134c
    ldr w10, [x10, #0x64]
    cmp w10, #0x37
    b.ne hq_00401348
    ldar w10, [x21]
    cmp w10, w8
    b.ne hq_00401348
    ldr x8, [x20, #8]
    cmp x8, x9
    cset w0, eq
    b hq_0040134c
hq_00401450:
    stp x30, x23, [sp, #-0x30]!
    stp x22, x21, [sp, #0x10]
    stp x20, x19, [sp, #0x20]
    mov x20, x0
    mov w0, wzr
    cbz x20, hq_00401488
    mov x21, x1
    cbz x1, hq_00401488
    orr w8, w21, w20
    and x8, x8, #3
    cbnz x8, hq_00401488
    ldr w8, [x20, #0x90]
    cbz w8, hq_00401498
hq_00401484:
    mov w0, wzr
hq_00401488:
    ldp x20, x19, [sp, #0x20]
    ldp x22, x21, [sp, #0x10]
    ldp x30, x23, [sp], #0x30
    ret
hq_00401498:
    ldr w0, [x20, #0xff0]
    ldr w23, [x21, #0x38]
    mov x19, x3
    mov x22, x2
    mov w1, w23
    bl hq_00401500
    cbz w0, hq_00401488
    ldr w8, [x21, #0x1c]
    add w9, w23, #0xf
    cmp w8, w9
    b.ne hq_00401484
    ldr w8, [x21, #0x48]
    cbnz w8, hq_00401484
    ldr w8, [x21, #0x6c]
    cbnz w8, hq_00401484
    add x0, x20, #0x24c
    bl hq_00401544
    cbz w0, hq_00401488
    mov x0, x22
    mov x1, x21
    mov x2, x20
    mov x3, x19
    bl hq_00401650
    cmp w0, #0
    cset w0, ne
    b hq_00401488
hq_00401500:
    cmp w1, #2
    b.eq hq_00401534
    cmp w1, #1
    b.ne hq_0040152c
    sub w8, w0, #1
    cmp w8, #5
    b.hs hq_0040152c
    nop
    adr x9, hq_00401c54
    ldr w0, [x9, w8, uxtw #2]
    ret
hq_0040152c:
    mov w0, wzr
    ret
hq_00401534:
    cmp w0, #2
    ccmp w0, #4, #4, ne
    cset w0, eq
    ret
hq_00401544:
    ldr w9, [x0, #0x34]
    sub w8, w9, #0x12
    cmn w8, #2
    b.lo hq_00401644
    ldrb w8, [x0]
    ldrb w10, [x0, #1]
    ldrb w11, [x0, #2]
    ldrb w12, [x0, #3]
    ldrb w13, [x0, #4]
    ldrb w14, [x0, #5]
    orr w8, w8, w10, lsl #8
    orr w10, w13, w14, lsl #8
    ldrb w13, [x0, #6]
    orr w11, w8, w11, lsl #16
    orr w10, w10, w13, lsl #16
    ldrb w13, [x0, #7]
    ldrb w8, [x0, #0x3c]
    orr w11, w11, w12, lsl #24
    orr w10, w10, w13, lsl #24
    cbnz w8, hq_004015ac
    mov w12, #0x1770
    cmp w11, w12
    b.ne hq_004015ac
    mov w12, #0x176a
    cmp w10, w12
    b.eq hq_004015cc
hq_004015ac:
    cmp w8, #1
    mov w8, wzr
    b.ne hq_00401648
    mov w12, #0x1388
    cmp w11, w12
    b.ne hq_00401648
    cmp w10, w12
    b.ne hq_00401648
hq_004015cc:
    ldrb w8, [x0, #0x13]
    cmp w8, #5
    b.ne hq_00401644
    ldr w8, [x0, #0x38]
    cmp w8, #5
    b.ne hq_00401644
    sub sp, sp, #0x60
    str x30, [sp, #0x50]
    mov x8, xzr
    add x10, sp, #0xc
hq_004015f4:
    ldrb w11, [x0, x8]
    strb w11, [x10, x8]
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_004015f4
    and w8, w9, #1
    add x0, sp, #0xc
    mov w1, #0x3f
    str w8, [sp, #0x40]
    mov w8, #0x4c00
    movk w8, #0x44, lsl #16
    blr x8
    sub w8, w0, #1
    cmp w0, #0x21
    ldr x30, [sp, #0x50]
    eor w9, w0, w8
    ccmp w9, w8, #0, lo
    cset w8, hi
    add sp, sp, #0x60
    b hq_00401648
hq_00401644:
    mov w8, wzr
hq_00401648:
    mov w0, w8
    ret
hq_00401650:
    mov w8, #0x3400
    mov w9, #0xabdc
    movk w8, #0x44, lsl #16
    movk w9, #0x27, lsl #16
    ldr w9, [x9]
    ldr w10, [x8]
    cmp w10, #1
    b.ne hq_004016b4
    ldr w8, [x8, #4]
    cmp w8, #0x37
    b.ne hq_004016b4
    sub w8, w9, #1
    cmp w8, #3
    b.hs hq_00401690
hq_00401688:
    mov w8, #1
    b hq_004016b8
hq_00401690:
    mov w8, wzr
    cbz x0, hq_004016b8
    mov w10, #0x4260
    movk w10, #0x41, lsl #16
    cmp x3, x10
    b.ne hq_004016b8
    cbnz w9, hq_004016b8
    tst x0, #3
    b.eq hq_004016c0
hq_004016b4:
    mov w8, wzr
hq_004016b8:
    mov w0, w8
    ret
hq_004016c0:
    mov x8, xzr
    add x9, x2, #0x24c
    add x10, x0, #0x258
hq_004016cc:
    ldrb w11, [x9, x8]
    ldrb w12, [x10, x8]
    cmp w11, w12
    b.ne hq_004016b4
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_004016cc
    ldr w8, [x0, #0x2e0]
    cbnz w8, hq_004016b4
    ldr w8, [x0, #0x2e4]
    cbnz w8, hq_004016b4
    mov w8, #0xe608
    movk w8, #0x21, lsl #16
    ldr w8, [x8]
    cmp w8, #1
    b.ne hq_004016b4
    ldr w8, [x0, #0x154]
    cmp w8, #0x1c
    b.ne hq_00401738
    ldr w8, [x1, #0x64]
    cmp w8, #0x1c
    b.ne hq_00401738
    mov w8, #0x3f94
    movk w8, #0x17, lsl #16
    ldr w8, [x8]
    cmp w8, #0x1c
    b.eq hq_00401688
hq_00401738:
    mov w3, #0x9cc0
    mov w9, #0x5248
    movk w3, #0x40, lsl #16
    movk w9, #0x3144, lsl #16
    add x8, x3, #0x160
    ldar w8, [x8]
    cmp w8, w9
    b.ne hq_004016b4
    ldr x8, [x3, #0x140]
    cmp x8, x0
    b.ne hq_004016b4
    ldr x8, [x3, #0x150]
    cmp x8, x1
    b.ne hq_004016b4
    mov w8, #0x6f00
    ldr x9, [x3, #0x170]
    movk w8, #0x41, lsl #16
    ldr x10, [x8, #0x48]
    cmp x9, x10
    b.ne hq_004016b4
    ldr x9, [x3, #0x148]
    ldr x8, [x8, #8]
    cmp x9, x8
    b.ne hq_004016b4
    mov w1, #0x6f00
    mov w2, wzr
    movk w1, #0x41, lsl #16
    br x3
hq_004017a8:
    cbz x0, hq_00401804
    str x30, [sp, #-0x20]!
    stp x20, x19, [sp, #0x10]
    mov w9, #0x3400
    mov w8, #0xabdc
    movk w9, #0x44, lsl #16
    movk w8, #0x27, lsl #16
    ldr w8, [x8]
    ldr w10, [x9]
    cmp w10, #1
    b.ne hq_004017f8
    ldr w9, [x9, #4]
    cmp w9, #0x37
    b.ne hq_004017f8
    sub w9, w8, #1
    cmp w9, #3
    b.hs hq_004017f4
hq_004017ec:
    mov w0, #1
    b hq_004017fc
hq_004017f4:
    cbz w8, hq_00401808
hq_004017f8:
    mov w0, wzr
hq_004017fc:
    ldp x20, x19, [sp, #0x10]
    ldr x30, [sp], #0x20
hq_00401804:
    ret
hq_00401808:
    mov w20, #0x9c00
    mov w1, #0x6f00
    mov w2, #0x1c
    movk w20, #0x40, lsl #16
    movk w1, #0x41, lsl #16
    mov x19, x0
    blr x20
    cbnz w0, hq_004017ec
    mov w1, #0x6f00
    add x8, x20, #0xc0
    mov x0, x19
    movk w1, #0x41, lsl #16
    mov w2, wzr
    blr x8
    cmp w0, #0
    cset w0, ne
    b hq_004017fc
hq_0040184c:
    sub sp, sp, #0x30
    stp x30, x21, [sp, #0x10]
    stp x20, x19, [sp, #0x20]
    mov x19, x1
    mov x20, x0
    bl hq_004017a8
    mov w21, w0
    bl hq_004005e0
    cbz x20, hq_0040187c
    cbz x19, hq_0040187c
    tst x20, #3
    b.eq hq_0040188c
hq_0040187c:
    ldp x20, x19, [sp, #0x20]
    ldp x30, x21, [sp, #0x10]
    add sp, sp, #0x30
    ret
hq_0040188c:
    tst x19, #3
    b.ne hq_0040187c
    cbz w21, hq_0040187c
    mov w9, #0x6f08
    movk w9, #0x41, lsl #16
    ldur w8, [x9, #-8]
    cbnz w8, hq_0040187c
    ldur w8, [x9, #-4]
    cbnz w8, hq_0040187c
    ldr x8, [x9]
    cbz x8, hq_0040187c
    tbnz w8, #0, hq_0040187c
    ldr x10, [x9, #8]
    cmp x10, x20
    b.ne hq_0040187c
    ldr x10, [x9, #0x10]
    eor x10, x10, x20
    cmn x10, #1
    b.ne hq_0040187c
    ldr w10, [x9, #0x1c]
    mov w11, #0x5332
    movk w11, #0x4549, lsl #16
    cmp w10, w11
    b.ne hq_0040187c
    ldr x10, [x9, #0x40]
    cmp x10, x19
    b.ne hq_0040187c
    ldr w10, [x9, #0x38]
    cmp w10, #1
    b.ne hq_0040187c
    ldr w10, [x9, #0x3c]
    cbnz w10, hq_0040187c
    ldr w1, [x9, #0x18]
    sub w10, w1, #3
    cmn w10, #2
    b.lo hq_0040187c
    mov w10, #0xb450
    ldr x9, [x9, #0x28]
    movk w10, #0x2d, lsl #16
    ldr x10, [x10]
    cbz x10, hq_0040187c
    add x10, x10, #0x198
    cmp x9, x10
    b.ne hq_0040187c
    ldr w10, [x9, #0x1c]
    add w11, w1, #0xf
    cmp w10, w11
    b.ne hq_0040187c
    ldr w10, [x9, #0x38]
    cmp w10, w1
    b.ne hq_0040187c
    ldr w10, [x9, #0x48]
    cbnz w10, hq_0040187c
    ldr w10, [x9, #0x6c]
    cbnz w10, hq_0040187c
    ldr w10, [x19, #0x90]
    cbnz w10, hq_0040187c
    ldr w0, [x19, #0xff0]
    stp x9, x8, [sp]
    bl hq_00401500
    cbz w0, hq_0040187c
    mov x8, xzr
    add x21, x20, #0x258
    add x9, x19, #0x24c
hq_0040198c:
    ldrb w10, [x9, x8]
    ldrb w11, [x21, x8]
    cmp w10, w11
    b.ne hq_0040187c
    add x8, x8, #1
    cmp x8, #0x44
    b.ne hq_0040198c
    mov x0, x21
    bl hq_00401544
    ldp x8, x9, [sp]
    mov w10, #0x6f08
    movk w10, #0x41, lsl #16
    cbz w0, hq_0040187c
    ldr x11, [x10]
    cmp x11, x9
    b.ne hq_0040187c
    ldr x10, [x10, #0x40]
    cmp x10, x19
    b.ne hq_0040187c
    mov w10, #0x9e00
    movk w10, #0x40, lsl #16
    str x20, [x10]
    str x9, [x10, #8]
    mov w9, #0x5248
    str x8, [x10, #0x10]
    movk w9, #0x3144, lsl #16
    str x21, [x10, #0x18]
    ldr w8, [x20, #0x28c]
    str w8, [x10, #0x24]
    orr x8, x10, #0x20
    str x19, [x10, #0x30]
    stlr w9, [x8]
    b hq_0040187c
hq_00401a10:
    mov x8, x0
    mov w0, wzr
    cbz x8, hq_00401b54
    add x9, x8, #0x2a4
    cmp x9, x1
    b.ne hq_00401b54
    sub sp, sp, #0x30
    str x30, [sp, #0x20]
    mov w9, #0x9e20
    mov w12, #0x5248
    movk w9, #0x40, lsl #16
    movk w12, #0x3144, lsl #16
    ldr w10, [x9, #8]
    ldar w11, [x9]
    cmp w11, w12
    b.ne hq_00401b48
    ldur x14, [x9, #-0x20]
    cmp x14, x8
    b.ne hq_00401b48
    ldur x12, [x9, #-8]
    add x11, x8, #0x258
    cmp x12, x11
    b.ne hq_00401b48
    ldr w12, [x9, #4]
    ldr w13, [x8, #0x28c]
    cmp w12, w13
    b.ne hq_00401b48
    mov w13, #0x6f08
    mov w0, wzr
    movk w13, #0x41, lsl #16
    ldr x12, [x13]
    ldr x15, [x13, #0x28]
    cbz x12, hq_00401b4c
    tbnz w12, #0, hq_00401b4c
    ldur w16, [x13, #-8]
    cbnz w16, hq_00401b48
    ldur w16, [x13, #-4]
    cbnz w16, hq_00401b48
    ldr x16, [x13, #8]
    cmp x16, x14
    b.ne hq_00401b48
    ldr x16, [x13, #0x10]
    eor x14, x16, x14
    cmn x14, #1
    b.ne hq_00401b48
    ldr w14, [x13, #0x1c]
    mov w16, #0x5332
    movk w16, #0x4549, lsl #16
    cmp w14, w16
    b.ne hq_00401b48
    ldr w14, [x13, #0x38]
    cmp w14, #1
    b.ne hq_00401b48
    str w10, [sp, #0xc]
    str x15, [sp, #0x28]
    stp x8, x11, [sp, #0x10]
    mov w8, #0x6f08
    ldr w10, [x13, #0x3c]
    movk w8, #0x41, lsl #16
    cbnz w10, hq_00401b48
    ldur x9, [x9, #-0x18]
    mov w10, #0x9e20
    str x12, [sp]
    movk w10, #0x40, lsl #16
    cmp x9, x12
    b.ne hq_00401b48
    ldur x11, [x10, #-0x10]
    ldr x9, [sp, #0x28]
    cmp x11, x9
    b.ne hq_00401b48
    ldr x9, [x10, #0x10]
    ldr x10, [x8, #0x40]
    cmp x9, x10
    b.ne hq_00401b48
    ldr w8, [x8, #0x18]
    sub w9, w8, #3
    cmn w9, #2
    b.hs hq_00401b58
hq_00401b48:
    mov w0, wzr
hq_00401b4c:
    ldr x30, [sp, #0x20]
    add sp, sp, #0x30
hq_00401b54:
    ret
hq_00401b58:
    mov w9, #0xb450
    mov w0, wzr
    movk w9, #0x2d, lsl #16
    ldr x9, [x9]
    cbz x9, hq_00401b4c
    add x10, x9, #0x198
    ldr x9, [sp, #0x28]
    cmp x9, x10
    b.ne hq_00401b4c
    ldr w9, [x9, #0x1c]
    add w10, w8, #0xf
    cmp w9, w10
    b.ne hq_00401b48
    ldr x9, [sp, #0x28]
    ldr w9, [x9, #0x38]
    cmp w9, w8
    b.ne hq_00401b48
    ldr x8, [sp, #0x28]
    ldr w8, [x8, #0x48]
    cbnz w8, hq_00401b48
    ldr x0, [sp, #0x28]
    ldr x1, [sp, #0x18]
    bl hq_00400ff4
    cbz w0, hq_00401b4c
    ldr x8, [sp, #0x28]
    ldr w8, [x8, #0x6c]
    cbnz w8, hq_00401b48
    ldr x0, [sp, #0x18]
    bl hq_00401544
    cbz w0, hq_00401b4c
    ldr x0, [sp, #0x10]
    bl hq_004017a8
    cbz w0, hq_00401b4c
    mov w8, #0x9e20
    movk w8, #0x40, lsl #16
    ldr w9, [x8, #8]
    ldr w8, [sp, #0xc]
    cmp w9, w8
    b.ne hq_00401b48
    mov w8, #0x9e20
    movk w8, #0x40, lsl #16
    ldar w9, [x8]
    mov w8, #0x5248
    movk w8, #0x3144, lsl #16
    cmp w9, w8
    b.ne hq_00401b48
    mov w8, #0x6f08
    movk w8, #0x41, lsl #16
    ldr x9, [x8]
    ldr x8, [sp]
    cmp x9, x8
    cset w0, eq
    b hq_00401b4c
hq_00401c2c:
    cbz x1, hq_00401c4c
    mov w8, #0x9e30
    movk w8, #0x40, lsl #16
    ldr x8, [x8]
    cmp x8, x1
    b.ne hq_00401c4c
    add x1, x0, #0x2a4
    b hq_00401a10
hq_00401c4c:
    mov w0, wzr
    ret

/* HDR class admission lookup. */
hq_00401c54:
    .long 0x00000001 /* data */
.org 0x1c5c
    .long 0x00000001 /* data */
.org 0x1c64
    .long 0x00000001 /* data */
.org 0x2000

.section .hq_support_47000,"ax"
/* File 0x47000..0x48000; RAM 0x407000. */
.org 0x0
hq_00407000:
    str x15, [sp, #-0x10]!
    ldr w15, [x17, #0x64]
    cmp w15, #0x37
    b.ne hq_00407060
    ldr w15, [x17, #0x6c]
    cbnz w15, hq_00407060
    ldr w15, [x17, #4]
    cmp w15, #1
    b.hi hq_00407060
    ldr w16, [x17, #0x28]
    cmp w16, w15
    b.ne hq_00407060
    cbnz w15, hq_00407040
    ldr w15, [x17, #0x60]
    mov w16, #0x1770
    b hq_00407048
hq_00407040:
    ldr w15, [x17, #0x60]
    mov w16, #0x1388
hq_00407048:
    cmp w15, w16
    b.ne hq_00407060
    mov w16, w15
    mov w17, w15
    ldr x15, [sp], #0x10
    b hq_0040c258
hq_00407060:
    ldr x15, [sp], #0x10
    b hq_0040c348
.org 0x100
hq_00407100:
    str x15, [sp, #-0x10]!
    ldr w15, [x17, #0x64]
    cmp w15, #0x37
    b.ne hq_00407160
    ldr w15, [x17, #0x6c]
    cbnz w15, hq_00407160
    ldr w15, [x17, #4]
    cmp w15, #1
    b.hi hq_00407160
    ldr w16, [x17, #0x28]
    cmp w16, w15
    b.ne hq_00407160
    cbnz w15, hq_00407140
    ldr w15, [x17, #0x60]
    mov w16, #0x1770
    b hq_00407148
hq_00407140:
    ldr w15, [x17, #0x60]
    mov w16, #0x1388
hq_00407148:
    cmp w15, w16
    b.ne hq_00407160
    mov w16, w15
    mov w17, w15
    ldr x15, [sp], #0x10
    b hq_0040d858
hq_00407160:
    ldr x15, [sp], #0x10
    b hq_0040d8bc
.org 0x200
hq_00407200:
    str x15, [sp, #-0x10]!
    ldr w15, [x17, #0x64]
    cmp w15, #0x37
    b.ne hq_00407260
    ldr w15, [x17, #0x6c]
    cbnz w15, hq_00407260
    ldr w15, [x17, #4]
    cmp w15, #1
    b.hi hq_00407260
    ldr w16, [x17, #0x28]
    cmp w16, w15
    b.ne hq_00407260
    cbnz w15, hq_00407240
    ldr w15, [x17, #0x60]
    mov w16, #0x1770
    b hq_00407248
hq_00407240:
    ldr w15, [x17, #0x60]
    mov w16, #0x1388
hq_00407248:
    cmp w15, w16
    b.ne hq_00407260
    mov w16, w15
    mov w17, w15
    ldr x15, [sp], #0x10
    b hq_00415458
hq_00407260:
    ldr x15, [sp], #0x10
    b hq_00415490
.org 0x300
hq_00407300:
    str x15, [sp, #-0x10]!
    ldr w15, [x17, #0x64]
    cmp w15, #0x37
    b.ne hq_00407360
    ldr w15, [x17, #0x6c]
    cbnz w15, hq_00407360
    ldr w15, [x17, #4]
    cmp w15, #1
    b.hi hq_00407360
    ldr w16, [x17, #0x28]
    cmp w16, w15
    b.ne hq_00407360
    cbnz w15, hq_00407340
    ldr w15, [x17, #0x60]
    mov w16, #0x1770
    b hq_00407348
hq_00407340:
    ldr w15, [x17, #0x60]
    mov w16, #0x1388
hq_00407348:
    cmp w15, w16
    b.ne hq_00407360
    mov w16, w15
    mov w17, w15
    ldr x15, [sp], #0x10
    b hq_00445458
hq_00407360:
    ldr x15, [sp], #0x10
    b hq_00445490
.org 0x400
hq_00407400:
    ldr w17, [x16, #4]
    cmp w17, #1
    b.hi hq_0040743c
    ldr w15, [x16, #0x28]
    cmp w15, w17
    b.ne hq_0040743c
    cbnz w17, hq_00407428
    ldr w17, [x16, #0x60]
    mov w15, #0x1770
    b hq_00407430
hq_00407428:
    ldr w17, [x16, #0x60]
    mov w15, #0x1388
hq_00407430:
    cmp w17, w15
    b.ne hq_0040743c
    b hq_004432ec
hq_0040743c:
    b hq_004432fc
.org 0x500
hq_00407500:
    ldr w10, [x9, #4]
    cmp w10, #1
    b.hi hq_0040753c
    ldr w11, [x9, #0x28]
    cmp w11, w10
    b.ne hq_0040753c
    cbnz w10, hq_00407528
    ldr w10, [x9, #0x60]
    mov w11, #0x1770
    b hq_00407530
hq_00407528:
    ldr w10, [x9, #0x60]
    mov w11, #0x1388
hq_00407530:
    cmp w10, w11
    b.ne hq_0040753c
    b hq_00416cbc
hq_0040753c:
    b hq_00416d10
.org 0x600
hq_00407600:
    ldr w9, [x15, #4]
    cmp w9, #1
    b.hi hq_0040763c
    ldr w10, [x15, #0x28]
    cmp w10, w9
    b.ne hq_0040763c
    cbnz w9, hq_00407628
    ldr w9, [x15, #0x60]
    mov w10, #0x1770
    b hq_00407630
hq_00407628:
    ldr w9, [x15, #0x60]
    mov w10, #0x1388
hq_00407630:
    cmp w9, w10
    b.ne hq_0040763c
    b hq_00416020
hq_0040763c:
    b hq_004161ac
.org 0x700
hq_00407700:
    ldr w9, [x15, #4]
    cmp w9, #1
    b.hi hq_0040773c
    ldr w10, [x15, #0x28]
    cmp w10, w9
    b.ne hq_0040773c
    cbnz w9, hq_00407728
    ldr w9, [x15, #0x60]
    mov w10, #0x1770
    b hq_00407730
hq_00407728:
    ldr w9, [x15, #0x60]
    mov w10, #0x1388
hq_00407730:
    cmp w9, w10
    b.ne hq_0040773c
    b hq_00445220
hq_0040773c:
    b hq_004453ac
.org 0x800
hq_00407800:
    ldr w9, [x19]
    ldr w10, [x19, #4]
    cmp w10, #1
    b.hi hq_0040784c
    mov w11, #0x1770
    mov w12, #0x1388
    cmp w10, #0
    csel w11, w11, w12, eq
    cmp w9, w11
    b.ne hq_0040784c
    ldr w11, [x19, #0x2c]
    cmp w11, w10
    b.ne hq_0040784c
    ldr w11, [x20]
    cmp w11, w9
    ldrb w11, [x20, #0x3c]
    ccmp w11, w10, #0, eq
    b.ne hq_0040784c
    b hq_0041b0a8
hq_0040784c:
    b hq_0041b39c
.org 0x900
hq_00407900:
    ldr w9, [x19]
    ldr w10, [x19, #4]
    cmp w10, #1
    b.hi hq_0040794c
    mov w11, #0x1770
    mov w12, #0x1388
    cmp w10, #0
    csel w11, w11, w12, eq
    cmp w9, w11
    b.ne hq_0040794c
    ldr w11, [x19, #0x2c]
    cmp w11, w10
    b.ne hq_0040794c
    ldr w11, [x20]
    cmp w11, w9
    ldrb w11, [x20, #0x3c]
    ccmp w11, w10, #0, eq
    b.ne hq_0040794c
    b hq_004150a4
hq_0040794c:
    b hq_00415198
.org 0xa00
hq_00407a00:
    ldr w9, [x10]
    mov w11, #0x1770
    cmp w9, w11
    b.eq hq_00407a38
    mov w11, #0x1388
    cmp w9, w11
    b.ne hq_00407a54
    ldr w9, [x10, #4]
    cmp w9, w11
    b.ne hq_00407a54
    ldrb w9, [x10, #0x3c]
    cmp w9, #1
    b.ne hq_00407a54
    b hq_0040c0ac
hq_00407a38:
    ldr w9, [x10, #4]
    mov w11, #0x176a
    cmp w9, w11
    b.ne hq_00407a54
    ldrb w9, [x10, #0x3c]
    cbnz w9, hq_00407a54
    b hq_0040c0ac
hq_00407a54:
    b hq_0040c110
.org 0xb00
hq_00407b00:
    ldr w9, [x16, #4]
    cmp w9, #1
    b.hi hq_00407b3c
    ldr w10, [x16, #0x28]
    cmp w10, w9
    b.ne hq_00407b3c
    cbnz w9, hq_00407b28
    ldr w9, [x16, #0x60]
    mov w10, #0x1770
    b hq_00407b30
hq_00407b28:
    ldr w9, [x16, #0x60]
    mov w10, #0x1388
hq_00407b30:
    cmp w9, w10
    b.ne hq_00407b3c
    b hq_0040f194
hq_00407b3c:
    b hq_0040f3b8
.org 0xc00
hq_00407c00:
    mov x29, sp
    str x1, [sp, #0x10]
    b hq_0040c008
.org 0xc40
hq_00407c40:
    ldr x1, [sp, #0x10]
    ldp x29, x30, [sp], #0x80
    ret
.org 0xd00
hq_00407d00:
    cmp w2, #0x70
    b.ne hq_00407da4
    ldr w9, [x1, #0x20]
    cbnz w9, hq_00407da4
    ldr w9, [x1, #0x40]
    cmp w9, #2
    b.ne hq_00407da4
    ldr w9, [x1, #0x44]
    cmp w9, #1
    b.ne hq_00407da4
    mov x9, #0xabdc
    movk x9, #0x27, lsl #16
    ldr w10, [x9]
    sub w11, w10, #1
    cmp w11, #2
    b.ls hq_00407da4
    cbnz w10, hq_00407dac
    ldr w9, [x0, #0x2e0]
    cbnz w9, hq_00407dac
    ldr w9, [x0, #0x2e4]
    cbnz w9, hq_00407dac
    mov x9, #0xe608
    movk x9, #0x21, lsl #16
    ldr w9, [x9]
    cmp w9, #1
    b.ne hq_00407dac
    ldr w10, [x0, #0x154]
    cmp w10, #0x70
    b.eq hq_00407d7c
    cmp w10, #0x37
    b.ne hq_00407dac
hq_00407d7c:
    ldr x9, [x1, #0x30]
    cbz x9, hq_00407dac
    ldr w11, [x9, #0x64]
    cmp w11, w10
    b.ne hq_00407dac
    mov x9, #0x3f94
    movk x9, #0x17, lsl #16
    ldr w11, [x9]
    cmp w11, w10
    b.ne hq_00407dac
hq_00407da4:
    mov w0, #1
    ret
hq_00407dac:
    mov w0, #0
    ret
.org 0xe00
hq_00407e00:
    sub sp, sp, #0x60
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x9, x10, [sp, #0x20]
    stp x11, x12, [sp, #0x30]
    str x30, [sp, #0x40]
    mrs x9, nzcv
    str x9, [sp, #0x48]
    mov x0, x21
    mov x1, #0x6f00
    movk x1, #0x41, lsl #16
    ldr w2, [x19, #0x28]
    bl hq_00407d00
    str w0, [sp, #0x50]
    ldr x9, [sp, #0x48]
    msr nzcv, x9
    ldr x30, [sp, #0x40]
    ldp x11, x12, [sp, #0x30]
    ldp x9, x10, [sp, #0x20]
    ldp x2, x3, [sp, #0x10]
    ldp x0, x1, [sp]
    ldr w9, [sp, #0x50]
    add sp, sp, #0x60
    cbz w9, hq_00407e68
    mov w9, #0x37
    b hq_0041b35c
hq_00407e68:
    b hq_0041b39c
.org 0xf00
hq_00407f00:
    sub sp, sp, #0x60
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x9, x10, [sp, #0x20]
    stp x11, x12, [sp, #0x30]
    str x30, [sp, #0x40]
    mrs x9, nzcv
    str x9, [sp, #0x48]
    mov x0, x21
    mov x1, #0x6f00
    movk x1, #0x41, lsl #16
    ldr w2, [x19, #0x28]
    bl hq_00407d00
    str w0, [sp, #0x50]
    ldr x9, [sp, #0x48]
    msr nzcv, x9
    ldr x30, [sp, #0x40]
    ldp x11, x12, [sp, #0x30]
    ldp x9, x10, [sp, #0x20]
    ldp x2, x3, [sp, #0x10]
    ldp x0, x1, [sp]
    ldr w9, [sp, #0x50]
    add sp, sp, #0x60
    cbz w9, hq_00407f68
    mov w9, #0x37
    b hq_0040fd90
hq_00407f68:
    b hq_0040fd94
.org 0x1000
