// Full OG boot materializer and startup relocation words.
.syntax unified
.thumb

.section .full_head,"ax"
.global full_head_entry
.thumb_func
full_head_entry:
    b.w       s1_boot_gate
    mrs       r0, apsr
    push      {r0, r1}
    mov.w     r0, #0x800000
    ldr       r1, .Lfull_head_0f0
    movw      r2, #0x280
    bl        full_copy_words
    ldr       r0, .Lfull_head_0f0
    ldr       r1, .Lfull_head_0f4
    bl        full_clean_and_invalidate
    ldr.w     pc, .Lfull_head_0f8
full_materialize:
    ldr       r0, .Lfull_head_0fc
    mov.w     r1, #0x800000
    movs      r2, #0x55
    bl        full_copy_words
    ldr       r0, .Lfull_head_100
    movs      r2, #0x23
    bl        full_copy_words
    ldr       r0, .Lfull_head_104
    movs      r2, #0x49
    bl        full_copy_words
    ldr       r0, .Lfull_head_108
    movs      r2, #0x53
    bl        full_copy_words
    ldr       r4, .Lfull_head_10c
    movs      r5, #0x1c
    mov.w     r6, #0x800000
.Lfull_head_050:
    ldr       r0, [r4], #4
    uxth      r1, r0
    lsrs      r0, r0, #0x10
    strh      r0, [r6, r1]
    subs      r5, r5, #1
    bne       .Lfull_head_050
    mov.w     r0, #0x800000
    movw      r2, #0x114
    movs      r3, #0
    bl        full_sum_words
    ldr       r0, .Lfull_head_110
    movw      r2, #0x1a3
    bl        full_sum_words
    ldr       r1, full_checksum_expected
    cmp       r3, r1
    bne.w     full_checksum_failure
    mov.w     r0, #0x800000
    ldr       r1, .Lfull_head_114
    bl        full_clean_and_invalidate
    pop       {r0, r1}
    msr       apsr_nzcvqg, r0
    pop.w     {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, ip, lr}
    ldr.w     pc, .Lfull_head_118
full_checksum_failure:
    mov.w     r0, #0x178000
    ldr       r1, .Lfull_head_11c
    movs      r2, #1
    ldr       r3, .Lfull_head_120
    stm.w     r0, {r1, r2, r3}
    mcr       p15, #0, r0, c7, c10, #1
    dsb       sy
    cpsid     if
.Lfull_head_0ae:
    b         .Lfull_head_0ae
    push.w    {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, ip, lr}
    mrs       r0, apsr
    push      {r0, r1}
    ldr.w     pc, .Lfull_head_124
full_copy_words:
    ldm       r0!, {r3}
    stm       r1!, {r3}
    subs      r2, r2, #1
    bne       full_copy_words
    bx        lr
full_sum_words:
    ldm       r0!, {r1}
    adds      r3, r3, r1
    subs      r2, r2, #1
    bne       full_sum_words
    bx        lr
full_clean_and_invalidate:
    mcr       p15, #0, r0, c7, c10, #1
    add.w     r0, r0, #0x20
    cmp       r0, r1
    blo       full_clean_and_invalidate
    dsb       sy
    mcr       p15, #0, r0, c7, c1, #0
    dsb       sy
    isb       sy
    bx        lr
.Lfull_head_0f0:
    // Offset 0xf0 parameter, pointer or padding.
    .word 0x0017f000
.Lfull_head_0f4:
    // Offset 0xf4 parameter, pointer or padding.
    .word 0x0017fa00
.Lfull_head_0f8:
    // Offset 0xf8 parameter, pointer or padding.
    .word 0x0017f025
.Lfull_head_0fc:
    // Offset 0xfc parameter, pointer or padding.
    .word 0xe0100000
.Lfull_head_100:
    // Offset 0x100 parameter, pointer or padding.
    .word 0x0017f19c
.Lfull_head_104:
    // Offset 0x104 parameter, pointer or padding.
    .word 0xe0100154
.Lfull_head_108:
    // Offset 0x108 parameter, pointer or padding.
    .word 0x0017f228
.Lfull_head_10c:
    // Offset 0x10c parameter, pointer or padding.
    .word 0x0017f12c
.Lfull_head_110:
    // Offset 0x110 parameter, pointer or padding.
    .word 0x0017f374
.Lfull_head_114:
    // Offset 0x114 parameter, pointer or padding.
    .word 0x00800450
.Lfull_head_118:
    // Offset 0x118 parameter, pointer or padding.
    .word 0x00800001
.Lfull_head_11c:
    // Offset 0x11c parameter, pointer or padding.
    .word 0x50583202
.Lfull_head_120:
    // Offset 0x120 parameter, pointer or padding.
    .word 0x800000fe
.Lfull_head_124:
    // Offset 0x124 parameter, pointer or padding.
    .word 0x0017f375
full_checksum_expected:
    // Offset 0x128 parameter, pointer or padding.
    .space 4
full_metadata_relocations:
    // Offset 0x12c parameter, pointer or padding.
    .word 0xf0000058, 0xf880005a, 0xf0000062, 0xf8810064, 0xf0000090, 0xf8640092
    .word 0xf000009a, 0xf865009c, 0xf00000b6, 0xf85100b8, 0xf00000c0, 0xf85200c2
    .word 0xf00000dc, 0xf83e00de, 0xf00000e6, 0xf83f00e8, 0x01750150, 0x00800152
    .word 0xf000020a, 0xf87b020c, 0xf000022c, 0xf876022e, 0xf000028e, 0xf83f0290
    .word 0x19f002b4, 0x001002b6, 0x400102c0, 0x001702c2
