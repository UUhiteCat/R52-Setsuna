.syntax unified
.thumb
.section .text.display,"ax",%progbits
.global display_record_entry
.thumb_func
display_record_entry:
    push.w {r0-r12,lr}
    mrs r0,apsr
    push {r0,r1}
    add.w r0,r4,#0x40
    ldr.w r1,[r10]
    mov r2,r8
    bl display_isolate_record
    pop {r0,r1}
    msr apsr_nzcvqg,r0
    pop.w {r0-r12,lr}
    /* E013F16A..173: restore the original load, compare and both continuations. */
    ldr.w r0,[r10]
    ldr r0,[r0,#0x2c]
    cmp r0,#1
    beq native_one
    ldr pc,=0xe013f175
native_one:
    ldr pc,=0xe013f191
.ltorg

.global display_lookup_entry
.thumb_func
display_lookup_entry:
    /* E04BDA80 original wrapper, including its fifth stack argument. */
    push {r3,r4,r5,lr}
    ldr r4,[sp,#16]
    str r4,[sp]
    ldr lr,=0xe058b22d
    blx lr
    push.w {r0-r3,r12,lr}
    mrs r1,apsr
    push {r1,r2}
    mov r1,r6
    mov r2,r7
    ldr r3,[sp,#44]
    /* E0176032 also calls this getter on behalf of the per-frame copy.
     * Only the E013F166 caller supplies the controller cell in saved r10.
     * Its original frame is above our 48-byte save area. */
    ldr r12,=0xe0176089
    cmp r3,r12
    bne .Lchoose
    movs r2,#0
    ldr r12,[sp,#84]
    ldr r1,=0xe013f16b
    cmp r12,r1
    bne .Lchoose
    ldr r12,[sp,#76]
    movw r1,#0x9bc0
    cmp r12,r1
    bne .Lchoose
    ldr r2,[r1]
.Lchoose:
    bl display_choose_record
    str r0,[sp,#8]
    pop {r1,r2}
    msr apsr_nzcvqg,r1
    pop.w {r0-r3,r12,lr}
    pop {r3,r4,r5,pc}
.ltorg
