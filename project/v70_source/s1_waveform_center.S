.syntax unified
.thumb
.section .wave_center, "ax"
.global waveform_centered
.thumb_func
/* r0 is the display row. r1 selects the active lens ratio.
 * A row is eligible when its dimensions and all remaining stock fields
 * agree with a centered waveform row for this output. */
waveform_centered:
    push {r4, r5, r6, r7, lr}
    add r7, sp, #12
    str.w r11, [sp, #-4]!
    ldr r2, [r0, #20]
    cmp.w r2, #540
    it ne
    cmpne.w r2, #680
    bne .Ltest_lens_height
.Lcompare_row:
    ldr.w r12, .Lfull_rows_index
    movw r1, #682
    subs r1, r1, r2
    movs r6, #0
.Lfield:
    mov r4, r6
    cmp r6, #5
    beq .Lheight_field
    cmp r4, #12
    beq .Lresult
    cmp r4, #7
    bne .Lstock_field
.Lheight_field:
    mov r5, r2
    b .Ltest_field
.Lstock_field:
    ldr.w r5, [r12, r4, lsl #2]
.Ltest_field:
    cmp r4, #11
    it eq
    lsreq r5, r1, #1
    ldr.w r3, [r0, r4, lsl #2]
    adds r6, r4, #1
    cmp r3, r5
    beq .Lfield
.Lresult:
    movs r0, #0
    cmp r4, #11
    it hi
    movhi r0, #1
.Lrestore:
    ldr.w r11, [sp], #4
    pop {r4, r5, r6, r7, pc}
.Ltest_lens_height:
    ldr r3, .Lnarrow_rows
    ldrh.w r3, [r3, r1, lsl #1]
    cmp r2, r3
    beq .Lcompare_row
    add.w r1, r1, r1, lsl #1
    ldr r3, .Lfull_rows_index
    add.w r1, r3, r1, lsl #4
    ldr r1, [r1, #20]
    cmp r2, r1
    beq .Lcompare_row
    movs r0, #0
    b .Lrestore
.balign 4
.Lnarrow_rows:
    .word narrow_waveform_heights
.Lfull_rows_index:
    .word fitted_waveform_rows
