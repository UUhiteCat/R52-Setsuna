// V7.0 S1 movie playback and panel rectangle helpers.
// Calls preserve the existing playback port ABI. Rotation and layout
// metadata remain in the same resident slot.
.syntax unified
.thumb
.section .movie_panel,"ax"
.global monitor_movie_present
.thumb_func
monitor_movie_present:
    push.w    {r4, r5, r6, r7, r8, sb, sl, fp, lr}
    sub       sp, #0x9c
    movw      r4, #0x2e4c
    mov       fp, r1
    movt      r4, #0x212
    mov       r5, r2
    ldr       r2, [r4]
    mov       r7, r3
    ldr       r1, [sp, #0xc4]
    cbz       r2, .Lpanel_03a
    movw      r2, #0xabc8
    movt      r2, #0x213
    ldr       r3, [r2]
    adds      r2, #0x24
    cmp       r3, #3
    itt       hi
    movwhi    r2, #0x8084
    movthi    r2, #0x17
    ldr       r2, [r2]
    lsl.w     r6, r2, #2
    b         .Lpanel_03c
.Lpanel_03a:
    movs      r6, #0
.Lpanel_03c:
    ldr       r2, [sp, #0xc0]
    mov       r3, r7
    strd      r2, r1, [sp]
    mov       r1, fp
    mov       r2, r5
    bl        pb_aspect_entry
    ldr.w     ip, [r4]
    movs      r4, #0
    cmp.w     ip, #0
    beq       .Lpanel_068
    cmp.w     ip, #6
    bhi       .Lpanel_068
    cmp.w     fp, #0
    it        ne
    cmpne     r5, #0
    bne       .Lpanel_080
.Lpanel_068:
    movw      r1, #0x2000
    orr.w     r2, r4, r6
    movt      r1, #0x212
    dmb       ish
    str       r2, [r1]
    add       sp, #0x9c
    pop.w     {r4, r5, r6, r7, r8, sb, sl, fp, pc}
.Lpanel_080:
    cmp       r7, #0
    beq       .Lpanel_068
    str       r5, [sp, #0x14]
    add       r1, sp, #8
    ldr       r5, [sp, #0xc0]
    add.w     sb, r7, #0xc
    stm       r1!, {r0, r6, r7}
    movs      r0, #0
    mov.w     lr, #0
    mov.w     r8, #0
    movs      r7, #0
    mov.w     sl, #0
    str       r0, [sp, #0x18]
.Lpanel_0a2:
    add.w     r0, fp, r8, lsl #1
    ldrb.w    r1, [r0, #0x38]
    cbz       r1, .Lpanel_0b6
    ldr       r1, [r0, #0x24]
    cmp       r1, #4
    bhi       .Lpanel_168
    cmp       r1, #1
    bls       .Lpanel_0d6
.Lpanel_0b6:
    add.w     r8, r8, #0x20
    cmp.w     sl, #2
    mov.w     r7, #0
    it        hi
    movhi     r7, #1
    add.w     sb, sb, #0x1c
    add.w     sl, sl, #1
    cmp.w     r8, #0x80
    bne       .Lpanel_0a2
    b         .Lpanel_19e
.Lpanel_0d6:
    ldr       r1, [sb, #-0xc]
    cmp       r1, #1
    bne       .Lpanel_168
    ldr       r1, [r0, #0x28]
    ldr       r3, [sb, #-0x4]
    cmp       r3, r1
    ittt      eq
    ldreq     r1, [r0, #0x2c]
    ldreq.w   r6, [sb]
    cmpeq     r6, r1
    bne       .Lpanel_168
    ldr.w     r1, [sb, #4]
    cmp       r5, #5
    bhi       .Lpanel_108
    movs      r2, #1
    lsls      r2, r5
    tst.w     r2, #0x23
    beq       .Lpanel_108
    movs      r2, #0
    b         .Lpanel_10a
.Lpanel_108:
    ldr       r2, [r0, #0x30]
.Lpanel_10a:
    cmp       r1, r2
    bne       .Lpanel_168
    ldr.w     r1, [sb, #8]
    cmp       r5, #5
    bhi       .Lpanel_124
    movs      r2, #1
    lsls      r2, r5
    tst.w     r2, #0x23
    beq       .Lpanel_124
    movs      r2, #0
    b         .Lpanel_126
.Lpanel_124:
    ldr       r2, [r0, #0x34]
.Lpanel_126:
    cmp       r1, r2
    bne       .Lpanel_168
    ldr       r1, [r0, #0x30]
    cmp.w     lr, r1, lsr #15
    itttt     eq
    orreq.w   r4, r6, r3
    ldreq     r2, [r0, #0x34]
    orreq.w   r0, r4, r2
    cmpeq.w   lr, r0, lsr #15
    bne       .Lpanel_168
    add       r0, sp, #0x1c
    mov       r4, ip
    add       r0, r8
    strd      r6, r0, [sp]
    mov       r0, ip
    bl        monitor_view
    mov.w     lr, #0
    cbz       r0, .Lpanel_168
    movs      r0, #1
    ldr       r1, [sp, #0x18]
    lsl.w     r0, r0, sl
    mov       ip, r4
    orrs      r1, r0
    str       r1, [sp, #0x18]
    b         .Lpanel_0b6
.Lpanel_168:
    lsls      r0, r7, #0x1f
    beq       .Lpanel_196
.Lpanel_16c:
    ldrd      r0, r6, [sp, #8]
    movs      r1, #0
    movs      r2, #1
    movs      r4, #0
.Lpanel_176:
    add.w     r3, fp, r1
    ldrb.w    r7, [r3, #0x38]
    cbz       r7, .Lpanel_18c
    ldr       r3, [r3, #0x24]
    cmp       r3, #1
    itt       ls
    lslls.w   r3, r2, r3
    orrls     r4, r3
.Lpanel_18c:
    adds      r1, #0x40
    cmp.w     r1, #0x100
    bne       .Lpanel_176
    b         .Lpanel_068
.Lpanel_196:
    ldrd      r0, r6, [sp, #8]
    movs      r4, #0
    b         .Lpanel_068
.Lpanel_19e:
    ldr       r7, [sp, #0x10]
    add.w     r6, fp, #0x64
    movs      r1, #0
    movs      r3, #3
    mov.w     lr, #1
.Lpanel_1ac:
    ldr       r0, [sp, #0x18]
    lsrs      r0, r1
    lsls      r0, r0, #0x1f
    beq       .Lpanel_23e
    add       r0, sp, #0x1c
    add.w     sl, fp, r1, lsl #6
    add.w     r0, r0, r1, lsl #5
    ldr.w     r4, [sl, #0x34]
    cmp       r5, #5
    ldr       r2, [r0, #0x14]
    ldr.w     sb, [r0, #0x1c]
    rsb       r0, r1, r1, lsl #3
    sub.w     r2, r2, r4
    add.w     r0, r7, r0, lsl #2
    bic       r2, r2, #1
    add.w     r8, r2, r4
    str.w     sb, [sl, #0x2c]
    str.w     sb, [r0, #0xc]
    str.w     r8, [sl, #0x34]
    bhi       .Lpanel_24a
    lsl.w     r2, lr, r5
    tst.w     r2, #0x23
    it        eq
    streq.w   r8, [r0, #0x14]
.Lpanel_1fa:
    cmp       r1, #2
    bhi       .Lpanel_22a
    add.w     r4, sl, #0x24
    movs      r7, #1
    mov       r0, r6
    mov       r2, r3
.Lpanel_208:
    ldrb      r5, [r0, #0x14]
    cbz       r5, .Lpanel_21c
    ldr       r5, [r4]
    ldr.w     ip, [r0]
    subs.w    r5, ip, r5
    it        ne
    movne     r5, #1
    ands      r7, r5
.Lpanel_21c:
    adds      r0, #0x40
    subs      r2, #1
    bne       .Lpanel_208
    lsls      r0, r7, #0x1f
    ldr       r7, [sp, #0x10]
    ldr       r5, [sp, #0xc0]
    beq       .Lpanel_23e
.Lpanel_22a:
    ldr.w     r0, [sl, #0x24]
    movs      r4, #0xc8
    ldr       r2, [sp, #0x14]
    mla       r0, r0, r4, r2
    str.w     sb, [r0, #0x30]
    str.w     r8, [r0, #0x28]
.Lpanel_23e:
    adds      r1, #1
    adds      r6, #0x40
    subs      r3, #1
    cmp       r1, #4
    bne       .Lpanel_1ac
    b         .Lpanel_16c
.Lpanel_24a:
    str.w     r8, [r0, #0x14]
    b         .Lpanel_1fa
signed_divide:
    push      {r4, lr}
    mov       r2, r0
    cmp       r0, #0
    bpl       .Lpanel_25a
    rsbs      r0, r2, #0
.Lpanel_25a:
    eor.w     r4, r1, r2
    cmp       r1, #0
    bpl       .Lpanel_264
    rsbs      r1, r1, #0
.Lpanel_264:
    bl        unsigned_divide
    eor.w     r0, r0, r4, asr #31
    sub.w     r0, r0, r4, asr #31
    pop       {r4, pc}
unsigned_divide:
    cbz       r1, .Lpanel_28a
    cbz       r0, .Lpanel_28a
    push      {r4, r5, r7, lr}
    clz       r2, r0
    clz       r3, r1
    subs      r4, r3, r2
    cmp       r4, #0x1f
    bls       .Lpanel_28e
    movs      r0, #0
    pop       {r4, r5, r7, pc}
.Lpanel_28a:
    movs      r0, #0
    bx        lr
.Lpanel_28e:
    bne       .Lpanel_292
.Lpanel_290:
    pop       {r4, r5, r7, pc}
.Lpanel_292:
    mvns      r3, r3
    add       r2, r3
    adds      r3, r4, #1
    eor       r4, r4, #0x1f
    lsr.w     r3, r0, r3
    lsl.w     r5, r0, r4
    movs      r4, #0
.Lpanel_2a6:
    orr.w     r0, r4, r5, lsl #1
    cmp       r2, #0
    beq       .Lpanel_290
    lsls      r3, r3, #1
    orr.w     r3, r3, r5, lsr #31
    mov       r5, r0
    mvns      r4, r3
    adds      r4, r4, r1
    it        mi
    submi     r3, r3, r1
    lsrs      r4, r4, #0x1f
    adds      r2, #1
    b         .Lpanel_2a6
    bx        lr
compare_display_fields:
    push      {r4, lr}
.Lpanel_2c8:
    cbz       r2, .Lpanel_2da
    ldrb      r4, [r0], #1
    subs      r2, #1
    ldrb      r3, [r1], #1
    subs      r3, r4, r3
    beq       .Lpanel_2c8
    b         .Lpanel_2dc
.Lpanel_2da:
    movs      r3, #0
.Lpanel_2dc:
    mov       r0, r3
    pop       {r4, pc}
s1_monitor_release_file:
    movw      r0, #0x2000
    movs      r1, #0
    movt      r0, #0x212
    dmb       ish
    str       r1, [r0]
    bx        lr
s1_monitor_close_file:
    push      {r7, lr}
    bl        pb_file_closed
    movw      r0, #0x2000
    movs      r1, #0
    movt      r0, #0x212
    dmb       ish
    str       r1, [r0]
    pop       {r7, pc}
s1_movie_owns_panel:
    cbz       r0, .Lpanel_378
    ldr       r1, [r0]
    cmp.w     r1, #0x640
    beq       .Lpanel_328
    cmp.w     r1, #0x400
    bne       .Lpanel_338
    ldr       r0, [r0, #4]
    subw      r0, r0, #0x2aa
    clz       r0, r0
    lsrs      r0, r0, #5
    b         .Lpanel_33a
.Lpanel_328:
    ldr       r0, [r0, #4]
    sub.w     r0, r0, #0x4b0
    clz       r0, r0
    lsrs      r0, r0, #5
    lsls      r0, r0, #1
    b         .Lpanel_33a
.Lpanel_338:
    movs      r0, #0
.Lpanel_33a:
    movw      r1, #0x2000
    movt      r1, #0x212
    ldr       r1, [r1]
    dmb       ish
    tst       r1, r0
    beq       .Lpanel_378
    movw      r0, #0xabc8
    bic       r1, r1, #3
    movt      r0, #0x213
    ldr       r2, [r0]
    adds      r0, #0x24
    cmp       r2, #3
    itt       hi
    movwhi    r0, #0x8084
    movthi    r0, #0x17
    ldr       r0, [r0]
    sub.w     r0, r1, r0, lsl #2
    clz       r0, r0
    lsr.w     r0, r0, #5
    bx        lr
.Lpanel_378:
    movs      r0, #0
    bx        lr
monitor_view:
    push.w    {r4, r5, r6, r7, r8, lr}
    mov       r5, r1
    mov       r1, r0
    movs      r0, #0
    cmp       r1, #6
    bhi       .Lpanel_3b6
    ldr.w     r8, [sp, #0x1c]
    cmp.w     r8, #0
    beq       .Lpanel_3b6
    cmp       r5, #0
    bmi       .Lpanel_3b6
    mov       r6, r2
    cmp       r2, #0
    bmi       .Lpanel_3b6
    cmp       r3, #1
    mov       r4, r3
    itt       ge
    ldrge     r7, [sp, #0x18]
    cmpge     r7, #1
    blt       .Lpanel_3b6
    cmp.w     r4, #0x8000
    it        lt
    cmplt.w   r7, #0x8000
    blt       .Lpanel_3ba
.Lpanel_3b6:
    pop.w     {r4, r5, r6, r7, r8, pc}
.Lpanel_3ba:
    movw      r2, #0x7fff
    subs      r3, r2, r4
    cmp       r5, r3
    itt       le
    suble     r2, r2, r7
    cmple     r6, r2
    bgt       .Lpanel_3b6
    mov       r2, r7
    cbz       r1, .Lpanel_3f8
    cmp       r7, #2
    mov       r2, r7
    blt       .Lpanel_3f8
    movw      r0, #0x1e38
    movt      r0, #0x212
    ldrb.w    r2, [r0, r1, lsl #3]
    add.w     r0, r0, r1, lsl #3
    ldrb      r0, [r0, #1]
    lsls      r1, r2, #1
    mla       r0, r7, r0, r2
    bl        signed_divide
    lsls      r2, r0, #1
    cmp       r0, #0
    it        eq
    moveq     r2, #2
.Lpanel_3f8:
    subs      r0, r7, r2
    strd      r5, r6, [r8]
    add.w     r0, r0, r0, lsr #31
    strd      r4, r7, [r8, #8]
    add.w     r0, r6, r0, asr #1
    strd      r4, r2, [r8, #0x18]
    strd      r5, r0, [r8, #0x10]
    movs      r0, #1
    pop.w     {r4, r5, r6, r7, r8, pc}
panel_records_add:
    push.w    {r4, r5, r6, r7, r8, sb, sl, fp, lr}
    sub       sp, #0x54
    mov       sb, r0
    add.w     fp, r0, #0x2c
    movw      r0, #0x2004
    mov       sl, r1
    movt      r0, #0x212
    str.w     sb, [sp, #0xc]
    ldrd      r0, r1, [r0]
    str       r0, [sp, #0x28]
    movs      r0, #0
    str       r1, [sp, #0x14]
.Lpanel_43c:
    cmp.w     sb, #0
    beq.w     .Lpanel_5b4
    ldr       r5, [fp, #-0x2c]
    cmp.w     r0, r5, lsr #15
    bne.w     .Lpanel_5b4
    ldr       r4, [fp, #-0x28]
    cmp.w     r0, r4, lsr #15
    itt       eq
    ldreq     r8, [fp, #-0x18]
    cmpeq.w   r0, r8, lsr #15
    bne.w     .Lpanel_5b4
    ldr       r3, [fp, #-0x10]
    cmp       r3, #0
    beq.w     .Lpanel_5b4
    cmp       r8, r3
    blo.w     .Lpanel_5b4
    ldr       lr, [fp, #-0x8]
    sub.w     r1, r8, r3
    cmp       lr, r1
    bhi.w     .Lpanel_5b4
    ldr       r6, [fp, #-0x14]
    ldr       r7, [fp, #-0x1c]
    cmp       r7, r6
    blo.w     .Lpanel_5b4
    ldr       r2, [fp, #-0xc]
    subs      r1, r7, r6
    cmp       r2, r1
    bhi.w     .Lpanel_5b2
    cmp       r5, r6
    blo.w     .Lpanel_5b2
    ldr       ip, [fp, #-0x4]
    subs      r1, r5, r6
    mov       r0, sb
    cmp       ip, r1
    mov       sb, ip
    str.w     ip, [sp, #0x30]
    bhi       .Lpanel_5b0
    cmp       r4, r3
    mov       sb, r0
    blo       .Lpanel_5b2
    str       r2, [sp, #0x2c]
    subs      r1, r4, r3
    ldr.w     r2, [fp]
    cmp       r2, r1
    bhi       .Lpanel_5b2
    strd      r4, r7, [sp, #0x1c]
    add       r1, sp, #0x34
    mov       r4, lr
    ldrd      r0, r7, [fp, #-0x24]
    strd      r3, r1, [sp]
    mov       r3, r6
    str       r0, [sp, #0x18]
    ldr       r0, [sp, #0x28]
    ldr       r1, [sp, #0x30]
    str.w     lr, [sp, #0x24]
    mov       r4, r0
    bl        monitor_view
    cmp       r0, #0
    beq       .Lpanel_5b2
    ldr       r0, [sp, #0x14]
    movw      r1, #0x2004
    movt      r1, #0x212
    mov       r2, r8
    add.w     r0, r0, r0, lsl #1
    add.w     r0, r1, r0, lsl #5
    add.w     sb, r0, #0x38
    str       r0, [sp, #0x10]
    sub.w     r0, fp, #0x2c
    str       r0, [sp, #0x14]
    cbz       r4, .Lpanel_53c
    cmp.w     r8, #2
    mov       r2, r8
    blt       .Lpanel_53c
    movw      r0, #0x1e38
    movt      r0, #0x212
    ldrb.w    r1, [r0, r4, lsl #3]
    add.w     r0, r0, r4, lsl #3
    ldrb      r0, [r0, #1]
    mla       r0, r8, r0, r1
    lsls      r1, r1, #1
    bl        signed_divide
    lsls      r2, r0, #1
    cmp       r0, #0
    it        eq
    moveq     r2, #2
.Lpanel_53c:
    ldr       r0, [sp, #0x48]
    mov       r4, r2
    ldr       r1, [sp, #0x30]
    ldr       r3, [sp, #0x50]
    str.w     r5, [sb]
    strd      r1, r0, [sb, #0x28]
    add.w     r1, sb, #0x10
    mov       r5, r3
    ldr       r0, [sp, #0x2c]
    str.w     r3, [sb, #0x1c]
    str.w     r0, [sb, #0x20]
    ldr       r0, [sp, #0x1c]
    str.w     r0, [sb, #4]
    ldr       r0, [sp, #0x18]
    strd      r0, r7, [sb, #8]
    ldr       r0, [sp, #0x20]
    stm       r1!, {r0, r2, r6}
    mov       r1, r8
    ldr       r0, [sp, #0x24]
    muls      r0, r2, r0
    add.w     r0, r0, r8, lsr #1
    bl        unsigned_divide
    subs      r1, r4, r5
    cmp       r0, r1
    it        lo
    movlo     r1, r0
    ldr       r5, [sp, #0x14]
    str.w     r1, [sb, #0x24]
    ldr       r0, [sp, #0x10]
    ldm       r5!, {r1, r2, r3, r4, r6, r7}
    adds      r0, #8
    stm       r0!, {r1, r2, r3, r4, r6, r7}
    ldm.w     r5, {r1, r2, r3, r4, r6, r7}
    stm       r0!, {r1, r2, r3, r4, r6, r7}
    movw      r1, #0x2004
    movt      r1, #0x212
    ldrd      r0, r2, [r1]
    ldr.w     sb, [sp, #0xc]
    adds      r2, #1
    str       r0, [sp, #0x28]
    str       r2, [sp, #0x14]
    str       r2, [r1, #4]
    b         .Lpanel_5b2
.Lpanel_5b0:
    mov       sb, r0
.Lpanel_5b2:
    movs      r0, #0
.Lpanel_5b4:
    add.w     fp, fp, #0x30
    subs.w    sl, sl, #1
    bne.w     .Lpanel_43c
    add       sp, #0x54
    pop.w     {r4, r5, r6, r7, r8, sb, sl, fp, pc}
get_panel_row:
    push      {r4, r5, r6, r7, lr}
    sub       sp, #4
    cbz       r0, .Lpanel_5f8
    movw      r6, #0x2004
    mov       r4, r0
    movt      r6, #0x212
    ldr       r0, [r6, #4]
    cbz       r0, .Lpanel_608
    add.w     r5, r6, #8
    movs      r7, #0
.Lpanel_5e0:
    mov       r0, r4
    mov       r1, r5
    movs      r2, #0x30
    bl        compare_display_fields
    cbz       r0, .Lpanel_5fc
    ldr       r0, [r6, #4]
    adds      r7, #1
    adds      r5, #0x60
    cmp       r7, r0
    blo       .Lpanel_5e0
    b         .Lpanel_608
.Lpanel_5f8:
    movs      r4, #0
    b         .Lpanel_608
.Lpanel_5fc:
    add.w     r0, r7, r7, lsl #1
    add.w     r0, r6, r0, lsl #5
    add.w     r4, r0, #0x38
.Lpanel_608:
    mov       r0, r4
    add       sp, #4
    pop       {r4, r5, r6, r7, pc}
s1_monitor_prepare:
    movw      r2, #0x2e4c
    movw      r0, #0x2004
    movt      r2, #0x212
    movt      r0, #0x212
    ldr       r2, [r2]
    movs      r1, #0
    strd      r2, r1, [r0]
    subs      r0, r2, #7
    cmn.w     r0, #6
    it        lo
    bxlo      lr
    push      {r7, lr}
    movw      r0, #0x5c34
    movs      r1, #0x21
    movt      r0, #2
    bl        panel_records_add
    movw      r0, #0x47b8
    movs      r1, #2
    movt      r0, #1
    bl        panel_records_add
    movw      r0, #0x1e98
    movs      r1, #3
    movt      r0, #0x212
    pop.w     {r7, lr}
    b.w       panel_records_add
s1_monitor_lookup:
    push      {r4, lr}
    mov       r4, r0
    movw      r0, #0x2e4c
    movt      r0, #0x212
    ldr       r0, [r0]
    cbz       r0, .Lpanel_6ae
    movw      r0, #0xaa2f
    movt      r0, #0xe017
    cmp       r3, r0
    beq       .Lpanel_694
    movw      r0, #0xa9a5
    movt      r0, #0xe017
    cmp       r3, r0
    beq       .Lpanel_696
    movw      r0, #0xa919
    movt      r0, #0xe017
    cmp       r3, r0
    bne       .Lpanel_6ae
.Lpanel_694:
    mov       r1, r2
.Lpanel_696:
    mov       r0, r1
    bl        movie_controller
    cbz       r0, .Lpanel_6ae
    mov       r0, r4
    bl        s1_movie_owns_panel
    cbnz      r0, .Lpanel_6ae
    mov       r0, r4
    bl        get_panel_row
    mov       r4, r0
.Lpanel_6ae:
    mov       r0, r4
    pop       {r4, pc}
movie_controller:
    mov       r1, r0
    movs      r0, #0
    cbz       r1, .Lpanel_6f8
    ands      r2, r1, #3
    it        ne
    bxne      lr
    ldr.w     r0, [r1, #0x1c4]
    cmp       r0, #1
    bne       .Lpanel_6d8
    ldr.w     r0, [r1, #0x1c8]
    cmp       r0, #1
    beq       .Lpanel_6e4
    ldr.w     r0, [r1, #0x1c8]
    cmp       r0, #4
    beq       .Lpanel_6e4
.Lpanel_6d8:
    movw      r0, #0xabe0
    movt      r0, #0x213
    ldr       r0, [r0]
    cbz       r0, .Lpanel_6e8
.Lpanel_6e4:
    movs      r0, #1
    bx        lr
.Lpanel_6e8:
    movw      r0, #0x5ee0
    movt      r0, #0x212
    ldr       r0, [r0]
    cmp       r0, #0
    it        ne
    movne     r0, #1
.Lpanel_6f8:
    bx        lr
s1_monitor_frame:
    push      {r4, r5, r6, r7, lr}
    sub       sp, #4
    cbz       r0, .Lpanel_732
    mov       r7, r0
    movw      r0, #0x2e4c
    movt      r0, #0x212
    ldr       r0, [r0]
    cbz       r0, .Lpanel_732
    mov       r0, r1
    bl        movie_controller
    cbz       r0, .Lpanel_732
    mov       r0, r7
    bl        s1_movie_owns_panel
    cbnz      r0, .Lpanel_732
    mov       r0, r7
    bl        get_panel_row
    cmp       r0, r7
    beq       .Lpanel_732
    ldm       r0!, {r1, r2, r3, r4, r5, r6}
    stm       r7!, {r1, r2, r3, r4, r5, r6}
    ldm.w     r0, {r1, r2, r3, r4, r5, r6}
    stm       r7!, {r1, r2, r3, r4, r5, r6}
.Lpanel_732:
    add       sp, #4
    pop       {r4, r5, r6, r7, pc}

    .fill 2, 1, 0xd4
// Lens ratios and menu label pointers.
panel_ratios:
    .word 0x0101, label_off
    .word 0x0405, label_125
    .word 0x6485, label_133
    .word 0x0203, label_150
    .word 0x0508, label_160
    .word 0x0509, label_180
    .word 0x0102, label_200
label_125: .asciz "1.25x"
label_133: .asciz "1.33x"
label_180: .asciz "1.80x"
label_160: .asciz "1.60x"
label_150: .asciz "1.50x"
label_200: .asciz "2.00x"
label_off: .asciz "Off"
// LCD and EVF factory-sized row records.
panel_fallback_rows:
    .word 1024,682,1024,682,1024,540,1024,540,0,0,0,71
    .word 1600,1200,1600,1066,1600,844,1600,844,0,0,0,111
    .word 1600,1200,1408,940,1408,742,1408,742,0,0,96,229
    .org 0x900
