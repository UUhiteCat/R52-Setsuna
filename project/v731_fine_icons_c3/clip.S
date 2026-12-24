.syntax unified
.cpu cortex-a9
.thumb

// Before the original installer cleans its prepared E04 display table.
// The inherited gallery installer remains the first call.
.section .stage,"ax"
.global install_clip
.thumb_func
install_clip:
    push {r4-r6,lr}
    bl gallery_install
    bl seed
    ldr r4,=0x021319f4           // lookup table, entry 0x7d
    ldr r0,[r4]
    ldr r1,=0xe047d756
    cmp r0,r1
    bne 8f
    ldr r0,=0xe047d5c0
    ldm r0,{r1,r2}
    ldr r3,=0xfe08f02a
    cmp r1,r3
    bne 8f
    ldr r3,=0x87fce8bd
    cmp r2,r3
    bne 8f
    ldr r0,=0xe047d000
    ldr r5,=0x0212f000
    mov r1,r5
    movw r2,#1024
1:  ldr r3,[r0],#4
    str r3,[r1],#4
    subs r2,#1
    bne 1b
    ldr r0,=0xf000f8df
    str.w r0,[r5,#0x5c0]
    ldr r0,=emit_clip
    str.w r0,[r5,#0x5c4]
    mov r0,r5
2:  mcr p15,0,r0,c7,c10,1
    adds r0,#32
    cmp r0,r1
    blo 2b
    addw r5,r5,#0x716
    str r5,[r4]
8:  pop {r4-r6,pc}
.ltorg

// Preserve the cold-start entry at +0x44 in the published receiver slot.
#include "receive.S"
.word 0xe04c514b

// Independent of the common vs Binned live-job callback. The boot loader
// has validated the control record. Install before MVP starts its queue.
.global seed
.thumb_func
seed:
    ldr r0,=clip_state
    movs r1,#0
    movs r2,#64
3:  subs r2,#4
    str r1,[r0,r2]
    bne 3b
    ldr r2,=0x213abc0
    ldr r1,[r2]
    ldr r3,=0x50424732
    cmp r1,r3
    bne 4f
    ldr r1,[r2,#8]
    and r1,r1,#1
    str r1,[r0]
    str r1,[r0,#4]
4:  bx lr
.ltorg

// S1 thumbnail product writer. Enter and exit with the inherited ABI.
// clip_state +0=policy, +4=cold, +8=deliveries, +12=visits, +16=reason,
// +20=kind, +24=size, +28..40=rate pair, +44=writes, +48=old, +52=policy at visit.
// No stack or frame buffer addresses are retained.
.section .emit,"ax"
.global emit_clip
.thumb_func
emit_clip:
    ldr r12,=0xe04a81d5
    blx r12
    ldr r7,=clip_state
    ldr r1,[r7,#12]
    adds r1,#1
    str r1,[r7,#12]
    ldr r5,[r7]
    str r5,[r7,#52]
    movs r3,#1
    ldr r1,[sp,#36]
    ldr r2,=0xe043d4e9
    cmp r1,r2
    bne 9f
    ldr r1,[sp,#8]
    ldr r2,[r1,#0x48]
    str r2,[r7,#20]
    movs r3,#2
    subs r2,#9
    cmp r2,#1
    bhi 9f
    movs r3,#3
    ldr r2,[r1,#0x28]
    cmp r2,r6
    bne 9f
    cmp r6,#0
    beq 9f
    movs r3,#4
    cmp r4,#0
    beq 9f
    movs r3,#5
    movw r2,#0x2751
    ldrb.w r1,[r8,r2]
    tst r1,#2
    beq 5f
    movw r2,#0x3f04
    ldr r1,[r4,r2]
    cmp r1,#1
    beq 9f
5:  ldrh.w r2,[r10,#0x6a]
    str r2,[r7,#48]
    movs r3,#6
    cmp r2,#0
    bne 9f
    movs r3,#7
    ldr r2,[r6,#0x1c]
    str r2,[r7,#24]
    ldrh.w r1,[r10,#0x14]
    cmp r2,#3
    bne 1f
    cmp r1,#143
    bne 9f
    b 2f
1:  cmp r2,#5
    bne 9f
    cmp r1,#136
    bne 9f
2:  movs r3,#8
    ldr r1,[r6,#0x20]
    ldr r2,[r6,#0x24]
    ldr r4,[r6,#0x28]
    ldr r12,[r6,#0x2c]
    str r1,[r7,#28]
    str r2,[r7,#32]
    str r4,[r7,#36]
    str r12,[r7,#40]
    cmp r1,r4
    bne 9f
    cmp r2,r12
    bne 9f
    movs r3,#9
    movw r4,#60000
    cmp r1,r4
    bne 3f
    movw r4,#1001
    cmp r2,r4
    bne 9f
    b 6f
3:  cmp r2,#1
    beq 4f
    cmp.w r2,#1000
    bne 9f
    movw r4,#50000
    cmp r1,r4
    bne 9f
    b 6f
4:  cmp r1,#50
    bne 9f
6:  movs r3,#10
    cmp r5,#1
    bne 9f
    ldr r1,[r7]
    cmp r1,r5
    bne 9f
    movs r1,#1
    strb.w r1,[r10,#0x6a]
    ldr r1,[r7,#44]
    adds r1,#1
    str r1,[r7,#44]
    movs r3,#11
9:  str r3,[r7,#16]
    pop.w {r2,r3,r4,r5,r6,r7,r8,r9,r10,pc}
.ltorg
