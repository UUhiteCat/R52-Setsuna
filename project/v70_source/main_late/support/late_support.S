/* Final V7.0 Main late publisher and immutable metadata.
 * Editable AArch64 recovery; the live C lowres/sampler/length components
 * occupy separately linked zero holes in this support image.
 * No previous BIN, native firmware image or captured state is embedded. */
.section .text.late_support,"ax"

.org 0x0

/* Combined late boot entry; existing service, playback and lowres setup. */
.global combined_main_entry
combined_main_entry:
    stp x29, x30, [sp, #-0x50]!
    mov x29, sp
    bl late_007b0acc
    stp x0, x1, [sp, #0x10]
    stp x2, x3, [sp, #0x20]
    stp x4, x5, [sp, #0x30]
    stp x6, x7, [sp, #0x40]
    bl combined_main_install
    cbnz w0, late_00770028
    bl late_0077181c
late_00770028:
    bl late_007a0fb8
    cbnz w0, late_00770034
    bl late_0077181c
late_00770034:
    bl late_00771850
    cbnz w0, late_00770040
    bl late_0077181c
late_00770040:
    ldp x0, x1, [sp, #0x10]
    ldp x2, x3, [sp, #0x20]
    ldp x4, x5, [sp, #0x30]
    ldp x6, x7, [sp, #0x40]
    ldp x29, x30, [sp], #0x50
    ret
late_00770058:
    ldp x16, x17, [sp], #0x10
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
    stp x18, x30, [sp, #0x90]
    mrs x9, nzcv
    str x9, [sp, #0xa0]
    mov x1, x20
    ldr x2, [sp, #0xb8]
    bl late_00772660
    str x0, [sp]
    ldr x9, [sp, #0xa0]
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
    ldp x18, x30, [sp, #0x90]
    add sp, sp, #0xb0
    str x0, [x19, #0x20]
    ldr x0, [x0, #0x50]
    mov w1, #0x10000
    str x0, [x19, #0x38]
    ldr x16, late_007700f0
    br x16

.org 0xf0
late_007700f0:
    .long 0xe151c884 /* data */

.org 0xf8
late_007700f8:
    ldp x16, x17, [sp], #0x10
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
    stp x18, x30, [sp, #0x90]
    mrs x9, nzcv
    str x9, [sp, #0xa0]
    mov x2, x20
    mov x3, x19
    bl late_007728d4
    str x0, [sp]
    ldr x9, [sp, #0xa0]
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
    ldp x18, x30, [sp, #0x90]
    add sp, sp, #0xb0
    stp w1, w0, [x19, #8]
    ldp x19, x20, [sp, #0x10]
    ldp x29, x30, [sp], #0x40
    ret

/* Existing Full OG adoption and descriptor ownership checks. */
.global og_hq_union_adopt
og_hq_union_adopt:
    adrp x8, late_0074b000
    ldr w8, [x8, #0x10]
    cbz w8, late_00770198
    mov w0, #-1
    ret
late_00770198:
    stp x30, x27, [sp, #-0x50]!
    stp x26, x25, [sp, #0x10]
    stp x24, x23, [sp, #0x20]
    stp x22, x21, [sp, #0x30]
    stp x20, x19, [sp, #0x40]
    mov w8, #0x4431
    nop
    adr x19, late_0074b010
    movk w8, #0x5541, lsl #16
    mov w20, #1
    mov w9, #0x4731
    str w8, [x19]
    adrp x8, late_0074b000
    movk w9, #0x554f, lsl #16
    str w20, [x19, #4]
    str wzr, [x19, #8]
    str wzr, [x19, #0xc]
    ldr w8, [x8]
    cmp w8, w9
    b.ne late_007705dc
    adrp x8, late_0074b000
    ldr w8, [x8, #4]
    cmp w8, #4
    b.ne late_007705dc
    adrp x8, late_0074b000
    ldr w8, [x8, #8]
    cbnz w8, late_007705dc
    adrp x8, late_0074b000
    ldr w8, [x8, #0xc]
    cmp w8, #1
    b.ne late_007705dc
    mrs x8, currentel
    cmp x8, #4
    b.ne late_007705dc
    mov w21, #0x7838
    mov w22, #0x7003
    movk w21, #0xdffc, lsl #16
    movk w22, #0xdffc, lsl #16
    ldr x8, [x21, #0x9e0]
    cmp x8, x22
    b.ne late_007705dc
    bl late_007707b8
    cbz w0, late_007705dc
    mov w23, #0x9dc5
    mov w24, #0x193
    mov w11, #0x9dc5
    mov x8, xzr
    movk w23, #0x811c, lsl #16
    movk w24, #0x100, lsl #16
    mov w9, #0x7c0000
    mov w10, #0x3fffc
    movk w11, #0x811c, lsl #16
late_00770268:
    ldr w12, [x8, x9]
    cmp x8, x10
    add x8, x8, #4
    eor w11, w12, w11
    mul w11, w11, w24
    b.lo late_00770268
    mov w25, #0xb64a
    movk w25, #0xd38b, lsl #16
    cmp w11, w25
    b.ne late_00770634
    mrs x20, daif
    msr daifset, #0xf
    bl late_007707b8
    cbz w0, late_00770674
    mov x8, xzr
    mov w9, #0x7c0000
    mov w10, #0x3fffc
late_007702ac:
    ldr w11, [x8, x9]
    cmp x8, x10
    add x8, x8, #4
    eor w11, w11, w23
    mul w23, w11, w24
    b.lo late_007702ac
    cmp w23, w25
    b.ne late_00770674
    mov x8, xzr
    nop
    adr x9, late_00772a90
late_007702d8:
    add x11, x9, x8, lsl #4
    mov w12, wzr
    ldr x10, [x11]
    ldr w11, [x11, #8]
late_007702e8:
    str wzr, [x10, w12, uxtw]
    add w12, w12, #4
    cmp w12, w11
    b.lo late_007702e8
    and x12, x10, #0xffffffffffffffc0
    add x10, x10, x11
late_00770300:
    cmp x12, x10
    b.hs late_00770314
    dc civac, x12
    add x12, x12, #0x40
    b late_00770300
late_00770314:
    dsb sy
    add x8, x8, #1
    cmp x8, #4
    b.ne late_007702d8
    mov w23, #0x4000
    mov x8, xzr
    movk w23, #0x7c, lsl #16
late_00770330:
    add x9, x8, #4
    cmp x8, #0xe4
    str wzr, [x8, x23]
    mov x8, x9
    b.lo late_00770330
    sub x25, x23, #0x40
    mov x8, x25
late_0077034c:
    add x8, x8, #0x40
    dc civac, x8
    add x9, x23, #0xa8
    cmp x8, x9
    b.lo late_0077034c
    dsb sy
    mov w24, #0x5008
    mov x8, xzr
    movk w24, #0x7d, lsl #16
late_00770370:
    add x9, x24, x8
    cmp x8, #0x44
    add x8, x8, #4
    stur wzr, [x9, #-8]
    b.lo late_00770370
    add x8, x23, #0x10, lsl #12
    add x8, x8, #0xfc0
late_0077038c:
    add x8, x8, #0x40
    dc civac, x8
    cmp x8, x24
    b.lo late_0077038c
    dsb sy
    mov w26, #0x3000
    mov x8, xzr
    movk w26, #0x7e, lsl #16
late_007703ac:
    add x9, x8, #4
    cmp x8, #0x3c
    str wzr, [x8, x26]
    mov x8, x9
    b.lo late_007703ac
    mov w9, #0x3000
    mov w27, #0x6000
    mov x8, xzr
    movk w9, #0x7e, lsl #16
    dc civac, x9
    movk w27, #0x7f, lsl #16
    dsb sy
late_007703dc:
    add x9, x8, #4
    cmp x8, #0x1c
    str wzr, [x8, x27]
    mov x8, x9
    b.lo late_007703dc
    mov w8, #0x6000
    mov w10, #0x4152
    mov x11, #0x44ff
    movk w8, #0x7f, lsl #16
    movk w10, #0x474f, lsl #16
    dc civac, x8
    mov w8, #0x9e
    dsb sy
    str w10, [x23]
    mov w10, #3
    str w8, [x23, #4]
    mov w8, #0x494f
    movk w8, #0x554e, lsl #16
    str w10, [x23, #8]
    mov w10, #4
    str w8, [x23, #0xe4]
    movk x11, #0x80c, lsl #16
    mov x9, xzr
    str x10, [x23, #0x10]
    add x10, x21, #0x9c8
    movk x11, #4, lsl #32
    str x10, [x23, #0x18]
    add x10, x21, #0x7c8
    nop
    adr x12, late_00772ad0
    str x10, [x23, #0x20]
    mov x10, #0x351e
    movk x10, #0xb527, lsl #16
    adrp x13, late_00772000
    add x13, x13, #0xd50
    movk x10, #1, lsl #32
    str x10, [x23, #0x28]
    mrs x10, sctlr_el1
    str x10, [x23, #0x30]
    nop
    adr x10, late_00772d10
    str x11, [x23, #0x38]
    mov w11, #0x30
    str x20, [x23, #0x40]
    str x22, [x23, #0x48]
late_00770490:
    ldr w14, [x10, x9, lsl #2]
    add x15, x23, x9, lsl #3
    umaddl x14, w14, w11, x12
    ldr x16, [x14, #0x10]
    str x16, [x15, #0x50]
    ldr x14, [x14, #8]
    ldr x14, [x14]
    str x14, [x15, #0x70]
    add x14, x23, x9, lsl #2
    ldr w15, [x13, x9, lsl #2]
    add x9, x9, #1
    cmp x9, #4
    str w15, [x14, #0x90]
    str w15, [x14, #0xa0]
    b.ne late_00770490
    mov w9, #0x5850
    mov w10, #0x3202
    mov w11, #0x800
    movk w9, #0x334d, lsl #16
    movk w10, #0x5058, lsl #16
    mov w22, #1
    stur w9, [x24, #-8]
    mov w9, #3
    stur w10, [x24, #-4]
    add w10, w10, #0xf04
    str w9, [x24]
    str w11, [x24, #0x20]
    mov w11, #0x550
    str w11, [x24, #0x24]
    mov w11, #0x4144
    movk w11, #0x3646, lsl #16
    str w11, [x26]
    str w10, [x26, #4]
    mov w10, #0xf003
    movk w10, #0x43, lsl #16
    str w9, [x26, #8]
    str w9, [x26, #0x10]
    str w9, [x26, #0x14]
    str w22, [x26, #0x30]
    str w9, [x26, #0x34]
    str x10, [x26, #0x20]
    ldr x10, [x21]
    str x10, [x26, #0x28]
    str w8, [x26, #0x38]
    mov w8, #0x4152
    movk w8, #0x5046, lsl #16
    str w8, [x27]
    mov w8, #0x4619
    movk w8, #0x5058, lsl #16
    str w8, [x27, #4]
    mov w8, #0x1f
    str w9, [x27, #8]
    str w8, [x27, #0x10]
    str w22, [x27, #0x14]
    str w22, [x27, #0x18]
    bl late_00770a90
    bl late_007707b8
    cbz w0, late_007706bc
    dmb sy
    mov w21, #4
    str w21, [x23, #8]
    str w21, [x24]
    str w21, [x26, #8]
    str w21, [x27, #8]
    bl late_00770a90
    str w22, [x19, #0xc]
    and x8, x19, #0xffffffffffffffc0
    add x9, x19, #0x10
    msr daif, x20
    str wzr, [x19, #8]
    cmp x8, x9
    dmb sy
    str w21, [x19, #4]
    b.hs late_007705d0
    adrp x9, late_0074b000
    add x9, x9, #0x20
late_007705c0:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo late_007705c0
late_007705d0:
    dsb sy
    mov w0, #1
    b late_0077061c
late_007705dc:
    str w20, [x19, #8]
    and x8, x19, #0xffffffffffffffc0
    add x9, x19, #0x10
    dmb sy
    mov w10, #2
    cmp x8, x9
    str w10, [x19, #4]
    b.hs late_00770614
    adrp x9, late_0074b000
    add x9, x9, #0x20
late_00770604:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo late_00770604
late_00770614:
    dsb sy
late_00770618:
    mov w0, #-1
late_0077061c:
    ldp x20, x19, [sp, #0x40]
    ldp x22, x21, [sp, #0x30]
    ldp x24, x23, [sp, #0x20]
    ldp x26, x25, [sp, #0x10]
    ldp x30, x27, [sp], #0x50
    ret
late_00770634:
    mov w9, #2
    and x8, x19, #0xffffffffffffffc0
    add x10, x19, #0x10
    str w9, [x19, #8]
    cmp x8, x10
    dmb sy
    str w9, [x19, #4]
    b.hs late_0077066c
    adrp x9, late_0074b000
    add x9, x9, #0x20
late_0077065c:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo late_0077065c
late_0077066c:
    dsb sy
    b late_00770618
late_00770674:
    mov w8, #4
    msr daif, x20
    add x9, x19, #0x10
    str w8, [x19, #8]
    and x8, x19, #0xffffffffffffffc0
    mov w10, #2
    dmb sy
    cmp x8, x9
    str w10, [x19, #4]
    b.hs late_007706b4
    adrp x9, late_0074b000
    add x9, x9, #0x20
late_007706a4:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo late_007706a4
late_007706b4:
    dsb sy
    b late_00770618
late_007706bc:
    mov x8, xzr
late_007706c0:
    add x9, x8, #4
    cmp x8, #0xe4
    str wzr, [x8, x23]
    mov x8, x9
    b.lo late_007706c0
late_007706d4:
    add x25, x25, #0x40
    dc civac, x25
    add x8, x23, #0xa8
    cmp x25, x8
    b.lo late_007706d4
    dsb sy
    mov x8, xzr
late_007706f0:
    add x9, x24, x8
    cmp x8, #0x44
    add x8, x8, #4
    stur wzr, [x9, #-8]
    b.lo late_007706f0
    add x8, x23, #0x10, lsl #12
    add x8, x8, #0xfc0
late_0077070c:
    add x8, x8, #0x40
    dc civac, x8
    cmp x8, x24
    b.lo late_0077070c
    dsb sy
    mov x8, xzr
late_00770724:
    add x9, x8, #4
    cmp x8, #0x3c
    str wzr, [x8, x26]
    mov x8, x9
    b.lo late_00770724
    mov w8, #0x3000
    movk w8, #0x7e, lsl #16
    dc civac, x8
    dsb sy
    mov x8, xzr
late_0077074c:
    add x9, x8, #4
    cmp x8, #0x1c
    str wzr, [x8, x27]
    mov x8, x9
    b.lo late_0077074c
    mov w8, #0x6000
    add x9, x19, #0x10
    mov w10, #2
    movk w8, #0x7f, lsl #16
    dc civac, x8
    dsb sy
    mov w8, #8
    msr daif, x20
    str w8, [x19, #8]
    and x8, x19, #0xffffffffffffffc0
    dmb sy
    cmp x8, x9
    str w10, [x19, #4]
    b.hs late_007707b0
    adrp x9, late_0074b000
    add x9, x9, #0x20
late_007707a0:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo late_007707a0
late_007707b0:
    dsb sy
    b late_00770618
late_007707b8:
    str x30, [sp, #-0x10]!
    bl prepared
    cbz w0, late_00770a80
    mov x8, xzr
    nop
    adr x9, late_00772ad0
late_007707d0:
    add x10, x9, x8
    ldr x11, [x10, #8]
    ldr x11, [x11]
    ldr x10, [x10, #0x18]
    orr x10, x10, #3
    cmp x11, x10
    b.ne late_00770a7c
    add x8, x8, #0x30
    cmp x8, #0x240
    b.ne late_007707d0
    adrp x8, late_0074b000
    mov w14, #0xfaff
    mov x12, xzr
    ldr w11, [x8, #0x20]
    mov w8, #0x193
    nop
    adr x13, late_00773598
    movk w8, #0x100, lsl #16
    movk w14, #0x3fe, lsl #16
    and x9, x11, #1
    and w10, w11, #0xfffffffe
late_00770824:
    sub x15, x12, #8
    cmp x15, #0x11
    b.hi late_007708b4
    add x16, x13, x12, lsl #5
    mov w0, #0x9dc5
    mov x18, #-4
    movk w0, #0x811c, lsl #16
    ldr x17, [x16, #8]
late_00770844:
    add x15, x17, x18
    add x18, x18, #4
    ldr w15, [x15, #4]
    cmp x18, #0xffc
    eor w15, w15, w0
    mul w0, w15, w8
    b.lo late_00770844
    add x17, x16, x9, lsl #2
    ldr w17, [x17, #0x10]
    cmp w0, w17
    b.ne late_00770a7c
    cmp w10, #4
    b.ne late_00770880
    lsr x17, x14, x12
    tbz w17, #0, late_007708b4
late_00770880:
    ldr x16, [x16]
    mov w18, #0x9dc5
    mov x17, #-4
    movk w18, #0x811c, lsl #16
late_00770890:
    add x0, x16, x17
    add x17, x17, #4
    ldr w0, [x0, #4]
    cmp x17, #0xffc
    eor w0, w0, w18
    mul w18, w0, w8
    b.lo late_00770890
    cmp w0, w15
    b.ne late_00770a7c
late_007708b4:
    add x12, x12, #1
    cmp x12, #0x1a
    b.ne late_00770824
    mov x12, xzr
    nop
    adr x13, late_00772f80
late_007708cc:
    lsl x14, x12, #5
    mov w17, #0x9dc5
    mov x16, #-4
    movk w17, #0x811c, lsl #16
    ldr x15, [x13, x14]
late_007708e0:
    add x14, x15, x16
    add x16, x16, #4
    ldr w14, [x14, #4]
    cmp x16, #0xffc
    eor w14, w14, w17
    mul w17, w14, w8
    b.lo late_007708e0
    add x15, x13, x12, lsl #5
    ldr w16, [x15, #0x18]
    cmp w17, w16
    b.ne late_00770a7c
    ldr x15, [x15, #8]
    mov w17, #0x9dc5
    mov x16, #-4
    movk w17, #0x811c, lsl #16
late_0077091c:
    add x18, x15, x16
    add x16, x16, #4
    ldr w18, [x18, #4]
    cmp x16, #0xffc
    eor w18, w18, w17
    mul w17, w18, w8
    b.lo late_0077091c
    cmp w18, w14
    b.ne late_00770a7c
    add x12, x12, #1
    cmp x12, #0xb
    b.ne late_007708cc
    tbz w11, #1, late_007709dc
    mov x11, xzr
    nop
    adr x12, late_00772d60
late_0077095c:
    lsl x13, x11, #5
    mov w16, #0x9dc5
    mov x15, #-4
    movk w16, #0x811c, lsl #16
    ldr x14, [x12, x13]
late_00770970:
    add x13, x14, x15
    add x15, x15, #4
    ldr w13, [x13, #4]
    cmp x15, #0xffc
    eor w13, w13, w16
    mul w16, w13, w8
    b.lo late_00770970
    add x14, x12, x11, lsl #5
    ldr w15, [x14, #0x18]
    cmp w16, w15
    b.ne late_00770a7c
    ldr x14, [x14, #8]
    mov w16, #0x9dc5
    mov x15, #-4
    movk w16, #0x811c, lsl #16
late_007709ac:
    add x17, x14, x15
    add x15, x15, #4
    ldr w17, [x17, #4]
    cmp x15, #0xffc
    eor w17, w17, w16
    mul w16, w17, w8
    b.lo late_007709ac
    cmp w17, w13
    b.ne late_00770a7c
    add x11, x11, #1
    cmp x11, #0x11
    b.ne late_0077095c
late_007709dc:
    cmp w10, #4
    b.ne late_00770a88
    mov x10, xzr
    nop
    adr x11, late_007730e0
    mov w0, #1
late_007709f4:
    lsl x12, x10, #5
    mov w14, #0x9dc5
    mov x15, #-4
    movk w14, #0x811c, lsl #16
    ldr x13, [x11, x12]
late_00770a08:
    add x12, x13, x15
    add x15, x15, #4
    ldr w12, [x12, #4]
    cmp x15, #0xffc
    eor w12, w12, w14
    mul w14, w12, w8
    b.lo late_00770a08
    add x13, x11, x10, lsl #5
    add x15, x13, x9, lsl #2
    ldr w15, [x15, #0x10]
    cmp w14, w15
    b.ne late_00770a7c
    ldr x13, [x13, #8]
    mov w15, #0x9dc5
    mov x14, #-4
    movk w15, #0x811c, lsl #16
late_00770a48:
    add x16, x13, x14
    add x14, x14, #4
    ldr w16, [x16, #4]
    cmp x14, #0xffc
    eor w16, w16, w15
    mul w15, w16, w8
    b.lo late_00770a48
    cmp w16, w12
    b.ne late_00770a7c
    add x10, x10, #1
    cmp x10, #0x24
    b.ne late_007709f4
    b late_00770a80
late_00770a7c:
    mov w0, wzr
late_00770a80:
    ldr x30, [sp], #0x10
    ret
late_00770a88:
    mov w0, #1
    b late_00770a80
late_00770a90:
    mov w8, #0x3fc0
    mov w9, #0x3fc0
    movk w8, #0x7c, lsl #16
    movk w9, #0x7c, lsl #16
late_00770aa0:
    add x9, x9, #0x40
    dc civac, x9
    add x10, x8, #0xe8
    cmp x9, x10
    b.lo late_00770aa0
    dsb sy
    mov w9, #0x5008
    add x8, x8, #0x11, lsl #12
    movk w9, #0x7d, lsl #16
late_00770ac4:
    add x8, x8, #0x40
    dc civac, x8
    cmp x8, x9
    b.lo late_00770ac4
    dsb sy
    mov w8, #0x3000
    movk w8, #0x7e, lsl #16
    dc civac, x8
    dsb sy
    mov w8, #0x6000
    movk w8, #0x7f, lsl #16
    dc civac, x8
    dsb sy
    ret

/* Main shared page publisher; final V7.0 recognition residency branch retained. */
.global combined_main_install
combined_main_install:
    adrp x8, late_0074b000
    ldr w8, [x8]
    cbz w8, late_00770b10
    mov w0, wzr
    ret
late_00770b10:
    sub sp, sp, #0x70
    str x30, [sp, #0x20]
    stp x26, x25, [sp, #0x30]
    stp x24, x23, [sp, #0x40]
    stp x22, x21, [sp, #0x50]
    stp x20, x19, [sp, #0x60]
    mov w19, #0x3004
    movk w19, #0x79, lsl #16
    ldur w8, [x19, #-4]
    cbnz w8, late_00771014
    mov w9, #0x4731
    nop
    adr x8, late_0074b000
    movk w9, #0x554f, lsl #16
    mov w21, #1
    mov w1, #0x4801
    str w9, [x8]
    mov w2, #0x8000
    add x0, x19, #0xfc
    str w21, [x8, #4]
    mov w8, #0x4253
    add x3, sp, #0x2c
    movk w8, #0x4f47, lsl #16
    movk w1, #0x5247, lsl #16
    movk w2, #0x14, lsl #16
    stur w8, [x19, #-4]
    str w21, [x19]
    str wzr, [sp, #0x2c]
    bl late_00782278
    lsr w8, w0, #3
    adrp x20, late_0074b000
    str w0, [x20, #0x20]
    str w8, [x19, #0x14]
    ldr w8, [x20, #0x20]
    and w8, w8, #7
    str w8, [x20, #0x20]
    str w8, [x19, #4]
    ldr w8, [sp, #0x2c]
    str w8, [x19, #8]
    mrs x8, currentel
    cmp x8, #4
    b.ne late_00770fd0
    mov w8, #0x8218
    mov w9, #0x7003
    movk w8, #0xdffc, lsl #16
    movk w9, #0xdffc, lsl #16
    ldr x8, [x8]
    cmp x8, x9
    b.ne late_00770fd0
    bl late_007712e8
    cbz w0, late_00770fd0
    mov w23, #0x9dc5
    mov w24, #0x193
    mov w9, #0x9dc5
    mov x8, xzr
    movk w23, #0x811c, lsl #16
    movk w24, #0x100, lsl #16
    mov w10, #0x7c0000
    mov w11, #0x3fffc
    movk w9, #0x811c, lsl #16
late_00770c00:
    ldr w12, [x8, x10]
    cmp x8, x11
    add x8, x8, #4
    eor w9, w12, w9
    mul w9, w9, w24
    b.lo late_00770c00
    ldr w8, [x20, #0x20]
    mov w11, #0x96d5
    movk w11, #0xa5d7, lsl #16
    and w10, w8, #0xfffffffe
    cmp w10, #4
    mov w10, #0xdd77
    movk w10, #0x127, lsl #16
    csel w10, w11, w10, eq
    cmp w9, w10
    b.ne late_00771034
    mov x9, xzr
    nop
    adr x25, late_00772d60
late_00770c4c:
    add x10, x25, x9, lsl #5
    mov w13, #0x9dc5
    mov x12, #-4
    movk w13, #0x811c, lsl #16
    ldr x11, [x10, #0x10]
late_00770c60:
    add x14, x11, x12
    add x12, x12, #4
    ldr w14, [x14, #4]
    cmp x12, #0xffc
    eor w13, w14, w13
    mul w13, w13, w24
    b.lo late_00770c60
    ldr w10, [x10, #0x18]
    cmp w13, w10
    b.ne late_0077107c
    add x9, x9, #1
    cmp x9, #0x11
    b.ne late_00770c4c
    mov x9, xzr
    nop
    adr x21, late_00772f80
late_00770ca0:
    add x10, x21, x9, lsl #5
    mov w13, #0x9dc5
    mov x12, #-4
    movk w13, #0x811c, lsl #16
    ldr x11, [x10, #0x10]
late_00770cb4:
    add x14, x11, x12
    add x12, x12, #4
    ldr w14, [x14, #4]
    cmp x12, #0xffc
    eor w13, w14, w13
    mul w13, w13, w24
    b.lo late_00770cb4
    ldr w10, [x10, #0x18]
    cmp w13, w10
    b.ne late_007710c8
    add x9, x9, #1
    cmp x9, #0xb
    b.ne late_00770ca0
    mov w12, #0x703
    mov x9, xzr
    mov w10, #0x1fb
    mov w11, #0x30
    nop
    adr x22, late_00772ad0
    movk w12, #0x20, lsl #16
late_00770d04:
    madd x14, x9, x11, x22
    lsr x15, x10, x9
    mov x13, xzr
    mov w17, #0x703
    ldr x16, [x14, #0x18]
late_00770d18:
    tbnz w15, #0, late_00770d28
    ldr x18, [x14]
    add x18, x17, x18
    b late_00770d34
late_00770d28:
    ldur x18, [x14, #0x10]
    and x18, x18, #0xfffffffffffff000
    ldr x18, [x13, x18]
late_00770d34:
    add x17, x17, #1, lsl #12
    str x18, [x16, x13]
    add x13, x13, #8
    cmp x17, x12
    b.ne late_00770d18
    add x9, x9, #1
    cmp x9, #0xc
    b.ne late_00770d04
    tbz w8, #1, late_00770d7c
    mov x26, xzr
late_00770d5c:
    add x0, x25, x26
    bl late_00771504
    add x0, x25, x26
    bl late_00771548
    add x26, x26, #0x20
    cmp x26, #0x220
    b.ne late_00770d5c
    ldr w8, [x20, #0x20]
late_00770d7c:
    and w8, w8, #0xfffffffe
    cmp w8, #4
    b.ne late_00770de4
    mov x8, xzr
    nop
    adr x9, late_007730e0
    mov w10, #0x703
late_00770d98:
    add x12, x9, x8, lsl #5
    mov x11, xzr
    ldp x13, x14, [x12]
    lsr x15, x13, #9
    and x12, x13, #0xffffffffffe00000
    orr x13, x14, x10
    and x14, x15, #0xff8
late_00770db4:
    ldr x15, [x22, x11]
    cmp x12, x15
    b.ne late_00770dcc
    add x15, x22, x11
    ldr x15, [x15, #0x18]
    str x13, [x15, x14]
late_00770dcc:
    add x11, x11, #0x30
    cmp x11, #0x240
    b.ne late_00770db4
    add x8, x8, #1
    cmp x8, #0x24
    b.ne late_00770d98
late_00770de4:
    mov x25, xzr
late_00770de8:
    add x0, x21, x25
    bl late_00771504
    add x0, x21, x25
    bl late_00771548
    add x25, x25, #0x20
    cmp x25, #0x160
    b.ne late_00770de8
    ldrb w8, [x20, #0x20]
    b late_00771114
late_00770e0c:
    mov x8, xzr
    mov w9, #0x30
late_00770e14:
    madd x10, x8, x9, x22
    ldr x11, [x10, #0x18]
    and x10, x11, #0xffffffffffffffc0
    add x11, x11, #1, lsl #12
late_00770e24:
    cmp x10, x11
    b.hs late_00770e38
    dc civac, x10
    add x10, x10, #0x40
    b late_00770e24
late_00770e38:
    dsb sy
    add x8, x8, #1
    cmp x8, #0xc
    b.ne late_00770e14
    bl late_007712e8
    cbz w0, late_00771190
    bl prepared
    cbz w0, late_00771190
    mrs x23, daif
    msr daifset, #0xf
    ldr w8, [x20, #0x20]
    and w8, w8, #0xfffffffe
    cmp w8, #4
    b.ne late_00770e78
    bl late_00771598
    cbz w0, late_00771298
late_00770e78:
    mov w0, #1
    mov w24, #1
    bl late_007776b4
    bl late_007707b8
    cbz w0, late_00771228
    mov w8, #4
    adrp x9, late_0074b000
    add x9, x9, #4
    str w8, [x9]
    str w24, [x9, #8]
    ldrb w8, [x20, #0x20]
    tbz w8, #1, late_00770eb4
    bl og_hq_union_adopt
    cmp w0, #1
    b.ne late_00771228
late_00770eb4:
    mov x8, xzr
    add x9, x19, #0x204
    adrp x10, late_00772000
    add x10, x10, #0xd30
    mov w11, #0x30
late_00770ec8:
    ldr w12, [x10, x8]
    add x8, x8, #4
    cmp x8, #0x10
    umaddl x12, w12, w11, x22
    ldr x13, [x12, #8]
    ldr x12, [x12, #0x18]
    orr x12, x12, #3
    stp x12, x13, [sp, #0x10]
    ldr x12, [sp, #0x18]
    stur x12, [x9, #-8]
    ldr x12, [sp, #0x10]
    str x12, [x9], #0x10
    b.ne late_00770ec8
    mov x8, xzr
    mov w9, #0x703
late_00770f04:
    add x11, x21, x8, lsl #5
    add x13, x19, x8, lsl #4
    mov x10, xzr
    ldr x12, [x11], #8
    add x13, x13, #0x1fc
    lsr x14, x12, #9
    and x12, x12, #0xffffffffffe00000
    and x14, x14, #0xff8
late_00770f24:
    ldr x15, [x22, x10]
    cmp x12, x15
    b.ne late_00770f58
    add x15, x22, x10
    ldr x16, [x11]
    ldr x15, [x15, #0x18]
    orr x16, x16, x9
    add x15, x15, x14
    stp x16, x15, [sp]
    ldr x15, [sp, #8]
    str x15, [x13, #0x40]
    ldr x15, [sp]
    str x15, [x13, #0x48]
late_00770f58:
    add x10, x10, #0x30
    cmp x10, #0x240
    b.ne late_00770f24
    add x8, x8, #1
    cmp x8, #0xb
    b.ne late_00770f04
    mov w8, #0x3004
    mov w9, #4
    movk w8, #0x79, lsl #16
    str w9, [x8], #0xffffffffffffffbc
late_00770f80:
    add x8, x8, #0x40
    dc civac, x8
    add x9, x19, #0x2bc
    cmp x8, x9
    b.lo late_00770f80
    dsb sy
    mov w8, #0x7ed0
    msr daif, x23
    movk w8, #0x42, lsl #16
    blr x8
    cbz w0, late_00770fb0
    bl late_00782be0
late_00770fb0:
    bl late_00783a0c
    mov w8, #0x3000
    str w0, [x19, #0x10]
    mov w0, #1
    movk w8, #0x79, lsl #16
    dc civac, x8
    dsb sy
    b late_00771018
late_00770fd0:
    adrp x8, late_0074b000
    add x8, x8, #4
    mov w10, #2
    ldr w9, [x8, #4]
    orr w9, w9, #1
    str w9, [x8, #4]
    str w10, [x8]
    mov w8, #0xb000
    str w10, [x19]
    movk w8, #0x74, lsl #16
    str w21, [x19, #0xc]
    dc civac, x8
    mov w8, #0x3000
    dsb sy
    movk w8, #0x79, lsl #16
    dc civac, x8
    dsb sy
late_00771014:
    mov w0, wzr
late_00771018:
    ldp x20, x19, [sp, #0x60]
    ldr x30, [sp, #0x20]
    ldp x22, x21, [sp, #0x50]
    ldp x24, x23, [sp, #0x40]
    ldp x26, x25, [sp, #0x30]
    add sp, sp, #0x70
    ret
late_00771034:
    adrp x8, late_0074b000
    add x8, x8, #4
    mov w10, #2
    ldr w9, [x8, #4]
    orr w9, w9, #2
    str w9, [x8, #4]
    str w10, [x8]
    mov w8, #0xb000
    str w10, [x19]
    movk w8, #0x74, lsl #16
    str w10, [x19, #0xc]
    dc civac, x8
    mov w8, #0x3000
    dsb sy
    movk w8, #0x79, lsl #16
    dc civac, x8
    dsb sy
    b late_00771014
late_0077107c:
    adrp x8, late_0074b000
    add x8, x8, #4
    ldr w9, [x8, #4]
    orr w9, w9, #4
    str w9, [x8, #4]
    mov w9, #2
    str w9, [x8]
    mov w8, #4
    str w9, [x19]
    str w8, [x19, #0xc]
    mov w8, #0xb000
    movk w8, #0x74, lsl #16
    dc civac, x8
    dsb sy
    mov w8, #0x3000
    movk w8, #0x79, lsl #16
    dc civac, x8
    dsb sy
    b late_00771014
late_007710c8:
    adrp x8, late_0074b000
    add x8, x8, #4
    ldr w9, [x8, #4]
    orr w9, w9, #8
    str w9, [x8, #4]
    mov w9, #2
    str w9, [x8]
    mov w8, #8
    str w9, [x19]
    str w8, [x19, #0xc]
    mov w8, #0xb000
    movk w8, #0x74, lsl #16
    dc civac, x8
    dsb sy
    mov w8, #0x3000
    movk w8, #0x79, lsl #16
    dc civac, x8
    dsb sy
    b late_00771014
late_00771114:
    mov w9, #0x8004
    mov w10, #0x9dc5
    mov x8, #-4
    movk w9, #0xe155, lsl #16
    movk w10, #0x811c, lsl #16
late_00771128:
    ldr w11, [x8, x9]
    add x8, x8, #4
    cmp x8, #0xffc
    eor w10, w11, w10
    mul w10, w10, w24
    b.lo late_00771128
    mov w8, #0xa15f
    movk w8, #0xc475, lsl #16
    cmp w10, w8
    b.ne late_007711dc
    mov x8, xzr
late_00771154:
    add x9, x8, #0x73d, lsl #12
    cmp x8, #0xffc
    add x8, x8, #4
    ldr w9, [x9]
    eor w9, w9, w23
    mul w23, w9, w24
    b.lo late_00771154
    mov w8, #0x3c06
    movk w8, #0x99, lsl #16
    cmp w23, w8
    b.ne late_007711dc
    nop
    adr x0, late_00773560
    bl late_00771548
    b late_00770e0c
late_00771190:
    adrp x8, late_0074b000
    add x8, x8, #4
    ldr w9, [x8, #4]
    orr w9, w9, #0x10
    str w9, [x8, #4]
    mov w9, #2
    str w9, [x8]
    mov w8, #0x10
    str w9, [x19]
    str w8, [x19, #0xc]
    mov w8, #0xb000
    movk w8, #0x74, lsl #16
    dc civac, x8
    dsb sy
    mov w8, #0x3000
    movk w8, #0x79, lsl #16
    dc civac, x8
    dsb sy
    b late_00771014
late_007711dc:
    adrp x8, late_0074b000
    add x8, x8, #4
    ldr w9, [x8, #4]
    orr w9, w9, #8
    str w9, [x8, #4]
    mov w9, #2
    str w9, [x8]
    mov w8, #8
    str w9, [x19]
    str w8, [x19, #0xc]
    mov w8, #0xb000
    movk w8, #0x74, lsl #16
    dc civac, x8
    dsb sy
    mov w8, #0x3000
    movk w8, #0x79, lsl #16
    dc civac, x8
    dsb sy
    b late_00771014
late_00771228:
    mov w0, wzr
    bl late_007776b4
    ldr w8, [x20, #0x20]
    and w8, w8, #0xfffffffe
    cmp w8, #4
    b.ne late_00771244
    bl late_00771724
late_00771244:
    adrp x8, late_0074b000
    add x8, x8, #4
    str wzr, [x8, #8]
    msr daif, x23
    ldr w9, [x8, #4]
    orr w9, w9, #0x20
    str w9, [x8, #4]
    mov w9, #2
    str w9, [x8]
    mov w8, #0x20
    str w9, [x19]
    str w8, [x19, #0xc]
    mov w8, #0xb000
    movk w8, #0x74, lsl #16
    dc civac, x8
    dsb sy
    mov w8, #0x3000
    movk w8, #0x79, lsl #16
    dc civac, x8
    dsb sy
    b late_00771014
late_00771298:
    msr daif, x23
    adrp x8, late_0074b000
    add x8, x8, #4
    ldr w9, [x8, #4]
    orr w9, w9, #0x40
    str w9, [x8, #4]
    mov w9, #2
    str w9, [x8]
    mov w8, #0x40
    str w9, [x19]
    str w8, [x19, #0xc]
    mov w8, #0xb000
    movk w8, #0x74, lsl #16
    dc civac, x8
    dsb sy
    mov w8, #0x3000
    movk w8, #0x79, lsl #16
    dc civac, x8
    dsb sy
    b late_00771018
late_007712e8:
    mov w8, #0x193
    mov x9, xzr
    mov w10, #0x30
    movk w8, #0x100, lsl #16
    nop
    adr x11, late_00772ad0
    mov w12, #0x1fb
late_00771304:
    madd x14, x9, x10, x11
    ldp x13, x14, [x14, #8]
    ldr x13, [x13]
    cmp x13, x14
    b.ne late_007714fc
    lsr x14, x12, x9
    tbz w14, #0, late_0077135c
    mov w14, #0x9dc5
    and x13, x13, #0xfffffffffffff000
    mov x15, #-4
    movk w14, #0x811c, lsl #16
late_00771330:
    add x16, x13, x15
    add x15, x15, #4
    ldr w16, [x16, #4]
    cmp x15, #0xffc
    eor w14, w16, w14
    mul w14, w14, w8
    b.lo late_00771330
    madd x13, x9, x10, x11
    ldr w13, [x13, #0x20]
    cmp w14, w13
    b.ne late_007714fc
late_0077135c:
    add x9, x9, #1
    cmp x9, #0xc
    b.ne late_00771304
    adrp x9, late_0074b000
    mov x12, xzr
    nop
    adr x10, late_00773598
    ldr w11, [x9, #0x20]
    and x9, x11, #1
late_00771380:
    add x14, x10, x12, lsl #5
    mov w17, #0x9dc5
    mov x16, #-4
    movk w17, #0x811c, lsl #16
    ldr x15, [x14, #8]
late_00771394:
    add x13, x15, x16
    add x16, x16, #4
    ldr w13, [x13, #4]
    cmp x16, #0xffc
    eor w13, w13, w17
    mul w17, w13, w8
    b.lo late_00771394
    add x14, x14, x9, lsl #2
    ldr w14, [x14, #0x10]
    cmp w17, w14
    b.ne late_007714fc
    lsl x14, x12, #5
    mov w16, #0x9dc5
    mov x15, #-4
    movk w16, #0x811c, lsl #16
    ldr x14, [x10, x14]
late_007713d4:
    add x17, x14, x15
    add x15, x15, #4
    ldr w17, [x17, #4]
    cmp x15, #0xffc
    eor w17, w17, w16
    mul w16, w17, w8
    b.lo late_007713d4
    cmp w17, w13
    b.ne late_007714fc
    add x12, x12, #1
    cmp x12, #0x1a
    b.ne late_00771380
    mov x12, xzr
    nop
    adr x13, late_00772d60
late_00771410:
    lsl x14, x12, #5
    mov w16, #0x9dc5
    mov x15, #-4
    movk w16, #0x811c, lsl #16
    ldr x14, [x13, x14]
late_00771424:
    add x17, x14, x15
    add x15, x15, #4
    ldr w17, [x17, #4]
    cmp x15, #0xffc
    eor w16, w17, w16
    mul w16, w16, w8
    b.lo late_00771424
    add x14, x13, x12, lsl #5
    ldr w14, [x14, #0x1c]
    cmp w16, w14
    b.ne late_007714fc
    add x12, x12, #1
    cmp x12, #0x11
    b.ne late_00771410
    and w11, w11, #0xfffffffe
    cmp w11, #4
    b.ne late_007714e4
    add x12, x10, x9, lsl #2
    mov x11, xzr
    nop
    adr x13, late_007730e0
    add x12, x12, #0x10
late_0077147c:
    add x15, x13, x11, lsl #5
    mov x16, xzr
    ldr w14, [x15, #0x18]
    ldr x15, [x15]
late_0077148c:
    ldr x17, [x10, x16]
    cmp x17, x15
    b.ne late_0077149c
    ldr w14, [x12, x16]
late_0077149c:
    add x16, x16, #0x20
    cmp x16, #0x340
    b.ne late_0077148c
    mov w17, #0x9dc5
    mov x16, #-4
    movk w17, #0x811c, lsl #16
late_007714b4:
    add x18, x15, x16
    add x16, x16, #4
    ldr w18, [x18, #4]
    cmp x16, #0xffc
    eor w17, w18, w17
    mul w17, w17, w8
    b.lo late_007714b4
    cmp w17, w14
    b.ne late_007714fc
    add x11, x11, #1
    cmp x11, #0x24
    b.ne late_0077147c
late_007714e4:
    mov w8, #0x3400
    movk w8, #0x44, lsl #16
    ldr w8, [x8]
    cmp w8, w9
    cset w0, eq
    ret
late_007714fc:
    mov w0, wzr
    ret
late_00771504:
    mov x8, xzr
late_00771508:
    ldp x10, x9, [x0, #8]
    ldr x9, [x8, x9]
    str x9, [x10, x8]
    add x8, x8, #8
    cmp x8, #1, lsl #12
    b.ne late_00771508
    ldr x9, [x0, #8]
    and x8, x9, #0xffffffffffffffc0
    add x9, x9, #1, lsl #12
late_0077152c:
    cmp x8, x9
    b.hs late_00771540
    dc civac, x8
    add x8, x8, #0x40
    b late_0077152c
late_00771540:
    dsb sy
    ret
late_00771548:
    mov x8, xzr
    mov w9, #0x703
    nop
    adr x10, late_00772ad0
late_00771558:
    ldr x11, [x0]
    ldr x12, [x10, x8]
    and x13, x11, #0xffffffffffe00000
    cmp x13, x12
    b.ne late_00771588
    add x12, x10, x8
    lsr x11, x11, #9
    ldr x13, [x0, #8]
    ldr x12, [x12, #0x18]
    and x11, x11, #0xff8
    orr x13, x13, x9
    str x13, [x12, x11]
late_00771588:
    add x8, x8, #0x30
    cmp x8, #0x240
    b.ne late_00771558
    ret
late_00771598:
    mov x8, xzr
    nop
    adr x9, late_007738e8
late_007715a4:
    add x10, x9, x8
    ldr x11, [x10]
    ldr w11, [x11]
    ldr w10, [x10, #8]
    cmp w11, w10
    b.ne late_0077171c
    add x8, x8, #0x10
    cmp x8, #0x70
    b.ne late_007715a4
    mov x8, xzr
    nop
    adr x10, late_00773958
late_007715d4:
    ldr x11, [x10, x8]
    ldr w11, [x11]
    cmn w11, #1
    b.ne late_0077171c
    add x8, x8, #0x10
    cmp x8, #0x480
    b.ne late_007715d4
    mov x14, xzr
    adrp x8, late_00772000
    add x8, x8, #0xd40
    mov w15, #1
    nop
    adr x11, late_00773dd8
late_00771608:
    ldr x14, [x8, x14, lsl #3]
    mov x13, xzr
    mov w12, w15
late_00771614:
    ldr w15, [x14, x13]
    ldr w16, [x11, x13]
    cmp w15, w16
    b.ne late_0077171c
    add x13, x13, #4
    cmp x13, #0xc
    b.ne late_00771614
    mov w15, wzr
    mov w14, #1
    tbnz w12, #0, late_00771608
    mov x11, xzr
late_00771640:
    add x12, x10, x11, lsl #4
    ldr x13, [x12]
    ldr w14, [x12, #0xc]
    and x12, x13, #0xffffffffffffffc0
    str w14, [x13], #4
late_00771654:
    cmp x12, x13
    b.hs late_00771668
    dc civac, x12
    add x12, x12, #0x40
    b late_00771654
late_00771668:
    dsb sy
    add x11, x11, #1
    cmp x11, #0x48
    b.ne late_00771640
    mov x10, xzr
late_0077167c:
    add x11, x9, x10, lsl #4
    ldr x12, [x11]
    ldr w13, [x11, #0xc]
    and x11, x12, #0xffffffffffffffc0
    str w13, [x12], #4
late_00771690:
    cmp x11, x12
    b.hs late_007716a4
    dc civac, x11
    add x11, x11, #0x40
    b late_00771690
late_007716a4:
    dsb sy
    add x10, x10, #1
    cmp x10, #7
    b.ne late_0077167c
    mov w9, #0x810
    mov w10, #0xef0
    mov w11, #0x200
    mov x0, xzr
    mov w12, #1
    movk w9, #0xd28e, lsl #16
    movk w10, #0xf2a0, lsl #16
    movk w11, #0xd61f, lsl #16
late_007716d4:
    ldr x16, [x8, x0, lsl #3]
    mov w13, w12
    and x14, x16, #0xffffffffffffffc0
    add x15, x16, #0xc
    str w9, [x16]
    cmp x14, x15
    str w10, [x16, #4]
    str w11, [x16, #8]
    b.hs late_00771708
late_007716f8:
    dc civac, x14
    add x14, x14, #0x40
    cmp x14, x15
    b.lo late_007716f8
late_00771708:
    dsb sy
    mov w12, wzr
    mov w0, #1
    tbnz w13, #0, late_007716d4
    b late_00771720
late_0077171c:
    mov w0, wzr
late_00771720:
    ret
late_00771724:
    mov x8, xzr
    nop
    adr x9, late_007738e8
late_00771730:
    add x10, x9, x8, lsl #4
    ldr x11, [x10]
    ldr w12, [x10, #8]
    and x10, x11, #0xffffffffffffffc0
    str w12, [x11], #4
late_00771744:
    cmp x10, x11
    b.hs late_00771758
    dc civac, x10
    add x10, x10, #0x40
    b late_00771744
late_00771758:
    dsb sy
    add x8, x8, #1
    cmp x8, #7
    b.ne late_00771730
    mov x8, xzr
    nop
    adr x9, late_00773958
    mov w10, #-1
late_00771778:
    lsl x11, x8, #4
    ldr x12, [x9, x11]
    and x11, x12, #0xffffffffffffffc0
    str w10, [x12], #4
late_00771788:
    cmp x11, x12
    b.hs late_0077179c
    dc civac, x11
    add x11, x11, #0x40
    b late_00771788
late_0077179c:
    dsb sy
    add x8, x8, #1
    cmp x8, #0x48
    b.ne late_00771778
    mov w9, #0x4390
    mov w10, #0x18d0
    mov w11, #0x200
    mov x14, xzr
    mov w12, #1
    adrp x8, late_00772000
    add x8, x8, #0xd40
    movk w9, #0xd280, lsl #16
    movk w10, #0xf2bc, lsl #16
    movk w11, #0xd61f, lsl #16
late_007717d4:
    ldr x16, [x8, x14, lsl #3]
    mov w13, w12
    and x14, x16, #0xffffffffffffffc0
    add x15, x16, #0xc
    str w9, [x16]
    cmp x14, x15
    str w10, [x16, #4]
    str w11, [x16, #8]
    b.hs late_00771808
late_007717f8:
    dc civac, x14
    add x14, x14, #0x40
    cmp x14, x15
    b.lo late_007717f8
late_00771808:
    dsb sy
    mov w12, wzr
    mov w14, #1
    tbnz w13, #0, late_007717d4
    ret
late_0077181c:
    str x30, [sp, #-0x10]!
    mov w8, #0x8b30
    movk w8, #0xe051, lsl #16
    blr x8
    mov w8, #0x48c
    nop
    adr x2, late_00773580
    movk w8, #0xe145, lsl #16
    mov x1, xzr
    mov w3, #0xc01
    blr x8
late_00771848:
    wfe
    b late_00771848
late_00771850:
    sub sp, sp, #0x150
    stp x29, x30, [sp, #0xf0]
    stp x28, x27, [sp, #0x100]
    stp x26, x25, [sp, #0x110]
    stp x24, x23, [sp, #0x120]
    stp x22, x21, [sp, #0x130]
    stp x20, x19, [sp, #0x140]
    movi v0.2d, #0000000000000000
    mov w8, #0x3332
    str xzr, [sp, #0xe0]
    movk w8, #0x4c52, lsl #16
    nop
    adr x9, late_0074b100
    str w8, [sp, #0xec]
    mov w8, #1
    mov w20, #0x3008
    str w8, [sp, #0xe8]
    movk w20, #0x79, lsl #16
    stp q0, q0, [sp, #0xb0]
    str q0, [sp, #0xd0]
    ldr w8, [sp, #0xec]
    str w8, [x9]
    ldr w8, [sp, #0xe8]
    str w8, [x9, #4]
    ldr q0, [sp, #0xb0]
    ldr q1, [sp, #0xc0]
    ldr q2, [sp, #0xd0]
    ldr x8, [sp, #0xe0]
    str x8, [x9, #0x38]
    stur q2, [x9, #0x28]
    stur q1, [x9, #0x18]
    stur q0, [x9, #8]
    ldr w0, [x20, #0x10]
    bl late_00781084
    mov x8, xzr
    nop
    adr x9, late_0074b200
late_007718e4:
    str wzr, [x9, x8]
    add x8, x8, #4
    cmp x8, #0x58
    b.ne late_007718e4
    mov w8, #0x4352
    adrp x11, late_0074b000
    mov x9, xzr
    movk w8, #0x4c52, lsl #16
    add w10, w8, #0x2fb
    str w10, [x11, #0x200]
    nop
    adr x10, late_0074b300
late_00771914:
    str wzr, [x10, x9]
    add x9, x9, #4
    cmp x9, #0x20
    b.ne late_00771914
    add w10, w8, #0x104
    adrp x11, late_0074b000
    mov x9, xzr
    str w10, [x11, #0x300]
    nop
    adr x10, late_0074b380
late_0077193c:
    str wzr, [x10, x9]
    add x9, x9, #4
    cmp x9, #0x60
    b.ne late_0077193c
    add w10, w8, #0xcf2
    adrp x11, late_0074b000
    mov x9, xzr
    str w10, [x11, #0x380]
    nop
    adr x10, late_0074b400
late_00771964:
    str wzr, [x10, x9]
    add x9, x9, #4
    cmp x9, #0x50
    b.ne late_00771964
    adrp x9, late_0074b000
    mov w10, #0x4253
    str w8, [x9, #0x400]
    movk w10, #0x4f47, lsl #16
    ldr w8, [x20]
    ldur w9, [x20, #-8]
    cmp w9, w10
    b.ne late_007719ac
    ldur w9, [x20, #-4]
    cmp w9, #4
    ccmp w8, #1, #0, eq
    ccmp w8, #6, #2, hi
    cset w19, lo
    b late_007719b0
late_007719ac:
    mov w19, wzr
late_007719b0:
    mov w8, #1
    tbnz w19, #0, late_007719d0
    cbnz w8, late_007719d0
    adrp x8, late_0074b000
    mov w9, #4
    mov w19, #1
    str w9, [x8, #0x104]
    b late_00772510
late_007719d0:
    cbz w8, late_007719e0
    mov w21, #1
    mov w20, #0xa
    b late_007719f8
late_007719e0:
    ldr w8, [x20]
    and w8, w8, #0xfffffffe
    cmp w8, #4
    mov w8, #9
    cset w21, eq
    cinc x20, x8, eq
late_007719f8:
    mov w9, #0x7850
    movk w9, #0xdffc, lsl #16
    ldr x10, [x9]
    mvn w8, w10
    tst x8, #3
    mov x8, #-0xd000
    movk x8, #0xff8b, lsl #16
    b.ne late_00771a34
    and x10, x10, #0xfffffffff000
    mov w12, #0x878
    add x11, x10, x8
    orr x10, x10, x12
    cmn x11, #0xd, lsl #12
    csel x10, xzr, x10, lo
    b late_00771a38
late_00771a34:
    mov x10, xzr
late_00771a38:
    str x10, [sp, #0x60]
    ldur x10, [x9, #-0x20]
    mvn w11, w10
    tst x11, #3
    b.ne late_00771a68
    and x10, x10, #0xfffffffff000
    mov w12, #0x460
    add x11, x10, x8
    orr x10, x10, x12
    cmn x11, #0xd, lsl #12
    csel x10, xzr, x10, lo
    b late_00771a6c
late_00771a68:
    mov x10, xzr
late_00771a6c:
    str x10, [sp, #0x68]
    ldr x10, [x9]
    mvn w11, w10
    tst x11, #3
    b.ne late_00771a9c
    and x10, x10, #0xfffffffff000
    mov w12, #0x910
    add x11, x10, x8
    orr x10, x10, x12
    cmn x11, #0xd, lsl #12
    csel x10, xzr, x10, lo
    b late_00771aa0
late_00771a9c:
    mov x10, xzr
late_00771aa0:
    str x10, [sp, #0x70]
    ldur x10, [x9, #-0x38]
    mvn w11, w10
    tst x11, #3
    b.ne late_00771ad0
    and x10, x10, #0xfffffffff000
    mov w12, #0x128
    add x11, x10, x8
    orr x10, x10, x12
    cmn x11, #0xd, lsl #12
    csel x10, xzr, x10, lo
    b late_00771ad4
late_00771ad0:
    mov x10, xzr
late_00771ad4:
    str x10, [sp, #0x78]
    ldr x10, [x9, #8]
    mvn w11, w10
    tst x11, #3
    b.ne late_00771b00
    and x10, x10, #0xfffffffff000
    add x11, x10, x8
    orr x10, x10, #0x800
    cmn x11, #0xd, lsl #12
    csel x10, xzr, x10, lo
    b late_00771b04
late_00771b00:
    mov x10, xzr
late_00771b04:
    str x10, [sp, #0x80]
    ldr x10, [x9]
    mvn w11, w10
    tst x11, #3
    b.ne late_00771b34
    and x10, x10, #0xfffffffff000
    mov w12, #0x8c8
    add x11, x10, x8
    orr x10, x10, x12
    cmn x11, #0xd, lsl #12
    csel x10, xzr, x10, lo
    b late_00771b38
late_00771b34:
    mov x10, xzr
late_00771b38:
    str x10, [sp, #0x88]
    ldr x10, [x9]
    mvn w11, w10
    tst x11, #3
    b.ne late_00771b68
    and x10, x10, #0xfffffffff000
    mov w12, #0x8e0
    add x11, x10, x8
    orr x10, x10, x12
    cmn x11, #0xd, lsl #12
    csel x10, xzr, x10, lo
    b late_00771b6c
late_00771b68:
    mov x10, xzr
late_00771b6c:
    str x10, [sp, #0x90]
    ldur x10, [x9, #-0x38]
    mvn w11, w10
    tst x11, #3
    b.ne late_00771b9c
    and x10, x10, #0xfffffffff000
    mov w12, #0x170
    add x11, x10, x8
    orr x10, x10, x12
    cmn x11, #0xd, lsl #12
    csel x10, xzr, x10, lo
    b late_00771ba0
late_00771b9c:
    mov x10, xzr
late_00771ba0:
    str x10, [sp, #0x98]
    ldur x10, [x9, #-0x38]
    mvn w11, w10
    tst x11, #3
    b.ne late_00771bd0
    and x10, x10, #0xfffffffff000
    mov w12, #0x158
    add x11, x10, x8
    orr x10, x10, x12
    cmn x11, #0xd, lsl #12
    csel x10, xzr, x10, lo
    b late_00771bd4
late_00771bd0:
    mov x10, xzr
late_00771bd4:
    str x10, [sp, #0xa0]
    ldr x9, [x9]
    mvn w10, w9
    tst x10, #3
    b.ne late_00771c04
    and x9, x9, #0xfffffffff000
    mov w10, #0x598
    add x8, x9, x8
    orr x9, x9, x10
    cmn x8, #0xd, lsl #12
    csel x8, xzr, x9, lo
    b late_00771c08
late_00771c04:
    mov x8, xzr
late_00771c08:
    cmp w19, #0
    mov w9, #8
    str x8, [sp, #0xa8]
    csel x26, xzr, x9, ne
    add x8, sp, #0x60
    mov x9, x26
late_00771c20:
    ldr x10, [x8, x9, lsl #3]
    cbz x10, late_00772500
    add x9, x9, #1
    cmp x9, x20
    b.lo late_00771c20
    cbz w19, late_00771f64
    mov w9, #0xf3dc
    mov x8, xzr
    adrp x10, late_00776000
    add x10, x10, #0x838
    movk w9, #0xe150, lsl #16
late_00771c4c:
    add w11, w8, w9
    and x11, x11, #0xfffffffc
    ldr w11, [x11]
    ldr w12, [x10, x8]
    cmp w11, w12
    b.ne late_00772540
    add x8, x8, #4
    cmp x8, #0x18
    b.ne late_00771c4c
    mov w9, #0x2a30
    mov x8, xzr
    adrp x10, late_00776000
    add x10, x10, #0x850
    movk w9, #0xe152, lsl #16
late_00771c84:
    add w11, w8, w9
    and x11, x11, #0xfffffffc
    ldr w11, [x11]
    ldr w12, [x10, x8]
    cmp w11, w12
    b.ne late_0077254c
    add x8, x8, #4
    cmp x8, #0x18
    b.ne late_00771c84
    mov w8, #0x10
    mov w9, #0x200
    mov w14, #0x10
    mov w12, #0x47f0
    mov x10, xzr
    movk w8, #0xf2a0, lsl #16
    movk w9, #0xd61f, lsl #16
    movk w14, #0xd280, lsl #16
    mov w15, #1
    adrp x11, late_00772000
    add x11, x11, #0xd20
    movk w12, #0xa9bf, lsl #16
    nop
    adr x13, late_0074b140
late_00771ce0:
    ldr x0, [x11, x10, lsl #3]
    ldr w16, [x0, #4]
    ldr w18, [x0, #8]
    ldr w17, [x0]
    and w1, w16, #0xffe0001f
    cmp w17, w12
    and w17, w18, #0xffe0001f
    ccmp w1, w14, #0, eq
    ccmp w17, w8, #0, eq
    b.ne late_007725b0
    mov w17, w15
    ldr w15, [x0, #0xc]
    cmp w15, w9
    b.ne late_007725b0
    lsl w18, w18, #0xb
    mov w15, wzr
    bfxil w18, w16, #5, #0x10
    str x18, [x13, x10, lsl #3]
    mov w10, #1
    tbnz w17, #0, late_00771ce0
    mov w12, #0x5310
    mov w13, #0x201f
    mov w15, #0xd6e0
    mov w16, #0x6000
    mov w0, #0x3800
    mov x10, xzr
    mov x11, xzr
    movk w12, #0xe062, lsl #16
    movk w13, #0xd503, lsl #16
    add w14, w14, #0x70, lsl #12
    movk w15, #0xb08f, lsl #16
    movk w16, #0xb944, lsl #16
    adrp x17, late_00776000
    add x17, x17, #0x8b0
    nop
    adr x18, late_0074b150
    movk w0, #0x44, lsl #16
late_00771d74:
    ldr w1, [x10, x12]
    cmp w1, w15
    b.ne late_00771dc4
    add x1, x12, x10
    ldr w2, [x1, #4]
    cmp w2, w16
    b.ne late_00771dc4
    ldr w1, [x1, #8]
    ldr w2, [x17, x11, lsl #2]
    cmp w1, w2
    b.ne late_00771dc4
    add x2, x12, x10
    ldr w2, [x2, #0xc]
    cmp w2, w13
    b.ne late_00771dc4
    add x2, x12, x11, lsl #4
    ubfiz x1, x1, #2, #0x1a
    orr x2, x2, #8
    add x1, x2, x1
    b late_00771e0c
late_00771dc4:
    cmp x11, #2
    b.hi late_00772618
    ldr w1, [x10, x12]
    cmp w14, w1
    b.ne late_00772618
    add x1, x12, x10
    add w3, w8, #0x880
    ldr w2, [x1, #4]
    cmp w2, w3
    b.ne late_00772618
    ldr w1, [x1, #8]
    cmp w1, w9
    b.ne late_00772618
    add x1, x12, x10
    ldr w1, [x1, #0xc]
    cmp w1, w13
    b.ne late_00772618
    add x1, x10, x0
late_00771e0c:
    add x10, x10, #0x10
    str x1, [x18, x11, lsl #3]
    add x11, x11, #1
    cmp x10, #0x70
    add w14, w14, #0x200
    b.ne late_00771d74
    mov x8, xzr
    adrp x9, late_00776000
    add x9, x9, #0x8d0
    mov w10, #-0x1e900000
    adrp x11, late_00776000
    add x11, x11, #0x8f0
late_00771e3c:
    ldr w12, [x9, x8]
    add w12, w12, w10
    ldr w12, [x12]
    ldr w13, [x11, x8]
    cmp w12, w13
    b.ne late_00772624
    add x8, x8, #4
    cmp x8, #0x1c
    b.ne late_00771e3c
    mov w9, #0xc080
    mov w10, #0x3bec
    mov x8, xzr
    movk w9, #0xe0c8, lsl #16
    movk w10, #0x1f37, lsl #16
    nop
    adr x11, late_00776f40
late_00771e7c:
    and x12, x8, x10
    add x12, x9, x12
    ldr w12, [x12, #0x390]
    ldr w13, [x11, x8]
    cmp w12, w13
    b.ne late_00772630
    add x8, x8, #4
    cmp x8, #0x10
    b.ne late_00771e7c
    mov w9, #0x93ac
    mov x8, xzr
    nop
    adr x10, late_00776f50
    movk w9, #0xe151, lsl #16
late_00771eb4:
    add w11, w9, #0x1ec
    and x11, x11, #0xfffffffc
    ldr w11, [x11]
    ldr w12, [x10, x8, lsl #2]
    cmp w11, w12
    b.ne late_0077263c
    add x11, x10, x8, lsl #2
    and x12, x9, #0xfffffffc
    ldr w12, [x12]
    ldr w11, [x11, #0x10]
    cmp w12, w11
    b.ne late_0077263c
    add x8, x8, #1
    add x9, x9, #4
    cmp x8, #4
    b.ne late_00771eb4
    mov w9, #0xc874
    mov x8, xzr
    adrp x10, late_00776000
    add x10, x10, #0xf20
    movk w9, #0xe151, lsl #16
late_00771f08:
    add w11, w8, w9
    and x11, x11, #0xfffffffc
    ldr w11, [x11]
    ldr w12, [x10, x8]
    cmp w11, w12
    b.ne late_00772648
    add x8, x8, #4
    cmp x8, #0x10
    b.ne late_00771f08
    mov w9, #0xec44
    mov x8, xzr
    adrp x10, late_00776000
    add x10, x10, #0xf00
    movk w9, #0xe062, lsl #16
late_00771f40:
    add w11, w8, w9
    and x11, x11, #0xfffffffc
    ldr w11, [x11]
    ldr w12, [x10, x8]
    cmp w11, w12
    b.ne late_00772654
    add x8, x8, #4
    cmp x8, #0x10
    b.ne late_00771f40
late_00771f64:
    mov w23, #0xb088
    mov x8, xzr
    adrp x9, late_00776000
    add x9, x9, #0xf10
    movk w23, #0xe062, lsl #16
late_00771f78:
    add w10, w8, w23
    and x10, x10, #0xfffffffc
    ldr w10, [x10]
    ldr w11, [x9, x8]
    cmp w10, w11
    b.ne late_00772534
    add x8, x8, #4
    cmp x8, #0x10
    b.ne late_00771f78
    cbz w21, late_00771fe0
    mov w9, #0x3950
    mov w10, #0xc6ac
    mov x8, xzr
    movk w9, #0xe14b, lsl #16
    movk w10, #0x1eb4, lsl #16
    adrp x11, late_00776000
    add x11, x11, #0xf30
late_00771fbc:
    and x12, x8, x10
    orr x12, x12, x9
    ldr w12, [x12]
    ldr w13, [x11, x8]
    cmp w12, w13
    b.ne late_0077260c
    add x8, x8, #4
    cmp x8, #0x10
    b.ne late_00771fbc
late_00771fe0:
    add x8, sp, #0x60
    add x9, sp, #0x10
    mov x10, x26
late_00771fec:
    ldr x11, [x8, x10, lsl #3]
    ldr x11, [x11]
    str x11, [x9, x10, lsl #3]
    add x10, x10, #1
    cmp x10, x20
late_00772000:
    b.lo late_00771fec
    nop
    adr x8, late_00773de8
    nop
    adr x24, late_00773e38
    mov x9, x26
late_00772018:
    ldr x10, [x8, x9, lsl #3]
    ldr x11, [x24, x9, lsl #3]
    mov x12, xzr
late_00772024:
    ldr x13, [x10, x12]
    str x13, [x11, x12]
    add x12, x12, #8
    cmp x12, #1, lsl #12
    b.ne late_00772024
    add x9, x9, #1
    cmp x9, x20
    b.lo late_00772018
    mov w9, #0x10
    mov w8, #0x200
    mov w10, #0x10
    mov w11, #0x47f0
    movk w9, #0xf2a0, lsl #16
    movk w8, #0xd61f, lsl #16
    movk w10, #0xd280, lsl #16
    movk w11, #0xa9bf, lsl #16
    tbz w19, #0, late_00772268
    nop
    adr x13, late_00775af8
    mov w15, #0xb3e0
    ubfiz w14, w13, #5, #0x10
    lsr w13, w13, #0x10
    movk w15, #0x79, lsl #16
    str w11, [x15]
    mov x12, xzr
    orr w14, w14, w10
    orr w13, w9, w13, lsl #5
    str w14, [x15, #4]
    nop
    adr x14, late_00775800
    str w13, [x15, #8]
    ubfiz w13, w14, #5, #0x10
    lsr w14, w14, #0x10
    str w8, [x15, #0xc]
    orr w13, w13, w10
    orr w14, w9, w14, lsl #5
    str w11, [x15, #0xc9c]
    str w13, [x15, #0xca0]
    nop
    adr x13, late_00775848
    str w14, [x15, #0xca4]
    ubfiz w14, w13, #5, #0x10
    lsr w13, w13, #0x10
    str w8, [x15, #0xca8]
    orr w14, w14, w10
    orr w13, w9, w13, lsl #5
    str w11, [x15, #0xd98]
    str w14, [x15, #0xd9c]
    nop
    adr x14, late_00775ab8
    str w13, [x15, #0xda0]
    ubfiz w13, w14, #5, #0x10
    lsr w14, w14, #0x10
    str w8, [x15, #0xda4]
    mov w15, #0xc410
    movk w15, #0x79, lsl #16
    orr w13, w13, w10
    orr w14, w9, w14, lsl #5
    str w11, [x15]
    str w13, [x15, #4]
    nop
    adr x13, late_00775ba8
    str w14, [x15, #8]
    ubfiz w14, w13, #5, #0x10
    lsr w13, w13, #0x10
    str w8, [x15, #0xc]
    mov w15, #0xe3b0
    movk w15, #0x74, lsl #16
    orr w14, w14, w10
    orr w13, w9, w13, lsl #5
    str w11, [x15, #0x1e8]
    str w14, [x15, #0x1ec]
    nop
    adr x14, late_00775c38
    str w13, [x15, #0x1f0]
    ubfiz w13, w14, #5, #0x10
    lsr w14, w14, #0x10
    str w8, [x15, #0x1f4]
    orr w13, w13, w10
    orr w14, w9, w14, lsl #5
    stur w11, [x15, #-4]
    str w13, [x15]
    nop
    adr x13, late_00770058
    str w14, [x15, #4]
    ubfiz w14, w13, #5, #0x10
    lsr w13, w13, #0x10
    str w8, [x15, #8]
    mov w15, #0xf874
    movk w15, #0x74, lsl #16
    orr w14, w14, w10
    orr w13, w9, w13, lsl #5
    str w11, [x15]
    str w14, [x15, #4]
    nop
    adr x14, late_007700f8
    str w13, [x15, #8]
    ubfiz w13, w14, #5, #0x10
    lsr w14, w14, #0x10
    str w8, [x15, #0xc]
    mov w15, #0xcc44
    movk w15, #0x76, lsl #16
    orr w13, w13, w10
    orr w14, w9, w14, lsl #5
    str w11, [x15]
    str w13, [x15, #4]
    mov w13, #0x50
    str w14, [x15, #8]
    movk w13, #0x5800, lsl #16
    mov w14, #0xda30
    str w8, [x15, #0xc]
    movk w14, #0x79, lsl #16
    orr w15, w13, #0x20
    str w11, [x14]
    str w15, [x14, #4]
    mov w15, #0x201f
    movk w15, #0xd503, lsl #16
    str w8, [x14, #8]
    str w15, [x14, #0xc]
    nop
    adr x15, late_00775b48
    str x15, [x14, #0x10]
    add x14, x14, #0x8e0
    adrp x15, late_00776000
    add x15, x15, #0x870
late_00772218:
    str w13, [x14]
    str w8, [x14, #4]
    ldr x16, [x15, x12]
    add x12, x12, #8
    cmp x12, #0x38
    str x16, [x14, #8]
    add x14, x14, #0x10
    b.ne late_00772218
    mov x12, xzr
    adrp x13, late_00776000
    add x13, x13, #0x910
    adrp x14, late_00776000
    add x14, x14, #0x8d0
late_0077224c:
    ldr w15, [x14, x12]
    ldr w16, [x13, x12]
    add x12, x12, #4
    cmp x12, #0x1c
    add x15, x15, #0x79f, lsl #12
    str w16, [x15]
    b.ne late_0077224c
late_00772268:
    nop
    adr x12, lowres_frame_record_entry
    mov w27, #0xd088
    ubfiz w13, w12, #5, #0x10
    lsr w12, w12, #0x10
    movk w27, #0x74, lsl #16
    mov w25, #0xf950
    str w11, [x27]
    orr w12, w9, w12, lsl #5
    orr w13, w13, w10
    movk w25, #0x73, lsl #16
    str w13, [x27, #4]
    str w12, [x27, #8]
    mov x12, x26
    str w8, [x27, #0xc]
    tbz w21, #0, late_007722c4
    add w10, w10, #0x1c0, lsl #12
    add w9, w9, #0xe60
    mov x12, x26
    str w11, [x25]
    str w10, [x25, #4]
    str w9, [x25, #8]
    str w8, [x25, #0xc]
late_007722c4:
    ldr x9, [x24, x12, lsl #3]
    and x8, x9, #0xffffffffffffffc0
    add x9, x9, #1, lsl #12
late_007722d0:
    cmp x8, x9
    b.hs late_007722e4
    dc civac, x8
    add x8, x8, #0x40
    b late_007722d0
late_007722e4:
    dsb sy
    add x12, x12, #1
    cmp x12, x20
    b.lo late_007722c4
    nop
    adr x9, late_0074b140
    and x8, x9, #0xffffffffffffffc0
    add x9, x9, #0x10
    cmp x8, x9
    b.hs late_00772324
    adrp x9, late_0074b000
    add x9, x9, #0x150
late_00772314:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo late_00772314
late_00772324:
    nop
    adr x9, late_0074b150
    dsb sy
    and x8, x9, #0xffffffffffffffc0
    add x9, x9, #0x38
    cmp x8, x9
    b.hs late_00772358
    adrp x9, late_0074b000
    add x9, x9, #0x188
late_00772348:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo late_00772348
late_00772358:
    dsb sy
    add x28, sp, #0x60
    add x29, sp, #0x10
    mov x22, x26
    mrs x8, daif
    msr daifset, #0xf
    str x8, [sp, #8]
late_00772374:
    ldr x8, [x29, x22, lsl #3]
    ldr x9, [x24, x22, lsl #3]
    ldr x0, [x28, x22, lsl #3]
    and x8, x8, #0xffff000000000fff
    orr x1, x8, x9
    bl late_00776264
    add x22, x22, #1
    cmp x22, x20
    b.lo late_00772374
    tbz w19, #0, late_00772558
    mov w9, #0xf3dc
    mov w10, #0x765
    movk w9, #0xe150, lsl #16
    movk w10, #0x9400, lsl #16
    ldr w8, [x9]
    cmp w8, w10
    b.ne late_00772560
    mov w8, #0xb3e0
    ldr w9, [x9, #4]
    movk w8, #0x79, lsl #16
    ldr w10, [x8]
    cmp w9, w10
    b.ne late_00772560
    mov w9, #0xc080
    movk w9, #0xe0c8, lsl #16
    ldr w10, [x9]
    ldr w11, [x8, #0xca0]
    cmp w10, w11
    b.ne late_00772560
    ldr w9, [x9, #0xfc]
    ldr w8, [x8, #0xd9c]
    cmp w9, w8
    b.ne late_00772560
    mov w8, #0x2a30
    mov w9, #0xda30
    movk w8, #0xe152, lsl #16
    movk w9, #0x79, lsl #16
    ldr w8, [x8]
    ldr w9, [x9]
    cmp w8, w9
    b.ne late_00772560
    mov w8, #0x5310
    mov w9, #0x50
    movk w8, #0xe062, lsl #16
    movk w9, #0x5800, lsl #16
    ldr w8, [x8]
    cmp w8, w9
    b.ne late_00772560
    mov w8, #0xdc
    movk w8, #0xe170, lsl #16
    ldr w8, [x8]
    sub w8, w8, #0x4b1, lsl #12
    cmp w8, #0xb00
    b.ne late_00772560
    ldr w8, [x23]
    ldr w9, [x27]
    cmp w8, w9
    b.ne late_00772560
    ldr w8, [x23, #4]
    ldr w9, [x27, #4]
    cmp w8, w9
    b.ne late_00772560
    mov w8, #0x93ac
    mov w9, #0xe3b0
    movk w8, #0xe151, lsl #16
    movk w9, #0x74, lsl #16
    ldr w10, [x8, #0x1f0]
    ldr w11, [x9, #0x1ec]
    cmp w10, w11
    b.ne late_00772560
    ldr w8, [x8, #4]
    ldr w9, [x9]
    cmp w8, w9
    b.ne late_00772560
    mov w8, #0xc874
    mov w9, #0xf874
    movk w8, #0xe151, lsl #16
    movk w9, #0x74, lsl #16
    ldr w10, [x8]
    ldr w11, [x9]
    cmp w10, w11
    b.ne late_00772560
    ldr w8, [x8, #4]
    ldr w9, [x9, #4]
    cmp w8, w9
    b.ne late_00772560
    mov w8, #0xec44
    mov w9, #0xcc44
    movk w8, #0xe062, lsl #16
    movk w9, #0x76, lsl #16
    ldr w10, [x8]
    ldr w11, [x9]
    cmp w10, w11
    b.ne late_00772560
    ldr w8, [x8, #4]
    ldr w9, [x9, #4]
    cmp w8, w9
    cset w19, eq
    b late_00772564
late_00772500:
    adrp x8, late_0074b000
    mov w9, #1
late_00772508:
    mov w19, wzr
    str w9, [x8, #0x108]
late_00772510:
    mov w0, w19
    ldp x20, x19, [sp, #0x140]
    ldp x22, x21, [sp, #0x130]
    ldp x24, x23, [sp, #0x120]
    ldp x26, x25, [sp, #0x110]
    ldp x28, x27, [sp, #0x100]
    ldp x29, x30, [sp, #0xf0]
    add sp, sp, #0x150
    ret
late_00772534:
    adrp x8, late_0074b000
    mov w9, #9
    b late_00772508
late_00772540:
    adrp x8, late_0074b000
    mov w9, #2
    b late_00772508
late_0077254c:
    adrp x8, late_0074b000
    mov w9, #5
    b late_00772508
late_00772558:
    mov w19, #1
    b late_00772564
late_00772560:
    mov w19, wzr
late_00772564:
    cbz w21, late_007725a4
    mov w9, #0x3950
    mov w10, #0xc6ac
    mov x8, xzr
    movk w9, #0xe14b, lsl #16
    movk w10, #0x1eb4, lsl #16
late_0077257c:
    cbz w19, late_00772598
    and x11, x8, x10
    orr x11, x11, x9
    ldr w11, [x11]
    ldr w12, [x8, x25]
    cmp w11, w12
    cset w19, eq
late_00772598:
    add x8, x8, #4
    cmp x8, #0x10
    b.ne late_0077257c
late_007725a4:
    cbz w19, late_007725bc
    mov w8, #4
    b late_007725ec
late_007725b0:
    adrp x8, late_0074b000
    mov w9, #3
    b late_00772508
late_007725bc:
    add x21, sp, #0x60
    add x22, sp, #0x10
late_007725c4:
    ldr x0, [x21, x26, lsl #3]
    ldr x1, [x22, x26, lsl #3]
    bl late_00776264
    add x26, x26, #1
    cmp x26, x20
    b.lo late_007725c4
    adrp x8, late_0074b000
    mov w9, #4
    str w9, [x8, #0x108]
    mov w8, #2
late_007725ec:
    ldr x9, [sp, #8]
    ic ialluis
    dsb ish
    isb
    msr daif, x9
    adrp x9, late_0074b000
    str w8, [x9, #0x104]
    b late_00772510
late_0077260c:
    adrp x8, late_0074b000
    mov w9, #0xd
    b late_00772508
late_00772618:
    adrp x8, late_0074b000
    mov w9, #6
    b late_00772508
late_00772624:
    adrp x8, late_0074b000
    mov w9, #7
    b late_00772508
late_00772630:
    adrp x8, late_0074b000
    mov w9, #8
    b late_00772508
late_0077263c:
    adrp x8, late_0074b000
    mov w9, #0xa
    b late_00772508
late_00772648:
    adrp x8, late_0074b000
    mov w9, #0xb
    b late_00772508
late_00772654:
    adrp x8, late_0074b000
    mov w9, #0xc
    b late_00772508
late_00772660:
    adrp x9, late_0074b000
    add x9, x9, #0x384
    mov w10, #0x3000
    ldr w8, [x9]
    movk w10, #0x79, lsl #16
    add w8, w8, #1
    str w8, [x9]
    mov w8, #1
    stur x0, [x9, #0xc]
    stur x0, [x9, #0x14]
    str w8, [x9, #8]
    mov w8, #0x5098
    str wzr, [x9, #0x1c]
    movk w8, #0xe2a9, lsl #16
    str wzr, [x9, #0x20]
    cmp x0, x8
    stur x1, [x9, #0x24]
    stur x2, [x9, #0x3c]
    ldr w9, [x10, #8]
    b.ne late_007728c4
    ldr w11, [x10]
    mov w12, #0x4253
    movk w12, #0x4f47, lsl #16
    cmp w11, w12
    b.ne late_007728c8
    ldr w10, [x10, #4]
    cmp w10, #4
    b.ne late_007728c8
    cmp w9, #2
    b.lo late_007728c8
    cmp w9, #5
    b.hi late_007728c8
    adrp x10, late_0074b000
    mov w9, #2
    tst x1, #3
    str w9, [x10, #0x38c]
    b.ne late_007728c8
    subs x9, x1, #0x7e8
    b.lo late_007728c8
    mov w11, #0x2b8c
    movk w11, #0xe062, lsl #16
    cmp x2, x11
    b.ne late_007728c8
    ldr w11, [x1]
    cmp w11, #4
    b.ne late_007728c8
    ldr x9, [x9]
    adrp x12, late_0074b000
    add x12, x12, #0x38c
    mov w11, #3
    stur x9, [x12, #0x24]
    str w11, [x12]
    cbz x9, late_007728c8
    and x11, x9, #3
    cbnz x11, late_007728c8
    ldr w11, [x9, #0x4a0]
    adrp x13, late_0074b000
    add x13, x13, #0x3d8
    str w11, [x13]
    ldr w11, [x9, #0x2d8]
    str w11, [x13, #4]
    ldr w11, [x13]
    cmp w11, #4
    b.ne late_007728c8
    adrp x11, late_0074b000
    ldr w11, [x11, #0x3dc]
    cmp w11, #3
    b.ne late_007728c8
    ldr x11, [x9, #0x448]
    adrp x13, late_0074b000
    str x11, [x13, #0x3b8]
    cbz x11, late_007728c8
    and x13, x11, #3
    cbnz x13, late_007728c8
    ldr w13, [x11, #0x64]
    mov w14, #4
    str w13, [x12, #0x3c]
    ldr w13, [x11, #0x6c]
    str w13, [x12, #0x40]
    ldr w13, [x11, #0x1c]
    str w13, [x12, #0x44]
    ldr w13, [x11]
    str w13, [x12, #0x48]
    str w14, [x12]
    ldr w12, [x12, #0x3c]
    cmp w12, #0x40
    b.eq late_007727cc
    adrp x12, late_0074b000
    ldr w12, [x12, #0x3c8]
    cmp w12, #0x36
    b.ne late_007728c8
late_007727cc:
    adrp x12, late_0074b000
    ldr w12, [x12, #0x3cc]
    cmp w12, #1
    b.ne late_007728c8
    adrp x12, late_0074b000
    ldr w12, [x12, #0x3d0]
    cmp w12, #0xc
    b.ne late_007728c8
    adrp x12, late_0074b000
    ldr w12, [x12, #0x3d4]
    cmp w12, #1
    b.ne late_007728c8
    mov w12, #5
    str w12, [x10, #0x38c]
    ldr w10, [x8, #8]
    cmp w10, #0x800
    b.ne late_007728c8
    ldr w10, [x8, #0xc]
    cmp w10, #0x438
    b.ne late_007728c8
    ldr w10, [x8, #0x30]
    cmp w10, #0x438
    b.ne late_007728c8
    ldr w10, [x8, #0x48]
    cmp w10, #0x800
    b.ne late_007728c8
    ldr w10, [x8, #0x4c]
    cmp w10, #0x438
    b.ne late_007728c8
    ldr w10, [x8, #0x50]
    cmp w10, #0x7ff
    b.ne late_007728c8
    ldr w8, [x8, #0x54]
    cmp w8, #0x437
    b.ne late_007728c8
    dmb sy
    ldr x8, [x9, #0x448]
    cmp x8, x11
    b.ne late_007728c8
    adrp x8, late_0074b000
    ldr w9, [x11, #0x64]
    ldr w8, [x8, #0x3c8]
    cmp w9, w8
    b.ne late_007728c8
    ldr w8, [x11, #0x6c]
    mov w0, #0x5098
    movk w0, #0xe2a9, lsl #16
    cmp w8, #1
    b.ne late_007728c4
    adrp x8, late_0074b000
    add x8, x8, #0x388
    nop
    adr x0, late_00773e90
    mov w9, #0x800
    str x0, [x8, #0x10]
    str w9, [x8, #0x18]
    mov w9, #0x550
    str w9, [x8, #0x1c]
    ldr w9, [x8]
    add w9, w9, #1
    str w9, [x8]
    str wzr, [x8, #4]
late_007728c4:
    ret
late_007728c8:
    mov w0, #0x5098
    movk w0, #0xe2a9, lsl #16
    ret
late_007728d4:
    adrp x8, late_0074b000
    add x8, x8, #0x404
    cmp w0, #0x438
    ldr w9, [x8]
    add w9, w9, #1
    str w9, [x8]
    mov w9, #1
    str w9, [x8, #8]
    stur x2, [x8, #0xc]
    stur x3, [x8, #0x1c]
    str w1, [x8, #0x3c]
    str w0, [x8, #0x40]
    str w0, [x8, #0x44]
    b.ne late_00772a7c
    cmp w1, #0x800
    b.ne late_00772a7c
    str x30, [sp, #-0x20]!
    stp x20, x19, [sp, #0x10]
    mov x19, x2
    cbz x2, late_00772a74
    mov x20, x3
    cbz x3, late_00772a74
    orr w8, w20, w19
    and x8, x8, #3
    cbnz x8, late_00772a74
    bl late_00775cd8
    cbz w0, late_00772a70
    ldr w8, [x19, #0x4a0]
    adrp x9, late_0074b000
    add x9, x9, #0x40c
    mov w10, #2
    str w8, [x9, #0x2c]
    ldr w8, [x19, #0x2d8]
    str w8, [x9, #0x30]
    str w10, [x9]
    ldr w8, [x9, #0x2c]
    cmp w8, #4
    b.ne late_00772a70
    adrp x8, late_0074b000
    ldr w8, [x8, #0x43c]
    cmp w8, #3
    b.ne late_00772a70
    ldr x8, [x19, #0x448]
    adrp x10, late_0074b000
    mov w0, #0x438
    str x8, [x10, #0x418]
    cbz x8, late_00772a74
    and x10, x8, #3
    cbnz x10, late_00772a74
    ldr w10, [x8, #0x64]
    mov w11, #3
    str w10, [x9, #0x1c]
    ldr w10, [x8, #0x6c]
    str w10, [x9, #0x20]
    ldr w10, [x8, #0x1c]
    str w10, [x9, #0x24]
    ldr w10, [x8]
    str w10, [x9, #0x28]
    str w11, [x9]
    ldr w9, [x9, #0x1c]
    cmp w9, #0x40
    b.eq late_007729dc
    adrp x9, late_0074b000
    ldr w9, [x9, #0x428]
    cmp w9, #0x36
    b.ne late_00772a74
late_007729dc:
    adrp x9, late_0074b000
    ldr w9, [x9, #0x42c]
    cmp w9, #1
    b.ne late_00772a74
    adrp x9, late_0074b000
    ldr w9, [x9, #0x430]
    cmp w9, #0xc
    b.ne late_00772a74
    adrp x9, late_0074b000
    ldr w9, [x9, #0x434]
    cmp w9, #1
    b.ne late_00772a74
    ldr w9, [x20]
    cbnz w9, late_00772a74
    ldr w9, [x20, #4]
    cbnz w9, late_00772a74
    dmb sy
    ldr x9, [x19, #0x448]
    cmp x9, x8
    b.ne late_00772a80
    adrp x9, late_0074b000
    ldr w10, [x8, #0x64]
    ldr w9, [x9, #0x428]
    cmp w10, w9
    b.ne late_00772a80
    ldr w8, [x8, #0x6c]
    cmp w8, #1
    b.ne late_00772a80
    adrp x8, late_0074b000
    add x8, x8, #0x408
    mov w0, #0x550
    ldr w9, [x8]
    add w9, w9, #1
    str w9, [x8]
    str wzr, [x8, #4]
    str w0, [x8, #0x40]
    b late_00772a74
late_00772a70:
    mov w0, #0x438
late_00772a74:
    ldp x20, x19, [sp, #0x10]
    ldr x30, [sp], #0x20
late_00772a7c:
    ret
late_00772a80:
    adrp x8, late_0074b000
    mov w9, #4
    str w9, [x8, #0x40c]
    b late_00772a74

/* Zero-range descriptors, root records, indices and native page manifests. */
late_00772a90:
    .long 0x007e8ae0 /* data */

.org 0x2a98
    .long 0x000000a0 /* data */

.org 0x2aa0
    .long 0x007f0110 /* data */

.org 0x2aa8
    .long 0x00000004 /* data */

.org 0x2ab0
    .long 0x007f2490 /* data */

.org 0x2ab8
    .long 0x00000030 /* data */

.org 0x2ac0
    .long 0x007f9370 /* data */

.org 0x2ac8
    .long 0x000000c8 /* data */

.org 0x2ad0

/* 12 Root records: block/slot/original descriptor/shadow table; original and active hashes. */
late_00772ad0:
    .long 0xe0600000 /* data */

.org 0x2ad8
    .long 0xdffc7818 /* data */

.org 0x2ae0
    .long 0x0043b003 /* data */

.org 0x2ae8
    .long 0x00740000 /* data */

.org 0x2af0
    .long 0xe07d45c5 /* data */
    .long 0x783f25c5 /* data */
    .long 0x8e9e15c5 /* data */
    .long 0xa16685c5 /* data */
    .long 0xe0800000 /* data */

.org 0x2b08
    .long 0xdffc7820 /* data */

.org 0x2b10
    .long 0x00435003 /* data */

.org 0x2b18
    .long 0x00741000 /* data */

.org 0x2b20
    .long 0xb8a5b5c5 /* data */
    .long 0x2e38f5c5 /* data */
    .long 0x2e38f5c5 /* data */
    .long 0x2e38f5c5 /* data */
    .long 0xe0a00000 /* data */

.org 0x2b38
    .long 0xdffc7828 /* data */

.org 0x2b40
    .long 0xe0a00701 /* data */

.org 0x2b48
    .long 0x0074c000 /* data */

.org 0x2b54
    .long 0xe36b95c5 /* data */
    .long 0xe36b95c5 /* data */
    .long 0xe36b95c5 /* data */
    .long 0xe0c00000 /* data */

.org 0x2b68
    .long 0xdffc7830 /* data */

.org 0x2b70
    .long 0x0043d003 /* data */

.org 0x2b78
    .long 0x00742000 /* data */

.org 0x2b80
    .long 0x5b7e95c5 /* data */
    .long 0x5b7e95c5 /* data */
    .long 0x0693e5c5 /* data */
    .long 0xb1dc05c5 /* data */
    .long 0xe0e00000 /* data */

.org 0x2b98
    .long 0xdffc7838 /* data */

.org 0x2ba0
    .long 0x0043f003 /* data */

.org 0x2ba8
    .long 0x00743000 /* data */

.org 0x2bb0
    .long 0xad5d65c5 /* data */
    .long 0xad5d65c5 /* data */
    .long 0x5bacd5c5 /* data */
    .long 0x53c2b5c5 /* data */
    .long 0xe1000000 /* data */

.org 0x2bc8
    .long 0xdffc7840 /* data */

.org 0x2bd0
    .long 0x00434003 /* data */

.org 0x2bd8
    .long 0x00744000 /* data */

.org 0x2be0
    .long 0x0625a5c5 /* data */
    .long 0xf11f45c5 /* data */
    .long 0xf11f45c5 /* data */
    .long 0xf11f45c5 /* data */
    .long 0xe1200000 /* data */

.org 0x2bf8
    .long 0xdffc7848 /* data */

.org 0x2c00
    .long 0x00424003 /* data */

.org 0x2c08
    .long 0x00745000 /* data */

.org 0x2c10
    .long 0x0010c5c5 /* data */
    .long 0x0010c5c5 /* data */
    .long 0x0010c5c5 /* data */
    .long 0x0010c5c5 /* data */
    .long 0xe1400000 /* data */

.org 0x2c28
    .long 0xdffc7850 /* data */

.org 0x2c30
    .long 0x00436003 /* data */

.org 0x2c38
    .long 0x00746000 /* data */

.org 0x2c40
    .long 0x5b0905c5 /* data */
    .long 0x5b0905c5 /* data */
    .long 0x9b01e5c5 /* data */
    .long 0x9b01e5c5 /* data */
    .long 0xe1600000 /* data */

.org 0x2c58
    .long 0xdffc7858 /* data */

.org 0x2c60
    .long 0x0043a003 /* data */

.org 0x2c68
    .long 0x00747000 /* data */

.org 0x2c70
    .long 0x618765c5 /* data */
    .long 0x618765c5 /* data */
    .long 0xe20455c5 /* data */
    .long 0xe20455c5 /* data */
    .long 0xe1800000 /* data */

.org 0x2c88
    .long 0xdffc7860 /* data */

.org 0x2c90
    .long 0xe1800701 /* data */

.org 0x2c98
    .long 0x00748000 /* data */

.org 0x2ca4
    .long 0x7a1bb5c5 /* data */
    .long 0x398735c5 /* data */
    .long 0x277145c5 /* data */
    .long 0xe1a00000 /* data */

.org 0x2cb8
    .long 0xdffc7868 /* data */

.org 0x2cc0
    .long 0xe1a00701 /* data */

.org 0x2cc8
    .long 0x00749000 /* data */

.org 0x2cd4
    .long 0xbc5bb5c5 /* data */
    .long 0x6cee45c5 /* data */
    .long 0xbc5bb5c5 /* data */
    .long 0xe2a00000 /* data */

.org 0x2ce8
    .long 0xdffc78a8 /* data */

.org 0x2cf0
    .long 0xe2a00701 /* data */

.org 0x2cf8
    .long 0x0074a000 /* data */

.org 0x2d04
    .long 0x885bb5c5 /* data */
    .long 0x241cb5c5 /* data */
    .long 0x241cb5c5 /* data */
late_00772d10:
    .long 0x00000003 /* data */
    .long 0x0000000b /* data */
    .long 0x00000009 /* data */
    .long 0x00000008 /* data */
    .long 0xe0c8c07c /* data */

.org 0x2d28
    .long 0xe0c8c178 /* data */

.org 0x2d34
    .long 0x00000001 /* data */
    .long 0x00000005 /* data */
    .long 0x00000002 /* data */
    .long 0x0041a90c /* data */

.org 0x2d48
    .long 0x00443fec /* data */

.org 0x2d50
    .long 0x00000003 /* data */
    .long 0x0000001d /* data */
    .long 0x00000002 /* data */
    .long 0x00000002 /* data */

/* 17 OG page records: native/shadow/source pointers and page fingerprints. */
late_00772d60:
    .long 0xe0631000 /* data */

.org 0x2d68
    .long 0x007df000 /* data */

.org 0x2d70
    .long 0x00750000 /* data */

.org 0x2d78
    .long 0x00ebc912 /* data */
    .long 0xa78c6ec7 /* data */
    .long 0xe063e000 /* data */

.org 0x2d88
    .long 0x007e7000 /* data */

.org 0x2d90
    .long 0x00751000 /* data */

.org 0x2d98
    .long 0xe5daefeb /* data */
    .long 0xd47d040f /* data */
    .long 0xe063f000 /* data */

.org 0x2da8
    .long 0x007e9000 /* data */

.org 0x2db0
    .long 0x00752000 /* data */

.org 0x2db8
    .long 0xe2f39586 /* data */
    .long 0x7b329bb2 /* data */
    .long 0xe0c41000 /* data */

.org 0x2dc8
    .long 0x007c6000 /* data */

.org 0x2dd0
    .long 0x00753000 /* data */

.org 0x2dd8
    .long 0x9de739e2 /* data */
    .long 0xa7a27f0b /* data */
    .long 0xe0c8c000 /* data */

.org 0x2de8
    .long 0x007d8000 /* data */

.org 0x2df0
    .long 0x00754000 /* data */

.org 0x2df8
    .long 0x8d8ebd4f /* data */
    .long 0x3a8f6274 /* data */
    .long 0xe0e11000 /* data */

.org 0x2e08
    .long 0x007e5000 /* data */

.org 0x2e10
    .long 0x00755000 /* data */

.org 0x2e18
    .long 0xed4d3896 /* data */
    .long 0xda70ce91 /* data */
    .long 0xe0e2a000 /* data */

.org 0x2e28
    .long 0x007eb000 /* data */

.org 0x2e30
    .long 0x00756000 /* data */

.org 0x2e38
    .long 0x3ae626bf /* data */
    .long 0xbd233227 /* data */
    .long 0xe0ef4000 /* data */

.org 0x2e48
    .long 0x007e6000 /* data */

.org 0x2e50
    .long 0x00757000 /* data */

.org 0x2e58
    .long 0xa47016ec /* data */
    .long 0x1e098f69 /* data */
    .long 0xe1513000 /* data */

.org 0x2e68
    .long 0x007dd000 /* data */

.org 0x2e70
    .long 0x00758000 /* data */

.org 0x2e78
    .long 0x0befe93d /* data */
    .long 0x6356aef8 /* data */
    .long 0xe16f9000 /* data */

.org 0x2e88
    .long 0x007cb000 /* data */

.org 0x2e90
    .long 0x00759000 /* data */

.org 0x2e98
    .long 0x5b2c05ee /* data */
    .long 0x74f3b0ae /* data */
    .long 0xe16fc000 /* data */

.org 0x2ea8
    .long 0x007d9000 /* data */

.org 0x2eb0
    .long 0x0075a000 /* data */

.org 0x2eb8
    .long 0xad47a823 /* data */
    .long 0xad47a823 /* data */
    .long 0xe16fd000 /* data */

.org 0x2ec8
    .long 0x007da000 /* data */

.org 0x2ed0
    .long 0x0075b000 /* data */

.org 0x2ed8
    .long 0xcc41773d /* data */
    .long 0xcc41773d /* data */
    .long 0xe16fe000 /* data */

.org 0x2ee8
    .long 0x007db000 /* data */

.org 0x2ef0
    .long 0x0075c000 /* data */

.org 0x2ef8
    .long 0xba5e0c0e /* data */
    .long 0x3e744bce /* data */
    .long 0xe193b000 /* data */

.org 0x2f08
    .long 0x007c3000 /* data */

.org 0x2f10
    .long 0x0075d000 /* data */

.org 0x2f18
    .long 0x22df9b2b /* data */
    .long 0x054aa377 /* data */
    .long 0xe1b31000 /* data */

.org 0x2f28
    .long 0x007ea000 /* data */

.org 0x2f30
    .long 0x0075e000 /* data */

.org 0x2f38
    .long 0x886c8c26 /* data */
    .long 0xf3c0c4fa /* data */
    .long 0xe2a8f000 /* data */

.org 0x2f48
    .long 0x007c8000 /* data */

.org 0x2f50
    .long 0x0075f000 /* data */

.org 0x2f58
    .long 0x2349960d /* data */
    .long 0x0fb4c27d /* data */
    .long 0xe2a90000 /* data */

.org 0x2f68
    .long 0x007c9000 /* data */

.org 0x2f70
    .long 0x00760000 /* data */

.org 0x2f78
    .long 0x0fad6614 /* data */
    .long 0x92a64b30 /* data */

/* Menu page records and fingerprints. */
late_00772f80:
    .long 0xe06ad000 /* data */

.org 0x2f88
    .long 0x00785000 /* data */

.org 0x2f90
    .long 0x00761000 /* data */

.org 0x2f98
    .long 0x22b0dcaf /* data */

.org 0x2fa0
    .long 0xe0837000 /* data */

.org 0x2fa8
    .long 0x00786000 /* data */

.org 0x2fb0
    .long 0x00762000 /* data */

.org 0x2fb8
    .long 0x4a552c97 /* data */

.org 0x2fc0
    .long 0xe0838000 /* data */

.org 0x2fc8
    .long 0x00787000 /* data */

.org 0x2fd0
    .long 0x00763000 /* data */

.org 0x2fd8
    .long 0x63d6e7b6 /* data */

.org 0x2fe0
    .long 0xe0839000 /* data */

.org 0x2fe8
    .long 0x00788000 /* data */

.org 0x2ff0
    .long 0x00764000 /* data */

.org 0x2ff8
    .long 0x0d6ba6cd /* data */

.org 0x3000
    .long 0xe083a000 /* data */

.org 0x3008
    .long 0x00789000 /* data */

.org 0x3010
    .long 0x00765000 /* data */

.org 0x3018
    .long 0xd95dd00e /* data */

.org 0x3020
    .long 0xe083e000 /* data */

.org 0x3028
    .long 0x0078a000 /* data */

.org 0x3030
    .long 0x00766000 /* data */

.org 0x3038
    .long 0x04f9f156 /* data */

.org 0x3040
    .long 0xe088b000 /* data */

.org 0x3048
    .long 0x0078b000 /* data */

.org 0x3050
    .long 0x00767000 /* data */

.org 0x3058
    .long 0x6627e8a6 /* data */

.org 0x3060
    .long 0xe115d000 /* data */

.org 0x3068
    .long 0x0078c000 /* data */

.org 0x3070
    .long 0x00768000 /* data */

.org 0x3078
    .long 0xc2cfe2b6 /* data */

.org 0x3080
    .long 0xe091a000 /* data */

.org 0x3088
    .long 0x00794000 /* data */

.org 0x3090
    .long 0x00769000 /* data */

.org 0x3098
    .long 0x57f2878a /* data */

.org 0x30a0
    .long 0xe091b000 /* data */

.org 0x30a8
    .long 0x00795000 /* data */

.org 0x30b0
    .long 0x0076a000 /* data */

.org 0x30b8
    .long 0xbb2a2ccb /* data: Main+Proxy SET shadow */

.org 0x30c0
    .long 0xe0b30000 /* data */

.org 0x30c8
    .long 0x0079a000 /* data */

.org 0x30d0
    .long 0x0076b000 /* data */

.org 0x30d8
    .long 0x9eea44b4 /* data */

.org 0x30e0
late_007730e0:
    .long 0xe060b000 /* data */

.org 0x30e8
    .long 0x007ee000 /* data */

.org 0x30f0
    .long 0x05f25c49 /* data */
    .long 0x05f25c49 /* data */
    .long 0xb9064032 /* data */

.org 0x3100
    .long 0xe0625000 /* data */

.org 0x3108
    .long 0x007ed000 /* data */

.org 0x3110
    .long 0x8b7bd623 /* data */
    .long 0x8b7bd623 /* data */
    .long 0x8487bb8d /* data */

.org 0x3120
    .long 0xe0627000 /* data */

.org 0x3128
    .long 0x007e7000 /* data */

.org 0x3130
    .long 0xbfe1876c /* data */
    .long 0xbfe1876c /* data */
    .long 0xdadaaf2a /* data */

.org 0x3140
    .long 0xe0631000 /* data */

.org 0x3148
    .long 0x007df000 /* data */

.org 0x3150
    .long 0xd89eb812 /* data */
    .long 0xd89eb812 /* data */
    .long 0xa78c6ec7 /* data */

.org 0x3160
    .long 0xe0c41000 /* data */

.org 0x3168
    .long 0x007c6000 /* data */

.org 0x3170
    .long 0x9de739e2 /* data */
    .long 0x9de739e2 /* data */
    .long 0xa7a27f0b /* data */

.org 0x3180
    .long 0xe0c45000 /* data */

.org 0x3188
    .long 0x007e5000 /* data */

.org 0x3190
    .long 0x78effe84 /* data */
    .long 0x78effe84 /* data */
    .long 0xbb9d3603 /* data */

.org 0x31a0
    .long 0xe0c60000 /* data */

.org 0x31a8
    .long 0x007cf000 /* data */

.org 0x31b0
    .long 0xe603fb58 /* data */
    .long 0xe603fb58 /* data */
    .long 0xbf2726cc /* data */

.org 0x31c0
    .long 0xe0c8c000 /* data */

.org 0x31c8
    .long 0x007d8000 /* data */

.org 0x31d0
    .long 0x06d54d4f /* data */
    .long 0x06d54d4f /* data */
    .long 0x3a8f6274 /* data */

.org 0x31e0
    .long 0xe0d94000 /* data */

.org 0x31e8
    .long 0x007f2000 /* data */

.org 0x31f0
    .long 0xd9f883e5 /* data */
    .long 0xd9f883e5 /* data */
    .long 0x613c00db /* data */

.org 0x3200
    .long 0xe0d99000 /* data */

.org 0x3208
    .long 0x007e9000 /* data */

.org 0x3210
    .long 0x9effd5f1 /* data */
    .long 0x9effd5f1 /* data */
    .long 0x6710d40c /* data */

.org 0x3220
    .long 0xe0d9e000 /* data */

.org 0x3228
    .long 0x007f3000 /* data */

.org 0x3230
    .long 0xdb1f99ac /* data */
    .long 0xdb1f99ac /* data */
    .long 0x81f95359 /* data */

.org 0x3240
    .long 0xe0da3000 /* data */

.org 0x3248
    .long 0x007f4000 /* data */

.org 0x3250
    .long 0x0c41b95b /* data */
    .long 0x0c41b95b /* data */
    .long 0xf337960d /* data */

.org 0x3260
    .long 0xe0da4000 /* data */

.org 0x3268
    .long 0x007f5000 /* data */

.org 0x3270
    .long 0xbb99ab48 /* data */
    .long 0xbb99ab48 /* data */
    .long 0x2c66ec36 /* data */

.org 0x3280
    .long 0xe0dbb000 /* data */

.org 0x3288
    .long 0x007e1000 /* data */

.org 0x3290
    .long 0xfb430a43 /* data */
    .long 0xfb430a43 /* data */
    .long 0x7e9b92be /* data */

.org 0x32a0
    .long 0xe0dbc000 /* data */

.org 0x32a8
    .long 0x007e2000 /* data */

.org 0x32b0
    .long 0xfa7b3118 /* data */
    .long 0xfa7b3118 /* data */
    .long 0xa568bde1 /* data */

.org 0x32c0
    .long 0xe0dc3000 /* data */

.org 0x32c8
    .long 0x007cc000 /* data */

.org 0x32d0
    .long 0x23a14f80 /* data */
    .long 0x23a14f80 /* data */
    .long 0x152c0653 /* data */

.org 0x32e0
    .long 0xe0e11000 /* data */

.org 0x32e8
    .long 0x007ce000 /* data */

.org 0x32f0
    .long 0x27be3176 /* data */
    .long 0x27be3176 /* data */
    .long 0xda70ce91 /* data */

.org 0x3300
    .long 0xe1513000 /* data */

.org 0x3308
    .long 0x007dd000 /* data */

.org 0x3310
    .long 0x5374783d /* data */
    .long 0x5374783d /* data */
    .long 0x6356aef8 /* data */

.org 0x3320
    .long 0xe16f9000 /* data */

.org 0x3328
    .long 0x007cb000 /* data */

.org 0x3330
    .long 0x1f0e0c2e /* data */
    .long 0x1f0e0c2e /* data */
    .long 0x74f3b0ae /* data */

.org 0x3340
    .long 0xe16fc000 /* data */

.org 0x3348
    .long 0x007d9000 /* data */

.org 0x3350
    .long 0xad47a823 /* data */
    .long 0xad47a823 /* data */
    .long 0xad47a823 /* data */

.org 0x3360
    .long 0xe16fd000 /* data */

.org 0x3368
    .long 0x007da000 /* data */

.org 0x3370
    .long 0xcc41773d /* data */
    .long 0xcc41773d /* data */
    .long 0xcc41773d /* data */

.org 0x3380
    .long 0xe16fe000 /* data */

.org 0x3388
    .long 0x007db000 /* data */

.org 0x3390
    .long 0xba5e0c0e /* data */
    .long 0xba5e0c0e /* data */
    .long 0x3e744bce /* data */

.org 0x33a0
    .long 0xe1922000 /* data */

.org 0x33a8
    .long 0x007f6000 /* data */

.org 0x33b0
    .long 0x88a08e35 /* data */
    .long 0x88a08e35 /* data */
    .long 0x4b8a4d8d /* data */

.org 0x33c0
    .long 0xe1923000 /* data */

.org 0x33c8
    .long 0x007f7000 /* data */

.org 0x33d0
    .long 0x1b322f42 /* data */
    .long 0x1b322f42 /* data */
    .long 0xb078bc7a /* data */

.org 0x33e0
    .long 0xe1925000 /* data */

.org 0x33e8
    .long 0x007f8000 /* data */

.org 0x33f0
    .long 0xa4eca530 /* data */
    .long 0xa4eca530 /* data */
    .long 0xd3ca8ce8 /* data */

.org 0x3400
    .long 0xe1927000 /* data */

.org 0x3408
    .long 0x007f9000 /* data */

.org 0x3410
    .long 0x08ef4ad0 /* data */
    .long 0x08ef4ad0 /* data */
    .long 0x7236b458 /* data */

.org 0x3420
    .long 0xe192a000 /* data */

.org 0x3428
    .long 0x007fa000 /* data */

.org 0x3430
    .long 0xee0fee1b /* data */
    .long 0xee0fee1b /* data */
    .long 0x2ba9e643 /* data */

.org 0x3440
    .long 0xe192b000 /* data */

.org 0x3448
    .long 0x007fb000 /* data */

.org 0x3450
    .long 0xb79e9fc4 /* data */
    .long 0xb79e9fc4 /* data */
    .long 0xb62dfc9c /* data */

.org 0x3460
    .long 0xe192c000 /* data */

.org 0x3468
    .long 0x007fc000 /* data */

.org 0x3470
    .long 0xe268d127 /* data */
    .long 0xe268d127 /* data */
    .long 0x46de6d1f /* data */

.org 0x3480
    .long 0xe192d000 /* data */

.org 0x3488
    .long 0x007fd000 /* data */

.org 0x3490
    .long 0xaa8c9540 /* data */
    .long 0xaa8c9540 /* data */
    .long 0x40e54718 /* data */

.org 0x34a0
    .long 0xe1933000 /* data */

.org 0x34a8
    .long 0x007fe000 /* data */

.org 0x34b0
    .long 0x27b90314 /* data */
    .long 0x27b90314 /* data */
    .long 0xa26bdcec /* data */

.org 0x34c0
    .long 0xe1936000 /* data */

.org 0x34c8
    .long 0x007ff000 /* data */

.org 0x34d0
    .long 0x2c39d788 /* data */
    .long 0x2c39d788 /* data */
    .long 0xe490b750 /* data */

.org 0x34e0
    .long 0xe193a000 /* data */

.org 0x34e8
    .long 0x007d6000 /* data */

.org 0x34f0
    .long 0xc34445c7 /* data */
    .long 0xc34445c7 /* data */
    .long 0x851d9856 /* data */

.org 0x3500
    .long 0xe193b000 /* data */

.org 0x3508
    .long 0x007c3000 /* data */

.org 0x3510
    .long 0x43a38f66 /* data */
    .long 0x43a38f66 /* data */
    .long 0x054aa377 /* data */

.org 0x3520
    .long 0xe2a8f000 /* data */

.org 0x3528
    .long 0x007c8000 /* data */

.org 0x3530
    .long 0x1554e30d /* data */
    .long 0x1554e30d /* data */
    .long 0x0fb4c27d /* data */

.org 0x3540
    .long 0xe2a90000 /* data */

.org 0x3548
    .long 0x007c9000 /* data */

.org 0x3550
    .long 0x497ed010 /* data */
    .long 0x497ed010 /* data */
    .long 0x92a64b30 /* data */

.org 0x3560
late_00773560:
    .long 0xe1558000 /* data */

.org 0x3568
    .long 0x0073d000 /* data */

.org 0x3578
    .long 0x00993c06 /* data */
    .long 0xc475a15f /* data */
late_00773580:
    .long 0x4820474f /* data */
    .long 0x614d2051 /* data */
    .long 0x69206e69 /* data */
    .long 0x6174736e /* data */
    .long 0x00006c6c /* data */

.org 0x3598
late_00773598:
    .long 0xe06ad000 /* data */

.org 0x35a0
    .long 0x0042b000 /* data */

.org 0x35a8
    .long 0x420f6cef /* data */
    .long 0x420f6cef /* data */
    .long 0x00000001 /* data */

.org 0x35b8
    .long 0xe0837000 /* data */

.org 0x35c0
    .long 0x0042c000 /* data */

.org 0x35c8
    .long 0x4e68af57 /* data */
    .long 0x4e68af57 /* data */
    .long 0x00000001 /* data */

.org 0x35d8
    .long 0xe0838000 /* data */

.org 0x35e0
    .long 0x0042d000 /* data */

.org 0x35e8
    .long 0x624c0ef6 /* data */
    .long 0x624c0ef6 /* data */
    .long 0x00000001 /* data */

.org 0x35f8
    .long 0xe0839000 /* data */

.org 0x3600
    .long 0x0042e000 /* data */

.org 0x3608
    .long 0x1267f30d /* data */
    .long 0x1267f30d /* data */
    .long 0x00000001 /* data */

.org 0x3618
    .long 0xe083a000 /* data */

.org 0x3620
    .long 0x0042f000 /* data */

.org 0x3628
    .long 0x53f8340e /* data */
    .long 0x53f8340e /* data */
    .long 0x00000001 /* data */

.org 0x3638
    .long 0xe083e000 /* data */

.org 0x3640
    .long 0x00430000 /* data */

.org 0x3648
    .long 0xa119a716 /* data */
    .long 0xa119a716 /* data */
    .long 0x00000001 /* data */

.org 0x3658
    .long 0xe088b000 /* data */

.org 0x3660
    .long 0x00431000 /* data */

.org 0x3668
    .long 0x8c33ca66 /* data */
    .long 0x8c33ca66 /* data */
    .long 0x00000001 /* data */

.org 0x3678
    .long 0xe115d000 /* data */

.org 0x3680
    .long 0x00432000 /* data */

.org 0x3688
    .long 0x99ba6df6 /* data */
    .long 0x99ba6df6 /* data */
    .long 0x00000001 /* data */

.org 0x3698
    .long 0xe0c60000 /* data */

.org 0x36a0
    .long 0x00433000 /* data */

.org 0x36a8
    .long 0xbab84473 /* data */
    .long 0xbab84473 /* data */

.org 0x36b4
    .long 0x00000001 /* data */
    .long 0xe1511000 /* data */

.org 0x36c0
    .long 0x00437000 /* data */

.org 0x36c8
    .long 0xcf796731 /* data */
    .long 0xcf796731 /* data */

.org 0x36d8
    .long 0xe0625000 /* data */

.org 0x36e0
    .long 0x0043c000 /* data */

.org 0x36e8
    .long 0xb37cb43b /* data */
    .long 0xb37cb43b /* data */

.org 0x36f4
    .long 0x00000001 /* data */
    .long 0xe0e48000 /* data */

.org 0x3700
    .long 0x00440000 /* data */

.org 0x3708
    .long 0x0dc4d858 /* data */
    .long 0x0dc4d858 /* data */

.org 0x3718
    .long 0xe0e4a000 /* data */

.org 0x3720
    .long 0x00441000 /* data */

.org 0x3728
    .long 0xacd6b112 /* data */
    .long 0xacd6b112 /* data */

.org 0x3738
    .long 0xe1639000 /* data */

.org 0x3740
    .long 0x00442000 /* data */

.org 0x3748
    .long 0x3e112716 /* data */
    .long 0x3e112716 /* data */

.org 0x3758
    .long 0xe0c49000 /* data */

.org 0x3760
    .long 0x00439000 /* data */

.org 0x3768
    .long 0x54ba9b67 /* data */
    .long 0x54ba9b67 /* data */

.org 0x3778
    .long 0xe0c4a000 /* data */

.org 0x3780
    .long 0x0043e000 /* data */

.org 0x3788
    .long 0xc29f918e /* data */
    .long 0xc29f918e /* data */

.org 0x3798
    .long 0xe0c45000 /* data */

.org 0x37a0
    .long 0x00425000 /* data */

.org 0x37a8
    .long 0x78effe84 /* data */
    .long 0x78effe84 /* data */

.org 0x37b4
    .long 0x00000001 /* data */
    .long 0xe0c48000 /* data */

.org 0x37c0
    .long 0x00423000 /* data */

.org 0x37c8
    .long 0x394fd07c /* data */
    .long 0x394fd07c /* data */

.org 0x37d8
    .long 0xe124e000 /* data */

.org 0x37e0
    .long 0x0041f000 /* data */

.org 0x37e8
    .long 0x6a9d2a75 /* data */
    .long 0x6a9d2a75 /* data */

.org 0x37f8
    .long 0xe1253000 /* data */

.org 0x3800
    .long 0x00420000 /* data */

.org 0x3808
    .long 0x7f24b3ef /* data */
    .long 0x7f24b3ef /* data */

.org 0x3818
    .long 0xe1254000 /* data */

.org 0x3820
    .long 0x00421000 /* data */

.org 0x3828
    .long 0x943f6a63 /* data */
    .long 0x943f6a63 /* data */

.org 0x3838
    .long 0xe1255000 /* data */

.org 0x3840
    .long 0x00422000 /* data */

.org 0x3848
    .long 0x7872028f /* data */
    .long 0x7872028f /* data */

.org 0x3858
    .long 0xe1416000 /* data */

.org 0x3860
    .long 0x0041d000 /* data */

.org 0x3868
    .long 0x25ad43a9 /* data */
    .long 0x25ad43a9 /* data */

.org 0x3878
    .long 0xe1641000 /* data */

.org 0x3880
    .long 0x0041c000 /* data */

.org 0x3888
    .long 0xf7f07cb4 /* data */
    .long 0xf7f07cb4 /* data */

.org 0x3898
    .long 0xe1642000 /* data */

.org 0x38a0
    .long 0x00411000 /* data */

.org 0x38a8
    .long 0x48983423 /* data */
    .long 0x48983423 /* data */

.org 0x38b8
    .long 0xe123b000 /* data */

.org 0x38c0
    .long 0x0040e000 /* data */

.org 0x38c8
    .long 0x9573c1b4 /* data */
    .long 0x9573c1b4 /* data */

.org 0x38d8
late_007738d8:
    .long 0xe8f695c5 /* data */
    .long 0x22bf75c5 /* data */
    .long 0x22bf75c5 /* data */

.org 0x38e8
late_007738e8:
    .long 0x00417ea0 /* data */

.org 0x38f0
    .long 0xd28cc010 /* data */
    .long 0xa9bf47f0 /* data */
    .long 0x00417ea4 /* data */

.org 0x3900
    .long 0xf2a00830 /* data */
    .long 0x58000070 /* data */
    .long 0x00417ea8 /* data */

.org 0x3910
    .long 0xd61f0200 /* data */
    .long 0xd61f0200 /* data */
    .long 0x00417f1c /* data */

.org 0x3920
    .long 0xaa0003e5 /* data */
    .long 0xd503201f /* data */
    .long 0x00417f20 /* data */

.org 0x3930
    .long 0xaa0603e2 /* data */
    .long 0x00777000 /* data */
    .long 0x00417f24 /* data */

.org 0x3940
    .long 0x52800003 /* data */

.org 0x3948
    .long 0x00417f28 /* data */

.org 0x3950
    .long 0x5282ee01 /* data */
    .long 0x5282ee01 /* data */
late_00773958:
    .long 0x0011a778 /* data */

.org 0x3960
    .long 0xffffffff /* data */
    .long 0xd24c2158 /* data */
    .long 0x0011a77c /* data */

.org 0x3970
    .long 0xffffffff /* data */
    .long 0x00000847 /* data */
    .long 0x0011a780 /* data */

.org 0x3980
    .long 0xffffffff /* data */
    .long 0xd24c215c /* data */
    .long 0x0011a784 /* data */

.org 0x3990
    .long 0xffffffff /* data */
    .long 0x00000b07 /* data */
    .long 0x0011a788 /* data */

.org 0x39a0
    .long 0xffffffff /* data */
    .long 0xd24c2160 /* data */
    .long 0x0011a78c /* data */

.org 0x39b0
    .long 0xffffffff /* data */
    .long 0x0000109f /* data */
    .long 0x0011a790 /* data */

.org 0x39c0
    .long 0xffffffff /* data */
    .long 0xd24c2164 /* data */
    .long 0x0011a794 /* data */

.org 0x39d0
    .long 0xffffffff /* data */
    .long 0x00000587 /* data */
    .long 0x0011a798 /* data */

.org 0x39e0
    .long 0xffffffff /* data */
    .long 0xd24c2168 /* data */
    .long 0x0011a79c /* data */

.org 0x39f0
    .long 0xffffffff /* data */
    .long 0x0000084f /* data */
    .long 0x0011a7a0 /* data */

.org 0x3a00
    .long 0xffffffff /* data */
    .long 0xd24c216c /* data */
    .long 0x0011a7a4 /* data */

.org 0x3a10
    .long 0xffffffff /* data */
    .long 0x00000b0f /* data */
    .long 0x0011a7a8 /* data */

.org 0x3a20
    .long 0xffffffff /* data */
    .long 0xd24c22b0 /* data */
    .long 0x0011a7ac /* data */

.org 0x3a30
    .long 0xffffffff /* data */
    .long 0x000010a0 /* data */
    .long 0x0011a7b0 /* data */

.org 0x3a40
    .long 0xffffffff /* data */
    .long 0xd24c22b4 /* data */
    .long 0x0011a7b4 /* data */

.org 0x3a50
    .long 0xffffffff /* data */
    .long 0x00000b10 /* data */
    .long 0x0011a7b8 /* data */

.org 0x3a60
    .long 0xffffffff /* data */
    .long 0xd24c2358 /* data */
    .long 0x0011a7bc /* data */

.org 0x3a70
    .long 0xffffffff /* data */
    .long 0x02140000 /* data */
    .long 0x0011a7c0 /* data */

.org 0x3a80
    .long 0xffffffff /* data */
    .long 0xd24c235c /* data */
    .long 0x0011a7c4 /* data */

.org 0x3a90
    .long 0xffffffff /* data */

.org 0x3a98
    .long 0x0011a7c8 /* data */

.org 0x3aa0
    .long 0xffffffff /* data */
    .long 0xd24c25d4 /* data */
    .long 0x0011a7cc /* data */

.org 0x3ab0
    .long 0xffffffff /* data */
    .long 0x0000213f /* data */
    .long 0x0011a7d0 /* data */

.org 0x3ac0
    .long 0xffffffff /* data */
    .long 0xd24c25d8 /* data */
    .long 0x0011a7d4 /* data */

.org 0x3ad0
    .long 0xffffffff /* data */
    .long 0x0b0f213f /* data */
    .long 0x0011a7d8 /* data */

.org 0x3ae0
    .long 0xffffffff /* data */
    .long 0xd24c25dc /* data */
    .long 0x0011a7dc /* data */

.org 0x3af0
    .long 0xffffffff /* data */

.org 0x3af8
    .long 0x0011a7e0 /* data */

.org 0x3b00
    .long 0xffffffff /* data */
    .long 0xd24c25e0 /* data */
    .long 0x0011a7e4 /* data */

.org 0x3b10
    .long 0xffffffff /* data */
    .long 0x0000213f /* data */
    .long 0x0011a7e8 /* data */

.org 0x3b20
    .long 0xffffffff /* data */
    .long 0xd24c25e4 /* data */
    .long 0x0011a7ec /* data */

.org 0x3b30
    .long 0xffffffff /* data */

.org 0x3b38
    .long 0x0011a7f0 /* data */

.org 0x3b40
    .long 0xffffffff /* data */
    .long 0xd24c25e8 /* data */
    .long 0x0011a7f4 /* data */

.org 0x3b50
    .long 0xffffffff /* data */
    .long 0x0b0f213f /* data */
    .long 0x0011a7f8 /* data */

.org 0x3b60
    .long 0xffffffff /* data */
    .long 0xd24c26a0 /* data */
    .long 0x0011a7fc /* data */

.org 0x3b70
    .long 0xffffffff /* data */
    .long 0x0b0f213f /* data */
    .long 0x0011a800 /* data */

.org 0x3b80
    .long 0xffffffff /* data */
    .long 0xd24c26a4 /* data */
    .long 0x0011a804 /* data */

.org 0x3b90
    .long 0xffffffff /* data */
    .long 0x0b0f213f /* data */
    .long 0x0011a808 /* data */

.org 0x3ba0
    .long 0xffffffff /* data */
    .long 0xd24c26a8 /* data */
    .long 0x0011a80c /* data */

.org 0x3bb0
    .long 0xffffffff /* data */

.org 0x3bb8
    .long 0x0011a810 /* data */

.org 0x3bc0
    .long 0xffffffff /* data */
    .long 0xd24c26ac /* data */
    .long 0x0011a814 /* data */

.org 0x3bd0
    .long 0xffffffff /* data */
    .long 0x0b0f213f /* data */
    .long 0x0011a818 /* data */

.org 0x3be0
    .long 0xffffffff /* data */
    .long 0xd24c26b0 /* data */
    .long 0x0011a81c /* data */

.org 0x3bf0
    .long 0xffffffff /* data */

.org 0x3bf8
    .long 0x0011a820 /* data */

.org 0x3c00
    .long 0xffffffff /* data */
    .long 0xd24c26b4 /* data */
    .long 0x0011a824 /* data */

.org 0x3c10
    .long 0xffffffff /* data */
    .long 0x0b0f213f /* data */
    .long 0x0011a828 /* data */

.org 0x3c20
    .long 0xffffffff /* data */
    .long 0xd24c2720 /* data */
    .long 0x0011a82c /* data */

.org 0x3c30
    .long 0xffffffff /* data */

.org 0x3c38
    .long 0x0011a830 /* data */

.org 0x3c40
    .long 0xffffffff /* data */
    .long 0xd24c2ad4 /* data */
    .long 0x0011a834 /* data */

.org 0x3c50
    .long 0xffffffff /* data */
    .long 0x00000427 /* data */
    .long 0x0011a838 /* data */

.org 0x3c60
    .long 0xffffffff /* data */
    .long 0xd24c2b18 /* data */
    .long 0x0011a83c /* data */

.org 0x3c70
    .long 0xffffffff /* data */
    .long 0x21ff0b55 /* data */
    .long 0x0011a840 /* data */

.org 0x3c80
    .long 0xffffffff /* data */
    .long 0xd24c2b1c /* data */
    .long 0x0011a844 /* data */

.org 0x3c90
    .long 0xffffffff /* data */
    .long 0x21ff21ff /* data */
    .long 0x0011a848 /* data */

.org 0x3ca0
    .long 0xffffffff /* data */
    .long 0xd24c2b20 /* data */
    .long 0x0011a84c /* data */

.org 0x3cb0
    .long 0xffffffff /* data */
    .long 0x000021ff /* data */
    .long 0x0011a850 /* data */

.org 0x3cc0
    .long 0xffffffff /* data */
    .long 0xd24c2b24 /* data */
    .long 0x0011a854 /* data */

.org 0x3cd0
    .long 0xffffffff /* data */
    .long 0x16a90b55 /* data */
    .long 0x0011a858 /* data */

.org 0x3ce0
    .long 0xffffffff /* data */
    .long 0xd24c2b28 /* data */
    .long 0x0011a85c /* data */

.org 0x3cf0
    .long 0xffffffff /* data */
    .long 0x22002200 /* data */
    .long 0x0011a860 /* data */

.org 0x3d00
    .long 0xffffffff /* data */
    .long 0xd24c2b2c /* data */
    .long 0x0011a864 /* data */

.org 0x3d10
    .long 0xffffffff /* data */
    .long 0x00002200 /* data */
    .long 0x0011a868 /* data */

.org 0x3d20
    .long 0xffffffff /* data */
    .long 0xd24c2b50 /* data */
    .long 0x0011a86c /* data */

.org 0x3d30
    .long 0xffffffff /* data */

.org 0x3d38
    .long 0x0011a870 /* data */

.org 0x3d40
    .long 0xffffffff /* data */
    .long 0xd24c2b54 /* data */
    .long 0x0011a874 /* data */

.org 0x3d50
    .long 0xffffffff /* data */
    .long 0x004f211f /* data */
    .long 0x0011a878 /* data */

.org 0x3d60
    .long 0xffffffff /* data */
    .long 0xd24c2b58 /* data */
    .long 0x0011a87c /* data */

.org 0x3d70
    .long 0xffffffff /* data */
    .long 0x00500000 /* data */
    .long 0x0011a880 /* data */

.org 0x3d80
    .long 0xffffffff /* data */
    .long 0xd24c2b5c /* data */
    .long 0x0011a884 /* data */

.org 0x3d90
    .long 0xffffffff /* data */
    .long 0x0b07211f /* data */
    .long 0x0011a888 /* data */

.org 0x3da0
    .long 0xffffffff /* data */
    .long 0xd24c2b60 /* data */
    .long 0x0011a88c /* data */

.org 0x3db0
    .long 0xffffffff /* data */
    .long 0x0b070000 /* data */
    .long 0x0011a890 /* data */

.org 0x3dc0
    .long 0xffffffff /* data */
    .long 0xd24c2c48 /* data */
    .long 0x0011a894 /* data */

.org 0x3dd0
    .long 0xffffffff /* data */
    .long 0x0b07211f /* data */

/* Three-instruction replacement sampler trampoline template. */
late_00773dd8:
    mov x16, #0x21c
    movk x16, #0xe0c6, lsl #16
    br x16

.org 0x3de8

/* Lowres native and RAM page lists, plus processing geometry. */
late_00773de8:
    .long 0xe150f000 /* data */

.org 0x3df0
    .long 0xe0c8c000 /* data */

.org 0x3df8
    .long 0xe1522000 /* data */

.org 0x3e00
    .long 0xe0625000 /* data */

.org 0x3e08
    .long 0xe1700000 /* data */

.org 0x3e10
    .long 0xe1519000 /* data */

.org 0x3e18
    .long 0xe151c000 /* data */

.org 0x3e20
    .long 0xe062e000 /* data */

.org 0x3e28
    .long 0xe062b000 /* data */

.org 0x3e30
    .long 0xe14b3000 /* data */

.org 0x3e38
late_00773e38:
    .long 0x0079b000 /* data */

.org 0x3e40
    .long 0x0079c000 /* data */

.org 0x3e48
    .long 0x0079d000 /* data */

.org 0x3e50
    .long 0x0079e000 /* data */

.org 0x3e58
    .long 0x0079f000 /* data */

.org 0x3e60
    .long 0x0074e000 /* data */

.org 0x3e68
    .long 0x0074f000 /* data */

.org 0x3e70
    .long 0x0076c000 /* data */

.org 0x3e78
    .long 0x0074d000 /* data */

.org 0x3e80
    .long 0x0073f000 /* data */

.org 0x3e94
    .long 0x00000001 /* data */
    .long 0x00000800 /* data */
    .long 0x00000550 /* data */

.org 0x3eb0
    .long 0x00000800 /* data */

.org 0x3ec0
    .long 0x00000550 /* data */

.org 0x3ec8
    .long 0x00000007 /* data */
    .long 0x00000001 /* data */

.org 0x3ed8
    .long 0x00000800 /* data */
    .long 0x00000550 /* data */
    .long 0x000007ff /* data */
    .long 0x0000054f /* data */

.org 0x3ef4
    .long 0x00000090 /* data */
    .long 0x00000020 /* data */

.org 0x3f00
    .long 0xe2a95270 /* data */

.org 0x3f10
    .long 0x00000001 /* data */
    .long 0x00000001 /* data */
    .long 0x00000004 /* data */
    .long 0x00000004 /* data */
    .long 0x00000001 /* data */
    .long 0x00000001 /* data */

.org 0x3f48
    .long 0x00000001 /* data */

.org 0x3f5c
    .long 0x00000001 /* data */

.org 0x4000

/* Existing menu/property gateways, register saves and native continuations. */
late_00774000:
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0xdc08
    movk x0, #0xe06a, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #0
    mov x2, sp
    mov x3, xzr
    mov x16, #0x81c
    movk x16, #0x78, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_007740e0
    ldr x9, [sp, #0x318]
    str x9, [sp]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_007740e0:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ldr w3, [x28]
    cmp w3, #4
    b.eq late_0077413c
    b late_00774150
late_0077413c:
    mov x16, #0xddd0
    movk x16, #0xe06a, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16
late_00774150:
    b.gt late_00774158
    b late_0077416c
late_00774158:
    mov x16, #0xdce0
    movk x16, #0xe06a, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16
late_0077416c:
    mov x16, #0xdc18
    movk x16, #0xe06a, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0x7680
    movk x0, #0xe083, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #0
    mov x2, sp
    mov x3, xzr
    mov x16, #0x81c
    movk x16, #0x78, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_00774260
    ldr x9, [sp, #0x318]
    str x9, [sp]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_00774260:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    stp x29, x30, [sp, #-0x30]!
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    mov w20, w0
    mov x16, #0x7690
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0x76e0
    movk x0, #0xe083, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #0
    mov x2, sp
    mov x3, xzr
    mov x16, #0x81c
    movk x16, #0x78, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_007743b0
    ldr x9, [sp, #0x318]
    str x9, [sp]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_007743b0:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    stp x29, x30, [sp, #-0x20]!
    cmp w1, #1
    mov x29, sp
    str x19, [sp, #0x10]
    mov x16, #0x76f0
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0x7720
    movk x0, #0xe083, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #0
    mov x2, sp
    mov x3, xzr
    mov x16, #0x81c
    movk x16, #0x78, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_00774500
    ldr x9, [sp, #0x318]
    str x9, [sp]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_00774500:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    stp x29, x30, [sp, #-0x50]!
    mov x29, sp
    stp x23, x24, [sp, #0x30]
    mov w23, w0
    mov x16, #0x7730
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0x8620
    movk x0, #0xe083, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #0
    mov x2, sp
    mov x3, xzr
    mov x16, #0x81c
    movk x16, #0x78, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_00774650
    ldr x9, [sp, #0x318]
    str x9, [sp]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_00774650:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    stp x29, x30, [sp, #-0x60]!
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    mov w19, w2
    mov x16, #0x8630
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0x9620
    movk x0, #0xe083, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #0
    mov x2, sp
    mov x3, xzr
    mov x16, #0x81c
    movk x16, #0x78, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_007747a0
    ldr x9, [sp, #0x318]
    str x9, [sp]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_007747a0:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    stp x29, x30, [sp, #-0x10]!
    cmp w2, #0x1f
    mov x29, sp
    b.ls late_00774800
    b late_00774814
late_00774800:
    mov x16, #0x9684
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16
late_00774814:
    mov x16, #0x9630
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16

.org 0x4830
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0x96b0
    movk x0, #0xe083, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #0
    mov x2, sp
    mov x3, xzr
    mov x16, #0x81c
    movk x16, #0x78, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_00774910
    ldr x9, [sp, #0x318]
    str x9, [sp]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_00774910:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    stp x29, x30, [sp, #-0x10]!
    cmp w2, #0x1f
    mov x29, sp
    b.ls late_00774970
    b late_00774984
late_00774970:
    mov x16, #0x9718
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16
late_00774984:
    mov x16, #0x96c0
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16

.org 0x49a0
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0x9750
    movk x0, #0xe083, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #0
    mov x2, sp
    mov x3, xzr
    mov x16, #0x81c
    movk x16, #0x78, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_00774a80
    ldr x9, [sp, #0x318]
    str x9, [sp]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_00774a80:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    mov w3, w0
    mov x1, #0x2000
    movk x1, #0xe176, lsl #16
    movk x1, #0, lsl #32
    movk x1, #0, lsl #48
    add x1, x1, #0x568
    mov w2, #2
    mov x16, #0x9760
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16

.org 0x4b00
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0x97b0
    movk x0, #0xe083, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #0
    mov x2, sp
    mov x3, xzr
    mov x16, #0x81c
    movk x16, #0x78, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_00774be0
    ldr x9, [sp, #0x318]
    str x9, [sp]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_00774be0:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    mov x3, #0x2000
    movk x3, #0xe176, lsl #16
    movk x3, #0, lsl #32
    movk x3, #0, lsl #48
    add x3, x3, #0x568
    mov x2, x3
    mov w4, #2
    mov x16, #0x97c0
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16

.org 0x4c60
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0x9d50
    movk x0, #0xe083, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #0
    mov x2, sp
    mov x3, xzr
    mov x16, #0x81c
    movk x16, #0x78, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_00774d40
    ldr x9, [sp, #0x318]
    str x9, [sp]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_00774d40:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    stp x29, x30, [sp, #-0x20]!
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    mov w19, w1
    mov x16, #0x9d60
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    bl late_00774f34
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0xa630
    movk x0, #0xe083, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #2
    mov x2, sp
    add x3, sp, #0x320
    mov x16, #0x81c
    movk x16, #0x78, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_00774edc
    ldr x9, [sp, #0x318]
    str x9, [sp]
late_00774edc:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_00774f34:
    stp x29, x30, [sp, #-0x60]!
    mov x2, #0x38
    mov w1, #0
    mov x29, sp
    mov x16, #0xa640
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16

.org 0x4f60
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0xab40
    movk x0, #0xe083, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #0
    mov x2, sp
    mov x3, xzr
    mov x16, #0x81c
    movk x16, #0x78, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_00775040
    ldr x9, [sp, #0x318]
    str x9, [sp]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_00775040:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    stp x29, x30, [sp, #-0x30]!
    cmp w0, #0x22
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    mov x16, #0xab50
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0xe240
    movk x0, #0xe083, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #0
    mov x2, sp
    mov x3, xzr
    mov x16, #0x3f34
    movk x16, #0x7a, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_00775190
    ldr x9, [sp, #0x318]
    str x9, [sp]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_00775190:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    stp x29, x30, [sp, #-0x50]!
    mov x29, sp
    cbz x0, late_007751ec
    b late_00775200
late_007751ec:
    mov x16, #0xe390
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16
late_00775200:
    stp x19, x20, [sp, #0x10]
    mov x16, #0xe250
    movk x16, #0xe083, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16

.org 0x5220
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0xb9b0
    movk x0, #0xe088, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #0
    mov x2, sp
    mov x3, xzr
    mov x16, #0x81c
    movk x16, #0x78, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_00775300
    ldr x9, [sp, #0x318]
    str x9, [sp]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_00775300:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    stp x29, x30, [sp, #-0x30]!
    cmp w0, #1
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    mov x16, #0xb9c0
    movk x16, #0xe088, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    bl late_007754f4
    sub sp, sp, #0x320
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
    add x9, sp, #0x320
    str x9, [sp, #0xf8]
    mrs x9, nzcv
    str x9, [sp, #0x300]
    mov x0, #0xdf00
    movk x0, #0xe115, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov w1, #2
    mov x2, sp
    add x3, sp, #0x320
    mov x16, #0x81c
    movk x16, #0x78, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbz w0, late_0077549c
    ldr x9, [sp, #0x318]
    str x9, [sp]
late_0077549c:
    ldr x9, [sp, #0x300]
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
    ldp x18, x19, [sp, #0x90]
    ldp x20, x21, [sp, #0xa0]
    ldp x22, x23, [sp, #0xb0]
    ldp x24, x25, [sp, #0xc0]
    ldp x26, x27, [sp, #0xd0]
    ldp x28, x29, [sp, #0xe0]
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ldr x30, [sp, #0xf0]
    add sp, sp, #0x320
    ret
late_007754f4:
    stp x29, x30, [sp, #-0x20]!
    mov w1, #1
    mov x0, #0xa000
    movk x0, #0xe2d9, lsl #16
    movk x0, #0, lsl #32
    movk x0, #0, lsl #48
    mov x29, sp
    mov x16, #0xdf10
    movk x16, #0xe115, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    br x16

.org 0x7100

/* Frame record wrapper and retained legacy implementation. */
.global lowres_frame_record_entry
lowres_frame_record_entry:
    ldp x16, x17, [sp], #0x10
    stp x29, x30, [sp, #-0x10]!
    mov x0, x19
    mov x1, x20
    ldr x2, [sp, #0x18]
    bl lowres_frame_choose_record
    mov x19, x0
    ldp x29, x30, [sp], #0x10
    mov x1, x19
    mov x0, x21
    ldp x19, x20, [sp, #0x10]
    mov x2, #0x30
    ldr x16, late_00777138
    br x16
late_00777138:
    .long 0xe062b098 /* data */

.org 0x7140

/* Final frame selection forwards into the shared monitor implementation. */
.global lowres_frame_choose_record
lowres_frame_choose_record:
    b late_007a4cb4
    stp x28, x27, [sp, #0x10]
    stp x26, x25, [sp, #0x20]
    stp x24, x23, [sp, #0x30]
    stp x22, x21, [sp, #0x40]
    stp x20, x19, [sp, #0x50]
    adrp x8, late_0074b000
    add x8, x8, #0x204
    mov w10, #1
    ldr w9, [x8]
    mov x19, x0
    add w9, w9, #1
    str w9, [x8]
    mov w9, #0x3000
    str w10, [x8, #8]
    movk w9, #0x79, lsl #16
    stur x1, [x8, #0x1c]
    stur x0, [x8, #0x24]
    stur x2, [x8, #0x4c]
    ldr w8, [x9, #8]
    ldr w21, [x9, #0x18]
    cbz x1, late_00777328
    mov x20, x1
    tst x1, #3
    b.ne late_00777328
    cmp w8, #5
    b.hi late_00777328
    ldr w10, [x9]
    mov w11, #0x4253
    movk w11, #0x4f47, lsl #16
    cmp w10, w11
    b.ne late_00777328
    ldr w9, [x9, #4]
    cmp w9, #4
    b.ne late_00777328
    ldr w24, [x20, #0x64]
    ldr w25, [x20, #0x6c]
    adrp x10, late_0074b000
    add x10, x10, #0x210
    ldr w26, [x20, #0x1c]
    ldr w9, [x20]
    str w24, [x10]
    cmp w9, #1
    str w25, [x10, #4]
    str w26, [x10, #8]
    str w9, [x10, #0xc]
    b.ne late_00777328
    mov w27, #0x9550
    mov w9, #0xd3d4
    cmp w25, #1
    movk w27, #0x28, lsl #16
    movk w9, #0x22, lsl #16
    ccmp w26, #0xc, #0, eq
    ldr w9, [x9]
    ldr w28, [x27]
    ccmp w8, #1, #0, eq
    cset w22, hi
    cmp w28, #0xe
    b.ne late_00777240
    cmp w24, #0x40
    mov w8, #0x40
    ccmp w9, w8, #4, ne
    cset w23, eq
    b late_00777244
late_00777240:
    mov w23, wzr
late_00777244:
    cbz w22, late_00777268
    cmp w24, #0x40
    b.eq late_0077727c
    cmp w24, #0x36
    b.ne late_00777268
    bl late_00775cd8
    cmp w0, #0
    cset w8, ne
    b late_0077726c
late_00777268:
    mov w8, wzr
late_0077726c:
    cmp w21, #0
    csel w9, wzr, w23, eq
    tbnz w9, #0, late_0077727c
    cbz w8, late_00777328
late_0077727c:
    mov x0, x19
    mov w1, w21
    mov w2, w22
    mov w3, w23
    bl late_00781170
    cbz x0, late_00777328
    ldr w8, [x20, #0x64]
    cmp w8, w24
    b.ne late_00777328
    ldr w8, [x20]
    cmp w8, #1
    b.ne late_00777328
    ldr w8, [x20, #0x6c]
    cmp w8, w25
    b.ne late_00777328
    ldr w8, [x20, #0x1c]
    cmp w8, w26
    b.ne late_00777328
    ldr w8, [x27]
    cmp w8, w28
    b.ne late_00777328
    cmp w24, #0x40
    mov w8, #1
    adrp x10, late_0074b000
    add x10, x10, #0x208
    cinc w9, w8, ne
    str w9, [x10, #0x44]
    ldr w9, [x19, #0x14]
    str w9, [x10, #0x28]
    ldr w9, [x19, #0x1c]
    mov x19, x0
    str w9, [x10, #0x2c]
    ldr w9, [x0, #0x14]
    str w9, [x10, #0x30]
    ldr w9, [x0, #0x1c]
    str w9, [x10, #0x34]
    ldr w9, [x10]
    add w9, w9, #1
    str w9, [x10]
    str wzr, [x10, #4]
    str w24, [x10, #0x38]
    str w25, [x10, #0x3c]
    str w8, [x10, #0x40]
late_00777328:
    mov x0, x19
    ldp x20, x19, [sp, #0x50]
    ldp x22, x21, [sp, #0x40]
    ldp x24, x23, [sp, #0x30]
    ldp x26, x25, [sp, #0x20]
    ldp x28, x27, [sp, #0x10]
    ldr x30, [sp], #0x60
    ret

.org 0x7600

/* Final recognition-aware prepared-table verification and root publication. */
.global prepared
prepared:
    adrp x8, late_0074b000
    nop
    adr x12, late_007738d8
    ldr w8, [x8, #0x20]
    mov w15, #0x193
    mov x9, xzr
    mov w10, wzr
    nop
    adr x13, late_00772ad0
    lsr x11, x8, #1
    mov w14, #0x30
    movk w15, #0x100, lsl #16
    mov w16, #-0x1ec00000
    add x12, x12, x11, lsl #2
late_00777638:
    madd x17, x9, x14, x13
    mov x0, #-4
    ldr x18, [x17, #0x18]
    mov w17, #0x9dc5
    movk w17, #0x811c, lsl #16
late_0077764c:
    add x1, x18, x0
    add x0, x0, #4
    ldr w1, [x1, #4]
    cmp x0, #0xffc
    eor w17, w1, w17
    mul w17, w17, w15
    b.lo late_0077764c
    nop
    mul x18, x9, x14
    ldr x18, [x13, x18]
    cmp x18, x16
    mov x18, x12
    b.eq late_0077768c
    madd x18, x9, x14, x13
    add x18, x18, x11, lsl #2
    add x18, x18, #0x24
late_0077768c:
    ldr w18, [x18]
    cmp w17, w18
    b.ne late_007776ac
    cmp x9, #0xa
    add x9, x9, #1
    cset w10, hi
    cmp x9, #0xc
    b.ne late_00777638
late_007776ac:
    and w0, w10, #1
    ret
late_007776b4:
    mov x9, xzr
    mov w10, #0x30
    nop
    adr x8, late_00772ad0
late_007776c4:
    madd x11, x9, x10, x8
    ldr x11, [x11, #8]
    and x12, x11, #0xffffffffffffffc0
    str xzr, [x11], #8
late_007776d4:
    cmp x12, x11
    b.hs late_007776e8
    dc civac, x12
    add x12, x12, #0x40
    b late_007776d4
late_007776e8:
    dsb sy
    add x9, x9, #1
    cmp x9, #0xc
    b.ne late_007776c4
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    ic ialluis
    dsb ish
    isb
    mov x9, xzr
    mov w10, #0x30
late_0077771c:
    madd x11, x9, x10, x8
    cbz w0, late_00777730
    ldr x11, [x11, #0x18]
    orr x13, x11, #3
    b late_00777734
late_00777730:
    ldr x13, [x11, #0x10]
late_00777734:
    madd x11, x9, x10, x8
    ldr x12, [x11, #8]
    and x11, x12, #0xffffffffffffffc0
    str x13, [x12], #8
late_00777744:
    cmp x11, x12
    b.hs late_00777758
    dc civac, x11
    add x11, x11, #0x40
    b late_00777744
late_00777758:
    dsb sy
    add x9, x9, #1
    cmp x9, #0xc
    b.ne late_0077771c
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    ic ialluis
    dsb ish
    isb
    ret
.org 0x7800
