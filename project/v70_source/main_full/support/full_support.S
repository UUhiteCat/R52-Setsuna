/* V7.0 Full OG support: recovered editable AArch64 source.
 * Original C for this exact Full bank was not preserved; reconstruction
 * uses mnemonic instructions, named ABI entries and declared data tables.
 * No captured machine state and no original firmware image is included.
 * Layout is the established V7.0 ABI, BASE = 0x7c0000. */
.section .text.full_support,"ax"
.balign 4

.org 0x10000

.global full_enabled
.type full_enabled, %function
full_enabled:
    adrp x8, L_007d5000
    mov w9, #0x5850
    ldr w8, [x8]
    movk w9, #0x334d, lsl #16
    cmp w8, w9
    b.ne L_007d0044
    adrp x8, L_007d5000
    mov w9, #0x3202
    ldr w8, [x8, #4]
    movk w9, #0x5058, lsl #16
    cmp w8, w9
    b.ne L_007d0044
    adrp x8, L_007d5000
    ldr w8, [x8, #8]
    cmp w8, #4
    cset w0, eq
    ret
L_007d0044:
    mov w0, wzr
    ret

.global full_proxy_install
.type full_proxy_install, %function
full_proxy_install:
    sub sp, sp, #0x80
    mov w8, #0x1a4
    stp x20, x19, [sp, #0x70]
    mov w19, #0x3202
    mov w20, #0x5850
    movk w8, #0x7c, lsl #16
    stp x29, x30, [sp, #0x20]
    stp x28, x27, [sp, #0x30]
    add x29, sp, #0x20
    movk w19, #0x5058, lsl #16
    stp x26, x25, [sp, #0x40]
    movk w20, #0x334d, lsl #16
    stp x24, x23, [sp, #0x50]
    stp x22, x21, [sp, #0x60]
    blr x8
    nop
    adr x21, L_007d5000
    mov w9, #1
    adrp x10, L_007d4000
    add x10, x10, #8
    str w20, [x21]
    str w19, [x21, #4]
    mov x8, xzr
    str w9, [x21, #8]
    ldp w11, w9, [x10]
    str w11, [x21, #0x28]
    str w9, [x21, #0x2c]
    nop
    adr x9, L_007d4000
    stur wzr, [x29, #-4]
L_007d00c4:
    add x10, x9, x8
    add x8, x8, #1
    ldrb w10, [x10, #0x10]
    ldur w11, [x29, #-4]
    cmp x8, #0x20
    orr w10, w11, w10
    stur w10, [x29, #-4]
    b.ne L_007d00c4
    stur wzr, [x29, #-8]
    adrp x8, L_007d4000
    ldr w8, [x8]
    cmp w8, w20
    b.eq L_007d0100
    mov w8, #1
    stur w8, [x29, #-8]
L_007d0100:
    adrp x8, L_007d4000
    ldr w8, [x8, #4]
    cmp w8, w19
    b.eq L_007d0118
    mov w8, #1
    stur w8, [x29, #-8]
L_007d0118:
    adrp x8, L_007d4000
    ldr w8, [x8, #8]
    cmp w8, #0x800
    b.eq L_007d0130
    mov w8, #1
    stur w8, [x29, #-8]
L_007d0130:
    adrp x8, L_007d4000
    ldr w8, [x8, #0xc]
    cmp w8, #0x550
    b.eq L_007d0148
    mov w8, #1
    stur w8, [x29, #-8]
L_007d0148:
    ldur w8, [x29, #-8]
    cbz w8, L_007d0158
L_007d0150:
    mov w8, #1
    b L_007d0164
L_007d0158:
    ldur w8, [x29, #-4]
    cbz w8, L_007d0150
    mov w8, wzr
L_007d0164:
    mov w9, #0x4000
    mov w11, #0x4152
    movk w9, #0x7c, lsl #16
    movk w11, #0x474f, lsl #16
    ldr w10, [x9]
    cmp w10, w11
    b.ne L_007d018c
    ldr w9, [x9, #8]
    cmp w9, #4
    b.eq L_007d0190
L_007d018c:
    orr w8, w8, #2
L_007d0190:
    mov w9, #0x7830
    mov w11, #0x7003
    movk w9, #0xdffc, lsl #16
    movk w11, #0xdffc, lsl #16
    ldr x10, [x9, #0x9e8]
    cmp x10, x11
    b.ne L_007d01d0
    ldr x11, [x9]
    mov w10, #0x5003
    movk w10, #0x7c, lsl #16
    cmp x11, x10
    b.ne L_007d01d0
    ldr x9, [x9, #0x28]
    add x10, x10, #5, lsl #12
    cmp x9, x10
    b.eq L_007d01d4
L_007d01d0:
    orr w8, w8, #4
L_007d01d4:
    mov x9, xzr
    nop
    adr x22, L_007d0d98
L_007d01e0:
    add x10, x22, x9
    orr w12, w8, #8
    add x9, x9, #0x28
    ldp x11, x10, [x10, #0x10]
    ldr x11, [x11]
    cmp x11, x10
    csel w8, w8, w12, eq
    cmp x9, #0xf0
    b.ne L_007d01e0
    cbz w8, L_007d0244
    and x9, x21, #0xffffffffffffffc0
    add x10, x21, #0x48
    str w8, [x21, #0xc]
    mov w8, #2
    cmp x9, x10
    str w8, [x21, #8]
    b.hs L_007d023c
    adrp x8, L_007d5000
    add x8, x8, #0x48
L_007d022c:
    dc civac, x9
    add x9, x9, #0x40
    cmp x9, x8
    b.lo L_007d022c
L_007d023c:
    dsb sy
    b L_007d0840
L_007d0244:
    mov w8, #0xc07c
    mov w14, #0xe3e1
    mov w13, #0xc07c
    movk w8, #0xe0c8, lsl #16
    movk w14, #0x9100, lsl #16
    movk w13, #0xe0c8, lsl #16
    ldr w8, [x8]
    cmp w8, w14
    b.ne L_007d02f8
    add x9, x13, #4
    mov w8, #1
    adrp x10, full_enabled
    add x10, x10, #0xe88
L_007d0278:
    cmp x8, #6
    b.eq L_007d02a0
    ldr w11, [x9], #4
    ldr w12, [x10, x8, lsl #2]
    add x8, x8, #1
    cmp w11, w12
    b.eq L_007d0278
    sub x8, x8, #2
    cmp x8, #5
    b.lo L_007d02f8
L_007d02a0:
    ldr w8, [x13, #0xfc]
    add w9, w14, #4, lsl #12
    cmp w8, w9
    b.ne L_007d02f8
    add x9, x13, #0x100
    mov w8, #1
    adrp x10, full_enabled
    add x10, x10, #0xea0
L_007d02c0:
    cmp x8, #6
    b.eq L_007d02e8
    ldr w11, [x9], #4
    ldr w12, [x10, x8, lsl #2]
    add x8, x8, #1
    cmp w11, w12
    b.eq L_007d02c0
    sub x8, x8, #2
    cmp x8, #5
    b.lo L_007d02f8
L_007d02e8:
    mov w0, wzr
    bl full_proxy_new_pages_match
    mov w19, wzr
    cbnz w0, L_007d02fc
L_007d02f8:
    mov w19, #0x10
L_007d02fc:
    mov w0, wzr
    mov x1, xzr
    bl full_proxy_capacities_match
    orr w8, w19, #0x20
    cmp w0, #0
    csel w9, w8, w19, eq
    cbz w9, L_007d0354
    and x8, x21, #0xffffffffffffffc0
    add x10, x21, #0x48
    str w9, [x21, #0xc]
    mov w9, #2
    cmp x8, x10
    str w9, [x21, #8]
    b.hs L_007d034c
    adrp x9, L_007d5000
    add x9, x9, #0x48
L_007d033c:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo L_007d033c
L_007d034c:
    dsb sy
    b L_007d0840
L_007d0354:
    mov x8, xzr
    mov w9, #0x28
L_007d035c:
    madd x11, x8, x9, x22
    mov x12, xzr
    ldp x10, x11, [x11]
L_007d0368:
    ldr x13, [x10, x12]
    str x13, [x11, x12]
    add x12, x12, #8
    cmp x12, #1, lsl #12
    b.ne L_007d0368
    add x8, x8, #1
    cmp x8, #6
    b.ne L_007d035c
    mov w8, #0xd703
    mov w9, #0xbfc0
    mov w10, #0x703
    mov w11, #0x703
    movk w8, #0x7d, lsl #16
    mov w14, #1
    movk w9, #0x7d, lsl #16
    movk w10, #0xe060, lsl #16
    movk w11, #0xe140, lsl #16
L_007d03ac:
    tst w14, #1
    add x15, x9, #0x40
    add x16, x8, #0x8fd
    mov x13, xzr
    mov w12, w14
    csel x14, x11, x10, ne
    csel x15, x15, x16, ne
L_007d03c8:
    str x14, [x15, x13]
    add x13, x13, #8
    add x14, x14, #1, lsl #12
    cmp x13, #1, lsl #12
    b.ne L_007d03c8
    mov w14, wzr
    tbnz w12, #0, L_007d03ac
    mov w11, #0xf380
    mov w10, #0xe188
    mov x12, xzr
    movk w11, #0x7d, lsl #16
    movk w10, #0x7d, lsl #16
    str x8, [x9, #0x8d8]
    add x13, x11, #0x383
    adrp x14, full_enabled
    add x14, x14, #0xeb8
    str x13, [x10]
    mov w13, #0x18
L_007d0410:
    madd x16, x12, x13, x14
    mov x15, xzr
    ldr x18, [x16], #0xc
    and x17, x18, #0xfffffffffffff000
    and x18, x18, #0xfff
L_007d0424:
    ldr x0, [x22, x15]
    cmp x17, x0
    b.ne L_007d0440
    add x0, x22, x15
    ldr w1, [x16]
    ldr x0, [x0, #8]
    str w1, [x0, x18]
L_007d0440:
    add x15, x15, #0x28
    cmp x15, #0x78
    b.ne L_007d0424
    add x12, x12, #1
    cmp x12, #0xd
    b.ne L_007d0410
    mov w13, #0x807c
    mov x12, xzr
    nop
    adr x25, L_007d1250
    nop
    adr x26, L_007d1268
    movk w13, #0x7d, lsl #16
    nop
    adr x27, L_007d209c
L_007d047c:
    ldr w14, [x25, x12]
    add x15, x13, x12
    str w14, [x15]
    ldr w14, [x26, x12]
    str w14, [x15, #0xfc]
    add x15, x8, x12
    ldr w14, [x27, x12]
    add x12, x12, #4
    add x15, x15, #0x3f5
    cmp x12, #0x18
    str w14, [x15]
    b.ne L_007d047c
    mov x12, xzr
    adrp x13, L_007d1000
    add x13, x13, #8
    mov w14, #0xc0
L_007d04bc:
    madd x15, x12, x14, x11
    ldr x16, [x13, x12, lsl #3]
    mov x17, xzr
L_007d04c8:
    ldr w18, [x16, x17]
    str w18, [x15, x17]
    add x17, x17, #4
    cmp x17, #0x18
    b.ne L_007d04c8
    add x12, x12, #1
    cmp x12, #3
    b.ne L_007d04bc
    mov x11, xzr
    mov w12, #0x28
L_007d04f0:
    madd x13, x11, x12, x22
    ldr x14, [x13, #8]
    and x13, x14, #0xffffffffffffffc0
    add x14, x14, #1, lsl #12
L_007d0500:
    cmp x13, x14
    b.hs L_007d0514
    dc civac, x13
    add x13, x13, #0x40
    b L_007d0500
L_007d0514:
    dsb sy
    add x11, x11, #1
    cmp x11, #6
    b.ne L_007d04f0
    mov w11, #0xbfc0
    movk w11, #0x7d, lsl #16
L_007d052c:
    add x11, x11, #0x40
    dc civac, x11
    add x12, x9, #1, lsl #12
    cmp x11, x12
    b.lo L_007d052c
    dsb sy
    add x8, x8, #0x8bd
L_007d0548:
    add x8, x8, #0x40
    dc civac, x8
    add x9, x10, #0xe38
    cmp x8, x9
    b.lo L_007d0548
    adrp x10, L_007d2000
    adrp x11, L_007d1000
    dsb sy
    ldr w10, [x10, #0x9c]
    adrp x12, L_007d1000
    mov x28, xzr
    mov x24, xzr
    adrp x8, L_007d5000
    mov w9, #3
    stur w10, [x29, #-0xc]
    ldr w10, [x11, #0x250]
    str w10, [sp, #0x10]
    ldr w10, [x12, #0x268]
    str w10, [sp, #0xc]
    str w9, [x8, #8]
L_007d0598:
    mov w8, #0x28
    madd x23, x24, x8, x22
    ldr x20, [x23, #0x10]
    ldr x19, [x23, #0x20]
    mov x0, x20
    mov x1, x19
    bl full_proxy_publish
    ldr x8, [x20]
    cmp x24, #2
    b.hi L_007d05dc
    cmp x8, x19
    b.ne L_007d0700
    ldr x1, [x23]
    mov w0, #1
    bl full_proxy_capacities_match
    cbnz w0, L_007d06e8
    b L_007d0700
L_007d05dc:
    cmp w24, #4
    b.eq L_007d0640
    cmp w24, #3
    b.ne L_007d0658
    mov w10, #0x3af8
    cmp x8, x19
    movk w10, #0xe151, lsl #16
    b.ne L_007d0700
    ldr w8, [x10]
    ldur w9, [x29, #-0xc]
    cmp w8, w9
    b.ne L_007d0700
    add x8, x10, #4
    mov w9, #1
L_007d0614:
    cmp x9, #6
    b.eq L_007d06e8
    ldr w10, [x8], #4
    ldr w11, [x27, x9, lsl #2]
    add x9, x9, #1
    cmp w10, w11
    b.eq L_007d0614
    sub x8, x9, #2
    cmp x8, #4
    b.hi L_007d06e8
    b L_007d0700
L_007d0640:
    cmp x8, x19
    b.ne L_007d0700
    mov w0, #1
    bl full_proxy_new_pages_match
    cbnz w0, L_007d06e8
    b L_007d0700
L_007d0658:
    cmp x8, x19
    b.ne L_007d0700
    mov w12, #0xc07c
    movk w12, #0xe0c8, lsl #16
    ldr w8, [x12]
    ldr w9, [sp, #0x10]
    cmp w8, w9
    b.ne L_007d0700
    add x8, x12, #4
    mov w9, #1
L_007d0680:
    cmp x9, #6
    b.eq L_007d06a8
    ldr w10, [x8], #4
    ldr w11, [x25, x9, lsl #2]
    add x9, x9, #1
    cmp w10, w11
    b.eq L_007d0680
    sub x8, x9, #2
    cmp x8, #5
    b.lo L_007d0700
L_007d06a8:
    ldr w8, [x12, #0xfc]
    ldr w9, [sp, #0xc]
    cmp w8, w9
    b.ne L_007d0700
    add x8, x12, #0x100
    mov w9, #1
L_007d06c0:
    cmp x9, #6
    b.eq L_007d06e8
    ldr w10, [x8], #4
    ldr w11, [x26, x9, lsl #2]
    add x9, x9, #1
    cmp w10, w11
    b.eq L_007d06c0
    sub x8, x9, #2
    cmp x8, #5
    b.lo L_007d0700
L_007d06e8:
    add x24, x24, #1
    add x28, x28, #0x28
    cmp x24, #6
    b.ne L_007d0598
    mov w8, #4
    b L_007d0804
L_007d0700:
    add x8, x22, x28
    ldp x0, x1, [x8, #0x10]
    bl full_proxy_publish
    sub x28, x28, #0x28
    cmn x28, #0x28
    b.ne L_007d0700
    mov w0, wzr
    mov x1, xzr
    bl full_proxy_capacities_match
    cbz w0, L_007d07d4
    mov w13, #0xc07c
    mov w14, #0xe3e1
    movk w13, #0xe0c8, lsl #16
    movk w14, #0x9100, lsl #16
    ldr w8, [x13]
    cmp w8, w14
    b.ne L_007d07d0
    add x9, x13, #4
    mov w8, #1
    adrp x10, full_enabled
    add x10, x10, #0xe88
L_007d0754:
    cmp x8, #6
    b.eq L_007d077c
    ldr w11, [x9], #4
    ldr w12, [x10, x8, lsl #2]
    add x8, x8, #1
    cmp w11, w12
    b.eq L_007d0754
    sub x8, x8, #2
    cmp x8, #5
    b.lo L_007d07d0
L_007d077c:
    ldr w8, [x13, #0xfc]
    add w9, w14, #4, lsl #12
    cmp w8, w9
    b.ne L_007d07d0
    add x9, x13, #0x100
    mov w8, #1
    adrp x10, full_enabled
    add x10, x10, #0xea0
L_007d079c:
    cmp x8, #6
    b.eq L_007d07c4
    ldr w11, [x9], #4
    ldr w12, [x10, x8, lsl #2]
    add x8, x8, #1
    cmp w11, w12
    b.eq L_007d079c
    sub x8, x8, #2
    cmp x8, #5
    b.lo L_007d07d0
L_007d07c4:
    mov w0, wzr
    bl full_proxy_new_pages_match
    b L_007d07d4
L_007d07d0:
    mov w0, wzr
L_007d07d4:
    mov x8, xzr
L_007d07d8:
    add x9, x22, x8
    add x8, x8, #0x28
    ldp x10, x9, [x9, #0x10]
    ldr x10, [x10]
    cmp x10, x9
    csel w0, w0, wzr, eq
    cmp x8, #0xf0
    b.ne L_007d07d8
    cmp w0, #0
    mov w8, #5
    cinc w8, w8, eq
L_007d0804:
    str w8, [x21, #8]
    and x8, x21, #0xffffffffffffffc0
    add x9, x21, #0x48
    ic ialluis
    dsb ish
    isb
    cmp x8, x9
    b.hs L_007d083c
    adrp x9, L_007d5000
    add x9, x9, #0x48
L_007d082c:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo L_007d082c
L_007d083c:
    dsb sy
L_007d0840:
    ldp x20, x19, [sp, #0x70]
    ldp x22, x21, [sp, #0x60]
    ldp x24, x23, [sp, #0x50]
    ldp x26, x25, [sp, #0x40]
    ldp x28, x27, [sp, #0x30]
    ldp x29, x30, [sp, #0x20]
    add sp, sp, #0x80
    ret

.global full_proxy_new_pages_match
.type full_proxy_new_pages_match, %function
full_proxy_new_pages_match:
    mov w9, #0x3af8
    nop
    adr x8, L_007d209c
    cmp w0, #0
    adrp x10, full_enabled
    add x10, x10, #0xff0
    movk w9, #0xe151, lsl #16
    csel x8, x10, x8, eq
    ldr w10, [x9]
    ldr w11, [x8]
    cmp w10, w11
    b.ne L_007d0964
    add x10, x9, #4
    mov w9, #1
L_007d0898:
    cmp x9, #6
    b.eq L_007d08c0
    ldr w11, [x10], #4
    ldr w12, [x8, x9, lsl #2]
    add x9, x9, #1
    cmp w11, w12
    b.eq L_007d0898
    sub x8, x9, #2
    cmp x8, #5
    b.lo L_007d0964
L_007d08c0:
    mov w9, #0x1380
    mov x10, xzr
    mov w8, wzr
    movk w9, #0xe063, lsl #16
    adrp x11, L_007d1000
    add x11, x11, #0x20
    orr x12, x9, #4
    mov w13, #0x18
    adrp x14, L_007d1000
    add x14, x14, #8
L_007d08e8:
    cbz w0, L_007d08f4
    ldr x15, [x14, x10, lsl #3]
    b L_007d08f8
L_007d08f4:
    madd x15, x10, x13, x11
L_007d08f8:
    add x16, x10, x10, lsl #1
    lsl x16, x16, #6
    ldr w16, [x16, x9]
    ldr w17, [x15]
    cmp w16, w17
    b.ne L_007d095c
    mov x18, xzr
    add x15, x15, #4
    mov x16, x12
L_007d091c:
    mov x17, x18
    cmp x18, #5
    b.eq L_007d093c
    ldr w18, [x16], #4
    ldr w1, [x15, x17, lsl #2]
    cmp w18, w1
    add x18, x17, #1
    b.eq L_007d091c
L_007d093c:
    cmp x17, #4
    b.ls L_007d095c
    cmp x10, #1
    add x10, x10, #1
    add x12, x12, #0xc0
    cset w8, hi
    cmp x10, #3
    b.ne L_007d08e8
L_007d095c:
    and w0, w8, #1
    ret
L_007d0964:
    mov w0, wzr
    ret

.global full_proxy_capacities_match
.type full_proxy_capacities_match, %function
full_proxy_capacities_match:
    mov x10, xzr
    mov w8, wzr
    adrp x9, full_enabled
    add x9, x9, #0xec4
L_007d097c:
    ldur x11, [x9, #-0xc]
    cbz x1, L_007d0990
    and x12, x11, #0xfffffffffffff000
    cmp x12, x1
    b.ne L_007d09cc
L_007d0990:
    sub x12, x9, #4
    cmp w0, #0
    ldr w13, [x11]
    csel x12, x12, x9, eq
    ldr w12, [x12]
    cmp w13, w12
    b.ne L_007d09e4
    ldur w12, [x11, #-8]
    ldr w13, [x9, #4]
    cmp w12, w13
    b.ne L_007d09e4
    ldur w11, [x11, #-4]
    ldr w12, [x9, #8]
    cmp w11, w12
    b.ne L_007d09e4
L_007d09cc:
    cmp x10, #0xb
    add x10, x10, #1
    add x9, x9, #0x18
    cset w8, hi
    cmp x10, #0xd
    b.ne L_007d097c
L_007d09e4:
    and w0, w8, #1
    ret

.global full_proxy_publish
.type full_proxy_publish, %function
full_proxy_publish:
    mrs x8, daif
    msr daifset, #0xf
    mov x9, x0
    and x10, x0, #0xffffffffffffffc0
    str xzr, [x9], #8
    cmp x10, x9
    b.hs L_007d0a48
    mov x11, x10
L_007d0a0c:
    dc civac, x11
    add x11, x11, #0x40
    cmp x11, x9
    b.lo L_007d0a0c
    dsb sy
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    str x1, [x0]
L_007d0a34:
    dc civac, x10
    add x10, x10, #0x40
    cmp x10, x9
    b.lo L_007d0a34
    b L_007d0a60
L_007d0a48:
    dsb sy
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    str x1, [x0]
L_007d0a60:
    dsb sy
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    msr daif, x8
    ret

.global full_proxy_prepare_legacy
.type full_proxy_prepare_legacy, %function
full_proxy_prepare_legacy:
    adrp x8, L_007d5000
    add x8, x8, #8
    ldr w9, [x8, #8]
    add w9, w9, #1
    str w9, [x8, #8]
    ldr w8, [x8]
    cmp w8, #4
    b.ne L_007d0b20
    adrp x8, L_007d5000
    mov w9, #0x3202
    ldr w8, [x8, #4]
    movk w9, #0x5058, lsl #16
    cmp w8, w9
    b.ne L_007d0b20
    adrp x8, L_007d5000
    mov w9, #0x5850
    ldr w8, [x8]
    movk w9, #0x334d, lsl #16
    cmp w8, w9
    b.ne L_007d0b20
    sub sp, sp, #0x1a0
    tst x2, #0xf
    stp x29, x30, [sp, #0x140]
    add x29, sp, #0x140
    stp x28, x27, [sp, #0x150]
    stp x26, x25, [sp, #0x160]
    stp x24, x23, [sp, #0x170]
    stp x22, x21, [sp, #0x180]
    stp x20, x19, [sp, #0x190]
    b.eq L_007d0b30
L_007d0af4:
    adrp x8, L_007d5000
    mov w9, #0x15
L_007d0afc:
    str w9, [x8, #0x18]
L_007d0b00:
    ldp x20, x19, [sp, #0x190]
    ldp x22, x21, [sp, #0x180]
    ldp x24, x23, [sp, #0x170]
    ldp x26, x25, [sp, #0x160]
    ldp x28, x27, [sp, #0x150]
    ldp x29, x30, [sp, #0x140]
    add sp, sp, #0x1a0
    ret
L_007d0b20:
    adrp x8, L_007d5000
    mov w9, #0x14
    str w9, [x8, #0x18]
    ret
L_007d0b30:
    mov w21, w1
    mov x19, x0
    cmp w3, #0x48
    b.eq L_007d0b48
    cmp w3, #0x38
    b.ne L_007d0af4
L_007d0b48:
    add x8, x2, w3, uxtw
    cmp x8, x19
    b.ne L_007d0af4
    mov w25, #0xb43c
    movk w25, #0x2d, lsl #16
    ldr w8, [x25]
    ldr w9, [x25, #4]
    cmp w8, #9
    b.hi L_007d0d68
    cmp w9, #9
    b.hi L_007d0d68
    cmp w8, w9
    b.eq L_007d0d68
    mov w27, #0x6a30
    movk w27, #0xe141, lsl #16
    blr x27
    ldr w24, [x25]
    ldur x26, [x25, #0xc]
    cbz x0, L_007d0d68
    cmp w24, #9
    b.hi L_007d0d68
    mov w8, #0xcc
    mov x20, x0
    umaddl x8, w24, w8, x26
    cmp x8, x0
    b.ne L_007d0d68
    mov x8, xzr
    add x9, sp, #0x6c
L_007d0bb8:
    ldr w10, [x20, x8]
    str w10, [x9, x8]
    add x8, x8, #4
    cmp x8, #0xcc
    b.ne L_007d0bb8
    dmb sy
    adrp x9, L_007d5000
    ldr w8, [sp, #0xd0]
    cmp w8, #0x36
    str w8, [x9, #0x1c]
    b.ne L_007d0d74
    mov w28, #0xb280
    movk w28, #0xe0c8, lsl #16
    blr x28
    mov w8, #0x170
    mov w22, w0
    orr x8, x28, x8
    blr x8
    mov w23, w0
    orr x8, x28, #0x400
    mov w0, w21
    blr x8
    mov w21, w0
    blr x27
    dmb sy
    adrp x9, L_007d5000
    add x9, x9, #0x30
    ldr w8, [x25]
    cmp x0, x20
    str x20, [x9]
    str x0, [x9, #8]
    str w24, [x9, #0x10]
    str w8, [x9, #0x14]
    b.ne L_007d0d80
    cmp w8, w24
    b.ne L_007d0d80
    ldur x8, [x25, #0xc]
    cmp x8, x26
    b.ne L_007d0d80
    mov x8, xzr
    add x9, sp, #0x6c
L_007d0c5c:
    ldr w10, [x9, x8]
    ldr w11, [x20, x8]
    cmp w10, w11
    b.ne L_007d0d80
    add x8, x8, #4
    cmp x8, #0xcc
    b.ne L_007d0c5c
    dmb sy
    ldr w8, [x25]
    cmp w8, w24
    b.ne L_007d0d80
    ldur x8, [x25, #0xc]
    cmp x8, x26
    b.ne L_007d0d80
    lsl w8, w23, #4
    adrp x9, L_007d5000
    add x9, x9, #0x20
    str w21, [x9]
    orr w8, w8, w21, lsl #12
    orr w8, w8, w22
    str w8, [x9, #4]
    cbnz w21, L_007d0d8c
    cmp w23, #1
    b.ne L_007d0d8c
    cmp w22, #4
    b.ne L_007d0d8c
    mov w8, #0x474f
    mov w9, #1
    add x1, sp, #8
    movk w8, #0x5236, lsl #16
    mov x0, x19
    str w8, [sp, #8]
    mov w8, #0x14
    str w9, [sp, #0xc]
    str w9, [sp, #0x10]
    str w9, [sp, #0x14]
    str w9, [sp, #0x18]
    str w9, [sp, #0x1c]
    str w9, [sp, #0x20]
    str wzr, [sp, #0x24]
    str w8, [sp, #0x28]
    adrp x8, L_007d4000
    add x8, x8, #8
    ldp w9, w8, [x8]
    str wzr, [sp, #0x34]
    str w9, [sp, #0x2c]
    str w8, [sp, #0x30]
    mov w8, #0x36
    str x20, [sp, #0x38]
    str w24, [sp, #0x40]
    str w8, [sp, #0x44]
    str x20, [sp, #0x48]
    str w24, [sp, #0x50]
    str w8, [sp, #0x54]
    str x20, [sp, #0x58]
    str w24, [sp, #0x60]
    str w8, [sp, #0x64]
    bl full_rect_prepare_legacy
    adrp x8, L_007d5000
    cmp w0, #1
    str w0, [x8, #0x18]
    b.ne L_007d0b00
    adrp x8, L_007d5000
    ldr w9, [x8, #0x14]
    add w9, w9, #1
    str w9, [x8, #0x14]
    b L_007d0b00
L_007d0d68:
    adrp x8, L_007d5000
    mov w9, #0x16
    b L_007d0afc
L_007d0d74:
    adrp x8, L_007d5000
    mov w9, #7
    b L_007d0afc
L_007d0d80:
    adrp x8, L_007d5000
    mov w9, #0x17
    b L_007d0afc
L_007d0d8c:
    adrp x8, L_007d5000
    mov w9, #8
    b L_007d0afc

/* Six ShadowLeaf records: native, shadow, L3 slot, old descriptor, new descriptor. */
L_007d0d98:
    .long 0xe16fc000 /* data */

.org 0x10da0
    .long 0x007d9000 /* data */

.org 0x10da8
    .long 0x007ca7e0 /* data */

.org 0x10db0
    .long 0xe16fc703 /* data */

.org 0x10db8
    .long 0x007d9703 /* data */

.org 0x10dc0
    .long 0xe16fd000 /* data */

.org 0x10dc8
    .long 0x007da000 /* data */

.org 0x10dd0
    .long 0x007ca7e8 /* data */

.org 0x10dd8
    .long 0xe16fd703 /* data */

.org 0x10de0
    .long 0x007da703 /* data */

.org 0x10de8
    .long 0xe16fe000 /* data */

.org 0x10df0
    .long 0x007db000 /* data */

.org 0x10df8
    .long 0x007ca7f0 /* data */

.org 0x10e00
    .long 0xe16fe703 /* data */

.org 0x10e08
    .long 0x007db703 /* data */

.org 0x10e10
    .long 0xe1513000 /* data */

.org 0x10e18
    .long 0x007dd000 /* data */

.org 0x10e20
    .long 0xdffc7850 /* data */

.org 0x10e28
    .long 0xe1400701 /* data */

.org 0x10e30
    .long 0x007dc003 /* data */

.org 0x10e38
    .long 0xe0631000 /* data */

.org 0x10e40
    .long 0x007df000 /* data */

.org 0x10e48
    .long 0xdffc7818 /* data */

.org 0x10e50
    .long 0xe0600701 /* data */

.org 0x10e58
    .long 0x007de003 /* data */

.org 0x10e60
    .long 0xe0c8c000 /* data */

.org 0x10e68
    .long 0x007d8000 /* data */

.org 0x10e70
    .long 0x007c5460 /* data */

.org 0x10e78
    .long 0xe0c8c703 /* data */

.org 0x10e80
    .long 0x007d8703 /* data */

/* Native expected instruction words (comparison signatures, never executed here). */

.org 0x10e88
L_007d0e88:
    .long 0x9100e3e1 /* data */
    .long 0xd2800302 /* data */
    .long 0xd2823880 /* data */
    .long 0x8b0002c0 /* data */
    .long 0x941fe6d5 /* data */
    .long 0xd2823e83 /* data */
    .long 0x910123e1 /* data */
    .long 0xd2800302 /* data */
    .long 0xd2823880 /* data */
    .long 0x8b0002c0 /* data */
    .long 0x941fe696 /* data */
    .long 0xd2823e83 /* data */

/* 13 CapacityEdit records: address u64, old/new/kind/count u32. */
L_007d0eb8:
    .long 0xe16fc710 /* data */

.org 0x10ec0
    .long 0x00ee0d40 /* data */
    .long 0x012b8a80 /* data */
    .long 0x00000003 /* data */
    .long 0x00000003 /* data */
    .long 0xe16fc7d0 /* data */

.org 0x10ed8
    .long 0x00888f00 /* data */
    .long 0x00ac1580 /* data */
    .long 0x0000000f /* data */
    .long 0x00000003 /* data */
    .long 0xe16fccb0 /* data */

.org 0x10ef0
    .long 0x00888f00 /* data */
    .long 0x00ac1580 /* data */
    .long 0x0000000f /* data */
    .long 0x00000003 /* data */
    .long 0xe16fce18 /* data */

.org 0x10f08
    .long 0x00ee0d40 /* data */
    .long 0x012b8a80 /* data */
    .long 0x00000003 /* data */
    .long 0x00000003 /* data */
    .long 0xe16fd19c /* data */

.org 0x10f20
    .long 0x00888f00 /* data */
    .long 0x00ac1580 /* data */
    .long 0x0000000f /* data */
    .long 0x00000003 /* data */
    .long 0xe16fd1a8 /* data */

.org 0x10f38
    .long 0x00ee0d40 /* data */
    .long 0x012b8a80 /* data */
    .long 0x00000003 /* data */
    .long 0x00000003 /* data */
    .long 0xe16fe984 /* data */

.org 0x10f50
    .long 0x00550000 /* data */
    .long 0x006b8000 /* data */

.org 0x10f5c
    .long 0x00000003 /* data */
    .long 0xe16fe990 /* data */

.org 0x10f68
    .long 0x0088cf80 /* data */
    .long 0x00ac1580 /* data */
    .long 0x0000000f /* data */
    .long 0x00000003 /* data */
    .long 0xe16fe99c /* data */

.org 0x10f80
    .long 0x00ee0d40 /* data */
    .long 0x012b8a80 /* data */
    .long 0x00000003 /* data */
    .long 0x00000003 /* data */
    .long 0xe16fe9a8 /* data */

.org 0x10f98
    .long 0x00043e40 /* data */
    .long 0x000556c0 /* data */
    .long 0x00000005 /* data */
    .long 0x00000002 /* data */
    .long 0xe16fe9b4 /* data */

.org 0x10fb0
    .long 0x00011140 /* data */
    .long 0x00015780 /* data */
    .long 0x00000006 /* data */
    .long 0x00000002 /* data */
    .long 0xe16fe9c0 /* data */

.org 0x10fc8
    .long 0x00000140 /* data */
    .long 0x00000180 /* data */
    .long 0x00000007 /* data */
    .long 0x00000002 /* data */
    .long 0xe16fe9cc /* data */

.org 0x10fe0
    .long 0x0032a000 /* data */
    .long 0x003fc000 /* data */
    .long 0x00000001 /* data */
    .long 0x00000003 /* data */

/* Native expected callsite words, replacement addresses, and native length signatures. */
L_007d0ff0:
    .long 0x94012e9e /* data */
    .long 0x52800004 /* data */
    .long 0xd2800003 /* data */
    .long 0xd2800002 /* data */
L_007d1000:
    .long 0xd2800001 /* data */
    .long 0xd2800000 /* data */
    .long 0x007d1ce8 /* data */

.org 0x11010
    .long 0x007d1d00 /* data */

.org 0x11018
    .long 0x007d1d18 /* data */

.org 0x11020
    .long 0x2a0003e0 /* data */
    .long 0xd2800182 /* data */
    .long 0xd0008621 /* data */
    .long 0x91100021 /* data */
    .long 0xa9bd7bfd /* data */
    .long 0xd1032021 /* data */
    .long 0x2a0003e0 /* data */
    .long 0xd2800182 /* data */
    .long 0xd0008621 /* data */
    .long 0x91100021 /* data */
    .long 0xa9bd7bfd /* data */
    .long 0x91040021 /* data */
    .long 0x2a0003e0 /* data */
    .long 0xd2800182 /* data */
    .long 0xd0008621 /* data */
    .long 0x91100021 /* data */
    .long 0xa9bd7bfd /* data */
    .long 0x910b2021 /* data */

.global full_proxy_regular_entry
.type full_proxy_regular_entry, %function
full_proxy_regular_entry:
    ldp x16, x17, [sp], #0x10
    bl L_007d10f0
    add x1, sp, #0x38
    mov x2, #0x18
    mov x0, #0x11c4
    add x0, x22, x0
    ldr x30, L_007d10d8
    blr x30
    mov x3, #0x11f4
    stp x16, x17, [sp, #-0x10]!
    mov x30, #0xc090
    movk x30, #0xe0c8, lsl #16
    ldr x16, L_007d10e0
    br x16

.global full_proxy_cached_entry
.type full_proxy_cached_entry, %function
full_proxy_cached_entry:
    ldp x16, x17, [sp], #0x10
    bl L_007d11a0
    add x1, sp, #0x48
    mov x2, #0x18
    mov x0, #0x11c4
    add x0, x22, x0
    ldr x30, L_007d10d8
    blr x30
    mov x3, #0x11f4
    stp x16, x17, [sp, #-0x10]!
    mov x30, #0xc18c
    movk x30, #0xe0c8, lsl #16
    ldr x16, L_007d10e8
    br x16

/* ROM continuation pointers for proxy trampolines. */
L_007d10d8:
    .long 0xe1485be0 /* data */

.org 0x110e0
L_007d10e0:
    .long 0xe0c8c08c /* data */

.org 0x110e8
L_007d10e8:
    .long 0xe0c8c188 /* data */

.org 0x110f0
L_007d10f0:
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
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    str x30, [sp, #0xf0]
    mrs x9, nzcv
    str x9, [sp, #0xf8]
    add x2, sp, #0x110
    add x0, x2, #0x38
    mov w1, w20
    mov w3, #0x38
    bl full_proxy_prepare
    ldr x9, [sp, #0xf8]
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
    add sp, sp, #0x110
    ret
L_007d11a0:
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
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    str x30, [sp, #0xf0]
    mrs x9, nzcv
    str x9, [sp, #0xf8]
    add x2, sp, #0x110
    add x0, x2, #0x48
    mov w1, w19
    mov w3, #0x48
    bl full_proxy_prepare
    ldr x9, [sp, #0xf8]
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
    add sp, sp, #0x110
    ret
L_007d1250:
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x1068
    movk x16, #0x7d, lsl #16
    br x16
    ldp x16, x17, [sp], #0x10
    b L_007d1268
L_007d1268:
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x10a0
    movk x16, #0x7d, lsl #16
    br x16
    ldp x16, x17, [sp], #0x10
    b full_tonemap_prepare

.global full_tonemap_prepare
.type full_tonemap_prepare, %function
full_tonemap_prepare:
    sub sp, sp, #0xe0
    mov w9, #0x4846
    nop
    adr x8, L_007d5048
    movk w9, #0x4d54, lsl #16
    stp x29, x30, [sp, #0x80]
    add x29, sp, #0x80
    stp x28, x27, [sp, #0x90]
    mov w28, #0x2478
    mov w27, #0xe880
    stp x26, x25, [sp, #0xa0]
    movk w28, #0x10, lsl #16
    mov w25, #0xf560
    stp x24, x23, [sp, #0xb0]
    movk w25, #0x22, lsl #16
    mov w26, #0xd630
    stp x22, x21, [sp, #0xc0]
    movk w26, #0x2e, lsl #16
    movk w27, #0x2e, lsl #16
    stp x20, x19, [sp, #0xd0]
    mov w19, #0xd3d4
    str w9, [x8]
    mov w9, #0x3202
    movk w19, #0x22, lsl #16
    movk w9, #0x5058, lsl #16
    str w9, [x8, #4]
    ldr w9, [x8, #0x14]
    add w9, w9, #1
    str w9, [x8, #0x14]
    ldr w9, [x19]
    str w9, [x8, #0x60]
    ldr w9, [x28]
    str w9, [x8, #0x64]
    ldr w9, [x25]
    str w9, [x8, #0x68]
    ldr w9, [x25, #4]
    str w9, [x8, #0x6c]
    ldr x9, [x26, #0x70]
    str x9, [x8, #0x70]
    ldr x9, [x26]
    str x9, [x8, #0x78]
    ldr w9, [x27, #0x59c]
    cmp w9, #1
    mov w9, #2
    cinc w9, w9, ne
    str w9, [x8, #0x10]
    ldr w8, [x8, #8]
    cmn w8, #1
    b.eq L_007d1370
    adrp x24, L_007d5000
    add x24, x24, #0x50
    ldr w8, [x24]
    add w8, w8, #1
    str w8, [x24]
    ldr w8, [x24, #8]
    cmp w8, #3
    b.ne L_007d1390
    adrp x8, L_007d5000
    mov w9, #0xf
    b L_007d142c
L_007d1370:
    adrp x8, L_007d5000
    add x8, x8, #0x68
    mov w10, #1
    ldr w9, [x8, #0x14]
    add w9, w9, #1
    str w9, [x8, #0x14]
    str w10, [x8]
    b L_007d1440
L_007d1390:
    mov x20, x4
    mov x21, x2
    mov x22, x1
    mov x23, x0
    str x3, [sp, #8]
    bl full_enabled
    cbz w0, L_007d1424
    adrp x8, L_007d5000
    add x0, sp, #0x10
    mov w1, wzr
    str wzr, [x8, #0xa4]
    bl L_007d15fc
    cbz w0, L_007d1434
    cmn x20, #0x221
    mov w8, #3
    b.hi L_007d1438
    and x9, x20, #0xf
    cbnz x9, L_007d1438
    add x9, x20, #0x190
    cmp x9, x23
    b.ne L_007d1438
    add x9, x20, #0x48
    cmp x9, x22
    b.ne L_007d1438
    add x9, x20, #0xa0
    cmp x9, x21
    b.ne L_007d1438
    ldr x12, [sp, #8]
    add x9, x20, #0x108
    cmp x9, x12
    b.ne L_007d1438
    ldr x21, [x26, #0x70]
    ldr x20, [x26]
    ldrb w8, [x23]
    cbz w8, L_007d1460
L_007d141c:
    mov w8, #5
    b L_007d1438
L_007d1424:
    adrp x8, L_007d5000
    mov w9, #2
L_007d142c:
    str w9, [x8, #0x68]
    b L_007d1440
L_007d1434:
    mov w8, #0xe
L_007d1438:
    adrp x9, L_007d5000
    str w8, [x9, #0x68]
L_007d1440:
    ldp x20, x19, [sp, #0xd0]
    ldp x22, x21, [sp, #0xc0]
    ldp x24, x23, [sp, #0xb0]
    ldp x26, x25, [sp, #0xa0]
    ldp x28, x27, [sp, #0x90]
    ldp x29, x30, [sp, #0x80]
    add sp, sp, #0xe0
    ret
L_007d1460:
    mov w8, #1
    nop
    adr x9, L_007d1800
L_007d146c:
    cmp x8, #0x90
    b.eq L_007d1494
    ldrb w10, [x23, x8]
    ldrb w11, [x9, x8]
    add x8, x8, #1
    cmp w10, w11
    b.eq L_007d146c
    sub x8, x8, #2
    cmp x8, #0x8f
    b.lo L_007d141c
L_007d1494:
    ldrb w8, [x12]
    cmp w8, #0x10
    b.ne L_007d141c
    mov w8, #1
    adrp x9, L_007d1000
    add x9, x9, #0x890
L_007d14ac:
    cmp x8, #0x88
    b.eq L_007d14d4
    ldrb w10, [x12, x8]
    ldrb w11, [x9, x8]
    add x8, x8, #1
    cmp w10, w11
    b.eq L_007d14ac
    sub x8, x8, #2
    cmp x8, #0x87
    b.lo L_007d141c
L_007d14d4:
    ldr w8, [x19]
    ldr w22, [x28]
    cmp w8, #0x36
    mov w8, #6
    b.ne L_007d1438
    and w9, w22, #0xfffffffd
    cmp w9, #1
    b.ne L_007d1438
    dmb sy
    bl full_enabled
    cbz w0, L_007d15f4
    add x0, sp, #0x10
    mov w1, #1
    bl L_007d15fc
    cbz w0, L_007d15f4
    ldr w8, [x19]
    cmp w8, #0x36
    b.ne L_007d15f4
    ldr w8, [x28]
    cmp w8, w22
    b.ne L_007d15f4
    ldr x8, [x26, #0x70]
    cmp x8, x21
    b.ne L_007d15f4
    ldr x8, [x26]
    cmp x8, x20
    b.ne L_007d15f4
    mov w9, #0x36
    adrp x10, L_007d5000
    add x10, x10, #0x6c
    str w9, [x10]
    mov w11, #1
    mov x8, xzr
    ldr w9, [x27]
    str w9, [x10, #4]
    str w22, [x10, #0x18]
    ldr x9, [x26, #0x70]
    stur x9, [x10, #0x1c]
    ldr x9, [x26]
    stur x9, [x10, #0x24]
    ldr w9, [x25]
    str w9, [x10, #0x2c]
    ldr w9, [x25, #4]
    str w9, [x10, #0x30]
    mov w9, #0xc
    str w11, [x10, #0x38]
    adrp x10, L_007d1000
    add x10, x10, #0x918
    ldr x16, [sp, #8]
L_007d1598:
    madd x12, x8, x9, x10
    mov x11, xzr
    ldrh w13, [x12, #2]
    ldrh w14, [x12]
    ldr w12, [x12, #8]
    cmp w13, #1
    add x14, x16, x14
    csinc w13, w13, wzr, hi
    ubfiz x13, x13, #3, #0x20
L_007d15bc:
    lsr w15, w12, w11
    add x11, x11, #8
    cmp x13, x11
    strb w15, [x14], #1
    b.ne L_007d15bc
    add x8, x8, #1
    cmp x8, #4
    b.ne L_007d1598
    ldr w9, [x24]
    mov w8, wzr
    mov w10, #1
    str w9, [x24, #0x28]
    str w10, [x24, #8]
    b L_007d1438
L_007d15f4:
    mov w8, #7
    b L_007d1438
L_007d15fc:
    mov w9, #0xf588
    mov x11, xzr
    mov w8, wzr
    movk w9, #0x22, lsl #16
    add x10, x0, #0xc
    mov w12, #0x18
    mov w13, #0x78
    mov w14, #2
    adrp x15, L_007d1000
    add x15, x15, #0x954
L_007d1624:
    sub w16, w11, #3
    cmp x11, #3
    add w17, w9, #0x1c8
    csel w16, w11, w16, lo
    csel w17, w9, w17, lo
    cmp x11, #6
    madd w16, w16, w12, w13
    cinc w0, w14, eq
    csel w16, w12, w16, eq
    add x16, x16, x17
    ldr x18, [x16]
    ldr w17, [x16, #8]
    ldr w16, [x16, #0xc]
    cmp x18, #0
    ccmp w17, w0, #0, ne
    b.ne L_007d16bc
    ldr w0, [x15, x11, lsl #2]
    cmp w16, w0
    b.lo L_007d16bc
    cbz w1, L_007d169c
    ldur x0, [x10, #-0xc]
    cmp x0, x18
    b.ne L_007d16bc
    ldur w18, [x10, #-4]
    cmp w18, w17
    b.ne L_007d16bc
    ldr w17, [x10]
    cmp w17, w16
    b.eq L_007d16a4
    b L_007d16bc
L_007d169c:
    stur x18, [x10, #-0xc]
    stp w17, w16, [x10, #-4]
L_007d16a4:
    cmp x11, #5
    add x11, x11, #1
    add x10, x10, #0x10
    cset w8, hi
    cmp x11, #7
    b.ne L_007d1624
L_007d16bc:
    and w0, w8, #1
    ret
L_007d16c4:
    stp x29, x30, [sp, #-0x20]!
    stp x20, x19, [sp, #0x10]
    adrp x19, L_007d5000
    mov x29, sp
    ldr w8, [x19, #0x58]
    cmp w8, #1
    b.ne L_007d172c
    adrp x20, L_007d5000
    add x20, x20, #0x50
    ldr w8, [x20, #0x28]
    ldr w9, [x20]
    cmp w8, w9
    b.ne L_007d172c
    bl full_enabled
    cbz w0, L_007d172c
    ldr w8, [x20, #0x34]
    mov w9, #1
    str w8, [x20, #0x24]
    dmb sy
    ldr w8, [x20]
    str w8, [x20, #0x30]
    str w9, [x20, #4]
    ldr w8, [x20, #0x10]
    add w8, w8, #1
    str w8, [x20, #0x10]
    b L_007d175c
L_007d172c:
    ldr w8, [x19, #0x58]
    cmp w8, #2
    b.ne L_007d175c
    dmb sy
    adrp x8, L_007d5000
    add x8, x8, #0x50
    ldr w9, [x8]
    str w9, [x8, #0x30]
    str wzr, [x8, #4]
    ldr w9, [x8, #0x2c]
    add w9, w9, #1
    str w9, [x8, #0x2c]
L_007d175c:
    str wzr, [x19, #0x58]
    ldp x20, x19, [sp, #0x10]
    ldp x29, x30, [sp], #0x20
    ret
L_007d176c:
    stp x29, x30, [sp, #-0x20]!
    stp x20, x19, [sp, #0x10]
    adrp x8, L_007d5000
    mov x29, sp
    ldr w9, [x8, #0x64]
    mov w19, w1
    mov w20, w0
    add w9, w9, #1
    str w9, [x8, #0x64]
    bl full_enabled
    cbz w0, L_007d17e4
    adrp x8, L_007d5000
    and w9, w20, #0xfffffffd
    ldr w8, [x8, #0x54]
    cmp w9, #1
    b.ne L_007d17e4
    cmp w19, #2
    b.hi L_007d17e4
    cmp w8, #1
    b.ne L_007d17e4
    adrp x8, L_007d5000
    ldr w8, [x8, #0x74]
    cmp w8, w20
    b.ne L_007d17e4
    adrp x8, L_007d5000
    str wzr, [x8, #0xa0]
    adrp x8, L_007d1000
    add x8, x8, #0x948
    ldr w0, [x8, w19, uxtw #2]
    b L_007d17f4
L_007d17e4:
    adrp x8, L_007d5000
    mov w9, #0xa
    mov w0, wzr
    str w9, [x8, #0xa0]
L_007d17f4:
    ldp x20, x19, [sp, #0x10]
    ldp x29, x30, [sp], #0x20
    ret

/* ToneMap geometry/argument contracts and allocation stride constants. */
L_007d1800:
    .long 0x00000000 /* data */
    .long 0x00002020 /* data */
    .long 0x00001558 /* data */

.org 0x11810
    .long 0x00000005 /* data */
    .long 0x00000005 /* data */
    .long 0x00000005 /* data */
    .long 0x01010404 /* data */
    .long 0x00000002 /* data */

.org 0x1182c
    .long 0x0000201f /* data */
    .long 0x00001557 /* data */

.org 0x11840
    .long 0x00001558 /* data */

.org 0x1184c
    .long 0x00002020 /* data */
    .long 0x00001558 /* data */
    .long 0x0000000f /* data */
    .long 0x00000001 /* data */
    .long 0x00000002 /* data */
    .long 0x00000001 /* data */
    .long 0x00000002 /* data */
    .long 0x00010002 /* data */
    .long 0x00010002 /* data */
    .long 0x00000002 /* data */
    .long 0x00001010 /* data */
    .long 0x00000aac /* data */

.org 0x11884
    .long 0x00001010 /* data */
    .long 0x00000aac /* data */

.org 0x11890
    .long 0x00001010 /* data */
    .long 0x00000aac /* data */
    .long 0x00000004 /* data */
    .long 0x00000003 /* data */
    .long 0x00001008 /* data */
    .long 0x00000876 /* data */

.org 0x118bc
    .long 0x00000001 /* data */
    .long 0x00000001 /* data */

.org 0x118d0
    .long 0x00001010 /* data */
    .long 0x00000aac /* data */
    .long 0x00000001 /* data */

.org 0x118e8
    .long 0x00000003 /* data */
    .long 0x00000002 /* data */
    .long 0x00000002 /* data */

.org 0x118f8
    .long 0x00010101 /* data */
    .long 0x00880002 /* data */
    .long 0x00020001 /* data */
    .long 0x00000101 /* data */
    .long 0x00000011 /* data */
    .long 0x0009000f /* data */
    .long 0x00080000 /* data */
    .long 0x00000011 /* data */
    .long 0x00040014 /* data */
    .long 0x00000876 /* data */
    .long 0x00000aa6 /* data */
    .long 0x0002006e /* data */
    .long 0x00000088 /* data */
    .long 0x000000ab /* data */
    .long 0x0002007e /* data */
    .long 0x00000009 /* data */
    .long 0x0000000b /* data */
    .long 0x00020082 /* data */
    .long 0x00000008 /* data */
    .long 0x00000005 /* data */
    .long 0x000556aa /* data */
    .long 0x00015756 /* data */
    .long 0x00000176 /* data */
    .long 0x000556aa /* data */
    .long 0x00015756 /* data */
    .long 0x00000176 /* data */
    .long 0x000556aa /* data */
    .long 0x00015756 /* data */
    .long 0x00000176 /* data */
    .long 0x003fc000 /* data */
    ldp x16, x17, [sp], #0x10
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
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    str x30, [sp, #0xf0]
    mrs x9, nzcv
    str x9, [sp, #0xf8]
    mov w1, #0
    bl L_007d176c
    cbz w0, L_007d1a20
    str x0, [sp]
    ldr x9, [sp, #0xf8]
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
    add sp, sp, #0x110
    ret
L_007d1a20:
    ldr x9, [sp, #0xf8]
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
    add sp, sp, #0x110
    mov w0, w0
    mov x2, #0xc
    mov x1, #0x7400
    movk x1, #0xe16f, lsl #16
    stp x29, x30, [sp, #-0x30]!
    sub x1, x1, #0xc8
    stp x16, x17, [sp, #-0x10]!
    ldr x16, L_007d1a90
    br x16
L_007d1a90:
    .long 0xe0631390 /* data */

.org 0x11a98
    ldp x16, x17, [sp], #0x10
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
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    str x30, [sp, #0xf0]
    mrs x9, nzcv
    str x9, [sp, #0xf8]
    mov w1, #1
    bl L_007d176c
    cbz w0, L_007d1b48
    str x0, [sp]
    ldr x9, [sp, #0xf8]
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
    add sp, sp, #0x110
    ret
L_007d1b48:
    ldr x9, [sp, #0xf8]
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
    add sp, sp, #0x110
    mov w0, w0
    mov x2, #0xc
    mov x1, #0x7400
    movk x1, #0xe16f, lsl #16
    stp x29, x30, [sp, #-0x30]!
    add x1, x1, #0x100
    stp x16, x17, [sp, #-0x10]!
    ldr x16, L_007d1bb8
    br x16
L_007d1bb8:
    .long 0xe0631450 /* data */

.org 0x11bc0
    ldp x16, x17, [sp], #0x10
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
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    str x30, [sp, #0xf0]
    mrs x9, nzcv
    str x9, [sp, #0xf8]
    mov w1, #2
    bl L_007d176c
    cbz w0, L_007d1c70
    str x0, [sp]
    ldr x9, [sp, #0xf8]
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
    add sp, sp, #0x110
    ret
L_007d1c70:
    ldr x9, [sp, #0xf8]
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
    add sp, sp, #0x110
    mov w0, w0
    mov x2, #0xc
    mov x1, #0x7400
    movk x1, #0xe16f, lsl #16
    stp x29, x30, [sp, #-0x30]!
    add x1, x1, #0x2c8
    stp x16, x17, [sp, #-0x10]!
    ldr x16, L_007d1ce0
    br x16
L_007d1ce0:
    .long 0xe0631510 /* data */

.org 0x11ce8
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x1970
    movk x16, #0x7d, lsl #16
    br x16
    ldp x16, x17, [sp], #0x10
    b L_007d1d00
L_007d1d00:
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x1a98
    movk x16, #0x7d, lsl #16
    br x16
    ldp x16, x17, [sp], #0x10
    b L_007d1d18
L_007d1d18:
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x1bc0
    movk x16, #0x7d, lsl #16
    br x16
    ldp x16, x17, [sp], #0x10
    b full_rect_prepare_legacy

.global full_rect_prepare_legacy
.type full_rect_prepare_legacy, %function
full_rect_prepare_legacy:
    mov x8, x0
    mov w0, #2
    cbz x8, L_007d1d78
    cbz x1, L_007d1d78
    and x9, x8, #3
    cbnz x9, L_007d1d78
    cmn x1, #0x61
    b.hi L_007d1d78
    cmn x8, #0x19
    b.hi L_007d1d78
    and x9, x1, #7
    cbnz x9, L_007d1d78
    add x9, x1, #0x60
    cmp x9, x8
    b.ls L_007d1d7c
    add x9, x8, #0x18
    cmp x9, x1
    b.ls L_007d1d7c
L_007d1d78:
    ret
L_007d1d7c:
    ldr w9, [x1]
    mov w10, #0x474f
    movk w10, #0x5236, lsl #16
    cmp w9, w10
    b.ne L_007d1da4
    ldr w9, [x1, #4]
    cmp w9, #1
    b.ne L_007d1da4
    ldr w9, [x1, #0x2c]
    cbz w9, L_007d1dac
L_007d1da4:
    mov w0, #3
    ret
L_007d1dac:
    ldr w9, [x1, #8]
    cmp w9, #1
    b.ne L_007d1ecc
    ldr w9, [x1, #0xc]
    cmp w9, #1
    b.ne L_007d1ed4
    ldr w9, [x1, #0x10]
    cmp w9, #1
    b.ne L_007d1ed4
    ldr w9, [x1, #0x14]
    cmp w9, #1
    b.ne L_007d1edc
    ldr x9, [x1, #0x30]
    cbz x9, L_007d1edc
    ldr x10, [x1, #0x40]
    cmp x9, x10
    b.ne L_007d1edc
    ldr w11, [x1, #0x38]
    ldr w10, [x1, #0x48]
    cmp w11, w10
    b.ne L_007d1edc
    ldr w10, [x1, #0x3c]
    ldr w12, [x1, #0x4c]
    cmp w10, w12
    b.ne L_007d1edc
    ldr x12, [x1, #0x50]
    cmp x9, x12
    b.ne L_007d1edc
    ldr w9, [x1, #0x58]
    cmp w11, w9
    b.ne L_007d1edc
    ldr w9, [x1, #0x5c]
    cmp w10, w9
    b.ne L_007d1edc
    cmp w10, #0x36
    b.ne L_007d1ee4
    ldr w9, [x1, #0x18]
    cmp w9, #1
    b.ne L_007d1eec
    ldr w9, [x1, #0x1c]
    cbnz w9, L_007d1eec
    ldr w9, [x1, #0x20]
    cmp w9, #0x14
    b.ne L_007d1eec
    ldr w9, [x1, #0x24]
    cmp w9, #0x800
    b.ne L_007d1ef4
    ldr w9, [x1, #0x28]
    cmp w9, #0x550
    b.ne L_007d1ef4
    ldr w9, [x8]
    cmp w9, #0x400
    b.ne L_007d1efc
    ldr w9, [x8, #4]
    cmp w9, #0x2aa
    b.ne L_007d1efc
    ldr w9, [x8, #8]
    cbnz w9, L_007d1efc
    ldr w9, [x8, #0xc]
    cmp w9, #0x47
    b.ne L_007d1efc
    ldr w9, [x8, #0x10]
    cmp w9, #0x400
    b.ne L_007d1efc
    ldr w9, [x8, #0x14]
    cmp w9, #0x21c
    b.ne L_007d1efc
    mov w0, #1
    mov w9, #0x2a8
    str w0, [x8, #0xc]
    str w9, [x8, #0x14]
    ret
L_007d1ecc:
    mov w0, #4
    ret
L_007d1ed4:
    mov w0, #5
    ret
L_007d1edc:
    mov w0, #6
    ret
L_007d1ee4:
    mov w0, #7
    ret
L_007d1eec:
    mov w0, #8
    ret
L_007d1ef4:
    mov w0, #9
    ret
L_007d1efc:
    mov w0, #0xa
    ret

.org 0x11f08

.global full_tonemap_entry
.type full_tonemap_entry, %function
full_tonemap_entry:
    ldp x16, x17, [sp], #0x10
    bl L_007d1f58
    ldr x30, L_007d1f48
    blr x30
    bl L_007d1ffc
    mov w4, #0
    mov x3, #0
    mov x2, #0
    mov x1, #0
    mov x0, #0
    stp x16, x17, [sp, #-0x10]!
    mov x30, #0x3afc
    movk x30, #0xe151, lsl #16
    ldr x16, L_007d1f50
    br x16
    nop
L_007d1f48:
    .long 0xe155f570 /* data */

.org 0x11f50
L_007d1f50:
    .long 0xe1513b08 /* data */

.org 0x11f58
L_007d1f58:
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
    stp x18, x19, [sp, #0x90]
    stp x20, x21, [sp, #0xa0]
    stp x22, x23, [sp, #0xb0]
    stp x24, x25, [sp, #0xc0]
    stp x26, x27, [sp, #0xd0]
    stp x28, x29, [sp, #0xe0]
    str x30, [sp, #0xf0]
    mrs x9, nzcv
    str x9, [sp, #0xf8]
    add x4, sp, #0x110
    bl full_tonemap_prepare
    ldr x9, [sp, #0xf8]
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
    add sp, sp, #0x110
    ret
L_007d1ffc:
    sub sp, sp, #0x110
L_007d2000:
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
    bl L_007d16c4
    ldr x9, [sp, #0xf8]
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
    add sp, sp, #0x110
    ret
L_007d209c:
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x1f08
    movk x16, #0x7d, lsl #16
    br x16
    ldp x16, x17, [sp], #0x10
    b L_007d20b4

.org 0x12100

.global full_rect_equal
.type full_rect_equal, %function
full_rect_equal:
    ldr w3, [x0]
    ldr w2, [x1]
    cmp w3, w2
    b.ne L_007d2164
    ldr w3, [x0, #4]
    ldr w2, [x1, #4]
    cmp w3, w2
    b.ne L_007d2164
    ldr w3, [x0, #8]
    ldr w2, [x1, #8]
    cmp w3, w2
    b.ne L_007d2164
    ldr w3, [x0, #0xc]
    ldr w2, [x1, #0xc]
    cmp w3, w2
    b.ne L_007d2164
    ldr w3, [x0, #0x10]
    ldr w2, [x1, #0x10]
    cmp w3, w2
    b.ne L_007d2164
    ldr w2, [x0, #0x14]
    ldr w0, [x1, #0x14]
    cmp w2, w0
    cset w0, eq
L_007d2160:
    ret
L_007d2164:
    mov w0, #0
    b L_007d2160

.global full_proxy_prepare
.type full_proxy_prepare, %function
full_proxy_prepare:
    stp x29, x30, [sp, #-0x1a0]!
    adrp x7, L_007d5000
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    add x19, x7, #0
    mov x20, x0
    stp x21, x22, [sp, #0x20]
    stp x23, x24, [sp, #0x30]
    stp x25, x26, [sp, #0x40]
    mov w25, w1
    mov w1, #0x5645
    stp x27, x28, [sp, #0x50]
    movk w1, #0x474c, lsl #16
    ldr w0, [x19, #0x10]
    add w0, w0, #1
    str w0, [x19, #0x10]
    mov x0, #0xd3d4
    movk x0, #0x22, lsl #16
    ldr w9, [x0]
    mov x0, #0x5100
    movk x0, #0x7d, lsl #16
    ldr w4, [x0]
    cmp w4, w1
    b.eq L_007d21dc
    str w1, [x0]
    str wzr, [x0, #4]
    str wzr, [x0, #8]
    str wzr, [x0, #0xc]
L_007d21dc:
    mov x0, #0x5104
    mov w1, #0x60
    movk x0, #0x7d, lsl #16
    add x0, x0, #0xc
    ldur w6, [x0, #-0xc]
    ldur w5, [x0, #-8]
    and w5, w5, #0xf
    umaddl x5, w5, w1, x0
    cbz w6, L_007d2344
    ldr w1, [x5, #4]
    mov w0, #0xffff
    cmp w1, w0
    b.ne L_007d2344
    ldr w0, [x5, #0xc]
    cmp w9, w0
    b.ne L_007d2344
    ldr w0, [x5, #8]
    cmp w25, w0
    cset w4, eq
L_007d2228:
    mov x0, x20
    mov w1, #0
    b L_007d2270
L_007d2234:
    add x4, x5, w1, uxtw #2
    ldr w8, [x0]
    ldr w10, [x4, #0x18]
    cmp w10, w8
    b.ne L_007d233c
    ldr w8, [x0, #0x30]
    ldr w10, [x4, #0x30]
    cmp w10, w8
    b.ne L_007d233c
    ldr w4, [x4, #0x48]
    ldr w8, [x0, #0x18]
    cmp w8, w4
    cset w4, eq
L_007d2268:
    add w1, w1, #1
    add x0, x0, #4
L_007d2270:
    cmp w1, #6
    cset w8, ne
    tst w8, w4
    b.ne L_007d2234
    cbnz w4, L_007d22fc
    and w8, w6, #0xf
    mov x0, #0x5110
    movk x0, #0x7d, lsl #16
    mov w4, #0x60
    add w6, w6, #1
    mov w1, #0
    umaddl x4, w8, w4, x0
    mov w0, #0xffff
    str w6, [x4]
    str w0, [x4, #4]
    str w25, [x4, #8]
    str w9, [x4, #0xc]
    ldur x0, [x2, #-0x60]
    str x0, [x4, #0x10]
    mov x0, x20
L_007d22c0:
    add x5, x4, w1, uxtw #2
    ldr w9, [x0]
    add w1, w1, #1
    add x0, x0, #4
    str w9, [x5, #0x18]
    ldr w9, [x0, #0x2c]
    str w9, [x5, #0x30]
    ldr w9, [x0, #0x14]
    str w9, [x5, #0x48]
    cmp w1, #6
    b.ne L_007d22c0
    mov x0, #0x5108
    movk x0, #0x7d, lsl #16
    str w8, [x0]
    stur w6, [x0, #-4]
L_007d22fc:
    ldr w0, [x19, #8]
    cmp w0, #4
    b.ne L_007d2330
    ldr w1, [x19, #4]
    mov w0, #0x3202
    movk w0, #0x5058, lsl #16
    cmp w1, w0
    b.ne L_007d2330
    ldr w1, [x7]
    mov w0, #0x5850
    movk w0, #0x334d, lsl #16
    cmp w1, w0
    b.eq L_007d234c
L_007d2330:
    mov w0, #0x14
L_007d2334:
    str w0, [x19, #0x18]
    b L_007d279c
L_007d233c:
    mov w4, #0
    b L_007d2268
L_007d2344:
    mov w4, #0
    b L_007d2228
L_007d234c:
    ands x24, x2, #0xf
    b.ne L_007d2370
    cmp w3, #0x38
    mov w0, #0x48
    ccmp w3, w0, #4, ne
    b.ne L_007d2370
    add x3, x2, w3, uxtw
    cmp x3, x20
    b.eq L_007d2378
L_007d2370:
    mov w0, #0x15
    b L_007d2334
L_007d2378:
    mov x22, #0xb43c
    mov x1, #0xb440
    movk x22, #0x2d, lsl #16
    movk x1, #0x2d, lsl #16
    ldr w0, [x22]
    ldr w1, [x1]
    cmp w0, #9
    ccmp w1, #9, #2, ls
    b.hi L_007d23a4
    cmp w1, w0
    b.ne L_007d23ac
L_007d23a4:
    mov w0, #0x16
    b L_007d2334
L_007d23ac:
    mov x0, #0x6a30
    movk x0, #0xe141, lsl #16
    blr x0
    mov x21, x0
    mov x0, #0xb448
    movk x0, #0x2d, lsl #16
    ldr w23, [x22]
    cmp x21, #0
    ldr x1, [x0]
    ccmp w23, #9, #2, ne
    b.hi L_007d23a4
    mov w0, #0xcc
    umaddl x0, w23, w0, x1
    cmp x0, x21
    b.ne L_007d23a4
    add x28, sp, #0xd0
    mov x2, #0
L_007d23f0:
    ldr w0, [x21, x2]
    str w0, [x2, x28]
    add x2, x2, #4
    cmp x2, #0xcc
    b.ne L_007d23f0
    dmb sy
    ldr w0, [sp, #0x134]
    str w0, [x19, #0x1c]
    cmp w0, #0x36
    b.eq L_007d2420
    mov w0, #7
    b L_007d2334
L_007d2420:
    str x1, [sp, #0x68]
    mov x22, #0xb280
    movk x22, #0xe0c8, lsl #16
    blr x22
    add x22, x22, #0x170
    mov w26, w0
    blr x22
    add x22, x22, #0x290
    mov w27, w0
    mov w0, w25
    blr x22
    mov w22, w0
    mov x0, #0x6a30
    movk x0, #0xe141, lsl #16
    blr x0
    dmb sy
    mov x2, #0xb43c
    cmp x21, x0
    movk x2, #0x2d, lsl #16
    ldr w3, [x2]
    str x21, [x19, #0x30]
    str x0, [x19, #0x38]
    ccmp w23, w3, #0, eq
    str w23, [x19, #0x40]
    str w3, [x19, #0x44]
    b.ne L_007d2498
    ldur x2, [x2, #0xc]
    ldr x1, [sp, #0x68]
    cmp x1, x2
    b.eq L_007d24a0
L_007d2498:
    mov w0, #0x17
    b L_007d2334
L_007d24a0:
    ldr w2, [x0, x24]
    ldr w3, [x28, x24]
    cmp w3, w2
    b.ne L_007d2498
    add x24, x24, #4
    cmp x24, #0xcc
    b.ne L_007d24a0
    dmb sy
    mov x0, #0xb43c
    movk x0, #0x2d, lsl #16
    ldr w2, [x0]
    cmp w23, w2
    b.ne L_007d2498
    ldur x0, [x0, #0xc]
    cmp x1, x0
    b.ne L_007d2498
    lsl w1, w27, #4
    str w22, [x19, #0x20]
    orr w1, w1, w22, lsl #12
    lsl w2, w22, #0xc
    orr w1, w1, w26
    str w1, [x19, #0x24]
    tst w22, #0xfffffffb
    b.eq L_007d2508
    cmp w22, #7
    b.ne L_007d2514
L_007d2508:
    cmp w27, #1
    ccmp w26, #4, #0, eq
    b.eq L_007d251c
L_007d2514:
    mov w0, #8
    b L_007d2334
L_007d251c:
    mov w0, #0x474f
    cmp w22, #0
    movk w0, #0x5236, lsl #16
    str w0, [sp, #0x70]
    mov w0, #1
    str w0, [sp, #0x74]
    str w0, [sp, #0x78]
    str w0, [sp, #0x7c]
    str w0, [sp, #0x80]
    str w0, [sp, #0x84]
    cset w0, ne
    add w0, w0, #1
    str w0, [sp, #0x88]
    mov w0, #0x14
    orr w0, w2, w0
    str w22, [sp, #0x8c]
    str w0, [sp, #0x90]
    adrp x0, L_007d4000
    add x0, x0, #0
    str wzr, [sp, #0x9c]
    ldp w1, w0, [x0, #8]
    str w1, [sp, #0x94]
    str w0, [sp, #0x98]
    str x21, [sp, #0xa0]
    ldr w0, [sp, #0x134]
    str w23, [sp, #0xa8]
    str w0, [sp, #0xac]
    str x21, [sp, #0xb0]
    str w23, [sp, #0xb8]
    str w0, [sp, #0xbc]
    str x21, [sp, #0xc0]
    str w23, [sp, #0xc8]
    str w0, [sp, #0xcc]
    cbz x20, L_007d27f0
    tst x20, #3
    b.ne L_007d27f0
    add x0, sp, #0x70
    cmn x0, #0x61
    ccmn x20, #0x19, #2, ls
    b.hi L_007d27f0
    adrp x4, L_007d5000
    cmp x28, x20
    add x4, x4, #0
    b.ls L_007d25d8
    add x1, x20, #0x18
    cmp x0, x1
    b.lo L_007d27e8
L_007d25d8:
    ldr x1, [sp, #0x70]
    mov x0, #0x474f
    movk x0, #0x5236, lsl #16
    movk x0, #1, lsl #32
    cmp x1, x0
    b.ne L_007d27e0
    ldr w0, [sp, #0x9c]
    cbnz w0, L_007d27e0
    ldr w0, [sp, #0x78]
    cmp w0, #1
    b.ne L_007d27d8
    ldr w0, [sp, #0x7c]
    cmp w0, #1
    b.ne L_007d27d0
    ldr w0, [sp, #0x80]
    cmp w0, #1
    b.ne L_007d27d0
    ldr w7, [sp, #0x84]
    cmp w7, #1
    b.ne L_007d2664
    ldr x0, [sp, #0xa0]
    cbz x0, L_007d2664
    ldr x1, [sp, #0xb0]
    cmp x0, x1
    b.ne L_007d2664
    ldr x1, [sp, #0xa8]
    ldr x2, [sp, #0xb8]
    cmp x1, x2
    b.ne L_007d2664
    ldr x2, [sp, #0xc0]
    cmp x0, x2
    b.ne L_007d2664
    ldr x0, [sp, #0xc8]
    cmp x1, x0
    b.eq L_007d266c
L_007d2664:
    mov w0, #6
    b L_007d2798
L_007d266c:
    ldr w0, [sp, #0xac]
    cmp w0, #0x36
    b.ne L_007d27c8
    ldr x0, [sp, #0x88]
    cmp x0, #1
    b.ne L_007d26a0
    ldr w0, [sp, #0x90]
    cmp w0, #0x14
    b.ne L_007d27c0
    adrp x5, L_007d2000
    mov w6, #0x2a8
    add x5, x5, #0x7f8
    b L_007d270c
L_007d26a0:
    mov x1, #2
    movk x1, #4, lsl #32
    cmp x0, x1
    b.ne L_007d26d8
    ldr w1, [sp, #0x90]
    mov w0, #0x4014
    cmp w1, w0
    b.ne L_007d27c0
    adrp x5, L_007d2000
    add x5, x5, #0x7f8
    add x5, x5, #0x18
    mov w7, #0
    mov w6, #0x42a
    b L_007d270c
L_007d26d8:
    mov x1, #2
    movk x1, #7, lsl #32
    cmp x0, x1
    b.ne L_007d27c0
    ldr w1, [sp, #0x90]
    mov w0, #0x7014
    cmp w1, w0
    b.ne L_007d27c0
    adrp x5, L_007d2000
    add x5, x5, #0x7f8
    add x5, x5, #0x30
    mov w6, #0x3ac
    mov w7, #0x82
L_007d270c:
    ldr w0, [sp, #0x94]
    cmp w0, #0x800
    b.ne L_007d27b8
    ldr w0, [sp, #0x98]
    cmp w0, #0x550
    b.ne L_007d27b8
    mov x1, x5
    mov x0, x20
    bl full_rect_equal
    cbz w0, L_007d2794
    ldr w0, [sp, #0x88]
    str w7, [x20, #0xc]
    str w6, [x20, #0x14]
    cmp w0, #2
    b.ne L_007d277c
    add x8, x20, #0x18
    mov x0, x8
    bl full_rect_equal
    cbz w0, L_007d2760
    str w7, [x20, #0x24]
    str w6, [x20, #0x2c]
L_007d2760:
    add x20, x20, #0x30
    mov x1, x5
    mov x0, x20
    bl full_rect_equal
    cbz w0, L_007d277c
    str w7, [x20, #0xc]
    str w6, [x20, #0x14]
L_007d277c:
    mov w0, #1
    str w0, [x4, #0x18]
    ldr w0, [x4, #0x14]
    add w0, w0, #1
    str w0, [x4, #0x14]
    b L_007d279c
L_007d2794:
    mov w0, #0xa
L_007d2798:
    str w0, [x4, #0x18]
L_007d279c:
    ldp x19, x20, [sp, #0x10]
    ldp x21, x22, [sp, #0x20]
    ldp x23, x24, [sp, #0x30]
    ldp x25, x26, [sp, #0x40]
    ldp x27, x28, [sp, #0x50]
    ldp x29, x30, [sp], #0x1a0
    ret
L_007d27b8:
    mov w0, #9
    b L_007d2798
L_007d27c0:
    mov w0, #8
    b L_007d2798
L_007d27c8:
    mov w0, #7
    b L_007d2798
L_007d27d0:
    mov w0, #5
    b L_007d2798
L_007d27d8:
    mov w0, #4
    b L_007d2798
L_007d27e0:
    mov w0, #3
    b L_007d2798
L_007d27e8:
    mov w0, #2
    b L_007d2798
L_007d27f0:
    mov w0, #2
    b L_007d2334

/* TFT/EVF native rectangles: canvas W/H, image X/Y/W/H. */
L_007d27f8:
    .long 0x00000400 /* data */
    .long 0x000002aa /* data */

.org 0x12804
    .long 0x00000047 /* data */
    .long 0x00000400 /* data */
    .long 0x0000021c /* data */
    .long 0x00000640 /* data */
    .long 0x000004b0 /* data */

.org 0x1281c
    .long 0x0000006f /* data */
    .long 0x00000640 /* data */
    .long 0x0000034c /* data */
    .long 0x00000640 /* data */
    .long 0x000004b0 /* data */
    .long 0x00000060 /* data */
    .long 0x000000e5 /* data */
    .long 0x00000580 /* data */
    .long 0x000002e6 /* data */

/* Pair identity: magic, recipe, expected source W/H, fixed paired S1 digest. */

.org 0x14000
L_007d4000:
    .long 0x334d5850 /* data */
    .long 0x50583202 /* data */
    .long 0x00000800 /* data */
    .long 0x00000550 /* data */
    .long 0xf68f3640 /* data */
    .long 0x1f9d2ffd /* data */
    .long 0x9fb82c8b /* data */
    .long 0x7c66f58e /* data */
    .long 0x51514e16 /* data */
    .long 0x2ddc07ae /* data */
    .long 0xb175a21c /* data */
    .long 0x0837d89e /* data */

.org 0x20000

.global full_proxy_af_boot
.type full_proxy_af_boot, %function
full_proxy_af_boot:
    stp x29, x30, [sp, #-0x10]!
    mov x29, sp
    bl full_proxy_install
    bl full_af_parameter_install
    ldp x29, x30, [sp], #0x10
    ret

.org 0x20100

.global full_af_parameter_entry
.type full_af_parameter_entry, %function
full_af_parameter_entry:
    stp x29, x30, [sp, #-0x40]!
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    mov x19, x0
    mov x20, x1
    bl L_007e0138
    str x0, [sp, #0x20]
    mov x0, x19
    mov x1, x20
    bl full_af_parameter_prepare
    ldr x0, [sp, #0x20]
    ldp x19, x20, [sp, #0x10]
    ldp x29, x30, [sp], #0x40
    ret
L_007e0138:
    ldp x4, x2, [x1]
    add x3, x0, #0x20
    ldr x6, [x1, #0x10]
    mov x16, #0x1dec
    movk x16, #0xe0e1, lsl #16
    br x16
L_007e0150:
    and x2, x0, #0xffffffffffffffc0
    add x0, x0, x1
L_007e0158:
    cmp x0, x2
    b.hi L_007e0168
    dsb sy
    ret
L_007e0168:
    dc civac, x2
    add x2, x2, #0x40
    b L_007e0158
L_007e0174:
    stp x29, x30, [sp, #-0x10]!
    mov x4, x0
    mov x29, sp
    mrs x5, daif
    msr daifset, #0xf
    mov x3, #0x7838
    mov x1, #8
    movk x3, #0xdffc, lsl #16
    mov x0, x3
    str xzr, [x3]
    bl L_007e0150
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    str x4, [x3]
    mov x0, x3
    bl L_007e0150
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    msr daif, x5
    ldp x29, x30, [sp], #0x10
    ret

.global full_af_parameter_install
.type full_af_parameter_install, %function
full_af_parameter_install:
    mov x0, #0x3000
    mov w1, #0x4144
    movk x0, #0x7e, lsl #16
    movk w1, #0x3646, lsl #16
    str w1, [x0]
    mov w1, #0x4106
    movk w1, #0x5058, lsl #16
    str w1, [x0, #4]
    mov w1, #1
    str w1, [x0, #8]
    str w1, [x0, #0x30]
    mov w1, #3
    str w1, [x0, #0x34]
    mrs x6, currentel
    mrs x5, ttbr0_el1
    mrs x3, ttbr1_el1
    mrs x4, tcr_el1
    mrs x1, sctlr_el1
    mrs x2, mair_el1
    mov x0, #0x8200
    cmp x6, #4
    movk x0, #0xdffc, lsl #16
    ccmp x5, x0, #0, eq
    b.ne L_007e0320
    sub x0, x0, #0x200
    cmp x3, x0
    mov x3, #0x351e
    movk x3, #0xb527, lsl #16
    movk x3, #1, lsl #32
    ccmp x4, x3, #0, eq
    b.ne L_007e0320
    and x1, x1, #0xfffff
    and x1, x1, #0xfffffffffff80001
    cmp x1, #1
    b.ne L_007e0320
    mov x1, #0x44ff
    movk x1, #0x80c, lsl #16
    movk x1, #4, lsl #32
    cmp x2, x1
    b.ne L_007e0320
    ldr x1, [x0, #0x218]
    sub x0, x0, #0xffd
    cmp x1, x0
    mov x0, #0x4000
    movk x0, #0x7c, lsl #16
    cset w1, ne
    ldr w2, [x0]
    mov w0, #0x4152
    lsl w1, w1, #1
    movk w0, #0x474f, lsl #16
    cmp w2, w0
    b.ne L_007e02d0
    mov x0, #0x4008
    movk x0, #0x7c, lsl #16
    ldr w0, [x0]
    cmp w0, #4
    b.ne L_007e02d0
    mov x0, #0xbd10
    movk x0, #0xe193, lsl #16
    ldr w0, [x0]
    cmp w0, #1
    b.eq L_007e02d4
L_007e02d0:
    orr w1, w1, #4
L_007e02d4:
    mov x0, #0x7838
    movk x0, #0xdffc, lsl #16
    ldr x2, [x0]
    mov x0, #0x3000
    movk x0, #0x7e, lsl #16
    str x2, [x0, #0x20]
    mov x2, #0x701
    movk x2, #0xe0e0, lsl #16
    ldr x3, [x0, #0x20]
    cmp x3, x2
    b.eq L_007e0348
    orr w1, w1, #8
L_007e0304:
    mov x0, #0x3000
    movk x0, #0x7e, lsl #16
    str w1, [x0, #0xc]
    mov w1, #2
    str w1, [x0, #8]
    mov x1, #0x40
    b L_007e0344
L_007e0320:
    mov x1, #0x3000
    mov w0, #1
    movk x1, #0x7e, lsl #16
    str w0, [x1, #0xc]
    mov w0, #2
    str w0, [x1, #8]
    mov x0, #0x3000
    mov x1, #0x40
    movk x0, #0x7e, lsl #16
L_007e0344:
    b L_007e0150
L_007e0348:
    cbnz w1, L_007e0304
    mov x2, #0x1de0
    movk x2, #0xe0e1, lsl #16
    ldr w3, [x2]
    mov w2, #0x824
    movk w2, #0xa940, lsl #16
    cmp w3, w2
    b.ne L_007e03c8
    ldr w2, [x0, #0x10]
    add w2, w2, #1
    str w2, [x0, #0x10]
L_007e0374:
    mov x0, #0x1de4
    movk x0, #0xe0e1, lsl #16
    ldr w2, [x0]
    mov w0, #0x8003
    movk w0, #0x9100, lsl #16
    cmp w2, w0
    b.ne L_007e03d0
    mov x2, #0x3000
    movk x2, #0x7e, lsl #16
    ldr w0, [x2, #0x10]
    add w0, w0, #1
    str w0, [x2, #0x10]
L_007e03a4:
    mov x0, #0x1de8
    movk x0, #0xe0e1, lsl #16
    ldr w2, [x0]
    mov w0, #0x826
    movk w0, #0xf940, lsl #16
    cmp w2, w0
    b.eq L_007e03d8
L_007e03c0:
    mov w1, #0x20
    b L_007e0304
L_007e03c8:
    mov w1, #0x20
    b L_007e0374
L_007e03d0:
    mov w1, #0x20
    b L_007e03a4
L_007e03d8:
    mov x0, #0x3000
    movk x0, #0x7e, lsl #16
    ldr w2, [x0, #0x10]
    add w2, w2, #1
    str w2, [x0, #0x10]
    cbnz w1, L_007e03c0
    mov x3, #-0x10000
    add x0, x0, #1, lsl #12
    stp x29, x30, [sp, #-0x10]!
    mov w4, #0x200
    movk x3, #0xe460, lsl #16
    mov x2, #0x703
    mov x29, sp
L_007e040c:
    umaddl x1, w0, w4, x3
    orr x1, x1, x2
    str x1, [x0], #8
    cmp x0, #0x7e5, lsl #12
    b.ne L_007e040c
    mov x0, #0x1000
    mov x2, #-0xc000
    movk x0, #0xe0e1, lsl #16
    add x1, x0, #1, lsl #12
    movk x2, #0x1f9d, lsl #16
L_007e0434:
    ldr x3, [x0]
    str x3, [x0, x2]
    add x0, x0, #8
    cmp x0, x1
    b.ne L_007e0434
    mov x1, #0x4088
    mov x0, #0x5703
    movk x1, #0x7e, lsl #16
    movk x0, #0x7e, lsl #16
    mov w2, #0x2010
    mov x6, #0x3000
    str x0, [x1]
    add x1, x0, #0x6dd
    movk w2, #0xd280, lsl #16
    movk x6, #0x7e, lsl #16
    mov x7, #0x4003
    str w2, [x1]
    add x1, x0, #0x6e1
    mov w2, #0xfd0
    movk x7, #0x7e, lsl #16
    movk w2, #0xf2a0, lsl #16
    str w2, [x1]
    add x1, x0, #0x6e5
    mov w2, #0x200
    sub x0, x0, #0x703
    movk w2, #0xd61f, lsl #16
    str w2, [x1]
    mov x1, #0x1000
    bl L_007e0150
    mov x0, #0x4000
    movk x0, #0x7e, lsl #16
    bl L_007e0150
    mov w0, #3
    str w0, [x6, #8]
    mov x1, #0x40
    mov x0, x6
    bl L_007e0150
    mov x0, x7
    bl L_007e0174
    mov x0, #0x7838
    mov x5, #-0xc000
    movk x0, #0xdffc, lsl #16
    movk x5, #0x1f9d, lsl #16
    ldr x0, [x0]
    str x0, [x6, #0x28]
    ldr x0, [x6, #0x28]
    cmp x0, x7
    mov x0, #0x1000
    movk x0, #0xe0e1, lsl #16
    cset w1, eq
    add x2, x0, #1, lsl #12
L_007e0500:
    ldr w3, [x0]
    ldr w4, [x0, x5]
    add x0, x0, #4
    cmp w4, w3
    cset w3, eq
    and w1, w1, w3
    cmp x0, x2
    b.ne L_007e0500
    mov x6, #0x3000
    movk x6, #0x7e, lsl #16
    cbnz w1, L_007e05c0
    mov w0, #1
    str w0, [x6, #0x18]
    mov x7, #0x701
    movk x7, #0xe0e0, lsl #16
    mov x0, x7
    bl L_007e0174
    ldr w1, [x6, #0x1c]
    mov x0, #0x7838
    movk x0, #0xdffc, lsl #16
    add w1, w1, #1
    str w1, [x6, #0x1c]
    mov x1, #0x1de0
    ldr x0, [x0]
    movk x1, #0xe0e1, lsl #16
    ldr w3, [x1]
    cmp x0, x7
    ldr w2, [x1, #4]
    cset w0, eq
    ldr w4, [x1, #8]
    mov w1, #0x826
    movk w1, #0xf940, lsl #16
    cmp w4, w1
    b.ne L_007e05f0
    mov w1, #0x824
    movk w1, #0xa940, lsl #16
    cmp w3, w1
    mov w1, #0x8003
    movk w1, #0x9100, lsl #16
    ccmp w2, w1, #0, eq
    cset w1, eq
    and w1, w1, w0
    mov w0, #6
    sub w0, w0, w1
L_007e05b0:
    mov x1, #0x3000
    movk x1, #0x7e, lsl #16
    str w0, [x1, #8]
    b L_007e05d0
L_007e05c0:
    mov w0, #3
    str w0, [x6, #0x14]
    mov w0, #4
    str w0, [x6, #8]
L_007e05d0:
    ic ialluis
    dsb ish
    isb
    mov x0, #0x3000
    mov x1, #0x40
    ldp x29, x30, [sp], #0x10
    movk x0, #0x7e, lsl #16
    b L_007e0344
L_007e05f0:
    mov w0, #6
    b L_007e05b0

.global full_af_parameter_prepare
.type full_af_parameter_prepare, %function
full_af_parameter_prepare:
    ldr w5, [x1, #0x20]
    cmp w5, #3
    b.ne L_007e07b0
    ldr x3, [x1]
    mov x2, #0x88
    movk x2, #0xe1a4, lsl #16
    cmp x3, x2
    b.ne L_007e07b0
    ldr x2, [x1, #8]
    cmp x2, #0x3f
    b.ls L_007e07b0
    ldur w8, [x2, #-0x40]
    cmp w8, #4
    b.ne L_007e07b0
    mov x2, #0xd3d4
    mov x3, #0xbd10
    movk x2, #0x22, lsl #16
    movk x3, #0xe193, lsl #16
    ldr w7, [x2]
    mov x2, #0x2478
    movk x2, #0x10, lsl #16
    ldr w9, [x2]
    mov x2, #0x3100
    movk x2, #0x7e, lsl #16
    ldr w4, [x2, #0x28]
    ldr w6, [x3]
    mov w3, #0x4144
    movk w3, #0x364d, lsl #16
    add w4, w4, #1
    str w4, [x2, #0x28]
    str w3, [x2]
    mov w3, #0x4106
    movk w3, #0x5058, lsl #16
    str w3, [x2, #4]
    ldr w3, [x2, #8]
    add w3, w3, #1
    str w3, [x2, #8]
    str w8, [x2, #0x14]
    mov x3, #0
    str w5, [x2, #0x18]
    str w7, [x2, #0x1c]
    str w9, [x2, #0x20]
    str w6, [x2, #0x24]
L_007e06a4:
    mov w5, w3
    add x5, x5, #8
    ldr x8, [x0, x3, lsl #3]
    add x3, x3, #1
    str x8, [x2, x5, lsl #3]
    cmp x3, #8
    b.ne L_007e06a4
    cmp w7, #0x36
    cset w2, ne
    lsl w2, w2, #5
    cmp w6, #1
    b.eq L_007e06d8
    orr w2, w2, #1
L_007e06d8:
    ldr x3, [x1]
    mov x5, #0x2140
    movk x5, #0x468, lsl #32
    ldr x1, [x3]
    cmp x1, x5
    b.ne L_007e06fc
    ldr x3, [x3, #8]
    cmp x3, x1
    b.eq L_007e0700
L_007e06fc:
    orr w2, w2, #2
L_007e0700:
    ldr x3, [x0]
    cbz x3, L_007e0718
    ldr x1, [x0, #0x20]
    cbz x1, L_007e0718
    cmp x3, x1
    b.ne L_007e071c
L_007e0718:
    orr w2, w2, #4
L_007e071c:
    ldr x1, [x0, #8]
    cbnz x1, L_007e0740
    ldr x3, [x0, #0x10]
    mov x1, #0x4280
    movk x1, #0x233, lsl #32
    cmp x3, x1
    b.ne L_007e0740
    ldr w1, [x0, #0x18]
    cbz w1, L_007e0744
L_007e0740:
    orr w2, w2, #8
L_007e0744:
    ldr x3, [x0, #0x28]
    mov x5, #0x1e00
    movk x5, #3, lsl #16
    cmp x3, x5
    b.ne L_007e0778
    ldr x6, [x0, #0x30]
    mov x5, #0xa00
    movk x5, #1, lsl #16
    movk x5, #0x8c, lsl #32
    cmp x6, x5
    b.ne L_007e0778
    ldr w1, [x0, #0x38]
    cbz w1, L_007e07b4
L_007e0778:
    orr w2, w2, #0x10
L_007e077c:
    mov x3, #0x3100
    mov x1, #0
    movk x3, #0x7e, lsl #16
    str w2, [x3, #0x10]
L_007e078c:
    mov w2, w1
    add x2, x2, #0x10
    ldr x5, [x0, x1, lsl #3]
    add x1, x1, #1
    str x5, [x3, x2, lsl #3]
    cmp x1, #8
    b.ne L_007e078c
    dmb ishst
    str w4, [x3, #0xc0]
L_007e07b0:
    ret
L_007e07b4:
    cbnz w2, L_007e077c
    ldr x1, [x0, #0x30]
    stp x3, x1, [x0, #8]
    b full_af_buffer_gate
L_007e07c4:
    movk x3, #0x7e, lsl #16
    ldr w1, [x3, #0xc]
    add w1, w1, #1
    str w1, [x3, #0xc]
    b L_007e077c

.org 0x21000

.global full_af_buffer_rebase
.type full_af_buffer_rebase, %function
full_af_buffer_rebase:
    stp x16, x17, [sp, #-0x10]!
    ldr x16, [x0]
    add x16, x16, #0x4ad, lsl #12
    str x16, [x0]
    ldr x16, [x0, #0x20]
    add x16, x16, #0x4ad, lsl #12
    str x16, [x0, #0x20]
    ldp x16, x17, [sp], #0x10
    mov x3, #0x3100
    b L_007e07c4

.org 0x28000

.global full_pool_allocate_entry
.type full_pool_allocate_entry, %function
full_pool_allocate_entry:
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
    stp x18, xzr, [sp, #0x90]
    str x30, [sp, #0xa0]
    mrs x9, nzcv
    str x9, [sp, #0xa8]
    mov x0, sp
    mov x1, x27
    bl L_007e8150
    ldr x9, [sp, #0xa8]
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
    ldp x18, xzr, [sp, #0x90]
    ldr x30, [sp, #0xa0]
    add sp, sp, #0xb0
    mov x16, #0x2010
    movk x16, #0xe0ef, lsl #16
    blr x16
    mov x30, #0xee24
    movk x30, #0xe063, lsl #16
    mov x1, x26
    mov x2, x26
    mov x3, #0
    mov x16, #0xee30
    movk x16, #0xe063, lsl #16
    br x16

.global full_pool_address_entry
.type full_pool_address_entry, %function
full_pool_address_entry:
    ldp x16, x17, [sp], #0x10
    mov x0, #0xec4c
    movk x0, #0xe16f, lsl #16
    add x1, x11, x22
    add x11, x0, x11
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
    stp x18, xzr, [sp, #0x90]
    str x30, [sp, #0xa0]
    mrs x9, nzcv
    str x9, [sp, #0xa8]
    mov x0, sp
    mov x1, x27
    mov x2, x19
    mov x3, x22
    bl L_007e84b4
    ldr x9, [sp, #0xa8]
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
    ldp x18, xzr, [sp, #0x90]
    ldr x30, [sp, #0xa0]
    add sp, sp, #0xb0
    mov x16, #0xf140
    movk x16, #0xe063, lsl #16
    br x16
L_007e8150:
    sub sp, sp, #0xb0
    stp x29, x30, [sp, #0x60]
    nop
    adr x8, L_007e8ae0
    str x25, [sp, #0x70]
    mov w11, #1
    add x29, sp, #0x60
    stp x24, x23, [sp, #0x80]
    stp x22, x21, [sp, #0x90]
    stp x20, x19, [sp, #0xa0]
    mov w20, #0xf570
    movk w20, #0x22, lsl #16
    ldr w9, [x8]
    sub x10, x20, #0xf8
    add w9, w9, #1
    cmp x1, x10
    str w9, [x8]
    str w11, [x8, #8]
    b.ne L_007e8254
    ldr x8, [x0]
    mov x19, x0
    cmp x8, #0x21
    b.ne L_007e8254
    ldr x8, [x19, #8]
    mov w9, #0xe590
    movk w9, #0xe063, lsl #16
    cmp x8, x9
    b.ne L_007e8254
    ldr x8, [x19, #0x10]
    cmp x8, x20
    b.ne L_007e8254
    mov x8, xzr
    nop
    adr x24, L_007e8b10
    add x9, sp, #0x30
L_007e81dc:
    ldr w10, [x24, x8]
    str w10, [x9, x8]
    add x8, x8, #4
    cmp x8, #0x30
    b.ne L_007e81dc
    adrp x25, full_pool_allocate_entry
    mov w8, #2
    str w8, [x25, #0xae8]
    ldr w8, [sp, #0x30]
    cmp w8, #1
    b.ne L_007e8254
    ldr w8, [sp, #0x34]
    cmp w8, #1
    b.ne L_007e8254
    ldr w8, [sp, #0x38]
    cmp w8, #0x36
    b.ne L_007e8254
    ldr w8, [sp, #0x3c]
    cmp w8, #3
    b.ne L_007e8254
    ldr x21, [sp, #0x40]
    cbz x21, L_007e8254
    ldr x8, [sp, #0x48]
    cmp x21, x8
    b.ne L_007e8254
    ldr x22, [sp, #0x50]
    cbz x22, L_007e8254
    ldr x8, [x19, #8]
    cmp x22, x8
    b.ne L_007e8270
L_007e8254:
    ldp x20, x19, [sp, #0xa0]
    ldr x25, [sp, #0x70]
    ldp x22, x21, [sp, #0x90]
    ldp x24, x23, [sp, #0x80]
    ldp x29, x30, [sp, #0x60]
    add sp, sp, #0xb0
    ret
L_007e8270:
    tst x22, #3
    b.ne L_007e8254
    ldr x8, [sp, #0x58]
    nop
    adr x23, L_007e8b40
    cmp x8, x23
    b.ne L_007e8254
    mov w8, #3
    str w8, [x25, #0xae8]
    ldur w8, [x20, #-0x10]
    cmp w8, #0xe
    b.ne L_007e8254
    ldr x8, [x20]
    cbnz x8, L_007e8254
    bl L_007e83b0
    cbz w0, L_007e8254
    mov w8, #4
    str w8, [x25, #0xae8]
    adrp x8, full_pool_allocate_entry
    ldr w9, [x8, #0xb58]
    cmp w9, #1
    b.eq L_007e8254
    ldr w8, [x8, #0xb58]
    cmp w8, #2
    b.eq L_007e8254
    dmb sy
    mov x8, xzr
    mov x9, sp
L_007e82e0:
    ldr w10, [x24, x8]
    str w10, [x9, x8]
    add x8, x8, #4
    cmp x8, #0x30
    b.ne L_007e82e0
    mov w9, #5
    mov x8, xzr
    mov x10, sp
    str w9, [x25, #0xae8]
    add x9, sp, #0x30
L_007e8308:
    ldr w11, [x9, x8]
    ldr w12, [x10, x8]
    cmp w11, w12
    b.ne L_007e8254
    add x8, x8, #4
    cmp x8, #0x30
    b.ne L_007e8308
    ldur w8, [x20, #-0x10]
    cmp w8, #0xe
    b.ne L_007e8254
    ldr x8, [x20]
    cbnz x8, L_007e8254
    bl L_007e83b0
    cbz w0, L_007e8254
    ldp x9, x8, [x19, #8]
    str x9, [x23]
    str x8, [x23, #8]
    mov x8, #0x5631
    movk x8, #0x5249, lsl #16
    str x21, [x23, #0x10]
    movk x8, #0x5f50, lsl #32
    str wzr, [x23, #0x1c]
    movk x8, #0x4146, lsl #48
    str xzr, [x23, #0x20]
    str xzr, [x23, #0x28]
    str wzr, [x23, #0x30]
    str wzr, [x23, #0x34]
    str x8, [x23, #0x38]
    mov w8, #1
    dmb sy
    str w8, [x23, #0x18]
    mov w8, #0x2000
    stp x8, x22, [x19]
    adrp x8, full_pool_allocate_entry
    add x8, x8, #0xae4
    str x23, [x19, #0x10]
    ldr w9, [x8]
    add w9, w9, #1
    str w9, [x8]
    stur x21, [x8, #0xc]
    str wzr, [x8, #4]
    b L_007e8254
L_007e83b0:
    mov w8, #0x4000
    mov w10, #0x4152
    movk w8, #0x7c, lsl #16
    movk w10, #0x474f, lsl #16
    ldr w9, [x8]
    cmp w9, w10
    b.ne L_007e84ac
    ldr w8, [x8, #8]
    cmp w8, #4
    b.ne L_007e84ac
    mov w8, #0x4000
    mov w9, #0x5850
    movk w8, #0x7d, lsl #16
    movk w9, #0x334d, lsl #16
    ldr w10, [x8, #0x1000]
    cmp w10, w9
    b.ne L_007e84ac
    mov w11, #0x5004
    mov w10, #0x3202
    movk w11, #0x7d, lsl #16
    movk w10, #0x5058, lsl #16
    ldr w12, [x11]
    cmp w12, w10
    b.ne L_007e84ac
    ldr w11, [x11, #4]
    cmp w11, #4
    b.ne L_007e84ac
    ldr w11, [x8]
    cmp w11, w9
    b.ne L_007e84ac
    ldr w9, [x8, #4]
    cmp w9, w10
    b.ne L_007e84ac
    ldr w9, [x8, #8]
    cmp w9, #0x800
    b.ne L_007e84ac
    ldr w9, [x8, #0xc]
    cmp w9, #0x550
    b.ne L_007e84ac
    mov w9, #0xbd10
    movk w9, #0xe193, lsl #16
    ldr w9, [x9]
    cmp w9, #1
    b.ne L_007e84ac
    ldrb w9, [x8, #0x10]
    cmp w9, #0x40
    b.ne L_007e84ac
    mov x11, xzr
    nop
    adr x9, L_007e8ab4
L_007e8478:
    mov x10, x11
    cmp x11, #0x1f
    b.eq L_007e84a0
    add x11, x8, x10
    add x12, x9, x10
    ldrb w11, [x11, #0x11]
    ldrb w12, [x12, #1]
    cmp w11, w12
    add x11, x10, #1
    b.eq L_007e8478
L_007e84a0:
    cmp x10, #0x1e
    cset w0, hi
    ret
L_007e84ac:
    mov w0, wzr
    ret
L_007e84b4:
    sub sp, sp, #0x70
    stp x29, x30, [sp, #0x10]
    mov w10, #1
    add x29, sp, #0x10
    stp x28, x27, [sp, #0x20]
    stp x26, x25, [sp, #0x30]
    stp x24, x23, [sp, #0x40]
    stp x22, x21, [sp, #0x50]
    adrp x21, full_pool_allocate_entry
    add x21, x21, #0xaec
    stp x20, x19, [sp, #0x60]
    mov w22, #0xf570
    ldr w8, [x21, #0x1c]
    movk w22, #0x22, lsl #16
    sub x9, x22, #0xf8
    add w8, w8, #1
    cmp x1, x9
    str w8, [x21, #0x1c]
    str w10, [x21]
    b.ne L_007e8710
    mov w8, #0xeb98
    movk w8, #0xe16f, lsl #16
    cmp x3, x8
    b.ne L_007e8710
    mov x8, #0x4fa5
    mov x10, #0xc16c
    mov x20, x2
    movk x8, #0xa4fa, lsl #16
    movk x10, #0x6c16, lsl #16
    movk x8, #0xfa4f, lsl #32
    movk x10, #0x16c1, lsl #32
    movk x8, #0x4fa4, lsl #48
    movk x10, #0x16c, lsl #48
    mul x8, x2, x8
    ror x9, x8, #2
    ldur w8, [x22, #-0x10]
    cmp x9, x10
    b.hi L_007e8710
    cmp x20, #0x2d0
    b.hi L_007e8710
    cmp w8, #0xe
    b.ne L_007e8710
    mov w9, #0x1cd0
    ldr x8, [x0, #8]
    mov x19, x0
    movk w9, #0xe170, lsl #16
    add x9, x20, x9
    cmp x8, x9
    b.ne L_007e8710
    ldr x9, [x19, #0x58]
    add x8, x8, #0xb4
    cmp x9, x8
    b.ne L_007e8710
    ldr x8, [x22]
    mov x9, #0x1300000000000000
    mov w10, #2
    cmp x8, x9
    stur x8, [x21, #0xc]
    str w10, [x21]
    b.ne L_007e8710
    adrp x26, full_pool_allocate_entry
    mov w8, #3
    mov x9, #0x5631
    str w8, [x26, #0xaec]
    adrp x8, full_pool_allocate_entry
    movk x9, #0x5249, lsl #16
    ldr x8, [x8, #0xb78]
    movk x9, #0x5f50, lsl #32
    movk x9, #0x4146, lsl #48
    cmp x8, x9
    b.ne L_007e8710
    adrp x23, full_pool_allocate_entry
    ldr w8, [x23, #0xb58]
    cmp w8, #3
    b.ne L_007e8710
    adrp x24, full_pool_allocate_entry
    ldr w8, [x24, #0xb5c]
    cmp w8, #1
    b.ne L_007e8710
    adrp x25, full_pool_allocate_entry
    mov x9, #0x1300000000000000
    ldr x8, [x25, #0xb60]
    cmp x8, x9
    b.ne L_007e8710
    adrp x8, full_pool_allocate_entry
    ldr w8, [x8, #0xb74]
    cmp w8, #1
    b.ne L_007e8710
    adrp x8, full_pool_allocate_entry
    mov w9, #0xe590
    ldr x8, [x8, #0xb40]
    movk w9, #0xe063, lsl #16
    cmp x8, x9
    b.ne L_007e8710
    adrp x8, full_pool_allocate_entry
    ldr x8, [x8, #0xb48]
    cmp x8, x22
    b.ne L_007e8710
    adrp x27, full_pool_allocate_entry
    ldr x8, [x27, #0xb50]
    cbz x8, L_007e8710
    ldr x8, [x27, #0xb50]
    mov w28, #0x14c8
    mov x0, #0x1300000000000000
    movk w28, #0xe1b3, lsl #16
    str x8, [sp, #8]
    mov w8, #0x5cc0
    movk w8, #0xe0ef, lsl #16
    blr x8
    mov w8, #4
    cmp x0, x28
    stur x0, [x21, #0x14]
    str w8, [x21]
    b.ne L_007e8710
    ldr w8, [x28]
    cmp w8, #2, lsl #12
    b.ne L_007e8710
    mov w8, #5
    dmb sy
    mov x9, #0x1300000000000000
    str w8, [x26, #0xaec]
    ldr x8, [x22]
    cmp x8, x9
    b.ne L_007e8710
    ldur w8, [x22, #-0x10]
    cmp w8, #0xe
    b.ne L_007e8710
    ldr x8, [x27, #0xb50]
    ldr x9, [sp, #8]
    cmp x8, x9
    b.ne L_007e8710
    ldr w8, [x23, #0xb58]
    cmp w8, #3
    b.ne L_007e8710
    ldr w8, [x24, #0xb5c]
    cmp w8, #1
    b.ne L_007e8710
    ldr x8, [x25, #0xb60]
    mov x9, #0x1300000000000000
    cmp x8, x9
    b.ne L_007e8710
    nop
    adr x8, L_007e8730
    add x8, x20, x8
    str x8, [x19, #8]
    add x8, x8, #0xb4
    str x8, [x19, #0x58]
    ldr w8, [x21, #0x20]
    add w8, w8, #1
    str w8, [x21, #0x20]
    str wzr, [x21]
L_007e8710:
    ldp x20, x19, [sp, #0x60]
    ldp x22, x21, [sp, #0x50]
    ldp x24, x23, [sp, #0x40]
    ldp x26, x25, [sp, #0x30]
    ldp x28, x27, [sp, #0x20]
    ldp x29, x30, [sp, #0x10]
    add sp, sp, #0x70
    ret

/* Full-height allocation rows (kind, count, stride) and immutable component digest. */
L_007e8730:
    .long 0x00000005 /* data */
    .long 0x00000002 /* data */
    .long 0x0010ec40 /* data */
    .long 0x00000006 /* data */
    .long 0x00000002 /* data */
    .long 0x00043e40 /* data */
    .long 0x00000007 /* data */
    .long 0x00000002 /* data */
    .long 0x00000480 /* data */
    .long 0x00000008 /* data */
    .long 0x00000001 /* data */
    .long 0x003b8380 /* data */
    .long 0x00000002 /* data */
    .long 0x00000003 /* data */
    .long 0x00546000 /* data */

.org 0x28898
    .long 0x00000004 /* data */
    .long 0x00000003 /* data */
    .long 0x00140000 /* data */
    .long 0x0000000b /* data */
    .long 0x00000001 /* data */
    .long 0x02e7f800 /* data */
    .long 0x0000000c /* data */
    .long 0x00000001 /* data */
    .long 0x02e7f800 /* data */
    .long 0x00000003 /* data */
    .long 0x00000001 /* data */
    .long 0x02211f00 /* data */
    .long 0x0000000d /* data */
    .long 0x00000001 /* data */
    .long 0x0088cf80 /* data */

.org 0x28ab4
L_007e8ab4:
    .long 0xf68f3640 /* data */
    .long 0x1f9d2ffd /* data */
    .long 0x9fb82c8b /* data */
    .long 0x7c66f58e /* data */
    .long 0x51514e16 /* data */
    .long 0x2ddc07ae /* data */
    .long 0xb175a21c /* data */
    .long 0x0837d89e /* data */

.org 0x30000

.global full_af_kind_entry
.type full_af_kind_entry, %function
full_af_kind_entry:
    ldp x16, x17, [sp], #0x10
    sub sp, sp, #0x30
    stp x16, x17, [sp]
    str x30, [sp, #0x10]
    mrs x16, nzcv
    str x16, [sp, #0x18]
    adrp x16, full_af_kind_entry
    ldr w16, [x16, #0x110]
    cmp w16, #1
    b.ne L_007f0034
    cmp w0, #2, lsl #12
    b.ne L_007f0034
    mov w1, #3
L_007f0034:
    ldr x16, [sp, #0x18]
    msr nzcv, x16
    ldp x16, x17, [sp]
    mov x16, #0x3b10
    movk x16, #0xe0ef, lsl #16
    blr x16
    stp x16, x17, [sp]
    mrs x16, nzcv
    str x16, [sp, #0x18]
    adrp x16, full_af_kind_entry
    ldr w16, [x16, #0x110]
    cmp w16, #1
    b.ne L_007f007c
    mov x17, #0x14c8
    movk x17, #0xe1b3, lsl #16
    cmp x0, x17
    b.ne L_007f007c
    str wzr, [x19, #0x20]
L_007f007c:
    ldr x16, [sp, #0x18]
    msr nzcv, x16
    ldp x16, x17, [sp]
    add sp, sp, #0x30
    mov x20, x0
    ldr x1, [x21, #0x58]
    ldr w3, [x19]
    mov x30, #0x4d18
    movk x30, #0xe0ef, lsl #16
    mov x16, #0x4d24
    movk x16, #0xe0ef, lsl #16
    br x16

.global full_af_index_entry
.type full_af_index_entry, %function
full_af_index_entry:
    ldp x16, x17, [sp], #0x10
    stp x16, x17, [sp, #-0x20]!
    mrs x16, nzcv
    str x16, [sp, #0x10]
    adrp x16, full_af_kind_entry
    ldr w16, [x16, #0x110]
    cmp w16, #1
    b.ne L_007f00e0
    mov x16, #0x14c8
    movk x16, #0xe1b3, lsl #16
    cmp x20, x16
    b.ne L_007f00e0
    mov w1, #3
L_007f00e0:
    ldr x16, [sp, #0x10]
    msr nzcv, x16
    ldp x16, x17, [sp], #0x20
    ubfiz x3, x1, #4, #0x20
    ldr x4, [x21, #0x68]
    ldr x3, [x4, x3]
    sub x20, x20, x3
    mov x16, #0x4fb0
    movk x16, #0xe0ef, lsl #16
    br x16

.org 0x32000

.global full_request_entry
.type full_request_entry, %function
full_request_entry:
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
    stp x18, xzr, [sp, #0x90]
    str x30, [sp, #0xa0]
    mrs x9, nzcv
    str x9, [sp, #0xa8]
    mov x0, x19
    mov x1, x20
    bl L_007f21b4
    str x0, [sp, #8]
    ldr x9, [sp, #0xa8]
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
    ldp x18, xzr, [sp, #0x90]
    ldr x30, [sp, #0xa0]
    add sp, sp, #0xb0
    add x22, x22, #1
    mov x16, #0x3c20
    movk x16, #0xe0ef, lsl #16
    blr x16
    str w0, [x24], #4
    mov x30, #0x4d70
    movk x30, #0xe0ef, lsl #16
    mov x16, #0x4d74
    movk x16, #0xe0ef, lsl #16
    br x16

.global full_request_extent_entry
.type full_request_extent_entry, %function
full_request_extent_entry:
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
    stp x18, xzr, [sp, #0x90]
    str x30, [sp, #0xa0]
    mrs x9, nzcv
    str x9, [sp, #0xa8]
    mov x0, x19
    mov x1, x20
    mov w2, w23
    bl L_007f22b8
    cbnz x0, L_007f2168
    ldr x9, [sp, #0xa8]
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
    ldp x18, xzr, [sp, #0x90]
    ldr x30, [sp, #0xa0]
    add sp, sp, #0xb0
    cbnz w23, L_007f2150
    cbz w1, L_007f215c
    sub w1, w1, #1
    add x5, x20, #0x7e
    mov x16, #0x4d98
    movk x16, #0xe0ef, lsl #16
    br x16
L_007f2150:
    mov x16, #0x4e70
    movk x16, #0xe0ef, lsl #16
    br x16
L_007f215c:
    mov x16, #0x4e0c
    movk x16, #0xe0ef, lsl #16
    br x16
L_007f2168:
    ldr x9, [sp, #0xa8]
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
    ldp x18, xzr, [sp, #0x90]
    ldr x30, [sp, #0xa0]
    add sp, sp, #0xb0
    ldp x23, x24, [sp, #0x30]
    ldp x25, x26, [sp, #0x40]
    mov x16, #0x4fbc
    movk x16, #0xe0ef, lsl #16
    br x16
L_007f21b4:
    stp x29, x30, [sp, #-0x10]!
    adrp x8, full_request_entry
    mov x29, sp
    ldr w9, [x8, #0x490]
    add w9, w9, #1
    str w9, [x8, #0x490]
    bl L_007f21f8
    cbz w0, L_007f21ec
    adrp x8, full_request_entry
    mov x0, xzr
    ldr w9, [x8, #0x494]
    add w9, w9, #1
    str w9, [x8, #0x494]
    b L_007f21f0
L_007f21ec:
    mov w0, #1
L_007f21f0:
    ldp x29, x30, [sp], #0x10
    ret
L_007f21f8:
    mov x8, x0
    mov w0, wzr
    cbz x8, L_007f229c
    mov w9, #0x14c8
    movk w9, #0xe1b3, lsl #16
    cmp x1, x9
    b.ne L_007f229c
    stp x29, x30, [sp, #-0x10]!
    ldr w9, [x8]
    mov x29, sp
    cmp w9, #2, lsl #12
    b.ne L_007f2294
    ldr x9, [x8, #8]
    nop
    adr x10, L_007f22fc
    cmp x9, x10
    b.ne L_007f2294
    ldr x8, [x8, #0x10]
    nop
    adr x9, L_007e8b40
    cmp x8, x9
    b.ne L_007f2294
    nop
    adr x0, L_007e8b40
    bl L_007f23d8
    cbz w0, L_007f2298
    adrp x8, full_pool_allocate_entry
    ldr w8, [x8, #0xb58]
    cmp w8, #1
    b.ne L_007f2294
    adrp x8, full_pool_allocate_entry
    ldr w8, [x8, #0xb74]
    cbnz w8, L_007f2294
    adrp x8, full_pool_allocate_entry
    ldr w8, [x8, #0xb5c]
    cbnz w8, L_007f2294
    adrp x8, full_pool_allocate_entry
    ldr x8, [x8, #0xb60]
    cbz x8, L_007f22a0
L_007f2294:
    mov w0, wzr
L_007f2298:
    ldp x29, x30, [sp], #0x10
L_007f229c:
    ret
L_007f22a0:
    mov w8, #0xf560
    movk w8, #0x22, lsl #16
    ldr w8, [x8]
    cmp w8, #0xe
    cset w0, eq
    b L_007f2298
L_007f22b8:
    cbnz w2, L_007f22f4
    stp x29, x30, [sp, #-0x20]!
    str x19, [sp, #0x10]
    mov x29, sp
    mov x19, x0
    bl L_007f21f8
    cbz w0, L_007f22ec
    adrp x8, full_pool_allocate_entry
    str x19, [x8, #0xb68]
    adrp x8, full_request_entry
    ldr w9, [x8, #0x498]
    add w9, w9, #1
    str w9, [x8, #0x498]
L_007f22ec:
    ldr x19, [sp, #0x10]
    ldp x29, x30, [sp], #0x20
L_007f22f4:
    mov x0, xzr
    ret
L_007f22fc:
    stp x29, x30, [sp, #-0x20]!
    stp x20, x19, [sp, #0x10]
    mov x29, sp
    mov x20, x1
    mov x19, x0
    bl L_007f23d8
    cbz w0, L_007f2328
    ldr w8, [x19, #0x34]
    cbnz w8, L_007f2328
    ldr x8, [x19, #0x20]
    cbz x8, L_007f2348
L_007f2328:
    adrp x8, full_request_entry
    mov x0, xzr
    ldr w9, [x8, #0x4a4]
    add w9, w9, #1
    str w9, [x8, #0x4a4]
    ldp x20, x19, [sp, #0x10]
    ldp x29, x30, [sp], #0x20
    ret
L_007f2348:
    cbz x20, L_007f23c8
    mov w8, #0x5cc0
    mov x0, x20
    movk w8, #0xe0ef, lsl #16
    blr x8
    ldr w8, [x19, #0x18]
    cmp w8, #1
    b.ne L_007f2328
    mov w8, #0x14c8
    movk w8, #0xe1b3, lsl #16
    cmp x0, x8
    b.ne L_007f2328
    ldr w8, [x8]
    cmp w8, #2, lsl #12
    b.ne L_007f2328
    mov w8, #1
    mov w9, #3
    adrp x10, full_request_entry
    str w8, [x19, #0x1c]
    mov x1, x20
    str w9, [x19, #0x18]
    ldr w9, [x10, #0x49c]
    add w9, w9, #1
    str w9, [x10, #0x49c]
    str x20, [x19, #0x20]
    str w8, [x19, #0x34]
    dmb sy
    ldr x2, [x19]
    ldr x0, [x19, #8]
    ldp x20, x19, [sp, #0x10]
    ldp x29, x30, [sp], #0x20
    br x2
L_007f23c8:
    mov w8, #5
    str wzr, [x19, #0x1c]
    str w8, [x19, #0x18]
    b L_007f2328
L_007f23d8:
    adrp x8, full_request_entry
    ldr w9, [x8, #0x4a8]
    nop
    adr x8, L_007e8b40
    cmp x0, x8
    mov w0, wzr
    b.ne L_007f2478
    cmp w9, #1
    b.ne L_007f2478
    adrp x9, full_request_entry
    ldr x9, [x9, #0x4b0]
    cmp x9, x8
    b.ne L_007f247c
    adrp x8, full_request_entry
    ldr x9, [x8, #0x4b8]
    cbz x9, L_007f247c
    adrp x9, full_pool_allocate_entry
    ldr x9, [x9, #0xb50]
    ldr x8, [x8, #0x4b8]
    cmp x9, x8
    b.ne L_007f247c
    mov x9, #0x5631
    adrp x8, full_pool_allocate_entry
    movk x9, #0x5249, lsl #16
    ldr x8, [x8, #0xb78]
    movk x9, #0x5f50, lsl #32
    movk x9, #0x4146, lsl #48
    cmp x8, x9
    b.ne L_007f247c
    adrp x8, full_pool_allocate_entry
    mov w9, #0xe590
    ldr x8, [x8, #0xb40]
    movk w9, #0xe063, lsl #16
    cmp x8, x9
    b.ne L_007f247c
    adrp x8, full_pool_allocate_entry
    ldr x8, [x8, #0xb48]
    sub x8, x8, #0x22f, lsl #12
    cmp x8, #0x570
    cset w0, eq
L_007f2478:
    ret
L_007f247c:
    mov w0, wzr
    ret

.org 0x34000

.global fullheight_boot
.type fullheight_boot, %function
fullheight_boot:
    stp x29, x30, [sp, #-0x10]!
    mov x29, sp
    bl full_proxy_af_boot
    bl full_parent_install
    mov x16, #0x6000
    movk x16, #0x7f, lsl #16
    ldr w17, [x16, #8]
    cmp w17, #4
    b.ne L_007f4040
    ldr w17, [x16, #0xc]
    cbnz w17, L_007f4040
    ldr w17, [x16, #0x10]
    cmp w17, #0x1f
    b.ne L_007f4040
    ldp x29, x30, [sp], #0x10
    ret
L_007f4040:
    mov x16, #0x8b30
    movk x16, #0xe051, lsl #16
    blr x16
    mov x1, #0
    adr x2, L_007f4068
    mov w3, #0x619
    mov x16, #0x48c
    movk x16, #0xe145, lsl #16
    blr x16
L_007f4064:
    b L_007f4064

/* Installer diagnostic string: OG single parent install. */
L_007f4068:
    .long 0x7320474f /* data */
    .long 0x6c676e69 /* data */
    .long 0x61702065 /* data */
    .long 0x746e6572 /* data */
    .long 0x736e6920 /* data */
    .long 0x6c6c6174 /* data */

.org 0x34084

.global full_parent_install
.type full_parent_install, %function
full_parent_install:
    sub sp, sp, #0x70
    stp x29, x30, [sp, #0x10]
    adrp x8, L_007f6000
    mov w9, #0x4152
    stp x28, x27, [sp, #0x20]
    movk w9, #0x5046, lsl #16
    add x29, sp, #0x10
    stp x26, x25, [sp, #0x30]
    stp x24, x23, [sp, #0x40]
    stp x22, x21, [sp, #0x50]
    stp x20, x19, [sp, #0x60]
    ldr w8, [x8]
    cmp w8, w9
    mov w8, #0x4619
    movk w8, #0x5058, lsl #16
    b.ne L_007f41bc
    adrp x9, L_007f6000
    ldr w9, [x9, #4]
    cmp w9, w8
    b.ne L_007f4178
    adrp x8, L_007f6000
    ldr w8, [x8, #8]
    cmp w8, #4
    b.ne L_007f4178
    adrp x8, L_007f6000
    ldr w8, [x8, #0xc]
    cbnz w8, L_007f4178
    adrp x8, L_007f6000
    ldr w8, [x8, #0x10]
    cmp w8, #0x1f
    b.ne L_007f4178
    bl L_007f4a9c
    cbz w0, L_007f4178
    mov w8, #0x7868
    mov w9, #0x2000
    movk w8, #0xdffc, lsl #16
    movk w9, #0x7e, lsl #16
    ldr x8, [x8]
    orr x9, x9, #3
    cmp x8, x9
    b.ne L_007f4178
    mov x8, #-1
    adrp x9, fullheight_boot
    add x9, x9, #0xf10
L_007f4134:
    cmp x8, #3
    b.eq L_007f415c
    ldur x10, [x9, #-0x10]
    add x8, x8, #1
    ldr x10, [x10]
    ldr x11, [x9], #0x18
    cmp x10, x11
    b.eq L_007f4134
    cmp x8, #4
    b.lo L_007f4178
L_007f415c:
    mov w0, #1
    bl L_007f4c90
    cbz w0, L_007f4178
    mov w0, #1
    mov w1, wzr
    bl L_007f4d2c
    cbnz w0, L_007f4848
L_007f4178:
    nop
    adr x9, L_007f6000
    ldr w10, [x9, #0xc]
    and x8, x9, #0xffffffffffffffc0
    add x11, x9, #0x20
    cmp x8, x11
    orr w10, w10, #0x40
    str w10, [x9, #0xc]
    b.hs L_007f41b4
    adrp x9, L_007f6000
    add x9, x9, #0x20
L_007f41a4:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo L_007f41a4
L_007f41b4:
    dsb sy
    b L_007f4848
L_007f41bc:
    nop
    adr x19, L_007f6000
    str w9, [x19]
    str w8, [x19, #4]
    mov w8, #1
    str w8, [x19, #8]
    str wzr, [x19, #0xc]
    str wzr, [x19, #0x10]
    str w8, [x19, #0x14]
    str w8, [x19, #0x18]
    str wzr, [x19, #0x1c]
    bl L_007f4a9c
    cbz w0, L_007f4804
    mov w21, #0x7868
    mov w22, #0x701
    movk w21, #0xdffc, lsl #16
    movk w22, #0xe1a0, lsl #16
    ldr x8, [x21]
    cmp x8, x22
    b.ne L_007f47bc
    mov x8, #-1
    adrp x9, fullheight_boot
    add x9, x9, #0xf08
L_007f4218:
    cmp x8, #3
    b.eq L_007f4240
    ldp x10, x11, [x9, #-8]
    add x8, x8, #1
    add x9, x9, #0x18
    ldr x10, [x10]
    cmp x10, x11
    b.eq L_007f4218
    cmp x8, #4
    b.lo L_007f47bc
L_007f4240:
    mov w8, #0x4000
    mov w9, #0x703
    movk w8, #0x7e, lsl #16
    movk w9, #0xe0e0, lsl #16
    ldr x10, [x8]
    cmp x10, x9
    b.ne L_007f47bc
    mov w11, #0x5703
    add x8, x8, #8
    add x10, x9, #1, lsl #12
    mov x9, #-0x10
    movk w11, #0x7e, lsl #16
L_007f4270:
    cmp x9, #0x1ef
    b.eq L_007f42a0
    cmp x9, #0
    ldr x12, [x8], #8
    csel x13, x11, x10, eq
    add x9, x9, #1
    add x10, x10, #1, lsl #12
    cmp x12, x13
    b.eq L_007f4270
    add x8, x9, #0xf
    cmp x8, #0x1ff
    b.lo L_007f47bc
L_007f42a0:
    mov w23, #0x193
    mov x8, xzr
    nop
    adr x9, L_007f4e48
    movk w23, #0x100, lsl #16
L_007f42b4:
    add x11, x9, x8, lsl #4
    mov w14, #0x9dc5
    mov w10, wzr
    movk w14, #0x811c, lsl #16
    ldr x12, [x11]
    ldr w13, [x11, #8]
L_007f42cc:
    ldr w15, [x12, w10, uxtw]
    add w10, w10, #4
    cmp w10, w13
    eor w14, w15, w14
    mul w14, w14, w23
    b.lo L_007f42cc
    ldr w10, [x11, #0xc]
    cmp w14, w10
    b.ne L_007f4868
    add x8, x8, #1
    cmp x8, #6
    b.ne L_007f42b4
    mov w0, wzr
    mov w1, wzr
    bl L_007f4d2c
    cbz w0, L_007f48f8
    mov x8, xzr
    adrp x26, fullheight_boot
    add x26, x26, #0xf60
L_007f4318:
    add x10, x26, x8, lsl #5
    mov x11, xzr
    ldp x9, x10, [x10]
L_007f4324:
    ldr x12, [x9, x11]
    str x12, [x10, x11]
    add x11, x11, #8
    cmp x11, #1, lsl #12
    b.ne L_007f4324
    add x8, x8, #1
    cmp x8, #5
    b.ne L_007f4318
    mov w25, #0x2000
    mov x8, xzr
    add x9, x22, #2
    movk w25, #0x7e, lsl #16
L_007f4354:
    str x9, [x25, x8]
    add x8, x8, #8
    add x9, x9, #1, lsl #12
    cmp x8, #1, lsl #12
    b.ne L_007f4354
    mov w24, #0xa703
    mov x8, xzr
    adrp x9, L_007f5000
    add x9, x9, #0x18
    movk w24, #0x7e, lsl #16
    mov w10, #0x28
    adrp x11, L_007f5000
    add x11, x11, #0
    str x24, [x25, #0x988]
L_007f438c:
    mul x13, x8, x10
    mov x12, xzr
    ldr x14, [x11, x13]
    and x13, x14, #0xfffffffffffff000
    and x14, x14, #0xfff
L_007f43a0:
    lsl x15, x12, #5
    ldr x15, [x26, x15]
    cmp x13, x15
    b.ne L_007f43d4
    add x16, x26, x12, lsl #5
    mov x15, xzr
    ldr x16, [x16, #8]
    add x16, x14, x16
L_007f43c0:
    ldr w17, [x9, x15]
    str w17, [x16, x15]
    add x15, x15, #4
    cmp x15, #0x10
    b.ne L_007f43c0
L_007f43d4:
    add x12, x12, #1
    cmp x12, #5
    b.ne L_007f43a0
    add x8, x8, #1
    add x9, x9, #0x28
    cmp x8, #9
    b.ne L_007f438c
    mov x8, xzr
    adrp x9, L_007f5000
    add x9, x9, #0x168
L_007f43fc:
    ldr w10, [x9, x8]
    add x11, x24, x8
    add x8, x8, #4
    sub x11, x11, #0x23b
    cmp x8, #0x90
    str w10, [x11]
    b.ne L_007f43fc
    mov x8, xzr
L_007f441c:
    add x9, x26, x8, lsl #5
    ldr x10, [x9, #8]
    and x9, x10, #0xffffffffffffffc0
    add x10, x10, #1, lsl #12
L_007f442c:
    cmp x9, x10
    b.hs L_007f4440
    dc civac, x9
    add x9, x9, #0x40
    b L_007f442c
L_007f4440:
    dsb sy
    add x8, x8, #1
    cmp x8, #5
    b.ne L_007f441c
    sub x8, x25, #0x40
L_007f4454:
    add x8, x8, #0x40
    dc civac, x8
    add x9, x25, #0xfc0
    cmp x8, x9
    b.lo L_007f4454
    dsb sy
    mov w0, #1
    mov w1, #1
    bl L_007f4d2c
    cbz w0, L_007f48b0
    ldr x8, [x25]
    add x9, x22, #2
    cmp x8, x9
    b.ne L_007f48b0
    mov w10, #0x1703
    add x9, x25, #8
    mov x8, #-1
    movk w10, #0xe1a0, lsl #16
L_007f449c:
    cmp x8, #0x1fe
    b.eq L_007f44c8
    cmp x8, #0x12f
    ldr x11, [x9], #8
    csel x12, x24, x10, eq
    add x8, x8, #1
    add x10, x10, #1, lsl #12
    cmp x11, x12
    b.eq L_007f449c
    cmp x8, #0x1ff
    b.lo L_007f48b0
L_007f44c8:
    mov w0, wzr
    bl L_007f4c90
    cbz w0, L_007f48b0
    bl L_007f4a9c
    cbz w0, L_007f48b0
    ldr x8, [x21]
    cmp x8, x22
    b.ne L_007f48b0
    mov x8, #-1
    adrp x9, fullheight_boot
    add x9, x9, #0xf08
L_007f44f4:
    cmp x8, #3
    b.eq L_007f451c
    ldp x10, x11, [x9, #-8]
    add x8, x8, #1
    add x9, x9, #0x18
    ldr x10, [x10]
    cmp x10, x11
    b.eq L_007f44f4
    cmp x8, #4
    b.lo L_007f48b0
L_007f451c:
    mov x8, xzr
    adrp x9, fullheight_boot
    add x9, x9, #0xea8
L_007f4528:
    add x11, x9, x8, lsl #4
    ldr w10, [x11, #8]
    ldr x11, [x11]
    ubfx x12, x10, #2, #0x1e
    mov x13, x11
    cmp w12, #1
    csinc w12, w12, wzr, hi
L_007f4544:
    subs x12, x12, #1
    str wzr, [x13], #4
    b.ne L_007f4544
    and x12, x11, #0xffffffffffffffc0
    add x10, x11, x10
L_007f4558:
    cmp x12, x10
    b.hs L_007f456c
    dc civac, x12
    add x12, x12, #0x40
    b L_007f4558
L_007f456c:
    dsb sy
    add x8, x8, #1
    cmp x8, #4
    b.ne L_007f4528
    mov w8, #0x1703
    and x10, x19, #0xffffffffffffffc0
    mov w9, #3
    movk w8, #0xe1a0, lsl #16
    str x8, [sp]
    ldr w8, [x19, #0xc]
    str w8, [x19, #0xc]
    add x8, x19, #0x20
    dmb sy
    cmp x10, x8
    str w9, [x19, #8]
    b.hs L_007f45c8
    adrp x8, L_007f6000
    add x8, x8, #0x20
    mov x9, x10
L_007f45b8:
    dc civac, x9
    add x9, x9, #0x40
    cmp x9, x8
    b.lo L_007f45b8
L_007f45c8:
    str x10, [sp, #8]
    mov x27, xzr
    adrp x28, L_007f6000
    dsb sy
    ic ialluis
    dsb ish
    isb
L_007f45e4:
    adrp x8, fullheight_boot
    add x8, x8, #0xee8
    mov w9, #0x18
    madd x8, x27, x9, x8
    ldr x19, [x8]
    ldr x20, [x8, #0x10]
    mov x0, x19
    mov x1, x20
    bl L_007f4db8
    mov w8, #1
    ldr w9, [x28, #0x10]
    lsl w8, w8, w27
    orr w8, w9, w8
    str w8, [x28, #0x10]
    ldr x8, [x19]
    cmp x8, x20
    b.ne L_007f4940
    mov x8, xzr
    mov w9, wzr
L_007f4630:
    lsl x10, x8, #5
    mov x12, #-4
    ldr x11, [x26, x10]
    mov w10, #0x9dc5
    movk w10, #0x811c, lsl #16
L_007f4644:
    add x13, x11, x12
    add x12, x12, #4
    ldr w13, [x13, #4]
    cmp x12, #0xffc
    eor w10, w13, w10
    mul w10, w10, w23
    b.lo L_007f4644
    add x11, x26, x8, lsl #5
    ldr w12, [x28, #0x10]
    ldr w13, [x11, #0x18]
    lsr w12, w12, w13
    add x13, x11, #0x14
    add x11, x11, #0x10
    tst w12, #1
    csel x11, x11, x13, eq
    ldr w11, [x11]
    cmp w10, w11
    b.ne L_007f46a0
    cmp x8, #3
    add x8, x8, #1
    cset w9, hi
    cmp x8, #5
    b.ne L_007f4630
L_007f46a0:
    tbz w9, #0, L_007f4940
    add x27, x27, #1
    cmp x27, #5
    b.ne L_007f45e4
    bl L_007f4a9c
    cbz w0, L_007f4940
    ldr x8, [x21]
    add x9, x25, #3
    cmp x8, x9
    b.ne L_007f4940
    mov x8, #-1
    adrp x9, fullheight_boot
    add x9, x9, #0xf10
L_007f46d4:
    cmp x8, #3
    b.eq L_007f46fc
    ldur x10, [x9, #-0x10]
    add x8, x8, #1
    ldr x10, [x10]
    ldr x11, [x9], #0x18
    cmp x10, x11
    b.eq L_007f46d4
    cmp x8, #4
    b.lo L_007f4940
L_007f46fc:
    mov w0, #1
    bl L_007f4c90
    cbz w0, L_007f4940
    ldr x8, [x25]
    add x9, x22, #2
    cmp x8, x9
    b.ne L_007f4940
    add x9, x25, #8
    mov x8, #-1
L_007f4720:
    cmp x8, #0x1fe
    b.eq L_007f4754
    ldr x10, [x9], #8
    ldr x12, [sp]
    cmp x8, #0x12f
    add x8, x8, #1
    csel x11, x24, x12, eq
    add x12, x12, #1, lsl #12
    cmp x10, x11
    str x12, [sp]
    b.eq L_007f4720
    cmp x8, #0x1ff
    b.lo L_007f4940
L_007f4754:
    mov w0, #1
    mov w1, wzr
    bl L_007f4d2c
    cbz w0, L_007f4940
    ic ialluis
    dsb ish
    isb
    adrp x8, L_007f6000
    add x8, x8, #8
    ldr w9, [x8, #4]
    mov w10, #4
    str w9, [x8, #4]
    add x9, x8, #0x18
    dmb sy
    ldr x11, [sp, #8]
    str w10, [x8]
    cmp x11, x9
    b.hs L_007f47b4
    adrp x8, L_007f6000
    add x8, x8, #0x20
L_007f47a4:
    dc civac, x11
    add x11, x11, #0x40
    cmp x11, x8
    b.lo L_007f47a4
L_007f47b4:
    dsb sy
    b L_007f4848
L_007f47bc:
    ldr w8, [x19, #0xc]
    add x9, x19, #0x20
    mov w10, #2
    orr w8, w8, #2
    str w8, [x19, #0xc]
    and x8, x19, #0xffffffffffffffc0
    dmb sy
    cmp x8, x9
    str w10, [x19, #8]
    b.hs L_007f47fc
    adrp x9, L_007f6000
    add x9, x9, #0x20
L_007f47ec:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo L_007f47ec
L_007f47fc:
    dsb sy
    b L_007f4848
L_007f4804:
    ldr w8, [x19, #0xc]
    add x9, x19, #0x20
    mov w10, #2
    orr w8, w8, #1
    str w8, [x19, #0xc]
    and x8, x19, #0xffffffffffffffc0
    dmb sy
    cmp x8, x9
    str w10, [x19, #8]
    b.hs L_007f4844
    adrp x9, L_007f6000
    add x9, x9, #0x20
L_007f4834:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo L_007f4834
L_007f4844:
    dsb sy
L_007f4848:
    ldp x20, x19, [sp, #0x60]
    ldp x22, x21, [sp, #0x50]
    ldp x24, x23, [sp, #0x40]
    ldp x26, x25, [sp, #0x30]
    ldp x28, x27, [sp, #0x20]
    ldp x29, x30, [sp, #0x10]
    add sp, sp, #0x70
    ret
L_007f4868:
    ldr w8, [x19, #0xc]
    add x9, x19, #0x20
    mov w10, #2
    orr w8, w8, #0x80
    str w8, [x19, #0xc]
    and x8, x19, #0xffffffffffffffc0
    dmb sy
    cmp x8, x9
    str w10, [x19, #8]
    b.hs L_007f48a8
    adrp x9, L_007f6000
    add x9, x9, #0x20
L_007f4898:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo L_007f4898
L_007f48a8:
    dsb sy
    b L_007f4848
L_007f48b0:
    ldr w8, [x19, #0xc]
    add x9, x19, #0x20
    mov w10, #2
    orr w8, w8, #8
    str w8, [x19, #0xc]
    and x8, x19, #0xffffffffffffffc0
    dmb sy
    cmp x8, x9
    str w10, [x19, #8]
    b.hs L_007f48f0
    adrp x9, L_007f6000
    add x9, x9, #0x20
L_007f48e0:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo L_007f48e0
L_007f48f0:
    dsb sy
    b L_007f4848
L_007f48f8:
    ldr w8, [x19, #0xc]
    add x9, x19, #0x20
    mov w10, #2
    orr w8, w8, #4
    str w8, [x19, #0xc]
    and x8, x19, #0xffffffffffffffc0
    dmb sy
    cmp x8, x9
    str w10, [x19, #8]
    b.hs L_007f4938
    adrp x9, L_007f6000
    add x9, x9, #0x20
L_007f4928:
    dc civac, x8
    add x8, x8, #0x40
    cmp x8, x9
    b.lo L_007f4928
L_007f4938:
    dsb sy
    b L_007f4848
L_007f4940:
    adrp x8, L_007f6000
    ldr w9, [x8, #0xc]
    orr w9, w9, #0x10
    str w9, [x8, #0xc]
    bl L_007f8640
    adrp x23, fullheight_boot
    add x23, x23, #0xf50
    mov w24, #5
    mov w25, #1
L_007f4964:
    sub x24, x24, #1
    ldr w8, [x28, #0x10]
    lsl w26, w25, w24
    tst w8, w26
    b.eq L_007f49a0
    ldp x19, x20, [x23, #-8]
    mov x0, x19
    mov x1, x20
    bl L_007f4db8
    ldr x8, [x19]
    cmp x8, x20
    b.ne L_007f49a0
    ldr w8, [x28, #0x10]
    bic w8, w8, w26
    str w8, [x28, #0x10]
L_007f49a0:
    sub x23, x23, #0x18
    cbnz x24, L_007f4964
    ic ialluis
    dsb ish
    isb
    adrp x8, L_007f6000
    add x8, x8, #0x10
    ldr w9, [x8, #0xc]
    add w9, w9, #1
    str w9, [x8, #0xc]
    ldr w8, [x8]
    cbz w8, L_007f4a24
L_007f49d0:
    mov w8, #0x20
    mov w9, #6
L_007f49d8:
    adrp x10, L_007f6000
    add x10, x10, #8
    ldr w11, [x10, #4]
    orr w8, w11, w8
    str w8, [x10, #4]
    add x8, x10, #0x18
    dmb sy
    ldr x11, [sp, #8]
    str w9, [x10]
    cmp x11, x8
    b.hs L_007f4a1c
    adrp x8, L_007f6000
    add x8, x8, #0x20
L_007f4a0c:
    dc civac, x11
    add x11, x11, #0x40
    cmp x11, x8
    b.lo L_007f4a0c
L_007f4a1c:
    dsb sy
    b L_007f4848
L_007f4a24:
    bl L_007f4a9c
    cbz w0, L_007f49d0
    ldr x8, [x21]
    cmp x8, x22
    b.ne L_007f49d0
    mov x8, #-1
    adrp x9, fullheight_boot
    add x9, x9, #0xf08
L_007f4a44:
    cmp x8, #3
    b.eq L_007f4a6c
    ldp x10, x11, [x9, #-8]
    add x8, x8, #1
    add x9, x9, #0x18
    ldr x10, [x10]
    cmp x10, x11
    b.eq L_007f4a44
    cmp x8, #4
    b.lo L_007f49d0
L_007f4a6c:
    mov w0, wzr
    bl L_007f4c90
    cbz w0, L_007f49d0
    mov w0, wzr
    mov w1, wzr
    bl L_007f4d2c
    cmp w0, #0
    mov w9, #5
    cset w8, eq
    cinc w9, w9, eq
    lsl w8, w8, #5
    b L_007f49d8
L_007f4a9c:
    mrs x8, currentel
    cmp x8, #4
    b.ne L_007f4c88
    mov w8, #0x4000
    mov w10, #0x4152
    movk w8, #0x7c, lsl #16
    movk w10, #0x474f, lsl #16
    ldr w9, [x8]
    cmp w9, w10
    b.ne L_007f4c88
    ldr w9, [x8, #8]
    cmp w9, #4
    b.ne L_007f4c88
    ldr w8, [x8, #0xc]
    cbnz w8, L_007f4c88
    mov w8, #0xbd10
    movk w8, #0xe193, lsl #16
    ldr w8, [x8]
    cmp w8, #1
    b.ne L_007f4c88
    mov w8, #0x5000
    mov w10, #0x5850
    movk w8, #0x7d, lsl #16
    movk w10, #0x334d, lsl #16
    ldr w9, [x8]
    cmp w9, w10
    b.ne L_007f4c88
    ldr w10, [x8, #4]
    mov w9, #0x3202
    movk w9, #0x5058, lsl #16
    cmp w10, w9
    b.ne L_007f4c88
    ldr w10, [x8, #8]
    cmp w10, #4
    b.ne L_007f4c88
    ldr w8, [x8, #0xc]
    cbnz w8, L_007f4c88
    mov w8, #0x3000
    mov w11, #0x4144
    movk w8, #0x7e, lsl #16
    movk w11, #0x3646, lsl #16
    ldr w10, [x8]
    cmp w10, w11
    b.ne L_007f4c88
    ldr w10, [x8, #4]
    add w9, w9, #0xf04
    cmp w10, w9
    b.ne L_007f4c88
    ldr w9, [x8, #8]
    cmp w9, #4
    b.ne L_007f4c88
    ldr w9, [x8, #0xc]
    cbnz w9, L_007f4c88
    ldr w8, [x8, #0x14]
    cmp w8, #3
    b.ne L_007f4c88
    mov w8, #0x7818
    mov w10, #0x7003
    movk w8, #0xdffc, lsl #16
    movk w10, #0xdffc, lsl #16
    ldr x9, [x8, #0xa00]
    cmp x9, x10
    b.ne L_007f4c88
    ldr x9, [x8]
    sub x9, x9, #0x7de, lsl #12
    cmp x9, #3
    b.ne L_007f4c88
    ldr x8, [x8, #0x20]
    mov w9, #0x4003
    movk w9, #0x7e, lsl #16
    cmp x8, x9
    b.ne L_007f4c88
    ldur x8, [x9, #0x85]
    sub x8, x8, #0x7e5, lsl #12
    cmp x8, #0x703
    b.ne L_007f4c88
    mov w8, #0x1000
    mov w11, #0x2010
    movk w8, #0xe0e1, lsl #16
    movk w11, #0xd280, lsl #16
    ldr w10, [x8, #0xde0]
    cmp w10, w11
    b.ne L_007f4c88
    ldr w10, [x8, #0xde4]
    mov w11, #0xfd0
    movk w11, #0xf2a0, lsl #16
    cmp w10, w11
    b.ne L_007f4c88
    ldr w10, [x8, #0xde8]
    mov w11, #0x200
    movk w11, #0xd61f, lsl #16
    cmp w10, w11
    b.ne L_007f4c88
    mov w10, #0x9dc5
    mov w11, #0x193
    mov w13, #0x9dc5
    mov x12, xzr
    movk w10, #0x811c, lsl #16
    movk w11, #0x100, lsl #16
    movk w13, #0x811c, lsl #16
L_007f4c2c:
    add x14, x9, x12
    cmp x12, #0xffc
    add x12, x12, #4
    add x14, x14, #0xffd
    ldr w14, [x14]
    eor w13, w14, w13
    mul w13, w13, w11
    b.lo L_007f4c2c
    mov w9, #0x3896
    movk w9, #0xed4d, lsl #16
    cmp w13, w9
    b.ne L_007f4c88
    mov x12, #-4
L_007f4c60:
    add x13, x12, x8
    add x12, x12, #4
    ldr w13, [x13, #4]
    cmp x12, #0xffc
    eor w10, w13, w10
    mul w10, w10, w11
    b.lo L_007f4c60
    cmp w10, w9
    cset w0, eq
    ret
L_007f4c88:
    mov w0, wzr
    ret
L_007f4c90:
    mov w9, #0x4000
    mov w10, #0x703
    movk w9, #0x7e, lsl #16
    movk w10, #0xe0e0, lsl #16
    ldr x8, [x9]
    cmp x8, x10
    b.ne L_007f4d24
    mov w8, #0x5703
    mov x12, xzr
    add x9, x9, #8
    movk w8, #0x7e, lsl #16
    add x10, x10, #1, lsl #12
L_007f4cc0:
    mov x11, x12
    cmp x12, #0x1ff
    b.eq L_007f4d18
    cmp w0, #0
    add x15, x8, #1, lsl #12
    cset w12, ne
    cmp x11, #0x10
    csel x13, x8, x10, eq
    cmp x11, #0xf3
    add x10, x10, #1, lsl #12
    cset w14, eq
    tst w12, w14
    csel x13, x15, x13, ne
    cmp x11, #0x29
    add x15, x8, #6, lsl #12
    cset w14, eq
    tst w12, w14
    ldr x12, [x9], #8
    csel x13, x15, x13, ne
    cmp x12, x13
    add x12, x11, #1
    b.eq L_007f4cc0
L_007f4d18:
    cmp x11, #0x1fe
    cset w0, hi
    ret
L_007f4d24:
    mov w0, wzr
    ret
L_007f4d2c:
    mov w11, #0x193
    mov x8, xzr
    mov w9, wzr
    adrp x10, fullheight_boot
    add x10, x10, #0xf60
    movk w11, #0x100, lsl #16
L_007f4d44:
    add x12, x10, x8, lsl #5
    cmp w1, #0
    mov x15, #-4
    add x13, x12, #8
    csel x13, x12, x13, eq
    ldr x14, [x13]
    mov w13, #0x9dc5
    movk w13, #0x811c, lsl #16
L_007f4d64:
    add x16, x14, x15
    add x15, x15, #4
    ldr w16, [x16, #4]
    cmp x15, #0xffc
    eor w13, w16, w13
    mul w13, w13, w11
    b.lo L_007f4d64
    add x14, x12, #0x14
    add x12, x12, #0x10
    cmp w0, #0
    csel x12, x12, x14, eq
    ldr w12, [x12]
    cmp w13, w12
    b.ne L_007f4db0
    cmp x8, #3
    add x8, x8, #1
    cset w9, hi
    cmp x8, #5
    b.ne L_007f4d44
L_007f4db0:
    and w0, w9, #1
    ret
L_007f4db8:
    mrs x8, daif
    msr daifset, #0xf
    mov x9, x0
    and x10, x0, #0xffffffffffffffc0
    str xzr, [x9], #8
    cmp x10, x9
    b.hs L_007f4e14
    mov x11, x10
L_007f4dd8:
    dc civac, x11
    add x11, x11, #0x40
    cmp x11, x9
    b.lo L_007f4dd8
    dsb sy
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    str x1, [x0]
L_007f4e00:
    dc civac, x10
    add x10, x10, #0x40
    cmp x10, x9
    b.lo L_007f4e00
    b L_007f4e2c
L_007f4e14:
    dsb sy
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    str x1, [x0]
L_007f4e2c:
    dsb sy
    dsb ishst
    tlbi vmalle1is
    dsb ish
    isb
    msr daif, x8
    ret

/* Component address/length/checksum records, state extents, and shadow-page descriptors. */
L_007f4e48:
    .long 0x007e8000 /* data */

.org 0x34e50
    .long 0x00000730 /* data */
    .long 0x220e28db /* data */
    .long 0x007e8730 /* data */

.org 0x34e60
    .long 0x000003a4 /* data */
    .long 0xc7bb2377 /* data */
    .long 0x007f0000 /* data */

.org 0x34e70
    .long 0x00000108 /* data */
    .long 0x49b03dea /* data */
    .long 0x007f2000 /* data */

.org 0x34e80
    .long 0x00000484 /* data */
    .long 0x24c1d595 /* data */
    .long 0x007f8000 /* data */

.org 0x34e90
    .long 0x000012b0 /* data */
    .long 0x735e595c /* data */
    .long 0x007f92b0 /* data */

.org 0x34ea0
    .long 0x000000c0 /* data */
    .long 0x8734c145 /* data */
    .long 0x007e8ae0 /* data */

.org 0x34eb0
    .long 0x000000a0 /* data */

.org 0x34eb8
    .long 0x007f0110 /* data */

.org 0x34ec0
    .long 0x00000004 /* data */

.org 0x34ec8
    .long 0x007f2490 /* data */

.org 0x34ed0
    .long 0x00000030 /* data */

.org 0x34ed8
    .long 0x007f9370 /* data */

.org 0x34ee0
    .long 0x000000c8 /* data */

.org 0x34ee8
    .long 0xdffc7868 /* data */

.org 0x34ef0
    .long 0xe1a00701 /* data */

.org 0x34ef8
    .long 0x007e2003 /* data */

.org 0x34f00
    .long 0x007de1f8 /* data */

.org 0x34f08
    .long 0xe063f703 /* data */

.org 0x34f10
    .long 0x007e9703 /* data */

.org 0x34f18
    .long 0x007de1f0 /* data */

.org 0x34f20
    .long 0xe063e703 /* data */

.org 0x34f28
    .long 0x007e7703 /* data */

.org 0x34f30
    .long 0x007e47a0 /* data */

.org 0x34f38
    .long 0xe0ef4703 /* data */

.org 0x34f40
    .long 0x007e6703 /* data */

.org 0x34f48
    .long 0x007e4150 /* data */

.org 0x34f50
    .long 0xe0e2a703 /* data */

.org 0x34f58
    .long 0x007eb703 /* data */

/* Native-page address, RAM shadow, fingerprint and page index records. */

.org 0x34f60
L_007f4f60:
    .long 0xe1b31000 /* data */

.org 0x34f68
    .long 0x007ea000 /* data */

.org 0x34f70
    .long 0xf3c0c4fa /* data */
    .long 0x886c8c26 /* data */

.org 0x34f80
    .long 0xe063f000 /* data */

.org 0x34f88
    .long 0x007e9000 /* data */

.org 0x34f90
    .long 0x7b329bb2 /* data */
    .long 0xe2f39586 /* data */
    .long 0x00000001 /* data */

.org 0x34fa0
    .long 0xe063e000 /* data */

.org 0x34fa8
    .long 0x007e7000 /* data */

.org 0x34fb0
    .long 0xd47d040f /* data */
    .long 0xe5daefeb /* data */
    .long 0x00000002 /* data */

.org 0x34fc0
    .long 0xe0ef4000 /* data */

.org 0x34fc8
    .long 0x007e6000 /* data */

.org 0x34fd0
    .long 0x1e098f69 /* data */
    .long 0xa47016ec /* data */
    .long 0x00000003 /* data */

.org 0x34fe0
    .long 0xe0e2a000 /* data */

.org 0x34fe8
    .long 0x007eb000 /* data */

.org 0x34ff0
    .long 0xbd233227 /* data */
    .long 0x3ae626bf /* data */
    .long 0x00000004 /* data */

/* Hook records: native site u64; expected 16-byte signature; assembled 16-byte replacement. */

.org 0x35000
L_007f5000:
    .long 0xe0ef4d14 /* data */

.org 0x35008
    .long 0x97fffb7f /* data */
    .long 0xaa0003f4 /* data */
    .long 0xf9402ea1 /* data */
    .long 0xb9400263 /* data */
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0
    movk x16, #0x7f, lsl #16
    br x16
    .long 0xe0ef4fa0 /* data */

.org 0x35030
    .long 0xd37c7c23 /* data */
    .long 0xf94036a4 /* data */
    .long 0xf8636883 /* data */
    .long 0xcb030294 /* data */
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0xac
    movk x16, #0x7f, lsl #16
    br x16
    .long 0xe0ef4d64 /* data */

.org 0x35058
    .long 0x52800021 /* data */
    .long 0x910006d6 /* data */
    .long 0x97fffbad /* data */
    .long 0xb8004700 /* data */
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x2000
    movk x16, #0x7f, lsl #16
    br x16
    .long 0xe0ef4d88 /* data */

.org 0x35080
    .long 0x35000757 /* data */
    .long 0x34000401 /* data */
    .long 0x51000421 /* data */
    .long 0x9101fa85 /* data */
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x20ac
    movk x16, #0x7f, lsl #16
    br x16
    .long 0xe063ee20 /* data */

.org 0x350a8
    .long 0x9422cc7c /* data */
    .long 0xaa1a03e1 /* data */
    .long 0xaa1a03e2 /* data */
    .long 0xd2800003 /* data */
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x8000
    movk x16, #0x7e, lsl #16
    br x16
    .long 0xe063f130 /* data */

.org 0x350d0
    .long 0xf00085e0 /* data */
    .long 0x91313000 /* data */
    .long 0x8b160161 /* data */
    .long 0x8b0b000b /* data */
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x80ac
    movk x16, #0x7e, lsl #16
    br x16
    .long 0xe063ecf0 /* data */

.org 0x350f8
    .long 0xa9b37bfd /* data */
    .long 0x910003fd /* data */
    .long 0xa9025bf5 /* data */
    .long 0xaa0003f6 /* data */
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x8000
    movk x16, #0x7f, lsl #16
    br x16
    .long 0xe063e7d0 /* data */

.org 0x35120
    .long 0xa9bd7bfd /* data */
    .long 0x12800a20 /* data */
    .long 0xb0012fa2 /* data */
    .long 0x910fc042 /* data */
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x814c
    movk x16, #0x7f, lsl #16
    br x16
    .long 0xe0e2a580 /* data */

.org 0x35148
    .long 0xaa1303e0 /* data */
    .long 0x94005c8f /* data */
    .long 0x910183e1 /* data */
    .long 0x910243e0 /* data */
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x80a8
    movk x16, #0x7f, lsl #16
    br x16

/* Pool/geometry descriptor constants and terminal property IDs. */
L_007f5168:
    .long 0x00002000 /* data */
    .long 0x00000003 /* data */

.org 0x35178
    .long 0x284a0000 /* data */
    .long 0x12000001 /* data */
    .long 0x01630400 /* data */

.org 0x35190
    .long 0x12720000 /* data */
    .long 0x12000002 /* data */
    .long 0x00055800 /* data */

.org 0x351a8
    .long 0x292fd000 /* data */
    .long 0x12000003 /* data */
    .long 0x0c305000 /* data */

.org 0x351e8
    .long 0x00220021 /* data */
    .long 0xffff0042 /* data */
    .long 0x0000ffff /* data */

.org 0x36800

.global full_af_buffer_gate
.type full_af_buffer_gate, %function
full_af_buffer_gate:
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
    mov x16, x0
    ldr x0, [x16]
    ldr x1, [x16, #0x20]
    bl L_007f81e0
    cbz w0, L_007f6880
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
    b full_af_buffer_rebase
L_007f6880:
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
    mov x3, #0x3100
    b L_007e07c4

.org 0x38000

.global full_capture_entry
.type full_capture_entry, %function
full_capture_entry:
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
    stp x18, xzr, [sp, #0x90]
    str x30, [sp, #0xa0]
    mrs x9, nzcv
    str x9, [sp, #0xa8]
    ldr x16, [sp, #0xa0]
    mov x17, #0xa56c
    movk x17, #0xe0e2, lsl #16
    cmp x16, x17
    b.ne L_007f8054
    bl L_007f8830
L_007f8054:
    ldr x9, [sp, #0xa8]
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
    ldp x18, xzr, [sp, #0x90]
    ldr x30, [sp, #0xa0]
    add sp, sp, #0xb0
    stp x29, x30, [sp, #-0xd0]!
    mov x29, sp
    stp x21, x22, [sp, #0x20]
    mov x22, x0
    mov x16, #0xed00
    movk x16, #0xe063, lsl #16
    br x16

.global full_capture_prepare_entry
.type full_capture_prepare_entry, %function
full_capture_prepare_entry:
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
    stp x18, xzr, [sp, #0x90]
    str x30, [sp, #0xa0]
    mrs x9, nzcv
    str x9, [sp, #0xa8]
    bl L_007f8b5c
    ldr x9, [sp, #0xa8]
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
    ldp x18, xzr, [sp, #0x90]
    ldr x30, [sp, #0xa0]
    add sp, sp, #0xb0
    mov x0, x19
    mov x16, #0x17c0
    movk x16, #0xe0e4, lsl #16
    blr x16
    mov x30, #0xa588
    movk x30, #0xe0e2, lsl #16
    add x1, sp, #0x60
    add x0, sp, #0x90
    mov x16, #0xa590
    movk x16, #0xe0e2, lsl #16
    br x16

.global full_capture_cleanup_entry
.type full_capture_cleanup_entry, %function
full_capture_cleanup_entry:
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
    stp x18, xzr, [sp, #0x90]
    str x30, [sp, #0xa0]
    mrs x9, nzcv
    str x9, [sp, #0xa8]
    bl L_007f86a0
    ldr x9, [sp, #0xa8]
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
    ldp x18, xzr, [sp, #0x90]
    ldr x30, [sp, #0xa0]
    add sp, sp, #0xb0
    stp x29, x30, [sp, #-0x30]!
    mov w0, #-0x52
    mov x2, #0x33f0
    movk x2, #0xe2c3, lsl #16
    mov x16, #0xe7e0
    movk x16, #0xe063, lsl #16
    br x16
L_007f81e0:
    stp x29, x30, [sp, #-0x60]!
    str x28, [sp, #0x10]
    mov x29, sp
    stp x26, x25, [sp, #0x20]
    stp x24, x23, [sp, #0x30]
    stp x22, x21, [sp, #0x40]
    stp x20, x19, [sp, #0x50]
    sub sp, sp, #0x1f0
    adrp x8, L_007f9000
    mov x20, x0
    add x0, sp, #0xf8
    ldr w9, [x8, #0x418]
    mov x19, x1
    add w9, w9, #1
    str w9, [x8, #0x418]
    bl L_007f9024
    ldrb w8, [sp, #0x190]
    tbnz w8, #0, L_007f8280
    ldr x21, [sp, #0x100]
    cbz x21, L_007f8280
    ldr x8, [sp, #0xf8]
    cmp x21, x8
    b.ne L_007f8280
    mov w22, #0x6000
    mov w23, #0x4152
    movk w22, #0x7f, lsl #16
    movk w23, #0x5046, lsl #16
    ldr w8, [x22]
    cmp w8, w23
    b.ne L_007f8280
    ldr w8, [x22, #4]
    mov w24, #0x4619
    movk w24, #0x5058, lsl #16
    cmp w8, w24
    b.ne L_007f8280
    ldr w8, [x22, #8]
    cmp w8, #4
    b.ne L_007f8280
    ldr w8, [x22, #0xc]
    cbz w8, L_007f82c0
L_007f8280:
    mov w0, wzr
    mov w8, #2
L_007f8288:
    adrp x9, L_007f9000
    add x9, x9, #0x3f8
    str w8, [x9]
    ldr w8, [x9, #0x28]
    add w8, w8, #1
    str w8, [x9, #0x28]
L_007f82a0:
    add sp, sp, #0x1f0
    ldp x20, x19, [sp, #0x50]
    ldr x28, [sp, #0x10]
    ldp x22, x21, [sp, #0x40]
    ldp x24, x23, [sp, #0x30]
    ldp x26, x25, [sp, #0x20]
    ldp x29, x30, [sp], #0x60
    ret
L_007f82c0:
    ldr w8, [sp, #0x194]
    cmp w8, #1
    b.ne L_007f859c
    ldr x9, [sp, #0x108]
    mov x8, #0x1300000000000000
    cmp x9, x8
    b.ne L_007f859c
    ldr x9, [sp, #0x178]
    cmp x9, x8
    b.ne L_007f859c
    ldr x8, [sp, #0x110]
    cmp x8, x21
    b.ne L_007f859c
    ldr x8, [sp, #0x118]
    mov x9, #0x1300000000000000
    cmp x8, x9
    b.ne L_007f859c
    mov x9, #0x5631
    ldr x8, [sp, #0x120]
    movk x9, #0x5249, lsl #16
    movk x9, #0x5f50, lsl #32
    movk x9, #0x4146, lsl #48
    cmp x8, x9
    b.ne L_007f859c
    ldr w8, [sp, #0x198]
    cmp w8, #3
    b.ne L_007f859c
    ldr w8, [sp, #0x19c]
    cmp w8, #1
    b.ne L_007f859c
    ldr w8, [sp, #0x1a0]
    cmp w8, #1
    b.ne L_007f859c
    ldr x8, [sp, #0x128]
    mov w9, #0xe590
    movk w9, #0xe063, lsl #16
    cmp x8, x9
    b.ne L_007f859c
    ldr x8, [sp, #0x130]
    sub x8, x8, #0x22f, lsl #12
    cmp x8, #0x570
    b.ne L_007f859c
    ldr w8, [sp, #0x1a4]
    cmp w8, #0xe
    b.ne L_007f859c
    ldr w8, [sp, #0x1a8]
    cmp w8, #2, lsl #12
    b.ne L_007f859c
    ldr w8, [sp, #0x1ac]
    cmp w8, #1
    b.ne L_007f859c
    ldr w8, [sp, #0x1b0]
    cmp w8, #0x36
    b.ne L_007f859c
    ldr w8, [sp, #0x1d4]
    cbnz w8, L_007f859c
    ldr w8, [sp, #0x1d8]
    cmp w8, #1
    b.ne L_007f859c
    ldr w8, [sp, #0x1dc]
    cmp w8, #1
    b.ne L_007f859c
    ldr x8, [sp, #0x1e8]
    cmp x8, x21
    b.ne L_007f859c
    ldr x8, [sp, #0x1e0]
    nop
    adr x9, L_007e8b40
    cmp x8, x9
    b.ne L_007f859c
    ldr w8, [sp, #0x1b4]
    cmp w8, #1
    b.ne L_007f859c
    ldr w8, [sp, #0x1bc]
    cmp w8, #1
    b.ne L_007f859c
    ldr w10, [sp, #0x1b8]
    mov w11, #0xf800
    movk w11, #0x2e7, lsl #16
    cmp w10, w11
    b.ne L_007f859c
    ldr w9, [sp, #0x1c0]
    cmp w9, w11
    b.ne L_007f859c
    ldr w11, [sp, #0x1c4]
    cmp w11, #1
    b.ne L_007f859c
    ldr w11, [sp, #0x1c8]
    cmp w10, w11
    b.ne L_007f859c
    ldr w10, [sp, #0x1cc]
    cmp w8, w10
    b.ne L_007f859c
    ldr w8, [sp, #0x1d0]
    cmp w9, w8
    b.ne L_007f859c
    ldr x8, [sp, #0x138]
    ldr x9, [sp, #0x158]
    cmp x8, x9
    b.ne L_007f859c
    ldr x8, [sp, #0x140]
    ldr x9, [sp, #0x160]
    cmp x8, x9
    b.ne L_007f859c
    ldr x25, [sp, #0x148]
    ldr x8, [sp, #0x168]
    cmp x25, x8
    b.ne L_007f859c
    ldr x26, [sp, #0x150]
    ldr x8, [sp, #0x170]
    cmp x26, x8
    b.ne L_007f859c
    bl L_007e83b0
    cbz w0, L_007f859c
    cmp x25, x19
    b.ne L_007f85c8
    cmp x26, x20
    b.ne L_007f85c8
    mov w2, #0xa800
    mov w3, #0xf800
    mov x0, x19
    mov x1, x19
    movk w2, #0x2df, lsl #16
    movk w3, #0x2e7, lsl #16
    bl L_007f91a0
    cbz w0, L_007f85d4
    mov w2, #0xa800
    mov w3, #0xf800
    mov x0, x20
    mov x1, x20
    movk w2, #0x2df, lsl #16
    movk w3, #0x2e7, lsl #16
    bl L_007f91a0
    cbz w0, L_007f85d4
    mov w2, #0xea00
    mov w3, #0xf800
    add x1, x19, #0x4ad, lsl #12
    mov x0, x19
    movk w2, #0x246, lsl #16
    movk w3, #0x2e7, lsl #16
    bl L_007f91a0
    cbz w0, L_007f85d4
    mov w8, #0xd000
    mov w2, #0xea00
    mov w3, #0xf800
    movk w8, #0x4a, lsl #16
    mov x0, x20
    movk w2, #0x246, lsl #16
    add x1, x20, x8
    movk w3, #0x2e7, lsl #16
    bl L_007f91a0
    cbz w0, L_007f85d4
    dmb sy
    mov x0, sp
    bl L_007f9024
    mov x8, sp
    mov x9, xzr
    add x10, sp, #0xf8
L_007f8538:
    ldr w11, [x10, x9]
    ldr w12, [x8, x9]
    cmp w11, w12
    b.ne L_007f85f0
    add x9, x9, #4
    cmp x9, #0xf8
    b.ne L_007f8538
    ldr w8, [x22]
    cmp w8, w23
    b.ne L_007f8580
    ldr w8, [x22, #4]
    cmp w8, w24
    b.ne L_007f8580
    ldr w8, [x22, #8]
    cmp w8, #4
    b.ne L_007f8580
    ldr w8, [x22, #0xc]
    cbz w8, L_007f860c
L_007f8580:
    adrp x8, L_007f9000
    add x8, x8, #0x380
    mov w0, wzr
    str xzr, [x8]
    mov w9, #6
    dmb sy
    b L_007f85b4
L_007f859c:
    adrp x8, L_007f9000
    add x8, x8, #0x380
    mov w0, wzr
    str xzr, [x8]
    mov w9, #3
    dmb sy
L_007f85b4:
    str w9, [x8, #0x78]
    ldr w9, [x8, #0xa0]
    add w9, w9, #1
    str w9, [x8, #0xa0]
    b L_007f82a0
L_007f85c8:
    mov w0, wzr
    mov w8, #4
    b L_007f8288
L_007f85d4:
    adrp x8, L_007f9000
    add x8, x8, #0x380
    mov w0, wzr
    str xzr, [x8]
    mov w9, #5
    dmb sy
    b L_007f85b4
L_007f85f0:
    adrp x8, L_007f9000
    add x8, x8, #0x380
    mov w0, wzr
    str xzr, [x8]
    mov w9, #6
    dmb sy
    b L_007f85b4
L_007f860c:
    bl L_007e83b0
    cbz w0, L_007f8580
    adrp x8, L_007f9000
    add x8, x8, #0x3d8
    mov w0, #1
    str wzr, [x8, #0x20]
    ldr w9, [x8, #0x44]
    add w9, w9, #1
    str w9, [x8, #0x44]
    str x21, [x8]
    str x20, [x8, #8]
    str x19, [x8, #0x10]
    b L_007f82a0
L_007f8640:
    adrp x8, L_007f9000
    add x8, x8, #0x378
    ldr w9, [x8, #0x7c]
    orr w10, w9, #1
    and w9, w9, #0xfffffffe
    str w10, [x8, #0x7c]
    adrp x10, full_pool_allocate_entry
    add w9, w9, #2
    dmb sy
    str xzr, [x8, #8]
    str wzr, [x10, #0xb10]
    mov w10, #9
    str xzr, [x8]
    str w10, [x8, #0x80]
    ldr w10, [x8, #0x8c]
    add w10, w10, #1
    str w10, [x8, #0x8c]
    dmb sy
    str w9, [x8, #0x7c]
    dmb sy
    ldr w9, [x8, #0xac]
    add w9, w9, #1
    str w9, [x8, #0xac]
    ret
L_007f86a0:
    adrp x8, L_007f9000
    add x8, x8, #0x378
    ldr w9, [x8, #0x7c]
    orr w10, w9, #1
    and w9, w9, #0xfffffffe
    str w10, [x8, #0x7c]
    adrp x10, full_pool_allocate_entry
    add w9, w9, #2
    dmb sy
    str xzr, [x8, #8]
    str wzr, [x10, #0xb10]
    mov w10, #1
    str xzr, [x8]
    str w10, [x8, #0x80]
    ldr w10, [x8, #0x8c]
    add w10, w10, #1
    str w10, [x8, #0x8c]
    dmb sy
    str w9, [x8, #0x7c]
    dmb sy
    ret
L_007f86f4:
    adrp x9, L_007f9000
    add x9, x9, #0x378
    mov x8, xzr
    ldr w10, [x9, #0x7c]
    orr w11, w10, #1
    and w10, w10, #0xfffffffe
    str w11, [x9, #0x7c]
    adrp x11, full_pool_allocate_entry
    add w10, w10, #2
    dmb sy
    str xzr, [x9, #8]
    str wzr, [x11, #0xb10]
    mov w11, #1
    str xzr, [x9]
    str w11, [x9, #0x80]
    ldr w11, [x9, #0x8c]
    add w11, w11, #1
    str w11, [x9, #0x8c]
    nop
    adr x11, full_capture_patch_table
    dmb sy
    str w10, [x9, #0x7c]
    mov w10, #0x18
    dmb sy
    str wzr, [x9, #0x78]
    adrp x9, L_007f9000
    add x9, x9, #0x2b8
L_007f8760:
    mul x12, x8, x10
    mov x13, xzr
    ldr x12, [x11, x12]
L_007f876c:
    ldr w14, [x12, x13]
    ldr w15, [x9, x13]
    cmp w14, w15
    b.ne L_007f87f0
    add x13, x13, #4
    cmp x13, #0x10
    b.ne L_007f876c
    add x8, x8, #1
    add x9, x9, #0x18
    cmp x8, #6
    b.ne L_007f8760
    mov w8, #0x14c8
    movk w8, #0xe1b3, lsl #16
    ldr w8, [x8]
    cmp w8, #2, lsl #12
    b.ne L_007f87f0
    mov w8, #0x2fa0
    movk w8, #0x29, lsl #16
    ldr x8, [x8]
    cbz x8, L_007f87f0
    ldr w8, [x8]
    cbnz w8, L_007f87f0
    adrp x8, full_pool_allocate_entry
    ldr w9, [x8, #0xb58]
    cmp w9, #1
    b.eq L_007f87f0
    ldr w8, [x8, #0xb58]
    cmp w8, #2
    b.eq L_007f87f0
    mov w8, #0xf570
    movk w8, #0x22, lsl #16
    ldr x8, [x8]
    cbz x8, L_007f87f8
L_007f87f0:
    mov w0, wzr
    ret
L_007f87f8:
    nop
    adr x8, L_007f24a8
    nop
    adr x9, L_007e8b40
    mov w0, #1
    str x9, [x8, #8]
    adrp x9, full_af_kind_entry
    str xzr, [x8, #0x10]
    dmb sy
    str w0, [x9, #0x110]
    str w0, [x8]
    adrp x8, L_007f9000
    str w0, [x8, #0x3f0]
    ret
L_007f8830:
    sub sp, sp, #0x30
    mov w8, #0x6000
    stp x29, x30, [sp, #0x20]
    mov w10, #0x4152
    movk w8, #0x7f, lsl #16
    movk w10, #0x5046, lsl #16
    add x29, sp, #0x20
    ldr w9, [x8]
    cmp w9, w10
    b.ne L_007f8880
    ldr w9, [x8, #4]
    mov w10, #0x4619
    movk w10, #0x5058, lsl #16
    cmp w9, w10
    b.ne L_007f8880
    ldr w9, [x8, #8]
    cmp w9, #4
    b.ne L_007f8880
    ldr w8, [x8, #0xc]
    cbz w8, L_007f888c
L_007f8880:
    ldp x29, x30, [sp, #0x20]
    add sp, sp, #0x30
    ret
L_007f888c:
    adrp x8, L_007f9000
    ldr w8, [x8, #0x3f0]
    cmp w8, #1
    b.eq L_007f88a4
    bl L_007f86f4
    cbz w0, L_007f8880
L_007f88a4:
    adrp x8, L_007f9000
    add x8, x8, #0x378
    ldr w9, [x8, #0x84]
    add w9, w9, #1
    str w9, [x8, #0x84]
    ldr w9, [x8, #0x7c]
    orr w10, w9, #1
    and w9, w9, #0xfffffffe
    str w10, [x8, #0x7c]
    adrp x10, full_pool_allocate_entry
    add w9, w9, #2
    dmb sy
    str xzr, [x8, #8]
    str wzr, [x10, #0xb10]
    mov w10, #1
    str xzr, [x8]
    str w10, [x8, #0x80]
    ldr w10, [x8, #0x8c]
    add w10, w10, #1
    str w10, [x8, #0x8c]
    dmb sy
    str w9, [x8, #0x7c]
    dmb sy
    ldr w8, [x8, #0x78]
    cmp w8, #1
    b.ne L_007f8880
    adrp x8, full_request_entry
    ldr w8, [x8, #0x4a8]
    cmp w8, #1
    b.ne L_007f8880
    adrp x8, full_request_entry
    ldr x9, [x8, #0x4b0]
    nop
    adr x8, L_007e8b40
    cmp x9, x8
    b.ne L_007f8880
    mov w8, #0xf560
    movk w8, #0x22, lsl #16
    ldr x9, [x8, #0x10]
    cbnz x9, L_007f8880
    ldr w8, [x8]
    cbnz w8, L_007f8880
    adrp x8, full_pool_allocate_entry
    ldr w9, [x8, #0xb58]
    cmp w9, #1
    b.eq L_007f8880
    ldr w8, [x8, #0xb58]
    cmp w8, #2
    b.eq L_007f8880
    bl L_007e83b0
    cbz w0, L_007f8880
    mov w8, #0x2fa0
    movk w8, #0x29, lsl #16
    ldr x8, [x8]
    cbz x8, L_007f8880
    ldr w8, [x8]
    cbnz w8, L_007f8880
    sub x0, x29, #8
    add x1, sp, #0x10
    add x2, sp, #0xc
    bl L_007f8a28
    cbz w0, L_007f8880
    adrp x8, L_007f9000
    ldr x8, [x8, #0x370]
    cmn x8, #1
    b.eq L_007f8880
    nop
    adr x8, L_007f9370
    nop
    adr x11, L_007e8b10
    ldr x9, [x8]
    adrp x12, full_request_entry
    add x9, x9, #1
    str x9, [x8]
    str x9, [x8, #8]
    ldur x10, [x29, #-8]
    str x10, [x8, #0x18]
    ldr x10, [sp, #0x10]
    str x10, [x8, #0x20]
    mov w10, #1
    mov w8, #0x36
    str w10, [x11, #4]
    str w8, [x11, #8]
    ldr w8, [sp, #0xc]
    str w8, [x11, #0xc]
    nop
    adr x8, L_007f22fc
    str x9, [x11, #0x10]
    str x9, [x11, #0x18]
    str x8, [x11, #0x20]
    nop
    adr x8, L_007e8b40
    str x8, [x11, #0x28]
    str x9, [x12, #0x4b8]
    dmb sy
    str w10, [x11]
    b L_007f8880
L_007f8a28:
    stp x29, x30, [sp, #-0x60]!
    stp x24, x23, [sp, #0x30]
    mov w24, #0x4190
    mov x29, sp
    movk w24, #0xe0e4, lsl #16
    str x27, [sp, #0x10]
    stp x26, x25, [sp, #0x20]
    stp x22, x21, [sp, #0x40]
    mov x21, x0
    stp x20, x19, [sp, #0x50]
    mov x19, x2
    mov x20, x1
    blr x24
    cbz w0, L_007f8a68
L_007f8a60:
    mov w0, wzr
    b L_007f8b40
L_007f8a68:
    mov w26, #0x468
    add x8, x24, #0x2a0
    movk w26, #0x29, lsl #16
    ldr x25, [x26]
    blr x8
    cmp w0, #0x36
    mov w0, wzr
    b.ne L_007f8b40
    add x8, x24, #0x200
    mov w0, wzr
    blr x8
    cbz x0, L_007f8b40
    ldr w8, [x0]
    mov x22, x0
    cmp w8, #3
    b.eq L_007f8a60
    ldr w8, [x22, #0x50]
    cmp w8, #1
    b.eq L_007f8a60
    ldr w8, [x22, #0x10]
    cmp w8, #0x50, lsl #12
    b.eq L_007f8a60
    ldr w8, [x22, #0x10]
    cmp w8, #0xa0, lsl #12
    b.eq L_007f8a60
    mov w27, #0x59b0
    movk w27, #0xe0e4, lsl #16
    add x8, x27, #0x130
    blr x8
    mov w23, w0
    blr x27
    mov w8, #0x9e60
    mov w2, w0
    mov w0, wzr
    movk w8, #0xe0e4, lsl #16
    mov w1, w23
    mov w3, #0x36
    mov w4, wzr
    mov w5, wzr
    mov w6, wzr
    blr x8
    cmp w0, #3
    mov w0, wzr
    b.ne L_007f8b40
    ldr x8, [x26]
    cmp x8, x25
    b.ne L_007f8a60
    blr x24
    cbnz w0, L_007f8a60
    mov w8, #3
    mov w0, #1
    str x25, [x21]
    str x22, [x20]
    str w8, [x19]
L_007f8b40:
    ldp x20, x19, [sp, #0x50]
    ldr x27, [sp, #0x10]
    ldp x22, x21, [sp, #0x40]
    ldp x24, x23, [sp, #0x30]
    ldp x26, x25, [sp, #0x20]
    ldp x29, x30, [sp], #0x60
    ret
L_007f8b5c:
    stp x29, x30, [sp, #-0x60]!
    stp x28, x27, [sp, #0x10]
    adrp x9, L_007f9000
    add x9, x9, #0x380
    stp x26, x25, [sp, #0x20]
    mov w10, #0x4152
    mov x29, sp
    stp x24, x23, [sp, #0x30]
    movk w10, #0x5046, lsl #16
    stp x22, x21, [sp, #0x40]
    stp x20, x19, [sp, #0x50]
    ldr w8, [x9, #0x80]
    add w8, w8, #1
    str w8, [x9, #0x80]
    ldr w23, [x9, #0x74]
    orr w8, w23, #1
    str w8, [x9, #0x74]
    mov w8, #0x6000
    movk w8, #0x7f, lsl #16
    dmb sy
    str xzr, [x9]
    ldr w9, [x8]
    cmp w9, w10
    b.ne L_007f8be4
    ldr w9, [x8, #4]
    mov w10, #0x4619
    movk w10, #0x5058, lsl #16
    cmp w9, w10
    b.ne L_007f8be4
    ldr w9, [x8, #8]
    cmp w9, #4
    b.ne L_007f8be4
    ldr w8, [x8, #0xc]
    cbz w8, L_007f8c64
L_007f8be4:
    mov w9, #8
    adrp x8, L_007f9000
    add x8, x8, #0x3f8
    str w9, [x8]
    ldr w9, [x8, #0x14]
    add w9, w9, #1
    str w9, [x8, #0x14]
    adrp x9, full_pool_allocate_entry
    ldr w9, [x9, #0xb58]
    cmp w9, #4
    b.ne L_007f8c30
    adrp x9, full_pool_allocate_entry
    ldr w9, [x9, #0xb5c]
    cbnz w9, L_007f8c30
    ldr w9, [x8, #0x1c]
    mov w10, #7
    add w9, w9, #1
    str w9, [x8, #0x1c]
    str w10, [x8]
L_007f8c30:
    and w8, w23, #0xfffffffe
    adrp x9, L_007f9000
    dmb sy
    add w8, w8, #2
    str w8, [x9, #0x3f4]
    dmb sy
    ldp x20, x19, [sp, #0x50]
    ldp x22, x21, [sp, #0x40]
    ldp x24, x23, [sp, #0x30]
    ldp x26, x25, [sp, #0x20]
    ldp x28, x27, [sp, #0x10]
    ldp x29, x30, [sp], #0x60
    ret
L_007f8c64:
    mov w26, #0x2fa0
    mov w27, #0xf570
    adrp x25, L_007f9000
    movk w26, #0x29, lsl #16
    movk w27, #0x22, lsl #16
    ldr x19, [x25, #0x378]
    ldr x20, [x27]
    ldr x24, [x26]
    cbz x19, L_007f8be4
    bl L_007e83b0
    cbz w0, L_007f8be4
    ldr x8, [x26]
    cbz x8, L_007f8be4
    ldr w8, [x8]
    cbnz w8, L_007f8be4
    mov x0, x19
    mov x1, x20
    bl L_007f9208
    cbz w0, L_007f8be4
    mov x8, #0x1300000000000000
    cmp x20, x8
    b.ne L_007f8be4
    ldur w8, [x27, #-0x10]
    cmp w8, #0xe
    b.ne L_007f8be4
    mov w8, #0x14c8
    movk w8, #0xe1b3, lsl #16
    ldr w8, [x8]
    cmp w8, #2, lsl #12
    b.ne L_007f8be4
    ldr x20, [x27, #0x120]
    ldr w11, [x27, #0x128]
    ldr w9, [x27, #0x12c]
    ldr x21, [x27, #0x138]
    ldr w10, [x27, #0x140]
    ldr w8, [x27, #0x144]
    cmp w11, #1
    b.ne L_007f8be4
    cmp w10, #1
    b.ne L_007f8be4
    mov w10, #0xf800
    movk w10, #0x2e7, lsl #16
    cmp w9, w10
    b.ne L_007f8be4
    cmp w8, w10
    b.ne L_007f8be4
    mov w28, #0x24d0
    mov x0, #0x1300000000000000
    mov w1, #2
    movk w28, #0xe0ef, lsl #16
    add x8, x28, #0xd0
    blr x8
    mov x22, x0
    mov x0, #0x1300000000000000
    mov w1, #2
    mov w2, w22
    blr x28
    mov x11, xzr
    mov x10, xzr
    mov x9, xzr
    mov x8, xzr
    nop
    adr x12, L_007e8730
L_007f8d60:
    add x15, x12, x11
    ldr w13, [x15, #0x16c]
    cbz w13, L_007f8d9c
    ldr w14, [x15, #0x170]
    cbz w14, L_007f8d9c
    ldr w15, [x15, #0x168]
    add x16, x10, x0
    umaddl x10, w14, w13, x10
    add x11, x11, #0xc
    cmp w15, #0xb
    csel x9, x16, x9, eq
    cmp w15, #0xc
    csel x8, x16, x8, eq
    cmp x11, #0xb4
    b.ne L_007f8d60
L_007f8d9c:
    mov w11, #0x5000
    movk w11, #0xc30, lsl #16
    cmp x22, x11
    b.ne L_007f8be4
    mov w11, #0xde80
    movk w11, #0x8b5, lsl #16
    cmp x10, x11
    b.ne L_007f8be4
    mov x10, #0xd000
    movk x10, #0x292f, lsl #16
    movk x10, #3, lsl #32
    movk x10, #0x1200, lsl #48
    cmp x0, x10
    b.ne L_007f8be4
    cmp x20, x9
    b.ne L_007f8be4
    cmp x21, x8
    b.ne L_007f8be4
    mov w28, #0x10d0
    mov x0, x20
    movk w28, #0xe141, lsl #16
    blr x28
    mov x22, x0
    mov x0, x21
    blr x28
    eor x8, x0, x22
    mov w28, #0xf800
    lsr x8, x8, #0x20
    movk w28, #0x2e7, lsl #16
    cbnz x8, L_007f8be4
    mov w10, #0xf800
    movk w10, #0x2e7, lsl #16
    add x8, x22, x10
    cmp x8, x0
    b.ls L_007f8e34
    add x8, x0, x10
    cmp x8, x22
    b.hi L_007f8be4
L_007f8e34:
    cbz x22, L_007f8be4
    cbz x0, L_007f8be4
    mov w8, #0x7a0
    movk w8, #0x29, lsl #16
    ldr x9, [x8]
    cmp x9, x22
    b.ne L_007f8be4
    ldr x9, [x8, #8]
    cmp x9, x0
    b.ne L_007f8be4
    and x11, x22, #0xffffffff
    eor x9, x11, #0xfffff800
    cmp x9, x10
    b.lo L_007f8be4
    and x9, x0, #0xffffffff
    eor x12, x9, #0xfffff800
    cmp x12, x10
    b.lo L_007f8be4
    add x12, x22, #0x4ad, lsl #12
    mov w10, #0xea00
    and x13, x12, #0xffffffff
    movk w10, #0x246, lsl #16
    eor x14, x13, #0xfffffe00
    cmp x14, x10
    b.lo L_007f8be4
    cmp x13, x11
    b.lo L_007f8be4
    eor x12, x12, x22
    lsr x12, x12, #0x20
    cbnz x12, L_007f8be4
    mov w12, #0xe00
    sub x11, x13, x11
    movk w12, #0xa1, lsl #16
    cmp x11, x12
    b.hi L_007f8be4
    mov w11, #0xd000
    movk w11, #0x4a, lsl #16
    add x13, x0, x11
    and x11, x13, #0xffffffff
    eor x14, x11, #0xfffffe00
    cmp x14, x10
    b.lo L_007f8be4
    cmp x11, x9
    b.lo L_007f8be4
    eor x10, x13, x0
    lsr x10, x10, #0x20
    cbnz x10, L_007f8be4
    sub x9, x11, x9
    cmp x9, x12
    b.hi L_007f8be4
    dmb sy
    ldr x11, [x27, #0x120]
    ldr w10, [x27, #0x128]
    ldr w9, [x27, #0x12c]
    cmp x20, x11
    b.ne L_007f8be4
    cmp w10, #1
    b.ne L_007f8be4
    cmp w9, w28
    b.ne L_007f8be4
    ldr x11, [x27, #0x138]
    ldr w10, [x27, #0x140]
    ldr w9, [x27, #0x144]
    cmp x21, x11
    b.ne L_007f8be4
    cmp w10, #1
    b.ne L_007f8be4
    cmp w9, w28
    b.ne L_007f8be4
    ldr x9, [x27]
    mov x10, #0x1300000000000000
    cmp x9, x10
    b.ne L_007f8be4
    ldr x9, [x26]
    cmp x9, x24
    b.ne L_007f8be4
    ldr x9, [x8]
    cmp x9, x22
    b.ne L_007f8be4
    ldr x8, [x8, #8]
    cmp x8, x0
    b.ne L_007f8be4
    mov x26, x0
    mov x0, x19
    mov x1, #0x1300000000000000
    bl L_007f9208
    cbz w0, L_007f8be4
    ldr x8, [x25, #0x378]
    cmp x8, x19
    b.ne L_007f8be4
    bl L_007e83b0
    cbz w0, L_007f8be4
    mov x8, #0x1300000000000000
    adrp x9, L_007f9000
    add x9, x9, #0x378
    str x8, [x9, #0x20]
    mov x8, #0xd000
    movk x8, #0x292f, lsl #16
    str x20, [x9, #0x28]
    movk x8, #3, lsl #32
    str x21, [x9, #0x30]
    movk x8, #0x1200, lsl #48
    str x22, [x9, #0x38]
    str x26, [x9, #0x40]
    str x8, [x9, #0x48]
    mov w8, #0x5000
    movk w8, #0xc30, lsl #16
    str x8, [x9, #0x50]
    mov w8, #1
    str x24, [x9, #0x58]
    str w8, [x9, #0xb0]
    str w28, [x9, #0xb4]
    str w8, [x9, #0xb8]
    str w28, [x9, #0xbc]
    ldr x8, [x9]
L_007f9000:
    str x8, [x9, #8]
    str wzr, [x9, #0x80]
    ldr w8, [x9, #0x90]
    add w8, w8, #1
    str w8, [x9, #0x90]
    ldr w8, [x9, #0x98]
    add w8, w8, #1
    str w8, [x9, #0x98]
    b L_007f8c30
L_007f9024:
    adrp x9, L_007f9000
    add x9, x9, #0x378
    ldr w10, [x9, #0x7c]
    ldr x8, [x9]
    str x8, [x0]
    ldr x8, [x9, #8]
    str x8, [x0, #8]
    ldr w8, [x9, #0x78]
    stp w10, w8, [x0, #0x98]
    ldr x10, [x9, #0x20]
    ldr x11, [x9, #0x28]
    ldr x8, [x9, #0x30]
    stp x11, x8, [x0, #0x60]
    ldr x8, [x9, #0x38]
    str x8, [x0, #0x70]
    ldr x8, [x9, #0x40]
    stp x8, x10, [x0, #0x78]
    ldr x8, [x9, #0x58]
    str x8, [x0, #0x90]
    ldr w11, [x9, #0xb0]
    ldr w10, [x9, #0xb4]
    stp w11, w10, [x0, #0xcc]
    mov w10, #0xf560
    ldr w11, [x9, #0xb8]
    ldr w9, [x9, #0xbc]
    movk w10, #0x22, lsl #16
    stp w11, w9, [x0, #0xd4]
    ldr x9, [x10, #0x10]
    str x9, [x0, #0x10]
    nop
    adr x9, L_007e8b40
    ldr x11, [x9, #0x10]
    str x11, [x0, #0x18]
    ldr x11, [x9, #0x20]
    str x11, [x0, #0x20]
    ldr x11, [x9, #0x38]
    str x11, [x0, #0x28]
    ldr x11, [x9]
    str x11, [x0, #0x30]
    ldr x11, [x9, #8]
    str x11, [x0, #0x38]
    ldr w11, [x9, #0x18]
    str w11, [x0, #0xa0]
    ldr w11, [x9, #0x1c]
    ldr w9, [x9, #0x34]
    stp w11, w9, [x0, #0xa4]
    ldr x9, [x10, #0x130]
    ldr w11, [x10, #0x138]
    ldr w12, [x10, #0x13c]
    ldr x13, [x10, #0x148]
    ldr w14, [x10, #0x150]
    ldr w15, [x10, #0x154]
    stp w11, w12, [x0, #0xbc]
    stp x9, x13, [x0, #0x40]
    mov w9, #0x7a0
    stp w14, w15, [x0, #0xc4]
    movk w9, #0x29, lsl #16
    ldr x11, [x9]
    str x11, [x0, #0x50]
    ldr x9, [x9, #8]
    str x9, [x0, #0x58]
    ldr w9, [x10]
    str w9, [x0, #0xac]
    mov w9, #0x14c8
    movk w9, #0xe1b3, lsl #16
    ldr w9, [x9]
    str w9, [x0, #0xb0]
    mov w9, #0xbd10
    movk w9, #0xe193, lsl #16
    ldr w9, [x9]
    str w9, [x0, #0xb4]
    mov w9, #0xd3d4
    movk w9, #0x22, lsl #16
    ldr w9, [x9]
    str w9, [x0, #0xb8]
    mov w9, #0x2fa0
    movk w9, #0x29, lsl #16
    ldr x10, [x9]
    mov w9, #-1
    str x10, [x0, #0x88]
    cbz x10, L_007f9174
    cmp x10, x8
    b.ne L_007f9174
    ldr w9, [x8]
L_007f9174:
    str w9, [x0, #0xdc]
    nop
    adr x8, L_007f24a8
    ldr w10, [x8]
    ldr x9, [x8, #8]
    ldr x8, [x8, #0x10]
    stp x9, x8, [x0, #0xe8]
    adrp x8, full_af_kind_entry
    ldr w8, [x8, #0x110]
    stp w10, w8, [x0, #0xe0]
    ret
L_007f91a0:
    mov x8, x0
    and x9, x1, #0xffffffff
    mov w0, wzr
    cmp x9, w8, uxtw
    b.lo L_007f9204
    cbz x8, L_007f9204
    eor x10, x1, x8
    lsr x10, x10, #0x20
    cbnz x10, L_007f9204
    and x8, x8, #0xffffffff
    mov w0, wzr
    eor x10, x8, #0xffffffff
    cmp x10, w3, uxtw
    b.lo L_007f9204
    mov w10, w3
    subs x10, x10, x2
    b.lo L_007f9204
    sub x8, x9, x8
    cmp x8, x10
    b.ls L_007f91f8
    mov w0, wzr
    ret
L_007f91f8:
    eor x8, x9, #0xffffffff
    cmp x8, x2
    cset w0, hs
L_007f9204:
    ret
L_007f9208:
    mov x9, #0x5631
    adrp x8, full_pool_allocate_entry
    movk x9, #0x5249, lsl #16
    ldr x8, [x8, #0xb78]
    movk x9, #0x5f50, lsl #32
    movk x9, #0x4146, lsl #48
    cmp x8, x9
    b.ne L_007f92a8
    adrp x8, full_pool_allocate_entry
    ldr x8, [x8, #0xb50]
    cmp x8, x0
    b.ne L_007f92a8
    adrp x8, full_pool_allocate_entry
    ldr w8, [x8, #0xb58]
    cmp w8, #3
    b.ne L_007f92a8
    adrp x8, full_pool_allocate_entry
    ldr w8, [x8, #0xb5c]
    cmp w8, #1
    b.ne L_007f92a8
    adrp x8, full_pool_allocate_entry
    ldr w8, [x8, #0xb74]
    cmp w8, #1
    b.ne L_007f92a8
    adrp x8, full_pool_allocate_entry
    ldr x8, [x8, #0xb60]
    cmp x8, x1
    b.ne L_007f92a8
    adrp x8, full_pool_allocate_entry
    mov w9, #0xe590
    ldr x8, [x8, #0xb40]
    movk w9, #0xe063, lsl #16
    cmp x8, x9
    b.ne L_007f92a8
    adrp x8, full_pool_allocate_entry
    ldr x8, [x8, #0xb48]
    sub x8, x8, #0x22f, lsl #12
    cmp x8, #0x570
    cset w0, eq
    ret
L_007f92a8:
    mov w0, wzr
    ret

/* Hook records: native site u64 plus assembled 16-byte replacement. */

.global full_capture_patch_table
full_capture_patch_table:
    .long 0xe0ef4d14 /* data */

.org 0x392b8
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0
    movk x16, #0x7f, lsl #16
    br x16
    .long 0xe0ef4fa0 /* data */

.org 0x392d0
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0xac
    movk x16, #0x7f, lsl #16
    br x16
    .long 0xe0ef4d64 /* data */

.org 0x392e8
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x2000
    movk x16, #0x7f, lsl #16
    br x16
    .long 0xe0ef4d88 /* data */

.org 0x39300
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x20ac
    movk x16, #0x7f, lsl #16
    br x16
    .long 0xe063ee20 /* data */

.org 0x39318
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x8000
    movk x16, #0x7e, lsl #16
    br x16
    .long 0xe063f130 /* data */

.org 0x39330
    stp x16, x17, [sp, #-0x10]!
    mov x16, #0x80ac
    movk x16, #0x7e, lsl #16
    br x16

/* Capture snapshot field offsets. */
L_007f9340:
    .long 0x000000c8 /* data */
    .long 0x00000008 /* data */
    .long 0x00000010 /* data */
    .long 0x00000088 /* data */
    .long 0x000000a0 /* data */
    .long 0x000000a4 /* data */
    .long 0x000000a8 /* data */
    .long 0x000000ac /* data */
    .long 0x000000b0 /* data */
    .long 0x00000068 /* data */
    .long 0x00000070 /* data */
    .long 0x00000078 /* data */
