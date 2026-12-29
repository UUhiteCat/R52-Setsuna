/* EOS R5 II FW132. New CRM header, after Canon's CMT3 lookup, before
 * the two native length paths. No files are opened, no state is carried
 * over to a second recording. All code below runs on the S1. */
.syntax unified
.cpu cortex-a9
.thumb

.section .gate,"ax"
.global maker_entry
.thumb_func
maker_entry:
    push.w {r0-r7,ip,lr}
    cmp r7,#0                    // stale nonzero lookup status
    bne 9f
    cmp r1,#200
    bne 9f
    ldr r2,[sp,#84]              // original LR saved by E033E530
    ldr r3,=0xe033ecdf
    cmp r2,r3
    bne 9f
    ldr r2,[sp,#64]              // saved owner r4
    ldr r3,[r2,#0x38]
    cmp r3,r5
    bne 9f
    ldr r2,[r2,#0x3c]
    adds r1,r0,#208              // includes box header
    bcs 9f
    cmp r1,r2
    bhi 9f
    adds r5,r5,r0
    bcs 9f
    tst r5,#3
    bne 9f
    bl validate
9:  pop.w {r0-r7,ip,lr}
    // Exact displaced instructions. SBCS at the continuation consumes C.
    rsbs.w r1,r4,#-1
    add r5,r0
    movs r0,#0
    ldr.w pc,resume
    .balign 4
resume: .long 0xe033e5bd
.ltorg

.section .clock,"a"
.balign 4
clocks:
    // P Q, round(2^32 * P / (Q * 125000)), 8K and 4K Light
    .short 60000,1001
    .long 2059525
    .short 2600,840
    .short 50000,1000
    .long 1717987
    .short 2600,700
    .short 30000,1001
    .long 1029762
    .short 1670,420
    .short 25000,1000
    .long 858993
    .short 1400,350
    .short 24000,1000
    .long 824634
    .short 1340,330
    .short 24000,1001
    .long 823810
    .short 1340,330

.section .check,"ax"
.thumb_func
validate:
    ldr r0,[r5]
    cmp r0,#200
    bne 9f
    ldr r0,[r5,#4]
    cmp r0,#6
    bne 9f
    ldr r0,[r5,#0x94]
    ldr r1,=0x63727820
    cmp r0,r1
    bne 9f
    ldr r0,[r5,#0x54]
    subs r0,#1
    lsrs r0,r0,#24
    bne 9f
    ldr r0,[r5,#0x78]
    subs r0,#1
    cmp r0,#59
    bhi 9f
    ldr r0,[r5,#0x44]
    ldr r1,[r5,#0x48]
    ldr r2,[r5,#0x4c]
    ldr r3,[r5,#0x50]
    cmp r0,r2
    bne 9f
    cmp r1,r3
    bne 9f
    cmp r1,#1
    bne 1f
    cmp r0,#60
    bhi 9f
    mov.w r1,#1000
    muls r0,r1
1:  ldr r7,=clocks
    movs r3,#6
2:  ldrh r2,[r7]
    cmp r0,r2
    bne 3f
    ldrh r2,[r7,#2]
    cmp r1,r2
    beq.w measure
3:  adds r7,#12
    subs r3,#1
    bne 2b
9:  bx lr
.ltorg

.section .calc,"ax"
.thumb_func
measure:
    push {r7,lr}
    // Use this file's actual 64-bit length and sample count. Compute
    // per-group PCM allocation for the track cadence, including tail.
    ldrh r0,[r7,#2]
    ldr r1,=576000
    muls r0,r1
    ldrh r2,[r7]
    movs r1,#0
    bl quotient
    ldr r2,[r5,#0x78]
    muls r0,r2
    adds r0,#144                 // repi headers and alignment
    mov r7,r0
    ldr r0,[r5,#0x54]
    subs r0,#1
    movs r1,#0
    bl quotient
    adds r0,#1
    umull r0,r1,r7,r0
    ldr r2,[r5,#0x54]
    movw r3,#35575               // CTMD and two index words
    umlal r0,r1,r2,r3
    adds.w r0,r0,#0x200000
    adc r1,r1,#0
    subs r0,r4,r0
    sbcs r6,r1
    blo 8f
    cmp r6,r2
    bhs 8f
    mov r1,r6
    bl quotient
    ldr r7,[sp]
    ldr r1,[r7,#4]
    umull r1,r6,r0,r1
    lsrs r1,r1,#31
    adds r6,r1
    cmp r6,#125
    blo 8f
    ldr r0,[r5,#0xbc]
    cmp r0,#1
    beq 2f
    cmp r0,#2
    bne 8f
    ldr r1,[r5,#0x98]
    ldr r0,=2600200000
    cmp r0,r1
    bne 8f
    movw r0,#1670               // only 8K OG Binned Standard changes
    bl accept
    b 8f
2:  bl match_light
8:  pop {r7,pc}
.balign 2
.thumb_func
quotient:
    // Unsigned r1:r0 / r2. r1 < r2 < 2^25. Bounded 32 steps.
    movs r3,#32
1:  lsls r0,r0,#1
    adcs r1,r1
    cmp r1,r2
    blo 2f
    subs r1,r2
    adds r0,#1
2:  subs r3,#1
    bne 1b
    bx lr
.ltorg

.section .family,"a"
.balign 4
families:
#include "families.inc"

.section .select,"ax"
.thumb_func
match_light:
    ldr r4,=families
    ldr r1,[r5,#0x98]
    ldr r3,=1000000
    ldr r2,=200000
    subs r1,r2
1:  ldrh r0,[r4]
    cbz r0,8f
    adds r4,#2
    mul r2,r0,r3
    cmp r2,r1
    beq 3f
2:  ldrh r2,[r4]
    adds r4,#2
    cmp r2,#0
    bne 2b
    b 1b
3:  ldrh r1,[r7,#8]
    cmp r0,r1
    beq 4f
    ldrh r1,[r7,#10]
    cmp r0,r1
    bne 8f
4:  ldrh r0,[r4]
    cbz r0,8f
    adds r4,#2
    subs r1,r0,r6
    it mi
    rsbmi r1,r1,#0
    movs r2,#100
    muls r1,r2
    cmp r1,r0                   // 1% windows, including 437 vs 448
    bhi 4b
    b 7f
.thumb_func
accept:
    subs r1,r0,r6
    it mi
    rsbmi r1,r1,#0
    cmp r1,#16
    bhi 8f
    ldr r3,=1000000
7:  ldr r2,=200000
    mla r0,r0,r3,r2
    str r0,[r5,#0x98]
8:  bx lr
.ltorg
