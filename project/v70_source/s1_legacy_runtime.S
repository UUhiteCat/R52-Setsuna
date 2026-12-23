// Full and Binned OG RAM startup, local geometry records and packed edits.
.syntax unified
.thumb

.section .full_runtime,"ax"
.global full_runtime_entry
.thumb_func
full_runtime_entry:
    mov.w     r0, #0x178000
    ldr.w     r1, .Lfull_runtime_444
    movs      r2, #1
    movs      r3, #0
    movs      r4, #0
    stm.w     r0, {r1, r2, r3, r4}
    ldr.w     r0, .Lfull_runtime_448
    ldr.w     r1, .Lfull_runtime_44c
    movw      r2, #0x300
    bl        playback_helper_2b8
    mov.w     r0, #0x17e000
    ldr.w     r1, .Lfull_runtime_450
    movs      r2, #0
.Lfull_runtime_02c:
    mov       r3, r1
    cmp       r2, #0xea
    blo       .Lfull_runtime_044
    cmp       r2, #0xec
    bhi       .Lfull_runtime_044
    sub.w     r3, r2, #0xea
    lsl.w     r3, r3, #0xc
    ldr.w     r6, .Lfull_runtime_454
    add       r3, r6
.Lfull_runtime_044:
    str.w     r3, [r0, r2, lsl #2]
    add.w     r1, r1, #0x1000
    adds      r2, r2, #1
    cmp.w     r2, #0x100
    bne       .Lfull_runtime_02c
    ldr.w     r0, .Lfull_runtime_458
    ldr       r1, .Lfull_runtime_380
    movs      r2, #0xf
    bl        playback_helper_2b8
    ldr       r1, .Lfull_runtime_380
    movw      r0, #0x550
    str       r0, [r1, #0x40]
    str       r0, [r1, #0x5c]
    subs      r0, r0, #1
    str       r0, [r1, #0x68]
    ldr       r0, .Lfull_runtime_45c
    ldr       r1, .Lfull_runtime_3ac
    movs      r2, #0x53
    bl        playback_helper_2b8
    ldr       r0, .Lfull_runtime_384
    ldr       r1, .Lfull_runtime_388
    movs      r2, #3
    bl        playback_helper_2b8
    ldr       r1, .Lfull_runtime_3ac
    addw      r4, pc, #0x35e
    adr       r5, .Lfull_runtime_3d0
    movs      r6, #0x2e
.Lfull_runtime_08c:
    ldrh      r0, [r4], #2
    ubfx      r2, r0, #0, #0xb
    add       r2, r1
    lsrs      r0, r0, #0xb
    ldrsh.w   r3, [r5, r0, lsl #1]
    cmp       r0, #1
    it        eq
    lsleq     r3, r3, #2
    ldr       r0, [r2]
    add       r0, r3
    str       r0, [r2]
    subs      r6, r6, #1
    bne       .Lfull_runtime_08c
    ldr       r0, .Lfull_runtime_460
    adr       r4, .Lfull_runtime_3b0
    ldr       r5, .Lfull_runtime_464
    movs      r7, #0x1e
.Lfull_runtime_0b4:
    ldm.w     r0, {r1, r2, r3}
    and       r6, r5, #0xf
    cmp       r1, r6
    bne       .Lfull_runtime_16c
    ubfx      r6, r5, #4, #4
    cmp       r2, r6
    bne       .Lfull_runtime_16c
    ldr       r6, [r4], #4
    cmp       r3, r6
    bne       .Lfull_runtime_16c
    ldr       r6, [r4], #4
    str       r6, [r0, #8]
    adds      r0, #0xc
    lsrs      r5, r5, #8
    bne       .Lfull_runtime_0b4
    addw      r8, pc, #0x23c
    addw      sb, pc, #0x248
    addw      r4, pc, #0x1dc
    addw      r5, pc, #0x22f
    movs      r7, #0
.Lfull_runtime_0ee:
    bl        playback_helper_18c
    ldr       r3, [r0]
    adds      r7, r7, #1
    cmp       r3, r1
    bne       .Lfull_runtime_16c
    cmp       r4, r5
    blo       .Lfull_runtime_0ee
    addw      r4, pc, #0x1c4
.Lfull_runtime_102:
    bl        playback_helper_18c
    str       r2, [r0]
    bic       r0, r0, #0x1f
    mcr       p15, #0, r0, c7, c10, #1
    cmp       r4, r5
    blo       .Lfull_runtime_102
    mov.w     r0, #0x178000
    mcr       p15, #0, r0, c7, c10, #1
    ldr       r0, .Lfull_runtime_380
    ldr       r1, .Lfull_runtime_468
.Lfull_runtime_120:
    mcr       p15, #0, r0, c7, c10, #1
    add.w     r0, r0, #0x20
    cmp       r0, r1
    blo       .Lfull_runtime_120
    dsb       sy
    subw      r2, r0, #0x3ff
    ldr       r1, .Lfull_runtime_46c
    movs      r0, #0
    str       r0, [r1]
    mcr       p15, #0, r1, c7, c10, #1
    dsb       sy
    mcr       p15, #0, r0, c8, c3, #0
    dsb       sy
    str       r2, [r1]
    mcr       p15, #0, r1, c7, c10, #1
    dsb       sy
    mcr       p15, #0, r0, c8, c3, #0
    mcr       p15, #0, r0, c7, c1, #6
    mcr       p15, #0, r0, c7, c1, #0
    dsb       sy
    isb       sy
    movs      r7, #1
    b         .Lfull_runtime_170
.Lfull_runtime_16c:
    orr       r7, r7, #0x80000000
.Lfull_runtime_170:
    mov.w     r0, #0x178000
    str       r7, [r0, #8]
    mcr       p15, #0, r0, c7, c10, #1
    dsb       sy
    pop       {r0, r1}
    msr       apsr_nzcvqg, r0
    pop.w     {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, ip, lr}
    b.w       legacy_save_preview_and_start
playback_helper_18c:
    ldrb      r0, [r4]
    ldrb      r2, [r4, #1]
    orr.w     r0, r0, r2, lsl #8
    ldrb      r3, [r4, #2]
    adds      r4, r4, #3
    ubfx      r2, r3, #5, #2
    ldr.w     r2, [r8, r2, lsl #2]
    add.w     r0, r2, r0, lsl #2
    and       r6, r3, #0x1f
    add.w     r6, sb, r6, lsl #2
    ldr       r1, [r6]
    lsls      r3, r3, #0x18
    ite       mi
    movmi     r2, r1
    ldrpl     r2, [r6, #4]
    bx        lr
    push      {r4, r5, r6, r7, lr}
    mov       r7, r1
    sub       sp, #0x4c
    mov       r4, r0
    ldr       r5, .Lfull_runtime_470
    movs      r1, #0x20
    add       r0, sp, #0x2c
    blx       r5
    movs      r1, #0x28
    add       r0, sp, #4
    blx       r5
    ldr       r0, [r4, #0x14]
    ldr       r5, .Lfull_runtime_474
    blx       r5
    mrs       r5, apsr
    push.w    {r0, r1, r2, r3, r6, ip}
    ldr       r1, [r4, #0x14]
    cmp       r1, #3
    beq       .Lfull_runtime_1e6
    movs      r0, #2
    b         .Lfull_runtime_1fe
.Lfull_runtime_1e6:
    ldr       r1, .Lfull_runtime_478
    cmp       r0, r1
    it        ne
    movne     r0, #3
    bne       .Lfull_runtime_1fe
    bl        playback_helper_220
    cmp       r0, #1
    bne       .Lfull_runtime_1fe
    mov.w     r1, #0x17a000
    str       r1, [sp]
.Lfull_runtime_1fe:
    mov.w     r1, #0x178000
    str       r0, [r1, #0xc]
    cmp       r0, #3
    bhs       .Lfull_runtime_214
    pop.w     {r0, r1, r2, r3, r6, ip}
    msr       apsr_nzcvqg, r5
    ldr.w     pc, .Lfull_runtime_47c
.Lfull_runtime_214:
    mcr       p15, #0, r1, c7, c10, #1
    dsb       sy
    cpsid     if
.Lfull_runtime_21e:
    b         .Lfull_runtime_21e
playback_helper_220:
    push      {r4, r6, r7, lr}
    adr       r6, .Lfull_runtime_288
.Lfull_runtime_224:
    ldm       r6!, {r0, r1}
    uxtb      r2, r0
    ldr.w     ip, .Lfull_runtime_480
    add       ip, r2
    ldrd      r2, r3, [ip, #8]
    subs      r7, r3, #1
    cmp       r7, #4
    bhi       .Lfull_runtime_27e
    ldrd      r4, r7, [ip, #0x10]
    tst.w     r0, #-0x80000000
    ubfx      r0, r0, #8, #8
    bne       .Lfull_runtime_250
    cmp       r4, r0
    blo       .Lfull_runtime_27e
    cmp       r7, r1
    blo       .Lfull_runtime_27e
    b         .Lfull_runtime_258
.Lfull_runtime_250:
    cmp       r4, r0
    bne       .Lfull_runtime_27e
    cmp       r7, r1
    blo       .Lfull_runtime_27e
.Lfull_runtime_258:
    dmb       sy
    ldrd      r0, r1, [ip, #8]
    cmp       r0, r2
    bne       .Lfull_runtime_27e
    cmp       r1, r3
    bne       .Lfull_runtime_27e
    ldrd      r0, r1, [ip, #0x10]
    cmp       r0, r4
    bne       .Lfull_runtime_27e
    cmp       r1, r7
    bne       .Lfull_runtime_27e
    adr       r0, playback_helper_2b8
    cmp       r6, r0
    blo       .Lfull_runtime_224
    movs      r0, #1
    pop       {r4, r6, r7, pc}
.Lfull_runtime_27e:
    adr       r0, .Lfull_runtime_288
    subs      r0, r6, r0
    lsrs      r0, r0, #3
    adds      r0, r0, #3
    pop       {r4, r6, r7, pc}
.Lfull_runtime_288:
    // Offset 0x288 parameter, pointer or padding.
    .word 0x00000300, 0x001ae000, 0x00000360, 0x012b8a80, 0x800002a0, 0x000556aa
    .word 0x800002c0, 0x00015756, 0x800002e0, 0x00000176, 0x00000320, 0x003fc000
playback_helper_2b8:
    ldm       r0!, {r3, r4, r5, r6}
    stm       r1!, {r3, r4, r5, r6}
    subs      r2, r2, #1
    bne       playback_helper_2b8
    bx        lr
    // Offset 0x2c2 parameter, pointer or padding.
    .hword 0xbf00, 0x60d8, 0xd9a0, 0xa160, 0x62b1, 0xb2a0, 0xa262, 0x0e05
    .hword 0xe4e3, 0xc41d, 0x1e14, 0x4cc6, 0xc61f, 0x1fa6, 0x87c4, 0xc620
    .hword 0x208a, 0x81c4, 0x4826, 0x2684, 0x874a, 0x4426, 0xe25a, 0x6f2c
    .hword 0x2ee2, 0x974e, 0x5010, 0x1097, 0x9754, 0xff12, 0x1051, 0x5201
    .hword 0x0510, 0x1252, 0x90d2, 0xfb14, 0x168f, 0x6211, 0x12a0, 0x3862
    .hword 0xe259, 0x6e3a, 0x3ce2, 0xe270, 0x003e, 0x0000, 0x0000, 0x0000
    .hword 0x0400, 0x4000, 0x0017, 0x0000, 0xdffc, 0xf004, 0xe51f, 0xe6ff
    .hword 0xe013, 0x6b01, 0xe056, 0xd406, 0xe051, 0x0d40, 0x00ee, 0x8a80
    .hword 0x012b, 0x8f00, 0x0088, 0x1580, 0x00ac, 0x0000, 0x0055, 0x8000
    .hword 0x006b, 0xcf80, 0x0088, 0x1580, 0x00ac, 0x0880, 0x0000, 0x0560
    .hword 0x0000, 0x0870, 0x0000, 0x0550, 0x0000, 0x021c, 0x0000, 0x02a8
    .hword 0x0000, 0x0047, 0x0000, 0x0001, 0x0000, 0x66cc, 0xe08c
.Lfull_runtime_380:
    // Offset 0x380 parameter, pointer or padding.
    .word 0x00179000
.Lfull_runtime_384:
    // Offset 0x384 parameter, pointer or padding.
    .word 0xe08bd1d4
.Lfull_runtime_388:
    // Offset 0x388 parameter, pointer or padding.
    .word 0x0017a600, 0xe0579c4d, 0x0017f52d, 0x00002800, 0x00001400, 0x00001000
    .word 0x00000800, 0x00000004, 0x00000000
.Lfull_runtime_3ac:
    // Offset 0x3ac parameter, pointer or padding.
    .word 0x0017a000
.Lfull_runtime_3b0:
    // Offset 0x3b0 parameter, pointer or padding.
    .word 0x00043e40, 0x000556c0, 0x00011140, 0x00015780, 0x00000140, 0x00000180
    .word 0x0032a000, 0x003fc000
.Lfull_runtime_3d0:
    // Offset 0x3d0 parameter, pointer or padding.
    .word 0xb9dd0230, 0xb9ba0046, 0xffbc0023, 0x00200002, 0x01180010, 0x00409c0e
    .word 0x10a8088c, 0x20e418c8, 0x290428fc, 0x31182908, 0x01403120, 0x01a00168
    .word 0x01d801b8, 0x12280210, 0x12801260, 0x02d802a0, 0x133412fc, 0x236c234c
    .word 0x13c4138c, 0x242023e8, 0x34383430, 0x3c583c50, 0x44982490, 0x04bc4cb8
    .word 0x4cf44cc8, 0x551c4d00, 0x052c4d28, 0x06200604, 0xbf000628
.Lfull_runtime_444:
    // Offset 0x444 parameter, pointer or padding.
    .word 0x50583202
.Lfull_runtime_448:
    // Offset 0x448 parameter, pointer or padding.
    .word 0xe05ea000
.Lfull_runtime_44c:
    // Offset 0x44c parameter, pointer or padding.
    .word 0x0017b000
.Lfull_runtime_450:
    // Offset 0x450 parameter, pointer or padding.
    .word 0xe0500756
.Lfull_runtime_454:
    // Offset 0x454 parameter, pointer or padding.
    .word 0x0017b716
.Lfull_runtime_458:
    // Offset 0x458 parameter, pointer or padding.
    .word 0xe08c75cc
.Lfull_runtime_45c:
    // Offset 0x45c parameter, pointer or padding.
    .word 0xe08be2d4
.Lfull_runtime_460:
    // Offset 0x460 parameter, pointer or padding.
    .word 0x0017da20
.Lfull_runtime_464:
    // Offset 0x464 parameter, pointer or padding.
    .word 0x31272625
.Lfull_runtime_468:
    // Offset 0x468 parameter, pointer or padding.
    .word 0x0017e400
.Lfull_runtime_46c:
    // Offset 0x46c parameter, pointer or padding.
    .word 0xdffc3814
.Lfull_runtime_470:
    // Offset 0x470 parameter, pointer or padding.
    .word 0xe03dffe5
.Lfull_runtime_474:
    // Offset 0x474 parameter, pointer or padding.
    .word 0xe0586631
.Lfull_runtime_478:
    // Offset 0x478 parameter, pointer or padding.
    .word 0xe08bd344
.Lfull_runtime_47c:
    // Offset 0x47c parameter, pointer or padding.
    .word 0xe0579c6b
.Lfull_runtime_480:
    // Offset 0x480 parameter, pointer or padding.
    .word 0x00049af0, 0x00000000, 0x00000000
legacy_save_preview_and_start:
    push      {r0, r1, r2, r3, r4, r5, r6, r7, lr}
    mrs       r7, apsr
    adr       r6, .Lfull_runtime_4e8
.Lfull_runtime_494:
    ldm       r6!, {r0, r1}
    cmp       r0, #0
    beq       .Lfull_runtime_4d8
    add.w     r2, r0, #0xf0
    adr       r3, .Lfull_runtime_500
    add       r3, r1
    movs      r5, #0xc
.Lfull_runtime_4a4:
    ldr       r4, [r2], #4
    ldr       r1, [r3], #4
    cmp       r4, r1
    bne       .Lfull_runtime_4d6
    subs      r5, r5, #1
    bne       .Lfull_runtime_4a4
    add.w     r2, r0, #0xf0
    movs      r5, #0xc
.Lfull_runtime_4ba:
    ldr       r4, [r0], #4
    str       r4, [r2], #4
    subs      r5, r5, #1
    bne       .Lfull_runtime_4ba
    sub.w     r2, r2, #0x30
    mcr       p15, #0, r2, c7, c10, #1
    add.w     r2, r2, #0x2f
    mcr       p15, #0, r2, c7, c10, #1
.Lfull_runtime_4d6:
    b         .Lfull_runtime_494
.Lfull_runtime_4d8:
    dsb       sy
    msr       apsr_nzcvqg, r7
    pop.w     {r0, r1, r2, r3, r4, r5, r6, r7, lr}
    b.w       legacy_enter_combined_playback
.Lfull_runtime_4e8:
    // Offset 0x4e8 parameter, pointer or padding.
    .word 0x00025e44, 0x00000000, 0x00026054, 0x00000030, 0x00000000, 0x00000000
.Lfull_runtime_500:
    // Offset 0x500 parameter, pointer or padding.
    .word 0x00000640, 0x000004b0, 0x00000640, 0x0000042a, 0x00000640, 0x0000034c
    .word 0x00000640, 0x0000034c, 0x00000000, 0x00000000, 0x00000000, 0x0000006f
    .word 0x00000640, 0x000004b0, 0x00000580, 0x000003ac, 0x00000580, 0x000002e6
    .word 0x00000580, 0x000002e6, 0x00000000, 0x00000000, 0x00000060, 0x000000e5
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
legacy_enter_combined_playback:
    ldr.w     pc, .Lfull_runtime_590
.Lfull_runtime_590:
    // Offset 0x590 parameter, pointer or padding.
    .word 0x0213901d, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000

.section .binned_runtime,"ax"
.global binned_runtime_entry
.thumb_func
binned_runtime_entry:
    mov.w     r0, #0x178000
    ldr.w     r1, .Lbinned_runtime_468
    movs      r2, #1
    movs      r3, #0
    movs      r4, #0
    stm.w     r0, {r1, r2, r3, r4}
    ldr.w     r0, .Lbinned_runtime_46c
    ldr.w     r1, .Lbinned_runtime_470
    movw      r2, #0x300
    bl        playback_helper_2dc
    mov.w     r0, #0x17e000
    ldr.w     r1, .Lbinned_runtime_474
    movs      r2, #0
.Lbinned_runtime_02c:
    mov       r3, r1
    cmp       r2, #0xea
    blo       .Lbinned_runtime_044
    cmp       r2, #0xec
    bhi       .Lbinned_runtime_044
    sub.w     r3, r2, #0xea
    lsl.w     r3, r3, #0xc
    ldr.w     r6, .Lbinned_runtime_478
    add       r3, r6
.Lbinned_runtime_044:
    str.w     r3, [r0, r2, lsl #2]
    add.w     r1, r1, #0x1000
    adds      r2, r2, #1
    cmp.w     r2, #0x100
    bne       .Lbinned_runtime_02c
    ldr.w     r0, .Lbinned_runtime_47c
    ldr       r1, .Lbinned_runtime_3a4
    movs      r2, #0xf
    bl        playback_helper_2dc
    ldr       r1, .Lbinned_runtime_3a4
    movw      r0, #0x550
    str       r0, [r1, #0x40]
    str       r0, [r1, #0x5c]
    subs      r0, r0, #1
    str       r0, [r1, #0x68]
    ldr.w     r0, .Lbinned_runtime_480
    ldr       r1, .Lbinned_runtime_3d0
    movs      r2, #0x53
    bl        playback_helper_2dc
    ldr       r0, .Lbinned_runtime_3a8
    ldr       r1, .Lbinned_runtime_3ac
    movs      r2, #3
    bl        playback_helper_2dc
    ldr       r1, .Lbinned_runtime_3d0
    addw      r4, pc, #0x392
    adr       r5, .Lbinned_runtime_3f4
    mov       r7, r1
    addw      r8, pc, #0x36a
    addw      sb, pc, #0x3d3
.Lbinned_runtime_096:
    ldrsh     r3, [r5], #2
    cmp       r5, r8
    it        eq
    lsleq     r3, r3, #2
    ldrb      r0, [r4], #1
    and       r6, r0, #0xf
    cmp       r6, #0xf
    it        eq
    ldrbeq    r6, [r4], #1
    add.w     r7, r7, r6, lsl #2
    mov       r2, r7
    lsrs      r0, r0, #4
.Lbinned_runtime_0b8:
    ldr       r6, [r2]
    add       r6, r3
    str       r6, [r2]
    subs      r0, r0, #1
    beq       .Lbinned_runtime_0cc
    ldrb      r6, [r4], #1
    add.w     r2, r2, r6, lsl #2
    b         .Lbinned_runtime_0b8
.Lbinned_runtime_0cc:
    cmp       r4, sb
    blo       .Lbinned_runtime_096
    ldr       r0, .Lbinned_runtime_484
    adr       r4, .Lbinned_runtime_3d4
    ldr       r5, .Lbinned_runtime_488
    movs      r7, #0x1e
.Lbinned_runtime_0d8:
    ldm.w     r0, {r1, r2, r3}
    and       r6, r5, #0xf
    cmp       r1, r6
    bne       .Lbinned_runtime_190
    ubfx      r6, r5, #4, #4
    cmp       r2, r6
    bne       .Lbinned_runtime_190
    ldr       r6, [r4], #4
    cmp       r3, r6
    bne       .Lbinned_runtime_190
    ldr       r6, [r4], #4
    str       r6, [r0, #8]
    adds      r0, #0xc
    lsrs      r5, r5, #8
    bne       .Lbinned_runtime_0d8
    addw      r8, pc, #0x23c
    addw      sb, pc, #0x248
    addw      r4, pc, #0x1dc
    addw      r5, pc, #0x22f
    movs      r7, #0
.Lbinned_runtime_112:
    bl        playback_helper_1b0
    ldr       r3, [r0]
    adds      r7, r7, #1
    cmp       r3, r1
    bne       .Lbinned_runtime_190
    cmp       r4, r5
    blo       .Lbinned_runtime_112
    addw      r4, pc, #0x1c4
.Lbinned_runtime_126:
    bl        playback_helper_1b0
    str       r2, [r0]
    bic       r0, r0, #0x1f
    mcr       p15, #0, r0, c7, c10, #1
    cmp       r4, r5
    blo       .Lbinned_runtime_126
    mov.w     r0, #0x178000
    mcr       p15, #0, r0, c7, c10, #1
    ldr       r0, .Lbinned_runtime_3a4
    ldr       r1, .Lbinned_runtime_48c
.Lbinned_runtime_144:
    mcr       p15, #0, r0, c7, c10, #1
    add.w     r0, r0, #0x20
    cmp       r0, r1
    blo       .Lbinned_runtime_144
    dsb       sy
    subw      r2, r0, #0x3ff
    ldr       r1, .Lbinned_runtime_490
    movs      r0, #0
    str       r0, [r1]
    mcr       p15, #0, r1, c7, c10, #1
    dsb       sy
    mcr       p15, #0, r0, c8, c3, #0
    dsb       sy
    str       r2, [r1]
    mcr       p15, #0, r1, c7, c10, #1
    dsb       sy
    mcr       p15, #0, r0, c8, c3, #0
    mcr       p15, #0, r0, c7, c1, #6
    mcr       p15, #0, r0, c7, c1, #0
    dsb       sy
    isb       sy
    movs      r7, #1
    b         .Lbinned_runtime_194
.Lbinned_runtime_190:
    orr       r7, r7, #0x80000000
.Lbinned_runtime_194:
    mov.w     r0, #0x178000
    str       r7, [r0, #8]
    mcr       p15, #0, r0, c7, c10, #1
    dsb       sy
    pop       {r0, r1}
    msr       apsr_nzcvqg, r0
    pop.w     {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, ip, lr}
    b.w       legacy_install_evf
playback_helper_1b0:
    ldrb      r0, [r4]
    ldrb      r2, [r4, #1]
    orr.w     r0, r0, r2, lsl #8
    ldrb      r3, [r4, #2]
    adds      r4, r4, #3
    ubfx      r2, r3, #5, #2
    ldr.w     r2, [r8, r2, lsl #2]
    add.w     r0, r2, r0, lsl #2
    and       r6, r3, #0x1f
    add.w     r6, sb, r6, lsl #2
    ldr       r1, [r6]
    lsls      r3, r3, #0x18
    ite       mi
    movmi     r2, r1
    ldrpl     r2, [r6, #4]
    bx        lr
binned_read_live_metadata:
    push      {r4, r5, r6, r7, lr}
    mov       r7, r1
    sub       sp, #0x4c
    mov       r4, r0
    ldr       r5, .Lbinned_runtime_494
    movs      r1, #0x20
    add       r0, sp, #0x2c
    blx       r5
    movs      r1, #0x28
    add       r0, sp, #4
    blx       r5
    ldr       r0, [r4, #0x14]
    ldr       r5, .Lbinned_runtime_498
    blx       r5
    mrs       r5, apsr
    push.w    {r0, r1, r2, r3, r6, ip}
    ldr       r1, [r4, #0x14]
    cmp       r1, #3
    beq       .Lbinned_runtime_20a
    movs      r0, #2
    b         .Lbinned_runtime_222
.Lbinned_runtime_20a:
    ldr       r1, .Lbinned_runtime_49c
    cmp       r0, r1
    it        ne
    movne     r0, #3
    bne       .Lbinned_runtime_222
    bl        playback_helper_244
    cmp       r0, #1
    bne       .Lbinned_runtime_222
    mov.w     r1, #0x17a000
    str       r1, [sp]
.Lbinned_runtime_222:
    mov.w     r1, #0x178000
    str       r0, [r1, #0xc]
    cmp       r0, #3
    bhs       .Lbinned_runtime_238
    pop.w     {r0, r1, r2, r3, r6, ip}
    msr       apsr_nzcvqg, r5
    ldr.w     pc, .Lbinned_runtime_4a0
.Lbinned_runtime_238:
    mcr       p15, #0, r1, c7, c10, #1
    dsb       sy
    cpsid     if
.Lbinned_runtime_242:
    b         .Lbinned_runtime_242
playback_helper_244:
    push      {r4, r6, r7, lr}
    adr       r6, .Lbinned_runtime_2ac
.Lbinned_runtime_248:
    ldm       r6!, {r0, r1}
    uxtb      r2, r0
    ldr.w     ip, .Lbinned_runtime_4a4
    add       ip, r2
    ldrd      r2, r3, [ip, #8]
    subs      r7, r3, #1
    cmp       r7, #4
    bhi       .Lbinned_runtime_2a2
    ldrd      r4, r7, [ip, #0x10]
    tst.w     r0, #-0x80000000
    ubfx      r0, r0, #8, #8
    bne       .Lbinned_runtime_274
    cmp       r4, r0
    blo       .Lbinned_runtime_2a2
    cmp       r7, r1
    blo       .Lbinned_runtime_2a2
    b         .Lbinned_runtime_27c
.Lbinned_runtime_274:
    cmp       r4, r0
    bne       .Lbinned_runtime_2a2
    cmp       r7, r1
    blo       .Lbinned_runtime_2a2
.Lbinned_runtime_27c:
    dmb       sy
    ldrd      r0, r1, [ip, #8]
    cmp       r0, r2
    bne       .Lbinned_runtime_2a2
    cmp       r1, r3
    bne       .Lbinned_runtime_2a2
    ldrd      r0, r1, [ip, #0x10]
    cmp       r0, r4
    bne       .Lbinned_runtime_2a2
    cmp       r1, r7
    bne       .Lbinned_runtime_2a2
    adr       r0, playback_helper_2dc
    cmp       r6, r0
    blo       .Lbinned_runtime_248
    movs      r0, #1
    pop       {r4, r6, r7, pc}
.Lbinned_runtime_2a2:
    adr       r0, .Lbinned_runtime_2ac
    subs      r0, r6, r0
    lsrs      r0, r0, #3
    adds      r0, r0, #3
    pop       {r4, r6, r7, pc}
.Lbinned_runtime_2ac:
    // Offset 0x2ac parameter, pointer or padding.
    .word 0x00000300, 0x001ae000, 0x00000360, 0x012b8a80, 0x800002a0, 0x000556aa
    .word 0x800002c0, 0x00015756, 0x800002e0, 0x00000176, 0x00000320, 0x003fc000
playback_helper_2dc:
    ldm       r0!, {r3, r4, r5, r6}
    stm       r1!, {r3, r4, r5, r6}
    subs      r2, r2, #1
    bne       playback_helper_2dc
    bx        lr
    // Offset 0x2e6 parameter, pointer or padding.
    .hword 0xbf00, 0x60d8, 0xd9a0, 0xa160, 0x62b1, 0xb2a0, 0xa262, 0x0e05
    .hword 0xe4e3, 0xc41d, 0x1e14, 0x4cc6, 0xc61f, 0x1fa6, 0x87c4, 0xc620
    .hword 0x208a, 0x81c4, 0x4826, 0x2684, 0x874a, 0x4426, 0xe25a, 0x6f2c
    .hword 0x2ee2, 0x974e, 0x5010, 0x1097, 0x9754, 0xff12, 0x1051, 0x5201
    .hword 0x0510, 0x1252, 0x90d2, 0xfb14, 0x168f, 0x6211, 0x12a0, 0x3862
    .hword 0xe259, 0x6e3a, 0x3ce2, 0xe270, 0x003e, 0x0000, 0x0000, 0x0000
    .hword 0x0400, 0x4000, 0x0017, 0x0000, 0xdffc, 0xf004, 0xe51f, 0xe6ff
    .hword 0xe013, 0x6b01, 0xe056, 0xd406, 0xe051, 0x0d40, 0x00ee, 0x8a80
    .hword 0x012b, 0x8f00, 0x0088, 0x1580, 0x00ac, 0x0000, 0x0055, 0x8000
    .hword 0x006b, 0xcf80, 0x0088, 0x1580, 0x00ac, 0x0880, 0x0000, 0x0560
    .hword 0x0000, 0x0870, 0x0000, 0x0550, 0x0000, 0x021c, 0x0000, 0x02a8
    .hword 0x0000, 0x0047, 0x0000, 0x0001, 0x0000, 0x66cc, 0xe08c
.Lbinned_runtime_3a4:
    // Offset 0x3a4 parameter, pointer or padding.
    .word 0x00179000
.Lbinned_runtime_3a8:
    // Offset 0x3a8 parameter, pointer or padding.
    .word 0xe08bd1d4
.Lbinned_runtime_3ac:
    // Offset 0x3ac parameter, pointer or padding.
    .word 0x0017a600, 0xe0579c4d, 0x0017f535, 0x00002800, 0x00001400, 0x00001000
    .word 0x00000800, 0x00000004, 0x00000000
.Lbinned_runtime_3d0:
    // Offset 0x3d0 parameter, pointer or padding.
    .word 0x0017a000
.Lbinned_runtime_3d4:
    // Offset 0x3d4 parameter, pointer or padding.
    .word 0x00043e40, 0x000556c0, 0x00011140, 0x00015780, 0x00000140, 0x00000180
    .word 0x0032a000, 0x003fc000
.Lbinned_runtime_3f4:
    // Offset 0x3f4 parameter, pointer or padding.
    .word 0xff50fd90, 0x582c4e27, 0xffeaffb2, 0x16164e4e, 0xfff5ffd9, 0xfffd0066
    .word 0xffe0ffd0, 0xfce00118, 0xfffffbc8, 0x0f9f9c0e, 0x080c0a3f, 0x0c260c08
    .word 0x0e0a4091, 0x240e0806, 0x12111f0e, 0x080e6085, 0x0c180c1f, 0x080e6082
    .word 0x0e160e1f, 0x9a751216, 0x1c0c1f08, 0x089a620a, 0x361c0e1f, 0x02470102
    .word 0xce2f02c4, 0x38121f02, 0x1c511804, 0x2e020736, 0x00121803
.Lbinned_runtime_468:
    // Offset 0x468 parameter, pointer or padding.
    .word 0x53313601
.Lbinned_runtime_46c:
    // Offset 0x46c parameter, pointer or padding.
    .word 0xe05ea000
.Lbinned_runtime_470:
    // Offset 0x470 parameter, pointer or padding.
    .word 0x0017b000
.Lbinned_runtime_474:
    // Offset 0x474 parameter, pointer or padding.
    .word 0xe0500756
.Lbinned_runtime_478:
    // Offset 0x478 parameter, pointer or padding.
    .word 0x0017b716
.Lbinned_runtime_47c:
    // Offset 0x47c parameter, pointer or padding.
    .word 0xe08c75cc
.Lbinned_runtime_480:
    // Offset 0x480 parameter, pointer or padding.
    .word 0xe08be2d4
.Lbinned_runtime_484:
    // Offset 0x484 parameter, pointer or padding.
    .word 0x0017da20
.Lbinned_runtime_488:
    // Offset 0x488 parameter, pointer or padding.
    .word 0x31272625
.Lbinned_runtime_48c:
    // Offset 0x48c parameter, pointer or padding.
    .word 0x0017e400
.Lbinned_runtime_490:
    // Offset 0x490 parameter, pointer or padding.
    .word 0xdffc3814
.Lbinned_runtime_494:
    // Offset 0x494 parameter, pointer or padding.
    .word 0xe03dffe5
.Lbinned_runtime_498:
    // Offset 0x498 parameter, pointer or padding.
    .word 0xe0586631
.Lbinned_runtime_49c:
    // Offset 0x49c parameter, pointer or padding.
    .word 0xe08bd344
.Lbinned_runtime_4a0:
    // Offset 0x4a0 parameter, pointer or padding.
    .word 0xe0579c6b
.Lbinned_runtime_4a4:
    // Offset 0x4a4 parameter, pointer or padding.
    .word 0x00049af0
legacy_install_evf:
    push      {r0, r1, r2, r3, r4, r5, r6, r7, lr}
    mrs       r7, apsr
    mov.w     r0, #0x178000
    ldm.w     r0, {r1, r2, r3, r4}
    ldr       r5, .Lbinned_runtime_624
    cmp       r1, r5
    bne.w     .Lbinned_runtime_546
    cmp       r2, #1
    bne.w     .Lbinned_runtime_546
    cmp       r3, #1
    bne.w     .Lbinned_runtime_546
    cmp       r4, #0
    bne.w     .Lbinned_runtime_546
    addw      r6, pc, #0x84
.Lbinned_runtime_4d4:
    ldr       r0, [r6], #4
    cmp       r0, #0
    beq       .Lbinned_runtime_50c
    movs      r5, #0xc
.Lbinned_runtime_4de:
    ldr       r4, [r0], #4
    ldr       r1, [r6], #4
    cmp       r4, r1
    bne.w     .Lbinned_runtime_546
    subs      r5, r5, #1
    bne       .Lbinned_runtime_4de
    add.w     r0, r0, #0xc0
    movs      r5, #0xc
.Lbinned_runtime_4f6:
    ldr       r4, [r0], #4
    ldr       r1, [r6], #4
    cmp       r4, r1
    bne.w     .Lbinned_runtime_546
    subs      r5, r5, #1
    bne       .Lbinned_runtime_4f6
    b.w       .Lbinned_runtime_4d4
.Lbinned_runtime_50c:
    addw      r6, pc, #0x48
.Lbinned_runtime_510:
    ldr       r0, [r6], #4
    cmp       r0, #0
    beq       .Lbinned_runtime_546
    add.w     r6, r6, #0x60
    add.w     r2, r0, #0xf0
    mov       r3, r2
    movs      r5, #0xc
.Lbinned_runtime_524:
    ldr       r4, [r0], #4
    str       r4, [r2], #4
    subs      r5, r5, #1
    bne       .Lbinned_runtime_524
    bic       r3, r3, #0x1f
.Lbinned_runtime_534:
    mcr       p15, #0, r3, c7, c10, #1
    add.w     r3, r3, #0x20
    cmp       r3, r2
    blo.w     .Lbinned_runtime_534
    b.w       .Lbinned_runtime_510
.Lbinned_runtime_546:
    dsb       sy
    msr       apsr_nzcvqg, r7
    pop.w     {r0, r1, r2, r3, r4, r5, r6, r7, lr}
    b.w       binned_profile_entry
    // Offset 0x556 parameter, pointer or padding.
    .hword 0xbf00, 0x5e44, 0x0002, 0x0640, 0x0000, 0x04b0, 0x0000, 0x0640
    .hword 0x0000, 0x042a, 0x0000, 0x0640, 0x0000, 0x042a, 0x0000, 0x0640
    .hword 0x0000, 0x042a, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000
    .hword 0x0000, 0x0000, 0x0000, 0x0640, 0x0000, 0x04b0, 0x0000, 0x0640
    .hword 0x0000, 0x042a, 0x0000, 0x0640, 0x0000, 0x034c, 0x0000, 0x0640
    .hword 0x0000, 0x034c, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000, 0x0000
    .hword 0x0000, 0x006f, 0x0000, 0x6054, 0x0002, 0x0640, 0x0000, 0x04b0
    .hword 0x0000, 0x0580, 0x0000, 0x03ac, 0x0000, 0x0580, 0x0000, 0x03ac
    .hword 0x0000, 0x0580, 0x0000, 0x03ac, 0x0000, 0x0000, 0x0000, 0x0000
    .hword 0x0000, 0x0060, 0x0000, 0x0082, 0x0000, 0x0640, 0x0000, 0x04b0
    .hword 0x0000, 0x0580, 0x0000, 0x03ac, 0x0000, 0x0580, 0x0000, 0x02e6
    .hword 0x0000, 0x0580, 0x0000, 0x02e6, 0x0000, 0x0000, 0x0000, 0x0000
    .hword 0x0000, 0x0060, 0x0000, 0x00e5, 0x0000, 0x0000, 0x0000
.Lbinned_runtime_624:
    // Offset 0x624 parameter, pointer or padding.
    .word 0x53313601, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000, 0x00000000
    .word 0x00000000, 0x00000000, 0x00000000
