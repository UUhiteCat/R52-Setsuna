// Interface-4 L4 prime callbacks and guarded page/profile publication.
.arch armv8-a+simd
.section .binned_l4_prime,"ax"
l4_prime_after_setup:
    sub      sp, sp, #0x20
    stp      x0, x1, [sp]
    mrs      x16, nzcv
    str      x16, [sp, #0x10]
    ldr      w0, [sp, #0x54]
    cmp      w0, #0x10
    b.ne     .L_048
    ldr      w0, [sp, #0x4c]
    cmp      w0, #4
    b.ne     .L_048
    ldp      x0, x1, [sp]
    ldr      x16, [sp, #0x10]
    msr      nzcv, x16
    add      sp, sp, #0x20
    ldp      x16, x17, [sp], #0x10
    mov      x16, #0x4214
    movk     x16, #0xe0d9, lsl #16
    br       x16
.L_048:
    ldp      x0, x1, [sp]
    ldr      x16, [sp, #0x10]
    msr      nzcv, x16
    add      sp, sp, #0x20
    ldp      x16, x17, [sp], #0x10
    ldr      w1, [sp, #0x1c]
    ldr      w0, [sp, #0x24]
    mov      x16, #0x3968
    movk     x16, #0xe0dc, lsl #16
    blr      x16
    mov      x30, #0x42a4
    movk     x30, #0xe0d9, lsl #16
    cmp      w0, #0
    b.eq     .L_08c
    mov      x16, #0x42d8
    movk     x16, #0xe0d9, lsl #16
    br       x16
.L_08c:
    mov      x0, #0x8000
    movk     x0, #0x28, lsl #16
    mov      x16, #0x42b0
    movk     x16, #0xe0d9, lsl #16
    br       x16
l4_prime_before_submit:
    sub      sp, sp, #0x20
    stp      x0, x1, [sp]
    mrs      x16, nzcv
    str      x16, [sp, #0x10]
    ldr      w0, [sp, #0x54]
    cmp      w0, #0x10
    b.ne     .L_0e8
    ldr      w0, [sp, #0x4c]
    cmp      w0, #4
    b.ne     .L_0e8
    ldp      x0, x1, [sp]
    ldr      x16, [sp, #0x10]
    msr      nzcv, x16
    add      sp, sp, #0x20
    ldp      x16, x17, [sp], #0x10
    mov      x16, #0x44dc
    movk     x16, #0xe0d9, lsl #16
    br       x16
.L_0e8:
    ldp      x0, x1, [sp]
    ldr      x16, [sp, #0x10]
    msr      nzcv, x16
    add      sp, sp, #0x20
    ldp      x16, x17, [sp], #0x10
    str      xzr, [sp, #0x38]
    ldr      w0, [sp, #0x24]
    cmp      w0, #0x11
    b.ne     .L_118
    mov      x16, #0x45b0
    movk     x16, #0xe0d9, lsl #16
    br       x16
.L_118:
    ldr      w0, [sp, #0x24]
    cmp      w0, #0x11
    mov      x16, #0x43e8
    movk     x16, #0xe0d9, lsl #16
    br       x16
l4_prime_source_update:
    sub      sp, sp, #0x20
    stp      x0, x1, [sp]
    mrs      x16, nzcv
    str      x16, [sp, #0x10]
    ldr      w0, [sp, #0x90]
    cmp      w0, #0x10
    b.ne     .L_188
    ldr      x0, [sp, #0x48]
    ldr      w0, [x0]
    cmp      w0, #4
    b.ne     .L_188
    ldp      x0, x1, [sp]
    ldr      x16, [sp, #0x10]
    msr      nzcv, x16
    add      sp, sp, #0x20
    ldp      x16, x17, [sp], #0x10
    mov      w0, #0x218
    str      w0, [sp, #0x74]
    mov      w0, #0x170
    str      w0, [sp, #0x70]
    mov      x16, #0x33e8
    movk     x16, #0xe0da, lsl #16
    br       x16
.L_188:
    ldp      x0, x1, [sp]
    ldr      x16, [sp, #0x10]
    msr      nzcv, x16
    add      sp, sp, #0x20
    ldp      x16, x17, [sp], #0x10
    cmp      w0, #0
    b.eq     .L_1b0
    mov      x16, #0x33d8
    movk     x16, #0xe0da, lsl #16
    br       x16
.L_1b0:
    mov      x0, #0x9000
    movk     x0, #0xe192, lsl #16
    add      x1, x0, #0x3d8
    ldr      w0, [sp, #0x60]
    lsl      x0, x0, #4
    mov      x16, #0x33b4
    movk     x16, #0xe0da, lsl #16
    br       x16
l4_prime_source_commit:
    sub      sp, sp, #0x20
    stp      x0, x1, [sp]
    mrs      x16, nzcv
    str      x16, [sp, #0x10]
    ldr      w0, [sp, #0x54]
    cmp      w0, #0x10
    b.ne     .L_224
    ldr      x0, [sp, #0x48]
    ldr      w0, [x0]
    cmp      w0, #4
    b.ne     .L_224
    ldp      x0, x1, [sp]
    ldr      x16, [sp, #0x10]
    msr      nzcv, x16
    add      sp, sp, #0x20
    ldp      x16, x17, [sp], #0x10
    mov      w0, #0x1110
    str      w0, [sp, #0x3c]
    mov      x16, #0x4000
    movk     x16, #0xe0da, lsl #16
    br       x16
.L_224:
    ldp      x0, x1, [sp]
    ldr      x16, [sp, #0x10]
    msr      nzcv, x16
    add      sp, sp, #0x20
    ldp      x16, x17, [sp], #0x10
    cmp      w0, #0
    b.eq     .L_24c
    mov      x16, #0x3ff8
    movk     x16, #0xe0da, lsl #16
    br       x16
.L_24c:
    mov      x0, #0x9000
    movk     x0, #0xe192, lsl #16
    add      x0, x0, #0x550
    ldr      w1, [sp, #0x24]
    ldr      w0, [x0, x1, lsl #2]
    mov      x16, #0x3ff0
    movk     x16, #0xe0da, lsl #16
    br       x16
l4_prime_update_end:
    sub      sp, sp, #0x20
    stp      x0, x1, [sp]
    mrs      x16, nzcv
    str      x16, [sp, #0x10]
    ldr      w0, [sp, #0x4c]
    cmp      w0, #0x10
    b.ne     .L_2d8
    ldr      x0, [sp, #0x40]
    ldr      w0, [x0]
    cmp      w0, #4
    b.ne     .L_2d8
    ldp      x0, x1, [sp]
    ldr      x16, [sp, #0x10]
    msr      nzcv, x16
    add      sp, sp, #0x20
    ldp      x16, x17, [sp], #0x10
    mov      w0, #1
    str      w0, [sp, #0x28]
    mov      w0, #0x218
    str      w0, [sp, #0x2c]
    mov      w0, #0
    str      w0, [sp, #0x30]
    mov      w0, #0
    str      w0, [sp, #0x34]
    mov      x16, #0x44ac
    movk     x16, #0xe0da, lsl #16
    br       x16
.L_2d8:
    ldp      x0, x1, [sp]
    ldr      x16, [sp, #0x10]
    msr      nzcv, x16
    add      sp, sp, #0x20
    ldp      x16, x17, [sp], #0x10
    cmp      w0, #0
    b.eq     .L_300
    mov      x16, #0x448c
    movk     x16, #0xe0da, lsl #16
    br       x16
.L_300:
    mov      x0, #0x9000
    movk     x0, #0xe192, lsl #16
    add      x1, x0, #0x3d8
    ldr      w0, [sp, #0x1c]
    lsl      x0, x0, #4
    mov      x16, #0x4428
    movk     x16, #0xe0da, lsl #16
    br       x16
l4_prime_complete:
    sub      sp, sp, #0x20
    stp      x0, x1, [sp]
    mrs      x16, nzcv
    str      x16, [sp, #0x10]
    ldr      w0, [sp, #0x7c]
    cmp      w0, #0x10
    b.ne     .L_3c0
    ldr      x0, [sp, #0x48]
    ldr      w0, [x0]
    cmp      w0, #4
    b.ne     .L_3c0
    ldp      x0, x1, [sp]
    ldr      x16, [sp, #0x10]
    msr      nzcv, x16
    add      sp, sp, #0x20
    ldp      x16, x17, [sp], #0x10
    mov      x16, #0xdadc
    movk     x16, #0x11, lsl #16
    mov      x17, #0x80
    movk     x17, #0x50, lsl #16
    str      w17, [x16]
    mov      x16, #0xdb24
    movk     x16, #0x11, lsl #16
    mov      x17, #0xff
    movk     x17, #0xb07, lsl #16
    str      w17, [x16]
    mov      x16, #0x8294
    movk     x16, #0xe0d9, lsl #16
    blr      x16
    mov      x30, #0xe878
    movk     x30, #0xe0d9, lsl #16
    ldr      x0, [sp, #0x20]
    mov      x1, #0xd000
    movk     x1, #0x11, lsl #16
    add      x1, x1, #0xac0
    str      x1, [x0]
    nop
    mov      x16, #0xe88c
    movk     x16, #0xe0d9, lsl #16
    br       x16
.L_3c0:
    ldp      x0, x1, [sp]
    ldr      x16, [sp, #0x10]
    msr      nzcv, x16
    add      sp, sp, #0x20
    ldp      x16, x17, [sp], #0x10
    mov      x16, #0x8294
    movk     x16, #0xe0d9, lsl #16
    blr      x16
    mov      x30, #0xe878
    movk     x30, #0xe0d9, lsl #16
    ldr      x0, [sp, #0x20]
    mov      x1, #0xd000
    movk     x1, #0x11, lsl #16
    add      x1, x1, #0xac0
    str      x1, [x0]
    nop
    mov      x16, #0xe88c
    movk     x16, #0xe0d9, lsl #16
    br       x16
    .org 0x800
l4_prime_publish:
    adrp     x9, l4_page_block
    mov      x8, x0
    mov      w0, #1
    ldr      w9, [x9, #0xf00]
    cbz      w9, .L_818
    ret
.L_818:
    stp      x30, x19, [sp, #-0x10]!
    mov      w9, #0x4c01
    nop
    adr      x19, l4_publication_status
    movk     w9, #0x5331, lsl #16
    add      w10, w9, #0x33
    str      w10, [x19]
    str      w9, [x19, #4]
    str      w0, [x19, #8]
    str      x8, [x19, #0x20]
    cbz      x8, .L_be8
    blr      x8
    cbz      w0, .L_be8
    mov      w8, #0x7830
    mov      w9, #0x2003
    movk     w8, #0xdffc, lsl #16
    movk     w9, #0x7c, lsl #16
    ldr      x10, [x8]
    add      x11, x9, #3, lsl #12
    cmp      x10, x11
    b.ne     .L_c30
    ldr      x8, [x8, #0x30]
    cmp      x8, x9
    b.ne     .L_c30
    mov      w9, #0x193
    mov      x8, xzr
    nop
    adr      x10, l4_prime_pages
    movk     w9, #0x100, lsl #16
    mov      w11, #0x703
.L_890:
    add      x12, x10, x8, lsl #5
    ldr      x13, [x12, #0x10]
    ldr      x14, [x13]
    ldr      x13, [x12]
    orr      x15, x13, x11
    cmp      x14, x15
    b.ne     .L_c78
    mov      w14, #0x9dc5
    mov      x15, xzr
    movk     w14, #0x811c, lsl #16
.L_8b8:
    ldr      w16, [x13, x15]
    add      x15, x15, #4
    cmp      x15, #1, lsl #12
    eor      w14, w16, w14
    mul      w14, w14, w9
    b.ne     .L_8b8
    ldr      w12, [x12, #0x18]
    cmp      w14, w12
    b.ne     .L_cc4
    add      x8, x8, #1
    cmp      x8, #0xf
    b.ne     .L_890
    mov      w11, #0xa778
    mov      x8, xzr
    movk     w11, #0x11, lsl #16
.L_8f4:
    ldr      w12, [x8, x11]
    cmn      w12, #1
    b.ne     .L_d10
    add      x8, x8, #4
    cmp      x8, #0x128
    b.ne     .L_8f4
    mov      x12, xzr
    adrp     x13, l4_page_block
    add      x13, x13, #0x80
    and      x8, x19, #0xffffffffffffffc0
    mov      w14, #1
    adrp     x15, l4_page_block
.L_924:
    add      x17, x10, x12, lsl #5
    mov      x0, xzr
    ldp      x18, x16, [x17]
.L_930:
    ldr      x1, [x18, x0]
    str      x1, [x16, x0]
    add      x0, x0, #8
    cmp      x0, #1, lsl #12
    b.ne     .L_930
    mov      x0, xzr
.L_948:
    ldr      x1, [x13, x0]
    and      x2, x1, #0xfffffffffffff000
    cmp      x2, x18
    b.ne     .L_978
    and      x1, x1, #0xfff
    add      x2, x13, x0
    ldr      w3, [x16, x1]
    ldr      w4, [x2, #8]
    cmp      w3, w4
    b.ne     .L_d5c
    ldr      w2, [x2, #0xc]
    str      w2, [x16, x1]
.L_978:
    add      x0, x0, #0x10
    cmp      x0, #0x3f0
    b.ne     .L_948
    mov      w18, #0x9dc5
    mov      x0, xzr
    movk     w18, #0x811c, lsl #16
.L_990:
    ldr      w1, [x16, x0]
    add      x0, x0, #4
    cmp      x0, #1, lsl #12
    eor      w18, w1, w18
    mul      w18, w18, w9
    b.ne     .L_990
    ldr      w17, [x17, #0x1c]
    cmp      w18, w17
    b.ne     .L_dac
    and      x17, x16, #0xffffffffffffffc0
    add      x16, x16, #1, lsl #12
.L_9bc:
    cmp      x17, x16
    b.hs     .L_9d0
    dc       civac, x17
    add      x17, x17, #0x40
    b        .L_9bc
.L_9d0:
    dsb      sy
    lsl      w16, w14, w12
    add      x12, x12, #1
    ldr      w17, [x15, #0xf10]
    cmp      x12, #0xf
    orr      w16, w17, w16
    str      w16, [x15, #0xf10]
    b.ne     .L_924
    mov      x13, xzr
    adrp     x12, l4_page_block
    add      x12, x12, #0x470
.L_9fc:
    ldr      w14, [x12, x13]
    str      w14, [x13, x11]
    add      x13, x13, #4
    cmp      x13, #0x128
    b.ne     .L_9fc
    sub      x13, x11, #0x78
.L_a14:
    add      x13, x13, #0x40
    dc       civac, x13
    add      x14, x11, #0xe8
    cmp      x13, x14
    b.lo     .L_a14
    dsb      sy
    mov      x13, xzr
    adrp     x14, l4_page_block
    mov      w15, #0x4a
    str      w15, [x14, #0xf18]
.L_a3c:
    ldr      w14, [x13, x11]
    ldr      w15, [x12, x13]
    cmp      w14, w15
    b.ne     .L_dfc
    add      x13, x13, #4
    cmp      x13, #0x128
    b.ne     .L_a3c
    mov      w11, #0xffc0
    mov      w12, #0xffc0
    movk     w11, #0x7e, lsl #16
    movk     w12, #0x7e, lsl #16
.L_a68:
    add      x12, x12, #0x40
    dc       civac, x12
    add      x13, x11, #2, lsl #12
    cmp      x12, x13
    b.lo     .L_a68
    dsb      sy
    adrp     x12, l4_page_block
    mov      w13, #2
    ic       ialluis
    dsb      ish
    isb
    mov      x11, xzr
    str      w13, [x12, #0xf08]
    mov      w12, #0x703
    mov      w13, #1
    adrp     x14, l4_page_block
.L_aa8:
    add      x15, x10, x11, lsl #5
    ldp      x17, x16, [x15, #8]
    mrs      x18, daif
    msr      daifset, #0xf
    and      x0, x16, #0xffffffffffffffc0
    mov      x1, x16
    orr      x17, x17, x12
    str      xzr, [x1], #8
    cmp      x0, x1
    b.hs     .L_b10
    mov      x2, x0
.L_ad4:
    dc       civac, x2
    add      x2, x2, #0x40
    cmp      x2, x1
    b.lo     .L_ad4
    dsb      sy
    dsb      ishst
    tlbi     vmalle1is
    dsb      ish
    isb
    str      x17, [x16]
.L_afc:
    dc       civac, x0
    add      x0, x0, #0x40
    cmp      x0, x1
    b.lo     .L_afc
    b        .L_b28
.L_b10:
    dsb      sy
    dsb      ishst
    tlbi     vmalle1is
    dsb      ish
    isb
    str      x17, [x16]
.L_b28:
    dsb      sy
    dsb      ishst
    tlbi     vmalle1is
    dsb      ish
    isb
    msr      daif, x18
    lsl      w18, w13, w11
    ldr      w0, [x14, #0xf14]
    orr      w18, w0, w18
    str      w18, [x14, #0xf14]
    ldr      x16, [x16]
    cmp      x16, x17
    b.ne     .L_e4c
    lsl      x17, x11, #5
    mov      w18, #0x9dc5
    mov      x16, xzr
    movk     w18, #0x811c, lsl #16
    ldr      x17, [x10, x17]
.L_b70:
    ldr      w0, [x17, x16]
    add      x16, x16, #4
    cmp      x16, #1, lsl #12
    eor      w18, w0, w18
    mul      w18, w18, w9
    b.ne     .L_b70
    ldr      w15, [x15, #0x1c]
    cmp      w18, w15
    b.ne     .L_e4c
    add      x11, x11, #1
    cmp      x11, #0xf
    b.ne     .L_aa8
    adrp     x9, l4_page_block
    add      x9, x9, #0xf08
    ic       ialluis
    dsb      ish
    isb
    mov      w10, #4
    str      w10, [x9], #0x20
    cmp      x8, x9
    b.hs     .L_bdc
    adrp     x9, l4_page_block
    add      x9, x9, #0xf28
.L_bcc:
    dc       civac, x8
    add      x8, x8, #0x40
    cmp      x8, x9
    b.lo     .L_bcc
.L_bdc:
    dsb      sy
    mov      w0, wzr
    b        .L_c70
.L_be8:
    mov      w9, #2
    and      x8, x19, #0xffffffffffffffc0
    add      x10, x19, #0x28
    str      w9, [x19, #0xc]
    mov      w9, #2
    cmp      x8, x10
    movk     w9, #0x8000, lsl #16
    str      w9, [x19, #8]
    b.hs     .L_c24
    adrp     x9, l4_page_block
    add      x9, x9, #0xf28
.L_c14:
    dc       civac, x8
    add      x8, x8, #0x40
    cmp      x8, x9
    b.lo     .L_c14
.L_c24:
    dsb      sy
    mov      w0, #2
    b        .L_c70
.L_c30:
    mov      w9, #3
    and      x8, x19, #0xffffffffffffffc0
    add      x10, x19, #0x28
    str      w9, [x19, #0xc]
    mov      w9, #-0x7ffffffd
    cmp      x8, x10
    str      w9, [x19, #8]
    b.hs     .L_c68
    adrp     x9, l4_page_block
    add      x9, x9, #0xf28
.L_c58:
    dc       civac, x8
    add      x8, x8, #0x40
    cmp      x8, x9
    b.lo     .L_c58
.L_c68:
    dsb      sy
    mov      w0, #3
.L_c70:
    ldp      x30, x19, [sp], #0x10
    ret
.L_c78:
    mov      w10, #2
    mov      w9, #4
    and      x8, x19, #0xffffffffffffffc0
    movk     w10, #0x8000, lsl #16
    add      x11, x19, #0x28
    str      w9, [x19, #0xc]
    add      w9, w10, #2
    cmp      x8, x11
    str      w9, [x19, #8]
    b.hs     .L_cb8
    adrp     x9, l4_page_block
    add      x9, x9, #0xf28
.L_ca8:
    dc       civac, x8
    add      x8, x8, #0x40
    cmp      x8, x9
    b.lo     .L_ca8
.L_cb8:
    dsb      sy
    mov      w0, #4
    b        .L_c70
.L_cc4:
    mov      w10, #2
    mov      w9, #5
    and      x8, x19, #0xffffffffffffffc0
    movk     w10, #0x8000, lsl #16
    add      x11, x19, #0x28
    str      w9, [x19, #0xc]
    add      w9, w10, #3
    cmp      x8, x11
    str      w9, [x19, #8]
    b.hs     .L_d04
    adrp     x9, l4_page_block
    add      x9, x9, #0xf28
.L_cf4:
    dc       civac, x8
    add      x8, x8, #0x40
    cmp      x8, x9
    b.lo     .L_cf4
.L_d04:
    dsb      sy
    mov      w0, #5
    b        .L_c70
.L_d10:
    mov      w10, #2
    mov      w9, #6
    and      x8, x19, #0xffffffffffffffc0
    movk     w10, #0x8000, lsl #16
    add      x11, x19, #0x28
    str      w9, [x19, #0xc]
    orr      w9, w10, #4
    cmp      x8, x11
    str      w9, [x19, #8]
    b.hs     .L_d50
    adrp     x9, l4_page_block
    add      x9, x9, #0xf28
.L_d40:
    dc       civac, x8
    add      x8, x8, #0x40
    cmp      x8, x9
    b.lo     .L_d40
.L_d50:
    dsb      sy
    mov      w0, #6
    b        .L_c70
.L_d5c:
    adrp     x9, l4_page_block
    add      x9, x9, #0xf08
    mov      w11, #7
    add      x10, x9, #0x20
    str      w11, [x9, #4]
    mov      w11, #-0x7ffffff9
    cmp      x8, x10
    str      w11, [x9]
    b.hs     .L_da0
    adrp     x9, l4_page_block
    add      x9, x9, #0xf28
.L_d88:
    dc       civac, x8
    add      x8, x8, #0x40
    cmp      x8, x9
    b.lo     .L_d88
    dsb      sy
    b        .L_da4
.L_da0:
    dsb      sy
.L_da4:
    mov      w0, #7
    b        .L_c70
.L_dac:
    adrp     x9, l4_page_block
    add      x9, x9, #0xf08
    mov      w12, #2
    add      x10, x9, #0x20
    mov      w11, #8
    movk     w12, #0x8000, lsl #16
    str      w11, [x9, #4]
    add      w11, w12, #6
    cmp      x8, x10
    str      w11, [x9]
    b.hs     .L_df0
    adrp     x9, l4_page_block
    add      x9, x9, #0xf28
.L_de0:
    dc       civac, x8
    add      x8, x8, #0x40
    cmp      x8, x9
    b.lo     .L_de0
.L_df0:
    dsb      sy
    mov      w0, #8
    b        .L_c70
.L_dfc:
    adrp     x9, l4_page_block
    add      x9, x9, #0xf08
    mov      w12, #2
    add      x10, x9, #0x20
    mov      w11, #9
    movk     w12, #0x8000, lsl #16
    str      w11, [x9, #4]
    add      w11, w12, #7
    cmp      x8, x10
    str      w11, [x9]
    b.hs     .L_e40
    adrp     x9, l4_page_block
    add      x9, x9, #0xf28
.L_e30:
    dc       civac, x8
    add      x8, x8, #0x40
    cmp      x8, x9
    b.lo     .L_e30
.L_e40:
    dsb      sy
    mov      w0, #9
    b        .L_c70
.L_e4c:
    adrp     x9, l4_page_block
    add      x9, x9, #0xf08
    mov      w12, #2
    add      x10, x9, #0x20
    mov      w11, #0xa
    movk     w12, #0x8000, lsl #16
    str      w11, [x9, #4]
    orr      w11, w12, #8
    cmp      x8, x10
    str      w11, [x9]
    b.hs     .L_e90
    adrp     x9, l4_page_block
    add      x9, x9, #0xf28
.L_e80:
    dc       civac, x8
    add      x8, x8, #0x40
    cmp      x8, x9
    b.lo     .L_e80
.L_e90:
    dsb      sy
    mov      w0, #0xa
    b        .L_c70
    .org 0xea0
l4_prime_pages:
    .quad 0xe0d94000, 0x7f2000, 0x7c5ca0
    .word 0x613c00db, 0xd9f883e5
    .quad 0xe0d9e000, 0x7f3000, 0x7c5cf0
    .word 0x81f95359, 0xdb1f99ac
    .quad 0xe0da3000, 0x7f4000, 0x7c5d18
    .word 0xf337960d, 0x0c41b95b
    .quad 0xe0da4000, 0x7f5000, 0x7c5d20
    .word 0x2c66ec36, 0xbb99ab48
    .quad 0xe1922000, 0x7f6000, 0x7c2910
    .word 0x4b8a4d8d, 0x88a08e35
    .quad 0xe1923000, 0x7f7000, 0x7c2918
    .word 0xb078bc7a, 0x1b322f42
    .quad 0xe1925000, 0x7f8000, 0x7c2928
    .word 0xd3ca8ce8, 0xa4eca530
    .quad 0xe1927000, 0x7f9000, 0x7c2938
    .word 0x7236b458, 0x08ef4ad0
    .quad 0xe192a000, 0x7fa000, 0x7c2950
    .word 0x2ba9e643, 0xee0fee1b
    .quad 0xe192b000, 0x7fb000, 0x7c2958
    .word 0xb62dfc9c, 0xb79e9fc4
    .quad 0xe192c000, 0x7fc000, 0x7c2960
    .word 0x46de6d1f, 0xe268d127
l4_page_block:
    .quad 0xe192d000, 0x7fd000, 0x7c2968
    .word 0x40e54718, 0xaa8c9540
    .quad 0xe1933000, 0x7fe000, 0x7c2998
    .word 0xa26bdcec, 0x27b90314
    .quad 0xe1936000, 0x7ff000, 0x7c29b0
    .word 0xe490b750, 0x2c39d788
    .quad 0xe0dc3000, 0x7cc000, 0x7c5e18
    .word 0x152c0653, 0x23a14f80
l4_prime_edits:
    .quad 0xe1922238
    .word 0x00000000, 0x00002120
    .quad 0xe192223c
    .word 0x00000000, 0x00000b08
    .quad 0xe1923e40
    .word 0x00000000, 0x00002120
    .quad 0xe1923e44
    .word 0x00000000, 0x00000b08
    .quad 0xe1925428
    .word 0x00000000, 0x00002120
    .quad 0xe192542c
    .word 0x00000000, 0x00000b08
    .quad 0xe19277f0
    .word 0x00000000, 0x00002120
    .quad 0xe19277f4
    .word 0x00000000, 0x00000b08
    .quad 0xe192a0e8
    .word 0x00000000, 0x00002120
    .quad 0xe192a0ec
    .word 0x00000000, 0x00000b08
    .quad 0xe192b380
    .word 0x00000000, 0x00002120
    .quad 0xe192b384
    .word 0x00000000, 0x00000b08
    .quad 0xe192d960
    .word 0x00000000, 0x00002120
    .quad 0xe192d964
    .word 0x00000000, 0x00000b08
    .quad 0xe1933818
    .word 0x00000000, 0x00002120
    .quad 0xe193381c
    .word 0x00000000, 0x00000b08
    .quad 0xe1936d70
    .word 0x00000000, 0x00002120
    .quad 0xe1936d74
    .word 0x00000000, 0x00000b08
    .quad 0xe192cd48
    .word 0xffffffff, 0x0000000f
    .quad 0xe192cd4c
    .word 0xffffffff, 0x0b070050
    .quad 0xe192cd50
    .word 0xffffffff, 0x00ff0080
    .quad 0xe192cd54
    .word 0xffffffff, 0x211f0100
    .quad 0xe192cd58
    .word 0xffffffff, 0x00001004
    .quad 0xe0dc3988
    .incbin "l4-native-guards.bin", 0x0, 4
    .word 0x7200001f
    .quad 0xe0dc398c
    .incbin "l4-native-guards.bin", 0x4, 4
    .word 0x540001e1
    .quad 0xe0dc39a0
    .incbin "l4-native-guards.bin", 0x8, 4
    .word 0xd503201f
    .quad 0xe0dc39a4
    .incbin "l4-native-guards.bin", 0xc, 4
    .word 0xd503201f
    .quad 0xe0d94298
    .incbin "l4-native-guards.bin", 0x10, 4
    .word 0xa9bf47f0
    .quad 0xe0d9429c
    .incbin "l4-native-guards.bin", 0x14, 4
    .word 0x58000070
    .quad 0xe0d942a0
    .incbin "l4-native-guards.bin", 0x18, 4
    .word 0xd61f0200
    .quad 0xe0d942a4
    .incbin "l4-native-guards.bin", 0x1c, 4
    .word 0xd503201f
    .quad 0xe0d942a8
    .incbin "l4-native-guards.bin", 0x20, 4
    .word 0x007f0000
    .quad 0xe0d942ac
    .incbin "l4-native-guards.bin", 0x24, 4
    .word 0x00000000
    .quad 0xe0d943d0
    .incbin "l4-native-guards.bin", 0x28, 4
    .word 0xa9bf47f0
    .quad 0xe0d943d4
    .incbin "l4-native-guards.bin", 0x2c, 4
    .word 0x58000070
    .quad 0xe0d943d8
    .incbin "l4-native-guards.bin", 0x30, 4
    .word 0xd61f0200
    .quad 0xe0d943dc
    .incbin "l4-native-guards.bin", 0x34, 4
    .word 0xd503201f
    .quad 0xe0d943e0
    .incbin "l4-native-guards.bin", 0x38, 4
    .word 0x007f00a0
    .quad 0xe0d943e4
    .incbin "l4-native-guards.bin", 0x3c, 4
    .word 0x00000000
    .quad 0xe0da339c
    .incbin "l4-native-guards.bin", 0x40, 4
    .word 0xa9bf47f0
    .quad 0xe0da33a0
    .incbin "l4-native-guards.bin", 0x44, 4
    .word 0x58000070
    .quad 0xe0da33a4
    .incbin "l4-native-guards.bin", 0x48, 4
    .word 0xd61f0200
    .quad 0xe0da33a8
    .incbin "l4-native-guards.bin", 0x4c, 4
    .word 0xd503201f
    .quad 0xe0da33ac
    .incbin "l4-native-guards.bin", 0x50, 4
    .word 0x007f012c
    .quad 0xe0da33b0
    .incbin "l4-native-guards.bin", 0x54, 4
    .word 0x00000000
    .quad 0xe0da3fd8
    .incbin "l4-native-guards.bin", 0x58, 4
    .word 0xa9bf47f0
    .quad 0xe0da3fdc
    .incbin "l4-native-guards.bin", 0x5c, 4
    .word 0x58000070
    .quad 0xe0da3fe0
    .incbin "l4-native-guards.bin", 0x60, 4
    .word 0xd61f0200
    .quad 0xe0da3fe4
    .incbin "l4-native-guards.bin", 0x64, 4
    .word 0xd503201f
    .quad 0xe0da3fe8
    .incbin "l4-native-guards.bin", 0x68, 4
    .word 0x007f01d0
    .quad 0xe0da3fec
    .incbin "l4-native-guards.bin", 0x6c, 4
    .word 0x00000000
    .quad 0xe0da4410
    .incbin "l4-native-guards.bin", 0x70, 4
    .word 0xa9bf47f0
    .quad 0xe0da4414
    .incbin "l4-native-guards.bin", 0x74, 4
    .word 0x58000070
    .quad 0xe0da4418
    .incbin "l4-native-guards.bin", 0x78, 4
    .word 0xd61f0200
    .quad 0xe0da441c
    .incbin "l4-native-guards.bin", 0x7c, 4
    .word 0xd503201f
    .quad 0xe0da4420
    .incbin "l4-native-guards.bin", 0x80, 4
    .word 0x007f026c
    .quad 0xe0da4424
    .incbin "l4-native-guards.bin", 0x84, 4
    .word 0x00000000
    .quad 0xe0d9e874
    .incbin "l4-native-guards.bin", 0x88, 4
    .word 0xa9bf47f0
    .quad 0xe0d9e878
    .incbin "l4-native-guards.bin", 0x8c, 4
    .word 0x58000070
    .quad 0xe0d9e87c
    .incbin "l4-native-guards.bin", 0x90, 4
    .word 0xd61f0200
    .quad 0xe0d9e880
    .incbin "l4-native-guards.bin", 0x94, 4
    .word 0xd503201f
    .quad 0xe0d9e884
    .incbin "l4-native-guards.bin", 0x98, 4
    .word 0x007f0320
    .quad 0xe0d9e888
    .incbin "l4-native-guards.bin", 0x9c, 4
    .word 0x00000000
l4_profile_words:
    .word 0xd24c2158, 0x00000847
    .word 0xd24c215c, 0x00000b07
    .word 0xd24c2160, 0x0000109f
    .word 0xd24c2164, 0x00000587
    .word 0xd24c2168, 0x0000084f
    .word 0xd24c216c, 0x00000b0f
    .word 0xd24c22b0, 0x000010a0
    .word 0xd24c22b4, 0x00000b10
    .word 0xd24c2358, 0x02140000
    .word 0xd24c235c, 0x00000000
    .word 0xd24c25d4, 0x0000213f
    .word 0xd24c25d8, 0x0b0f213f
    .word 0xd24c25dc, 0x00000000
    .word 0xd24c25e0, 0x0000213f
    .word 0xd24c25e4, 0x00000000
    .word 0xd24c25e8, 0x0b0f213f
    .word 0xd24c26a0, 0x0b0f213f
    .word 0xd24c26a4, 0x0b0f213f
    .word 0xd24c26a8, 0x00000000
    .word 0xd24c26ac, 0x0b0f213f
    .word 0xd24c26b0, 0x00000000
    .word 0xd24c26b4, 0x0b0f213f
    .word 0xd24c2720, 0x00000000
    .word 0xd24c2ad4, 0x00000427
    .word 0xd24c2b18, 0x21ff0b55
    .word 0xd24c2b1c, 0x21ff21ff
    .word 0xd24c2b20, 0x000021ff
    .word 0xd24c2b24, 0x16a90b55
    .word 0xd24c2b28, 0x22002200
    .word 0xd24c2b2c, 0x00002200
    .word 0xd24c2b50, 0x00000000
    .word 0xd24c2b54, 0x004f211f
    .word 0xd24c2b58, 0x00500000
    .word 0xd24c2b5c, 0x0b07211f
    .word 0xd24c2b60, 0x0b070000
    .word 0xd24c2c48, 0x0b07211f
    .word 0xffffffff, 0xffffffff
    .org 0x1f00
// Retained initialization state. All fifteen guarded mappings published.
l4_publication_status:
    .word 0x53314c34, 0x53314c01, 4, 0
    .word 0x7fff, 0x7fff, 74, 0
    .quad 0x7d0000
    .org 0x2000
