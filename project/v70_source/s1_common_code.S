// V7.0 shared S1 resident gates and display routes.
// The linked C geometry records begin at offset 0x11e4.
.syntax unified
.thumb
.section .common_code,"ax"
.global playback_before_kernel
.thumb_func
playback_before_kernel:
    push.w    {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, ip, lr}
    mrs       r0, apsr
    push      {r0, r1}
    bl        playback_install
    pop       {r0, r1}
    msr       apsr_nzcvqg, r0
    pop.w     {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, ip, lr}
    ldr.w     pc, .Lcommon_literal_007c
playback_after_og:
    push.w    {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, ip, lr}
    mrs       r0, apsr
    push      {r0, r1}
    bl        playback_install
    pop       {r0, r1}
    msr       apsr_nzcvqg, r0
    pop.w     {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, ip, lr}
    ldr.w     pc, .Lcommon_literal_0080
playback_after_heap:
    push.w    {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, ip, lr}
    mrs       r0, apsr
    push      {r0, r1}
    ldr       r0, .Lcommon_literal_0084
    ldr       r0, [r0, #8]
    tst.w     r0, #1
    nop
    bl        beta_hq_install
    bl        playback_port_install
    cmp       r0, #1
    beq       .Lcommon_006c
    ldr       r0, .Lcommon_literal_0084
    movs      r1, #0xd3
    str       r1, [r0, #0xc]
    mcr       p15, #0, r0, c7, c10, #1
    dsb       sy
    cpsid     if
.Lcommon_0068:
    wfe
    b         .Lcommon_0068
.Lcommon_006c:
    bl        og_proxy_install
    pop       {r0, r1}
    msr       apsr_nzcvqg, r0
    pop.w     {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, ip, pc}
    .org 0x7c
.Lcommon_literal_007c:
    .word 0xe037f518
.Lcommon_literal_0080:
    .word 0x008001e1
.Lcommon_literal_0084:
    .word 0x0213abc0
beta_vertical_start:
    push.w    {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, ip, lr}
    mrs       r0, apsr
    push      {r0, r1}
    ldr       r0, .Lcommon_literal_00d8
    mov.w     r1, #0x800000
    movw      r2, #0x580
.Lcommon_009c:
    ldr       r3, [r0], #4
    str       r3, [r1], #4
    subs      r2, r2, #1
    bne       .Lcommon_009c
    mov.w     r0, #0x800000
    ldr       r1, .Lcommon_literal_00dc
.Lcommon_00ae:
    mcr       p15, #0, r0, c7, c10, #1
    adds      r0, #0x20
    cmp       r0, r1
    blo       .Lcommon_00ae
    dsb       sy
    movs      r0, #0
    mcr       p15, #0, r0, c7, c1, #0
    dsb       sy
    isb       sy
    pop       {r0, r1}
    msr       apsr_nzcvqg, r0
    pop.w     {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, ip, lr}
    ldr.w     pc, .Lcommon_literal_00e0
.Lcommon_literal_00d8:
    .word 0x00808200
.Lcommon_literal_00dc:
    .word 0x00801600
.Lcommon_literal_00e0:
    .word 0x00800001
playback_allocation_entry:
    push.w    {r0, r1, r2, r3, ip, lr}
    cmp       r0, #1
    bne       .Lcommon_0106
    bl        playback_is_fullheight_sraw
    cmp       r0, #0
    beq       .Lcommon_0106
    pop.w     {r0, r1, r2, r3, ip, lr}
    movw      r0, #0x2800
    str       r0, [r1]
    movw      r0, #0xac0
    str       r0, [r2]
    bx        lr
.Lcommon_0106:
    pop.w     {r0, r1, r2, r3, ip, lr}
    push      {r4, lr}
    cbnz      r0, .Lcommon_0112
    ldr.w     pc, .Lcommon_literal_0148
.Lcommon_0112:
    cmp       r0, #1
    beq       .Lcommon_011a
    ldr.w     pc, .Lcommon_literal_014c
.Lcommon_011a:
    ldr.w     pc, .Lcommon_literal_0150
playback_orca_geometry_entry:
    push.w    {r0, r1, r2, r3, ip, lr}
    bl        playback_is_fullheight_sraw
    cmp       r0, #0
    pop.w     {r0, r1, r2, r3, ip, lr}
    beq       .Lcommon_0138
    movw      r1, #0x1000
    movw      r2, #0xaa0
    b         .Lcommon_0140
.Lcommon_0138:
    movw      r1, #0x1000
    movw      r2, #0x870
.Lcommon_0140:
    ldr       r0, [r5]
    cmp       r0, #0
    ldr.w     pc, .Lcommon_literal_0154
.Lcommon_literal_0148:
    .word 0x04008403
.Lcommon_literal_014c:
    .word 0x040083f1
.Lcommon_literal_0150:
    .word 0x0400840f
.Lcommon_literal_0154:
    .word 0x0400982d
playback_postdev16_entry:
    push      {r1, r2, r3, lr}
    mrs       r3, apsr
    ldr       r1, .Lcommon_literal_0188
    ldr       r2, [r1, #0x18]
    cmp.w     r2, #0x1000
    bne       .Lcommon_0174
    ldr       r2, [r1, #0x1c]
    movw      r1, #0xaa0
    cmp       r2, r1
    it        eq
    moveq     r0, #0x10
.Lcommon_0174:
    msr       apsr_nzcvqg, r3
    pop.w     {r1, r2, r3, lr}
    str       r0, [sp]
    movs      r5, #0
    strd      r5, r4, [sp, #4]
    ldr.w     pc, .Lcommon_literal_018c
.Lcommon_literal_0188:
    .word 0x0213abc0
.Lcommon_literal_018c:
    .word 0x04008df9
playback_geometry_entry:
    push.w    {r0, r1, r2, r3, ip, lr}
    ldr.w     r0, [r8]
    ldr.w     r1, [r8, #4]
    mov       r2, r7
    bl        playback_geometry_for_file
    mov       r7, r0
    pop.w     {r0, r1, r2, r3, ip, lr}
    ldr.w     r0, [r4, #0xfcc]
    ldr       r1, [r7, #8]
    cmp       r0, #0
    ldr.w     pc, .Lcommon_literal_022c
playback_live_entry:
    push.w    {r0, r1, r2, r3, ip, lr}
    bl        playback_enter_live
    pop.w     {r0, r1, r2, r3, ip, lr}
    push      {r4, lr}
    mov       r4, r0
    ldr       r0, [r0, #0x34]
    cmp       r0, #0
    ldr.w     pc, .Lcommon_literal_0230
playback_ordinary_entry:
    ldr.w     ip, .Lcommon_literal_0234
    cmp       lr, ip
    beq       .Lcommon_01f2
    ldr.w     ip, .Lcommon_literal_0238
    cmp       lr, ip
    bne       .Lcommon_01ee
    ldr.w     ip, .Lcommon_literal_023c
    ldr.w     ip, [ip, #8]
    tst.w     ip, #2
    beq       .Lcommon_01ee
    ldr.w     pc, .Lcommon_literal_0240
.Lcommon_01ee:
    ldr.w     pc, .Lcommon_literal_0244
.Lcommon_01f2:
    push      {r4, r5, r6, r7, lr}
    mov       r7, r1
    sub       sp, #0x4c
    mov       r4, r0
    ldr       r5, .Lcommon_literal_0248
    movs      r1, #0x20
    add       r0, sp, #0x2c
    blx       r5
    movs      r1, #0x28
    add       r0, sp, #4
    blx       r5
    ldr       r0, [r4, #0x14]
    ldr       r5, .Lcommon_literal_024c
    blx       r5
    mrs       r5, apsr
    push.w    {r0, r1, r2, r3, r6, ip}
    ldr       r1, [r4, #0x14]
    bl        playback_ordinary_profile
    str       r0, [sp]
    pop.w     {r0, r1, r2, r3, r6, ip}
    msr       apsr_nzcvqg, r5
    ldr.w     pc, .Lcommon_literal_0250
    .org 0x22c
.Lcommon_literal_022c:
    .word 0xe03155d9
.Lcommon_literal_0230:
    .word 0x04000085
.Lcommon_literal_0234:
    .word 0x04016579
.Lcommon_literal_0238:
    .word 0x04024a01
.Lcommon_literal_023c:
    .word 0x0213abc0
.Lcommon_literal_0240:
    .word 0x0017f52d
.Lcommon_literal_0244:
    .word 0xe0579c4d
.Lcommon_literal_0248:
    .word 0xe03dffe5
.Lcommon_literal_024c:
    .word 0xe0586631
.Lcommon_literal_0250:
    .word 0xe0579c6b
display_record_entry:
    push.w    {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, ip, lr}
    mrs       r0, apsr
    push      {r0, r1}
    add.w     r0, r4, #0x40
    ldr.w     r1, [sl]
    mov       r2, r8
    bl        monitor_frame_receipt
    pop       {r0, r1}
    msr       apsr_nzcvqg, r0
    pop.w     {r0, r1, r2, r3, r4, r5, r6, r7, r8, sb, sl, fp, ip, lr}
    ldr.w     r0, [sl]
    ldr       r0, [r0, #0x2c]
    cmp       r0, #1
    beq       .Lcommon_0284
    ldr.w     pc, .Lcommon_literal_0288
.Lcommon_0284:
    ldr.w     pc, .Lcommon_literal_028c
.Lcommon_literal_0288:
    .word 0xe013f175
.Lcommon_literal_028c:
    .word 0xe013f191
display_lookup_entry:
    push      {r3, r4, r5, lr}
    ldr       r4, [sp, #0x10]
    str       r4, [sp]
    ldr.w     lr, .Lcommon_literal_02e0
    blx       lr
    push.w    {r0, r1, r2, r3, ip, lr}
    mrs       r1, apsr
    push      {r1, r2}
    mov       r1, r6
    mov       r2, r7
    ldr       r3, [sp, #0x2c]
    ldr.w     ip, .Lcommon_literal_02e4
    cmp       r3, ip
    bne       .Lcommon_02ce
    movs      r2, #0
    ldr.w     ip, [sp, #0x54]
    ldr       r1, .Lcommon_literal_02e8
    cmp       ip, r1
    bne       .Lcommon_02ce
    ldr.w     ip, [sp, #0x4c]
    movw      r1, #0x9bc0
    cmp       ip, r1
    bne       .Lcommon_02ce
    ldr       r2, [r1]
.Lcommon_02ce:
    bl        monitor_lookup_receipt
    str       r0, [sp, #8]
    pop       {r1, r2}
    msr       apsr_nzcvqg, r1
    pop.w     {r0, r1, r2, r3, ip, lr}
    pop       {r3, r4, r5, pc}
.Lcommon_literal_02e0:
    .word 0xe058b22d
.Lcommon_literal_02e4:
    .word 0xe0176089
.Lcommon_literal_02e8:
    .word 0xe013f16b
playback_install:
    push.w    {r4, r5, r6, r7, r8, sb, sl, fp, lr}
    sub       sp, #0x88
    movw      sl, #0xabc0
    movw      r1, #0x4732
    movt      sl, #0x213
    movt      r1, #0x5042
    ldr.w     r0, [sl]
    cmp       r0, r1
    bne.w     .Lcommon_06de
    ldr.w     r1, [sl, #4]
    movs      r0, #1
    cmp       r1, #4
    beq.w     .Lcommon_0764
    movw      sb, #0x37e0
    str.w     r0, [sl, #4]
    movt      sb, #0xdffc
    movw      lr, #0xd406
    ldr.w     r5, [sb, #0x2c]
    movw      r3, #0x6001
    movw      r0, #0xaba0
    movt      lr, #0xe005
    sub.w     r1, lr, #0x40000
    movs      r4, #0
    movt      r3, #0x17
    movt      r0, #0x213
    add.w     ip, sp, #0x48
    add.w     r8, sp, #8
.Lcommon_034e:
    add.w     r6, sb, r4
    ldr.w     r2, [sl, #8]
    ldr       r7, [r6, #0x20]
    cmp       r4, #0x14
    mov       r6, r1
    str.w     r7, [ip, r4]
    it        eq
    addeq.w   r6, r3, #0x8000
    cmp       r4, #0x18
    it        eq
    moveq     r6, r3
    lsls.w    r2, r2, #0x1e
    it        pl
    movpl     r6, r1
    cmp       r5, lr
    mov       r2, r5
    it        ne
    movne     r2, r6
    cmp       r7, r2
    bne.w     .Lcommon_0706
    cmp       r5, lr
    it        eq
    moveq     r6, r1
    str.w     r6, [r8, r4]
    adds      r4, #4
    add.w     r1, r1, #0x100000
    cmp       r4, #0x40
    bne       .Lcommon_034e
    movw      r7, #0x5000
    movw      r2, #0xf8d4
    movt      r7, #0xe031
    movt      r2, #0xfcc
    ldr.w     r1, [r7, #0x5d0]
    cmp       r1, r2
    bne.w     .Lcommon_0724
    movw      r1, #0x55d4
    movw      r2, #0x68b9
    movt      r1, #0xe031
    movt      r2, #0x2800
    ldr       r1, [r1]
    cmp       r1, r2
    bne.w     .Lcommon_0724
    ldr.w     r1, [sl, #8]
    movw      ip, #0x40
    movw      r2, #0xf52d
    movt      ip, #0x400
    movw      r3, #0xb510
    movt      r2, #0x17
    lsls      r1, r1, #0x1e
    itt       pl
    movwpl    r2, #0x9c4d
    movtpl    r2, #0xe057
    ldr.w     r1, [ip, #0x3c]
    movt      r3, #0x4604
    cmp       r1, r3
    bne.w     .Lcommon_0744
    movw      r3, #0x6b40
    ldr.w     r1, [ip, #0x40]
    movt      r3, #0x2800
    cmp       r1, r3
    bne.w     .Lcommon_0744
    movw      lr, #0x8848
    movt      lr, #0x401
    ldr.w     r1, [lr]
    cmp       r1, r2
    bne.w     .Lcommon_0744
    movw      r4, #0x83e8
    movw      r2, #0xb510
    movt      r4, #0x400
    movt      r2, #0xb150
    ldr       r1, [r4]
    cmp       r1, r2
    bne.w     .Lcommon_076a
    movw      r2, #0x2801
    ldr       r1, [r4, #4]
    movt      r2, #0xd00e
    cmp       r1, r2
    bne.w     .Lcommon_076a
    movw      r5, #0x8df0
    movw      r2, #0x6828
    movt      r5, #0x400
    ldrh.w    r1, [r5, #0xa30]
    cmp       r1, r2
    bne.w     .Lcommon_076a
    movw      fp, #0x9822
    movw      r1, #0xf44f
    movt      fp, #0x400
    ldrh.w    r2, [fp]
    cmp       r2, r1
    bne.w     .Lcommon_076a
    ldrh.w    r2, [fp, #2]
    cmp.w     r2, #0x5180
    bne.w     .Lcommon_076a
    ldrh.w    r2, [fp, #4]
    cmp       r2, r1
    bne.w     .Lcommon_076a
    ldrh.w    r1, [fp, #6]
    movw      r2, #0x6207
    cmp       r1, r2
    bne.w     .Lcommon_076a
    ldrh.w    r1, [fp, #8]
    cmp.w     r1, #0x2800
    bne.w     .Lcommon_076a
    movw      r2, #0x9000
    ldr       r1, [r5]
    movt      r2, #0x2500
    cmp       r1, r2
    bne.w     .Lcommon_078a
    movw      r2, #0xe9cd
    ldr       r1, [r5, #4]
    movt      r2, #0x5401
    cmp       r1, r2
    bne.w     .Lcommon_078a
    movw      r1, #0x437c
    movw      r2, #0x702c
    movt      r1, #2
    movt      r2, #0xe08c
    ldr       r1, [r1]
    cmp       r1, r2
    bne.w     .Lcommon_078a
    movw      r6, #0x7fe0
    movs      r1, #0
    movt      r6, #0x213
.Lcommon_04e4:
    ldr.w     r2, [r7, r1, lsl #2]
    add.w     r3, r6, r1, lsl #2
    adds      r1, #1
    cmp.w     r1, #0x400
    str       r2, [r3, #0x20]
    bne       .Lcommon_04e4
    movw      r3, #0x756
    movs      r2, #0
    movt      r3, #0xe030
.Lcommon_0500:
    add.w     r1, sl, r2, lsl #2
    adds      r2, #1
    cmp.w     r2, #0x100
    str       r3, [r1, #0x40]
    add.w     r3, r3, #0x1000
    bne       .Lcommon_0500
    movw      r1, #0xf8df
    movw      r3, #0x9191
    movt      r1, #0xf000
    movt      r3, #0x213
    str.w     r1, [r6, #0x5f0]
    movw      r1, #0x85d4
    movt      r1, #0x213
    str       r3, [r1]
    add.w     r1, r1, #0x142
    str.w     r1, [sl, #0x94]
    add.w     r1, sl, #0x41
    str       r1, [sp, #4]
    str       r1, [sp, #0x14]
.Lcommon_0540:
    adds      r6, #0x20
    sub.w     r1, r0, #0x1bc0
    cmp       r6, r1
    mcr       p15, #0, r6, c7, c10, #1
    blo       .Lcommon_0540
    add.w     r7, sl, #0x20
    dsb       sy
    mov       r1, r7
.Lcommon_0558:
    adds      r1, #0x20
    add.w     r3, sl, #0x420
    cmp       r1, r3
    mcr       p15, #0, r1, c7, c10, #1
    blo       .Lcommon_0558
    dsb       sy
    movs      r6, #0
    movs      r3, #0
    mrs       r1, apsr
    cpsid     if
    str       r1, [sp]
.Lcommon_0576:
    add.w     r2, sb, r3, lsl #2
    adds      r3, #1
    cmp       r3, #0x10
    str       r6, [r2, #0x20]
    bne       .Lcommon_0576
    mov       r3, sb
.Lcommon_0584:
    adds      r3, #0x20
    add.w     r6, sb, #0x40
    cmp       r3, r6
    mcr       p15, #0, r3, c7, c10, #1
    blo       .Lcommon_0584
    movs      r3, #0
    dsb       sy
    dsb       sy
    mcr       p15, #0, r3, c8, c3, #0
    dsb       sy
    mcr       p15, #0, r3, c7, c1, #0
    dsb       sy
    isb       sy
.Lcommon_05b0:
    ldr.w     r1, [r8, r3, lsl #2]
    add.w     r2, sb, r3, lsl #2
    adds      r3, #1
    cmp       r3, #0x10
    str       r1, [r2, #0x20]
    bne       .Lcommon_05b0
.Lcommon_05c0:
    add.w     sb, sb, #0x20
    mcr       p15, #0, sb, c7, c10, #1
    cmp       sb, r6
    blo       .Lcommon_05c0
    dsb       sy
    movs      r2, #0
    dsb       sy
    mcr       p15, #0, r2, c8, c3, #0
    dsb       sy
    mcr       p15, #0, r2, c7, c1, #0
    dsb       sy
    isb       sy
    movw      r2, #0xf8df
    ldr       r1, [sp]
    msr       cpsr_c, r1
    movw      r1, #0x91b5
    movt      r2, #0xf000
    movt      r1, #0x213
    str.w     r2, [ip, #0x3c]
    str.w     r1, [ip, #0x40]
    movw      r1, #0x91cd
    movt      r1, #0x213
    str.w     r1, [lr]
    movw      r1, #0x90e5
    movt      r1, #0x213
    str       r2, [r4]
    str       r1, [r4, #4]
    movw      r1, #0x911f
    movt      r1, #0x213
    str.w     r2, [r5, #0xa30]
    str.w     r1, [fp, #2]
    movw      r1, #0xf3af
    movt      r1, #0x8000
    str.w     r1, [fp, #6]
    movw      r1, #0x9159
    movt      r1, #0x213
    str       r2, [r5]
    str       r1, [r5, #4]
    mov       r1, ip
.Lcommon_064a:
    adds      r1, #0x20
    add.w     r2, ip, #0x24
    cmp       r1, r2
    mcr       p15, #0, r1, c7, c10, #1
    blo       .Lcommon_064a
    movw      r1, #0x8840
    dsb       sy
    movt      r1, #0x401
    mcr       p15, #0, r1, c7, c10, #1
    movw      r1, #0x83e0
    dsb       sy
    movt      r1, #0x400
    mcr       p15, #0, r1, c7, c10, #1
    movw      r1, #0x9820
    dsb       sy
    movt      r1, #0x400
    mcr       p15, #0, r1, c7, c10, #1
    movw      r1, #0x8de0
    dsb       sy
    movt      r1, #0x400
    mcr       p15, #0, r1, c7, c10, #1
    movs      r1, #0
    dsb       sy
    dsb       sy
    mcr       p15, #0, r1, c8, c3, #0
    dsb       sy
    mcr       p15, #0, r1, c7, c1, #0
    dsb       sy
    isb       sy
    ldr       r2, [sp, #0x54]
    str.w     r2, [sl, #0x10]
    ldr       r2, [sp, #4]
    str.w     r2, [sl, #0x14]
    str.w     r1, [sl, #0xc]
    movs      r1, #4
    str.w     r1, [sl, #4]
.Lcommon_06cc:
    adds      r0, #0x20
    mcr       p15, #0, r0, c7, c10, #1
    cmp       r0, r7
    blo       .Lcommon_06cc
    movs      r0, #1
    dsb       sy
    b         .Lcommon_0764
.Lcommon_06de:
    movs      r0, #1
    str.w     r0, [sl, #0xc]
    movs      r0, #2
    str.w     r0, [sl, #4]
    movw      r0, #0xaba0
    movt      r0, #0x213
.Lcommon_06f2:
    adds      r0, #0x20
    add.w     r1, sl, #0x20
    cmp       r0, r1
    mcr       p15, #0, r0, c7, c10, #1
    blo       .Lcommon_06f2
    dsb       sy
    b         .Lcommon_0762
.Lcommon_0706:
    movs      r1, #2
    str.w     r1, [sl, #0xc]
    str.w     r1, [sl, #4]
.Lcommon_0710:
    adds      r0, #0x20
    add.w     r1, sl, #0x20
    cmp       r0, r1
    mcr       p15, #0, r0, c7, c10, #1
    blo       .Lcommon_0710
    dsb       sy
    b         .Lcommon_0762
.Lcommon_0724:
    movs      r1, #3
    str.w     r1, [sl, #0xc]
    movs      r1, #2
    str.w     r1, [sl, #4]
.Lcommon_0730:
    adds      r0, #0x20
    add.w     r1, sl, #0x20
    cmp       r0, r1
    mcr       p15, #0, r0, c7, c10, #1
    blo       .Lcommon_0730
    dsb       sy
    b         .Lcommon_0762
.Lcommon_0744:
    movs      r1, #4
    str.w     r1, [sl, #0xc]
    movs      r1, #2
    str.w     r1, [sl, #4]
.Lcommon_0750:
    adds      r0, #0x20
    add.w     r1, sl, #0x20
    cmp       r0, r1
    mcr       p15, #0, r0, c7, c10, #1
    blo       .Lcommon_0750
    dsb       sy
.Lcommon_0762:
    movs      r0, #0
.Lcommon_0764:
    add       sp, #0x88
    pop.w     {r4, r5, r6, r7, r8, sb, sl, fp, pc}
.Lcommon_076a:
    movs      r1, #5
    str.w     r1, [sl, #0xc]
    movs      r1, #2
    str.w     r1, [sl, #4]
.Lcommon_0776:
    adds      r0, #0x20
    add.w     r1, sl, #0x20
    cmp       r0, r1
    mcr       p15, #0, r0, c7, c10, #1
    blo       .Lcommon_0776
    dsb       sy
    b         .Lcommon_0762
.Lcommon_078a:
    movs      r1, #6
    str.w     r1, [sl, #0xc]
    movs      r1, #2
    str.w     r1, [sl, #4]
.Lcommon_0796:
    adds      r0, #0x20
    add.w     r1, sl, #0x20
    cmp       r0, r1
    mcr       p15, #0, r0, c7, c10, #1
    blo       .Lcommon_0796
    dsb       sy
    b         .Lcommon_0762
playback_is_fullheight_sraw:
    movw      r0, #0xabd8
    movt      r0, #0x213
    ldr       r1, [r0]
    cmp.w     r1, #0x1000
    itt       ne
    movne     r0, #0
    bxne      lr
    ldr       r0, [r0, #4]
    sub.w     r0, r0, #0xaa0
    clz       r0, r0
    lsrs      r0, r0, #5
    bx        lr
playback_enter_live:
    push      {r7, lr}
    movs      r0, #0
    bl        source3_geometry
    movw      r0, #0xabec
    movt      r0, #0x213
    ldr       r1, [r0]
    adds      r1, #1
    str       r1, [r0]
    pop       {r7, pc}
source3_geometry:
    push      {r4, r5, r6, r7, lr}
    movw      lr, #0xabc8
    movw      ip, #0x702c
    movt      lr, #0x213
    movt      ip, #0xe08c
    cbz       r0, .Lcommon_082c
    ldr.w     r1, [lr, #0x10]
    movw      r6, #0xa3cc
    movt      r6, #0x213
    cmp.w     r1, #0x1000
    bne       .Lcommon_0846
    ldr.w     r1, [lr, #0x14]
    movw      r2, #0xa3fc
    movt      r2, #0x213
    cmp.w     r1, #0xaa0
    movw      r1, #0xa3e4
    it        eq
    moveq     ip, r2
    movt      r1, #0x213
    it        eq
    moveq     r6, r1
    b         .Lcommon_0846
.Lcommon_082c:
    ldr.w     r1, [lr]
    movw      r6, #0xa3b4
    movt      r6, #0x213
    lsls      r1, r1, #0x1e
    movw      r1, #0xa3cc
    movt      r1, #0x213
    it        pl
    movpl     r6, r1
.Lcommon_0846:
    ldrd      r3, r2, [r6]
    movw      r7, #0x8940
    movt      r7, #0x403
    ldrd      r1, r4, [r6, #8]
    str       r3, [r7, #0x24]
    str       r2, [r7, #0x28]
    str       r1, [r7, #0x78]
    str       r4, [r7, #0x7c]
    ldr       r5, [r6, #0x10]
    str.w     r5, [r7, #0x80]
    ldr       r5, [r6, #0x14]
    movw      r6, #0x4348
    movt      r6, #2
    str       r5, [r6]
    cbz       r0, .Lcommon_089c
    ldr.w     r5, [lr, #0x10]
    cmp.w     r5, #0x2000
    bne       .Lcommon_089c
    ldr.w     r5, [lr, #0x14]
    cmp.w     r5, #0x1540
    beq       .Lcommon_0890
    ldr.w     r5, [lr, #0x14]
    cmp.w     r5, #0xaa0
    bne       .Lcommon_089c
.Lcommon_0890:
    movw      r5, #0x5ee4
    movt      r5, #0x212
    ldr       r5, [r5]
    cbnz      r5, .Lcommon_08a0
.Lcommon_089c:
    str.w     ip, [r6, #0x34]
.Lcommon_08a0:
    mov       r5, r7
.Lcommon_08a2:
    adds      r5, #0x20
    add.w     r6, r7, #0x80
    cmp       r5, r6
    mcr       p15, #0, r5, c7, c10, #1
    blo       .Lcommon_08a2
    movw      r7, #0x4340
    dsb       sy
    movt      r7, #2
    mcr       p15, #0, r7, c7, c10, #1
    movw      r7, #0x4360
    dsb       sy
    movt      r7, #2
    mcr       p15, #0, r7, c7, c10, #1
    dsb       sy
    str.w     r0, [lr, #0x18]
    cbz       r0, .Lcommon_08ea
    str.w     r3, [lr, #0x28]
    str.w     r2, [lr, #0x2c]
    str.w     r1, [lr, #0x30]
    str.w     r4, [lr, #0x34]
.Lcommon_08ea:
    dmb       sy
    pop       {r4, r5, r6, r7, pc}
playback_geometry_for_file:
    push      {r4, r5, r6, r7, lr}
    sub       sp, #4
    movw      r7, #0xabd8
    mov       r5, r0
    movt      r7, #0x213
    mov       r4, r2
    str       r0, [r7]
    movs      r0, #1
    mov       r6, r1
    str       r1, [r7, #4]
    bl        source3_geometry
    ldr       r0, [r7, #0xc]
    cmp.w     r5, #0x2000
    add.w     r0, r0, #1
    str       r0, [r7, #0xc]
    it        eq
    cmpeq.w   r6, #0x1540
    beq       .Lcommon_0954
    cmp.w     r5, #0x1000
    it        eq
    cmpeq.w   r6, #0xaa0
    beq       .Lcommon_0954
    eor       r0, r6, #0x870
    eor       r1, r5, #0x1000
    orrs      r0, r1
    movw      r0, #0xa2cc
    eor       r1, r6, #0x10e0
    eor       r2, r5, #0x2000
    movt      r0, #0x213
    it        eq
    moveq     r4, r0
    orrs.w    r1, r1, r2
    it        eq
    moveq     r4, r0
    b         .Lcommon_095c
.Lcommon_0954:
    movw      r4, #0xa1e4
    movt      r4, #0x213
.Lcommon_095c:
    mov       r0, r4
    add       sp, #4
    pop       {r4, r5, r6, r7, pc}
playback_ordinary_profile:
    push      {r4, r5, r7, lr}
    mov       r4, r0
    movs      r0, #1
    mov       r5, r1
    bl        source3_geometry
    movw      r0, #0xabd8
    cmp       r5, #3
    movt      r0, #0x213
    ldr       r1, [r0, #0x10]
    add.w     r1, r1, #1
    str       r1, [r0, #0x10]
    bne       .Lcommon_099a
    ldr       r1, [r0]
    cmp.w     r1, #0x1000
    bne       .Lcommon_099a
    ldr       r0, [r0, #4]
    cmp.w     r0, #0xaa0
    itt       eq
    movweq    r4, #0xa4ec
    movteq    r4, #0x213
.Lcommon_099a:
    mov       r0, r4
    pop       {r4, r5, r7, pc}
beta_hq_install:
    push.w    {r4, r5, r6, r7, r8, lr}
    movw      r4, #0xaba0
    movt      r4, #0x213
    ldr       r0, [r4, #0x28]
    cmp       r0, #4
    blo       .Lcommon_0a60
    movw      r6, #0x8ac8
    movw      r7, #0xfd1d
    movt      r6, #0x401
    movt      r7, #0x17
    ldr       r0, [r6]
    mov       r5, r4
    cmp       r0, r7
    bne       .Lcommon_0a6e
    movw      r8, #0x1a8
    movw      r0, #0x6b01
    movt      r8, #0x18
    movt      r0, #0xe056
    ldr.w     r1, [r8]
    cmp       r1, r0
    bne       .Lcommon_0a6e
    str       r0, [r6]
    movw      r0, #0x8ac0
    movt      r0, #0x401
    mcr       p15, #0, r0, c7, c10, #1
    movw      r0, #0xba01
    movt      r0, #0x213
    dsb       sy
    blx       r0
    movw      r0, #0xbf80
    movt      r0, #0x213
    ldr       r1, [r0, #8]
    cmp       r1, #1
    bne       .Lcommon_0a8a
    movw      r2, #0x5348
    ldr       r1, [r0, #0xc]
    movt      r2, #0x3149
    cmp       r1, r2
    bne       .Lcommon_0a8a
    ldr       r1, [r6]
    ldr       r0, [r0]
    adds      r0, #0x81
    cmp       r1, r0
    bne       .Lcommon_0a8a
    ldr       r0, [r6]
    str.w     r0, [r8]
    movw      r0, #0x1a0
    str       r7, [r6]
    movt      r0, #0x18
    mcr       p15, #0, r0, c7, c10, #1
    movw      r0, #0x8ac0
    dsb       sy
    movt      r0, #0x401
    mcr       p15, #0, r0, c7, c10, #1
    movs      r0, #0
    dsb       sy
    dsb       sy
    mcr       p15, #0, r0, c7, c1, #0
    dsb       sy
    isb       sy
    pop.w     {r4, r5, r6, r7, r8, pc}
.Lcommon_0a60:
    movw      r0, #0xba01
    movt      r0, #0x213
    pop.w     {r4, r5, r6, r7, r8, lr}
    bx        r0
.Lcommon_0a6e:
    movs      r0, #0xb1
    str       r0, [r5, #0x2c]
.Lcommon_0a72:
    adds      r5, #0x20
    add.w     r0, r4, #0x40
    cmp       r5, r0
    mcr       p15, #0, r5, c7, c10, #1
    blo       .Lcommon_0a72
    dsb       sy
    cpsid     if
.Lcommon_0a86:
    wfe
    b         .Lcommon_0a86
.Lcommon_0a8a:
    movs      r0, #0xb2
    str       r0, [r5, #0x2c]
.Lcommon_0a8e:
    adds      r5, #0x20
    add.w     r0, r4, #0x40
    cmp       r5, r0
    mcr       p15, #0, r5, c7, c10, #1
    blo       .Lcommon_0a8e
    dsb       sy
    cpsid     if
.Lcommon_0aa2:
    wfe
    b         .Lcommon_0aa2
display_choose_record:
    push.w    {r4, r5, r6, r7, r8, sb, sl, fp, lr}
    sub       sp, #0x10
    movw      ip, #0x1404
    mov       fp, r0
    movt      ip, #0x213
    ldr.w     r0, [ip, #0x5c]
    adds      r0, #1
    str.w     r0, [ip, #0x5c]
    movs      r0, #1
    str.w     r3, [ip, #0x68]
    str.w     fp, [ip, #0x70]
    str.w     r0, [ip, #0x64]
    movw      r0, #0xa9a4
    movt      r0, #0xe017
    cmp       r3, r0
    bgt       .Lcommon_0afe
    movw      r0, #0x6089
    movt      r0, #0xe017
    cmp       r3, r0
    beq       .Lcommon_0b2c
    movw      r0, #0xa919
    movt      r0, #0xe017
    cmp       r3, r0
    bne       .Lcommon_0b22
    movs      r6, #0
    mov.w     sl, #0
    mov       lr, r2
    movs      r5, #0
    b         .Lcommon_0b40
.Lcommon_0afe:
    movw      r0, #0xaa2f
    movt      r0, #0xe017
    cmp       r3, r0
    beq       .Lcommon_0b36
    movw      r0, #0xa9a5
    movt      r0, #0xe017
    cmp       r3, r0
    bne       .Lcommon_0b22
    movs      r5, #1
    movs      r6, #0
    mov.w     sl, #0
    mov       lr, r1
    b         .Lcommon_0b40
.Lcommon_0b22:
    movs      r5, #4
    mov.w     sl, #0
    movs      r6, #1
    b         .Lcommon_0b3e
.Lcommon_0b2c:
    movs      r5, #3
    mov.w     sl, #1
    movs      r6, #0
    b         .Lcommon_0b3e
.Lcommon_0b36:
    movs      r5, #2
    movs      r6, #0
    mov.w     sl, #0
.Lcommon_0b3e:
    mov       lr, r2
.Lcommon_0b40:
    add.w     r5, ip, r5, lsl #2
    movw      r7, #0xabc8
    movt      r7, #0x213
    ldr       r0, [r5, #0x7c]
    add.w     r0, r0, #1
    str       r0, [r5, #0x7c]
    ldr       r4, [r7]
    cbz       r6, .Lcommon_0b64
.Lcommon_0b58:
    mov       r0, fp
    add       sp, #0x10
    pop.w     {r4, r5, r6, r7, r8, sb, sl, fp, lr}
    b.w       s1_monitor_lookup
.Lcommon_0b64:
    cmp.w     sl, #0
    beq       .Lcommon_0b82
    movw      r0, #0x5f34
    movt      r0, #2
    cmp       fp, r0
    beq       .Lcommon_0b82
    movw      r0, #0x6144
    movt      r0, #2
    cmp       fp, r0
    bne       .Lcommon_0b58
.Lcommon_0b82:
    ldr.w     r0, [ip]
    cmp       r0, #1
    bne       .Lcommon_0b58
    cmp       r4, #2
    blo       .Lcommon_0b58
    cmp       r4, #5
    bhi       .Lcommon_0b58
    movw      sb, #0x6144
    movt      sb, #2
    cmp       fp, sb
    beq       .Lcommon_0baa
    movw      r0, #0x5f34
    movt      r0, #2
    cmp       fp, r0
    bne       .Lcommon_0bc2
.Lcommon_0baa:
    lsls      r0, r4, #0x1f
    beq       .Lcommon_0b58
    ldr       r0, [r7, #0x18]
    cmp       r0, #0
    bne       .Lcommon_0b58
    movw      r0, #0x5ee0
    movt      r0, #0x212
    ldr       r0, [r0]
    cmp       r0, #0
    bne       .Lcommon_0b58
.Lcommon_0bc2:
    movw      r6, #0x5d24
    movs      r7, #2
    movt      r6, #2
    str.w     lr, [ip, #0x6c]
    add.w     r4, r6, #0x210
    add.w     r8, r6, #0x420
    sub.w     r0, fp, r8
    sub.w     r4, fp, r4
    clz       r0, r0
    clz       r4, r4
    lsr.w     r0, r0, #5
    lsr.w     r4, r4, #5
    orr.w     r4, r4, r0
    str.w     r7, [ip, #0x64]
    subs.w    r6, fp, r6
    it        ne
    movne     r6, #1
    eors      r6, r4
    bne       .Lcommon_0b58
    cmp.w     lr, #0
    beq       .Lcommon_0b58
    ands      r6, lr, #3
    bne       .Lcommon_0b58
    movw      r6, #0xaa30
    movw      r7, #0xaa90
    str.w     r8, [sp, #8]
    orr.w     r0, r0, r0, lsl #1
    movt      r6, #0x213
    movt      r7, #0x213
    cmp       r4, #0
    it        ne
    addne.w   r7, r6, r0, lsl #4
    cmp       fp, sb
    str       r7, [sp, #0xc]
    beq       .Lcommon_0c42
    movw      r0, #0x5f34
    movt      r0, #2
    cmp       fp, r0
    bne       .Lcommon_0c4a
.Lcommon_0c42:
    ldr       r0, [sp, #0xc]
    ldr.w     r8, [r0, #0xc]
    b         .Lcommon_0c4e
.Lcommon_0c4a:
    mov.w     r8, #0x2a8
.Lcommon_0c4e:
    cmp       fp, sb
    beq       .Lcommon_0c5e
    movw      r0, #0x5f34
    movt      r0, #2
    cmp       fp, r0
    bne       .Lcommon_0c6a
.Lcommon_0c5e:
    ldr       r0, [sp, #8]
    movs      r6, #0
    cmp       fp, r0
    it        eq
    moveq     r6, #0x82
    b         .Lcommon_0c6c
.Lcommon_0c6a:
    movs      r6, #1
.Lcommon_0c6c:
    movs      r4, #0
    mov       r0, fp
.Lcommon_0c70:
    and       r7, r4, #0xd
    cmp       r7, #5
    mov       r7, r8
    beq       .Lcommon_0c86
    cmp       r4, #0xb
    mov       r7, r6
    itt       ne
    ldrne     r7, [sp, #0xc]
    ldrne.w   r7, [r7, r4, lsl #2]
.Lcommon_0c86:
    ldr.w     sb, [r0]
    cmp       sb, r7
    bne.w     .Lcommon_0b58
    adds      r4, #1
    adds      r0, #4
    cmp       r4, #0xc
    bne       .Lcommon_0c70
    ldr.w     sb, [lr, #0xe4]
    movs      r0, #3
    ldr.w     r4, [lr, #0xe8]
    mvn       r7, #0x3c00
    str.w     sb, [ip, #0x74]
    str.w     r4, [ip, #0x78]
    str.w     r0, [ip, #0x64]
    movw      r0, #0x4001
    sub.w     r0, sb, r0
    cmp       r0, r7
    it        hs
    cmphs.w   r4, #0x21c
    blo.w     .Lcommon_0b58
    cmp.w     r4, #0x4000
    bhi.w     .Lcommon_0b58
    mov.w     r0, #0x21c
    mul       r0, sb, r0
    rsb       r7, r0, r4, lsl #10
    cmp.w     r0, r4, lsl #10
    it        hi
    subhi.w   r7, r0, r4, lsl #10
    cmp.w     r7, sb, lsl #1
    bls       .Lcommon_0d7c
    movw      r0, #0x5f34
    movt      r0, #2
    cmp       fp, r0
    beq       .Lcommon_0d04
    movw      r0, #0x6144
    movt      r0, #2
    cmp       fp, r0
    bne.w     .Lcommon_0b58
.Lcommon_0d04:
    lsl.w     r0, sb, #1
    lsls      r6, r4, #0xa
    str       r0, [sp, #4]
    add.w     r0, sb, sb, lsl #3
    lsl.w     r8, r0, #6
    sub.w     r7, r6, r0, lsl #6
    cmp       r8, r6
    it        hi
    rsbhi     r7, r6, r0, lsl #6
    ldr       r0, [sp, #4]
    cmp       r7, r0
    bhi.w     .Lcommon_0b58
    ldr       r0, [sp, #8]
    mov.w     r6, #0x384
    mov.w     r8, #0
    cmp       fp, r0
    it        eq
    moveq.w   r6, #0x318
    str       r6, [sp, #8]
    mov.w     r0, #0x53
    it        eq
    moveq     r0, #0xcc
    str       r0, [sp, #4]
    sub.w     r0, fp, #0x30
    str       r0, [sp]
.Lcommon_0d4c:
    and       r7, r8, #0xd
    cmp       r7, #5
    ldr       r7, [sp, #8]
    beq       .Lcommon_0d64
    cmp.w     r8, #0xb
    ldr       r7, [sp, #4]
    itt       ne
    ldrne     r6, [sp, #0xc]
    ldrne.w   r7, [r6, r8, lsl #2]
.Lcommon_0d64:
    ldr       r6, [r0]
    cmp       r6, r7
    bne.w     .Lcommon_0b58
    add.w     r8, r8, #1
    adds      r0, #4
    cmp.w     r8, #0xc
    bne       .Lcommon_0d4c
    ldr       r6, [sp]
    b         .Lcommon_0d7e
.Lcommon_0d7c:
    ldr       r6, [sp, #0xc]
.Lcommon_0d7e:
    movs      r0, #4
    dmb       sy
    str.w     r0, [ip, #0x64]
    ldr.w     r0, [lr, #0xe4]
    cmp       r0, sb
    bne.w     .Lcommon_0b58
    ldr.w     r0, [lr, #0xe8]
    cmp       r0, r4
    bne.w     .Lcommon_0b58
    cmp.w     sl, #0
    beq       .Lcommon_0dae
    movw      r0, #0x9bc0
    ldr       r0, [r0]
    cmp       r0, r2
    bne.w     .Lcommon_0b58
.Lcommon_0dae:
    ldr.w     r0, [ip, #0x60]
    mov       fp, r6
    adds      r0, #1
    str.w     r0, [ip, #0x60]
    ldr.w     r0, [r5, #0x90]
    adds      r0, #1
    str.w     r0, [r5, #0x90]
    movs      r0, #0
    str.w     r0, [ip, #0x64]
    str.w     r3, [ip, #0xa4]
    str.w     lr, [ip, #0xa8]
    str.w     sb, [ip, #0xac]
    str.w     r4, [ip, #0xb0]
    b         .Lcommon_0b58
display_isolate_frame:
    push      {r4, r5, r6, r7, lr}
    movw      r6, #0x1404
    movt      r6, #0x213
    ldr       r5, [r6, #8]
    add.w     r5, r5, #1
    str       r5, [r6, #8]
    mov.w     r5, #1
    str       r5, [r6, #0x14]
    str       r0, [r6, #0x20]
    str       r1, [r6, #0x1c]
    str       r2, [r6, #0x34]
    ldr       r5, [r6]
    cbz       r1, .Lcommon_0e0a
    cbz       r0, .Lcommon_0e0a
    cbz       r5, .Lcommon_0e0a
    orr.w     r5, r1, r0
    lsls      r5, r5, #0x1e
    beq       .Lcommon_0e12
.Lcommon_0e0a:
    pop.w     {r4, r5, r6, r7, lr}
    b.w       s1_monitor_frame
.Lcommon_0e12:
    movw      r4, #0xabc0
    movt      r4, #0x213
    ldr       r5, [r4, #8]
    str       r5, [r6, #0x18]
    ldr.w     ip, [r4]
    movw      r4, #0x4732
    movt      r4, #0x5042
    cmp       ip, r4
    bne       .Lcommon_0e0a
    cmp       r5, #2
    blo       .Lcommon_0e0a
    cmp       r5, #5
    bhi       .Lcommon_0e0a
    movw      ip, #0xaac0
    movs      r5, #2
    str       r5, [r6, #0x14]
    movs      r4, #0
    movt      ip, #0x213
.Lcommon_0e44:
    ldr       r5, [r0, r4]
    ldr.w     r3, [ip, r4]
    cmp       r5, r3
    bne       .Lcommon_0e0a
    adds      r4, #4
    cmp       r4, #0x30
    bne       .Lcommon_0e44
    ldr       r3, [r6, #0xc]
    mvn       r5, #0x3c00
    adds      r3, #1
    str       r3, [r6, #0xc]
    mov.w     r3, #0x2a8
    str       r3, [r6, #0x2c]
    str       r3, [r6, #0x30]
    movs      r3, #3
    ldr.w     lr, [r1, #0xe4]
    ldr.w     r4, [r1, #0xe8]
    str.w     lr, [r6, #0x24]
    str       r4, [r6, #0x28]
    str       r3, [r6, #0x14]
    movw      r3, #0x4001
    sub.w     r3, lr, r3
    cmp       r3, r5
    it        hs
    cmphs.w   r4, #0x21c
    blo       .Lcommon_0e0a
    cmp.w     r4, #0x4000
    bhi       .Lcommon_0e0a
    mov.w     r3, #0x21c
    mul       r3, lr, r3
    rsb       r5, r3, r4, lsl #10
    cmp.w     r3, r4, lsl #10
    it        hi
    subhi.w   r5, r3, r4, lsl #10
    cmp.w     r5, lr, lsl #1
    bhi       .Lcommon_0e0a
    movs      r3, #4
    str       r3, [r6, #0x14]
    dmb       sy
    ldr.w     r3, [r1, #0xe4]
    cmp       r3, lr
    bne       .Lcommon_0e0a
    ldr.w     r3, [r1, #0xe8]
    cmp       r3, r4
    bne       .Lcommon_0e0a
    movs      r5, #0
.Lcommon_0ec6:
    ldr       r3, [r0, r5]
    ldr.w     r7, [ip, r5]
    cmp       r3, r7
    bne       .Lcommon_0e0a
    adds      r5, #4
    cmp       r5, #0x30
    bne       .Lcommon_0ec6
    mov.w     r3, #0x21c
    movs      r7, #0x47
    str       r3, [r0, #0x14]
    str       r3, [r0, #0x1c]
    str       r7, [r0, #0x2c]
    str       r3, [r6, #0x30]
    ldr       r3, [r6, #0x10]
    adds      r3, #1
    str       r3, [r6, #0x10]
    movs      r3, #0
    str       r3, [r6, #0x14]
    str.w     lr, [r6, #0x3c]
    str       r4, [r6, #0x40]
    str       r1, [r6, #0x44]
    str       r0, [r6, #0x48]
    str       r2, [r6, #0x4c]
    dmb       sy
    b         .Lcommon_0e0a
install_peer_display_routes:
    push.w    {r4, r5, r6, r7, r8, sb, lr}
    sub       sp, #4
    movw      r5, #0xfe0
    movs      r0, #0
    movt      r5, #0x213
    movs      r1, #0
    mov       r6, r5
.Lcommon_0f14:
    add.w     r2, r5, r1, lsl #2
    adds      r1, #1
    cmp       r1, #0x2e
    str.w     r0, [r2, #0x420]
    bne       .Lcommon_0f14
    movw      r0, #0x4432
    movw      r7, #0xabc8
    movt      r0, #0x4c43
    movt      r7, #0x213
    str.w     r0, [r6, #0x420]
    movw      r4, #0x1404
    ldr       r0, [r7]
    movt      r4, #0x213
    str       r0, [r4, #0x18]
    bl        s1_monitor_prepare
    ldr       r0, [r7]
    cmp       r0, #1
    b         .Lcommon_0f5e
    movw      r0, #0x2e4c
    movt      r0, #0x212
    ldr       r0, [r0]
    cbnz      r0, .Lcommon_0f5e
    movs      r0, #2
    str       r0, [r4]
    b         .Lcommon_11de
.Lcommon_0f5e:
    movw      r8, #0x3804
    movw      r1, #0xd406
    movt      r8, #0xdffc
    movt      r1, #0xe011
    ldr.w     r0, [r8]
    cmp       r0, r1
    str       r0, [r4, #0x38]
    bne.w     .Lcommon_11ce
    movw      r3, #0xf000
    movw      r2, #0xaa1c
    movs      r1, #0
    movt      r3, #0xe013
    movt      r2, #0x213
.Lcommon_0f8c:
    add.w     r7, r3, r1, lsl #1
    lsls      r0, r1, #1
    ldrh      r0, [r2, r0]
    ldrh.w    r7, [r7, #0x16a]
    cmp       r7, r0
    bne.w     .Lcommon_11d2
    adds      r1, #1
    cmp       r1, #5
    bne       .Lcommon_0f8c
    movw      r1, #0xd406
    ldr.w     r0, [r8, #0xc]
    movt      r1, #0xe041
    cmp       r0, r1
    bne.w     .Lcommon_11d6
    movw      ip, #0xd000
    movw      r0, #0xaa26
    movs      r1, #0
    movt      ip, #0xe04b
    movt      r0, #0x213
.Lcommon_0fc8:
    add.w     r2, ip, r1, lsl #1
    lsls      r7, r1, #1
    ldrh      r7, [r0, r7]
    ldrh.w    r2, [r2, #0xa80]
    cmp       r2, r7
    bne.w     .Lcommon_11da
    adds      r1, #1
    cmp       r1, #5
    bne       .Lcommon_0fc8
    movw      sb, #0x16a
    movw      r7, #0xfe96
    movs      r0, #0
    movt      sb, #0x213
    movt      r7, #0xffff
.Lcommon_0ff2:
    ldr       r2, [r0, r3]
    add.w     r1, sb, r0
    adds      r0, #4
    cmp.w     r0, #0x1000
    str       r2, [r1, r7]
    bne       .Lcommon_0ff2
    movw      r0, #0xf8df
    movs      r3, #0
    strh.w    r0, [sb]
    movw      r0, #0xf004
    strh.w    r0, [sb, #2]
    mov.w     r0, #0xbf00
    strh.w    r0, [sb, #4]
    movw      r0, #0x9255
    movt      r0, #0x213
    str.w     r0, [sb, #6]
    movw      r0, #0x756
    movt      r0, #0xe010
.Lcommon_1030:
    add.w     r1, r5, r3, lsl #2
    adds      r3, #1
    cmp.w     r3, #0x100
    str       r0, [r1, #0x20]
    add.w     r0, r0, #0x1000
    bne       .Lcommon_1030
    movw      r0, #0x716
    movw      r3, #0x1fe0
    movt      r0, #0x213
    movt      r3, #0x213
    str.w     r0, [r6, #0x11c]
    movs      r0, #0
.Lcommon_1058:
    ldr.w     r1, [r0, ip]
    adds      r2, r3, r0
    adds      r0, #4
    cmp.w     r0, #0x1000
    str       r1, [r2, #0x20]
    bne       .Lcommon_1058
    movw      lr, #0x2a80
    movw      r0, #0xf8df
    movt      lr, #0x213
    movt      r0, #0xf000
    str.w     r0, [lr]
    movw      r0, #0x9291
    movt      r0, #0x213
    movs      r2, #0
    str.w     r0, [lr, #4]
    movw      r0, #0x756
    movt      r0, #0xe040
.Lcommon_1092:
    add.w     r1, r4, r2, lsl #2
    adds      r2, #1
    cmp.w     r2, #0x100
    str.w     r0, [r1, #0x3fc]
    add.w     r0, r0, #0x1000
    bne       .Lcommon_1092
    movw      ip, #0x1af4
    movw      r0, #0x2716
    movt      ip, #0x213
    movt      r0, #0x213
    str.w     r0, [ip]
    sub.w     r0, sb, #0x18a
.Lcommon_10be:
    adds      r0, #0x20
    mcr       p15, #0, r0, c7, c10, #1
    cmp       r0, r5
    blo       .Lcommon_10be
    b.w       install_mvp_entry
.Lcommon_10cc:
    adds      r6, #0x20
    add.w     r1, r5, #0x400
    cmp       r6, r1
    mcr       p15, #0, r6, c7, c10, #1
    blo       .Lcommon_10cc
    add.w     r0, lr, #0x560
    dsb       sy
.Lcommon_10e2:
    adds      r3, #0x20
    mcr       p15, #0, r3, c7, c10, #1
    cmp       r3, r0
    blo       .Lcommon_10e2
    add.w     r0, r4, #0x3dc
    add.w     r2, ip, #0xec
    dsb       sy
.Lcommon_10f8:
    adds      r0, #0x20
    mcr       p15, #0, r0, c7, c10, #1
    cmp       r0, r2
    blo       .Lcommon_10f8
    dsb       sy
    movs      r2, #0
    movw      r3, #0x3800
    mrs       r0, apsr
    cpsid     if
    str.w     r2, [r8]
    movt      r3, #0xdffc
    mcr       p15, #0, r3, c7, c10, #1
    add.w     r7, r5, #0x21
    dsb       sy
    dsb       sy
    mcr       p15, #0, r2, c8, c3, #0
    dsb       sy
    mcr       p15, #0, r2, c7, c1, #0
    dsb       sy
    isb       sy
    str.w     r7, [r8]
    movw      r7, #0x1801
    mcr       p15, #0, r3, c7, c10, #1
    movt      r7, #0x213
    dsb       sy
    dsb       sy
    mcr       p15, #0, r2, c8, c3, #0
    dsb       sy
    mcr       p15, #0, r2, c7, c1, #0
    dsb       sy
    isb       sy
    str.w     r2, [r8, #0xc]
    mcr       p15, #0, r3, c7, c10, #1
    dsb       sy
    dsb       sy
    mcr       p15, #0, r2, c8, c3, #0
    dsb       sy
    mcr       p15, #0, r2, c7, c1, #0
    dsb       sy
    isb       sy
    str.w     r7, [r8, #0xc]
    mcr       p15, #0, r3, c7, c10, #1
    dsb       sy
    dsb       sy
    mcr       p15, #0, r2, c8, c3, #0
    dsb       sy
    mcr       p15, #0, r2, c7, c1, #0
    dsb       sy
    isb       sy
    msr       cpsr_c, r0
    movs      r0, #1
    str       r0, [r4]
.Lcommon_11ba:
    adds      r1, #0x20
    add.w     r0, r4, #0x94
    cmp       r1, r0
    mcr       p15, #0, r1, c7, c10, #1
    blo       .Lcommon_11ba
    dsb       sy
    b         .Lcommon_11de
.Lcommon_11ce:
    movs      r0, #1
    b         .Lcommon_11dc
.Lcommon_11d2:
    movs      r0, #2
    b         .Lcommon_11dc
.Lcommon_11d6:
    movs      r0, #3
    b         .Lcommon_11dc
.Lcommon_11da:
    movs      r0, #4
.Lcommon_11dc:
    str       r0, [r4, #4]
.Lcommon_11de:
    add       sp, #4
    pop.w     {r4, r5, r6, r7, r8, sb, pc}
    .org 0x11e4
