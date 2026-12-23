 .syntax unified
.thumb
.global _start,stage2,runtime_bootstrap,materializer_reject,materializer_halted,copy_words,metadata_ready
.equ COPY_BASE,0x17f000
.thumb_func
_start:
file_base:
    stmdb sp!, {r0-r12, lr}
    mrs r0, apsr
    push {r0, r1}
    ldr r0, =0x800000
    ldr r1, =COPY_BASE
    movw r2, #1408
    bl copy_words
    ldr r0, =COPY_BASE
    ldr.n r1, copy_end_address
    bl clean_range
    ldr pc, =(COPY_BASE+(stage2-file_base))
.thumb_func
stage2:
    ldr r0, =0xe0100000
    ldr r1, =0x800000
    movs r2, #85
    bl copy_words
    ldr r0, =(COPY_BASE+(gap1-file_base))
    movs r2, #19
    bl copy_words
    movs r2, #16
    movs r4, #2
    lsls r4, r4, #16
gap1_expand:
    ldrh r3, [r0], #2
    adds r3, r3, r4
    stm r1!, {r3}
    subs r2, r2, #1
    bne gap1_expand
    ldr r0, =0xe0100154
    movs r2, #73
    bl copy_words
    ldr r0, =(COPY_BASE+(gap2-file_base))
    ldm r0!, {r3,r4}
    movs r2, #4
gap2_expand:
    stm r1!, {r3,r4}
    ldr r5, [r0], #4
    str r5, [r1], #4
    subs r2, r2, #1
    bne gap2_expand
    movs r2, #71
    bl copy_words
    ldr r4, =(COPY_BASE+(metadata_patches-file_base))
    movs r5, #28
    ldr r7, =(COPY_BASE+(metadata_patch_values-file_base))
    ldr r6, =0x800000
1:  ldrh r0, [r4], #2
    ubfx r1, r0, #0, #9
    lsls r1, r1, #1
    lsrs r0, r0, #9
    ldrh r0, [r7, r0, lsl #1]
    strh r0, [r6, r1]
    subs r5, r5, #1
    bne 1b
    ldr r0, =0x800000
    movw r2, #276
    movs r3, #0
    bl word_sum
    ldr r0, =(COPY_BASE+(runtime_data-file_base))
    movw r2, #1194
    bl word_sum
    ldr r1, checksum_value
    cmp r3, r1
    bne materializer_reject
    ldr r0, =0x800000
    ldr r1, =0x800450
    bl clean_range
metadata_ready:
    pop {r0, r1}
    msr apsr_nzcvqg, r0
    ldmia sp!, {r0-r12, lr}
    ldr pc, =0x800001
.thumb_func
materializer_reject:
    ldr r0, =0x178000
    ldr.w r1, runtime_data+1128
    movs r2, #1
    ldr r3, =0x800000fe
    stm r0, {r1-r3}
    mcr p15, 0, r0, c7, c10, 1
    dsb sy
    cpsid if
materializer_halted:
2:  b 2b
.thumb_func
runtime_bootstrap:
    stmdb sp!, {r0-r12, lr}
    mrs r0, apsr
    push {r0, r1}
    ldr pc, =(COPY_BASE+(runtime_data-file_base)+1)
.thumb_func
copy_words:
3:  ldm r0!, {r3}
    stm r1!, {r3}
    subs r2, r2, #1
    bne 3b
    bx lr
.thumb_func
word_sum:
4:  ldm r0!, {r1}
    adds r3, r3, r1
    subs r2, r2, #1
    bne 4b
    bx lr
.thumb_func
clean_range:
5:  mcr p15, 0, r0, c7, c10, 1
    add r0, r0, #32
    cmp r0, r1
    blo 5b
    dsb sy
    mcr p15, 0, r0, c7, c1, 0
    dsb sy
    isb sy
    bx lr
.balign 4
.ltorg
copy_end_address:
    .word COPY_BASE+5632
checksum_value:
    .word 3868192566
metadata_patch_values:
.hword 61440
.hword 63616
.hword 63617
.hword 63588
.hword 63589
.hword 63569
.hword 63570
.hword 63550
.hword 63551
.hword 373
.hword 128
.hword 63611
.hword 63606
.hword 6640
.hword 16
.hword 16385
.hword 23
metadata_patches:
.hword 44
.hword 557
.hword 49
.hword 1074
.hword 72
.hword 1609
.hword 77
.hword 2126
.hword 91
.hword 2652
.hword 96
.hword 3169
.hword 110
.hword 3695
.hword 115
.hword 4212
.hword 4776
.hword 5289
.hword 261
.hword 5894
.hword 278
.hword 6423
.hword 327
.hword 4424
.hword 7002
.hword 7515
.hword 8032
.hword 8545
.balign 4
gap1:
    .incbin "gap1.bin"
gap2:
    .incbin "gap2.bin"
.balign 4
runtime_data:
    .incbin "runtime_data.bin"
