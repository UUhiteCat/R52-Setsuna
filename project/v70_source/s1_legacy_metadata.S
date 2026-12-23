// Project boot metadata veneers and the geometry leaf/window setup.
.syntax unified
.thumb

.section .legacy_gap1,"ax"
.global legacy_gap1_entry
.thumb_func
legacy_gap1_entry:
    ldr       r0, .Llegacy_gap1_004
    bx        r0
.Llegacy_gap1_004:
    // Offset 0x4 parameter, pointer or padding.
    .word 0xe0100155
    ldr.w     ip, .Llegacy_gap1_010
    bx        ip
    nop
.Llegacy_gap1_010:
    // Offset 0x10 parameter, pointer or padding.
    .word 0xe03dfe65
    ldr.w     ip, .Llegacy_gap1_01c
    bx        ip
    nop
.Llegacy_gap1_01c:
    // Offset 0x1c parameter, pointer or padding.
    .word 0xe03dff39
metadata_copy_rows:
    push      {r1, r2, r3, r4, r5, r6, r7}
    b         .Llegacy_gap1_03c
    movs      r5, #8
.Llegacy_gap1_026:
    ldr       r0, [r4]
    ldr       r1, [r4, #4]
    ldm       r0!, {r2, r3, r6, r7}
    stm       r1!, {r2, r3, r6, r7}
    ldm       r0!, {r2, r3, r6, r7}
    stm       r1!, {r2, r3, r6, r7}
    ldm       r0!, {r2, r3, r6, r7}
    stm       r1!, {r2, r3, r6, r7}
    adds      r4, #8
    subs      r5, #1
    bne       .Llegacy_gap1_026
.Llegacy_gap1_03c:
    pop       {r1, r2, r3, r4, r5, r6, r7}
    ldr       r0, .Llegacy_gap1_048
    bx        r0
    // Offset 0x42 parameter, pointer or padding.
    .hword 0x0000, 0x01a0, 0x0080
.Llegacy_gap1_048:
    // Offset 0x48 parameter, pointer or padding.
    .word 0x00800339
metadata_row_sources:
    // Offset 0x4c parameter, pointer or padding.
    .word 0x00025c34, 0x00025cf4, 0x00025c34, 0x00025d24, 0x00025e44, 0x00025f04
    .word 0x00025e44, 0x00025f34, 0x00026054, 0x00026114, 0x00026054, 0x00026144
    .word 0x00026684, 0x00026744, 0x00026684, 0x00026774

.section .legacy_gap2,"ax"
.global legacy_gap2_entry
.thumb_func
legacy_gap2_entry:
    ldr.w     ip, .Llegacy_gap2_008
    bx        ip
    nop
.Llegacy_gap2_008:
    // Offset 0x8 parameter, pointer or padding.
    .word 0xe037f530
    ldr.w     ip, .Llegacy_gap2_014
    bx        ip
    nop
.Llegacy_gap2_014:
    // Offset 0x14 parameter, pointer or padding.
    .word 0xe037f518
    ldr.w     ip, .Llegacy_gap2_020
    bx        ip
    nop
.Llegacy_gap2_020:
    // Offset 0x20 parameter, pointer or padding.
    .word 0xe03dffe5
    ldr.w     ip, .Llegacy_gap2_02c
    bx        ip
    nop
.Llegacy_gap2_02c:
    // Offset 0x2c parameter, pointer or padding.
    .word 0xe0100287, 0x00000000
metadata_copy_heap_veneer:
    ldr       r0, .Llegacy_gap2_044
    ldr       r1, .Llegacy_gap2_048
    ldm       r0!, {r2, r3, r6, r7}
    stm       r1!, {r2, r3, r6, r7}
    ldr       r0, .Llegacy_gap2_04c
    bx        r0
    nop
    nop
.Llegacy_gap2_044:
    // Offset 0x44 parameter, pointer or padding.
    .word 0x00800328
.Llegacy_gap2_048:
    // Offset 0x48 parameter, pointer or padding.
    .word 0x00174000
.Llegacy_gap2_04c:
    // Offset 0x4c parameter, pointer or padding.
    .word 0x00800355
metadata_prepare_display_mmu:
    ldr       r0, .Llegacy_gap2_128
    ldr       r1, .Llegacy_gap2_12c
    add.w     r2, r0, #0x1000
.Llegacy_gap2_058:
    ldm       r0!, {r3, r4, r5, r6}
    stm       r1!, {r3, r4, r5, r6}
    cmp       r0, r2
    bne       .Llegacy_gap2_058
    ldr       r0, .Llegacy_gap2_130
    movw      r1, #0x1558
    str       r1, [r0, #4]
    movw      r1, #0x154b
    str       r1, [r0, #0x14]
    movw      r1, #0xaac
    str.w     r1, [r0, #0xc4]
    movw      r1, #0xaa5
    str.w     r1, [r0, #0xd4]
    movw      r1, #0x550
    nop.w
    ldr       r7, .Llegacy_gap2_134
    mov.w     r1, #0x176000
    movs      r2, #0
.Llegacy_gap2_08e:
    lsrs      r3, r2, #4
    cmp       r3, #1
    beq       .Llegacy_gap2_0a0
    lsls      r4, r3, #0x10
    add       r4, r7
    movw      r5, #0x5615
    orrs      r4, r5
    b         .Llegacy_gap2_0b8
.Llegacy_gap2_0a0:
    and       r3, r2, #0xf
    lsls      r4, r3, #0xc
    add       r4, r7
    add.w     r4, r4, #0x10000
    movw      r5, #0x756
    orrs      r4, r5
    cmp       r2, #0x1e
    bne       .Llegacy_gap2_0b8
    ldr       r4, .Llegacy_gap2_138
.Llegacy_gap2_0b8:
    str.w     r4, [r1, r2, lsl #2]
    adds      r2, r2, #1
    cmp.w     r2, #0x100
    bne       .Llegacy_gap2_08e
    ldr       r0, .Llegacy_gap2_12c
    ldr       r1, .Llegacy_gap2_13c
.Llegacy_gap2_0c8:
    mcr       p15, #0, r0, c7, c10, #1
    add.w     r0, r0, #0x20
    cmp       r0, r1
    blo       .Llegacy_gap2_0c8
    dsb       sy
    ldr       r0, .Llegacy_gap2_140
    mov.w     r5, #-0x20000000
    movw      r3, #0xd406
    movt      r3, #1
    movs      r2, #0
.Llegacy_gap2_0e8:
    cmp       r2, #6
    beq       .Llegacy_gap2_0f4
    lsls      r4, r2, #0x14
    add       r4, r5
    orrs      r4, r3
    b         .Llegacy_gap2_0f6
.Llegacy_gap2_0f4:
    ldr       r4, .Llegacy_gap2_144
.Llegacy_gap2_0f6:
    str.w     r4, [r0, r2, lsl #2]
    adds      r2, r2, #1
    cmp       r2, #0x10
    bne       .Llegacy_gap2_0e8
    mcr       p15, #0, r0, c7, c10, #1
    add.w     r1, r0, #0x20
    mcr       p15, #0, r1, c7, c10, #1
    dsb       sy
    movs      r0, #0
    mcr       p15, #0, r0, c8, c3, #0
    mcr       p15, #0, r0, c7, c1, #6
    dsb       sy
    isb       sy
    ldr       r0, .Llegacy_gap2_148
    bx        r0
    // Offset 0x126 parameter, pointer or padding.
    .space 2
.Llegacy_gap2_128:
    // Offset 0x128 parameter, pointer or padding.
    .word 0xe061e000
.Llegacy_gap2_12c:
    // Offset 0x12c parameter, pointer or padding.
    .word 0x00175000
.Llegacy_gap2_130:
    // Offset 0x130 parameter, pointer or padding.
    .word 0x0017569c
.Llegacy_gap2_134:
    // Offset 0x134 parameter, pointer or padding.
    .word 0xe0600000
.Llegacy_gap2_138:
    // Offset 0x138 parameter, pointer or padding.
    .word 0x00175716
.Llegacy_gap2_13c:
    // Offset 0x13c parameter, pointer or padding.
    .word 0x00176400
.Llegacy_gap2_140:
    // Offset 0x140 parameter, pointer or padding.
    .word 0xdffc3800
.Llegacy_gap2_144:
    // Offset 0x144 parameter, pointer or padding.
    .word 0x00176001
.Llegacy_gap2_148:
    // Offset 0x148 parameter, pointer or padding.
    .word 0x0017f0b1
