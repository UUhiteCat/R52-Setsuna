.syntax unified
.cpu cortex-a9
.thumb
.section .text,"ax",%progbits

/* E013F114 sets up and calls the original frame-buffer constructor. It
 * zeroes B8 even when the source has no display-action request. Choose the
 * proxy intermediate after it has returned, before the main Orca pass. */
.global route_slot, route_direct, route_second
.thumb_func
route_slot:
    ldr.w r0,[r10]
    ldr r0,[r0,#0x2c]
    ldr lr,=0xe015d261
    blx lr
    push.w {r0-r3,r12,lr}
    mrs r0,apsr
    push {r0,r1}
    mov r0,r4
    bl proxy_select_slot
    pop {r0,r1}
    msr apsr_nzcvqg,r0
    pop.w {r0-r3,r12,lr}
    ldr lr,=0xe013f11f
    ldr pc,=0xe013f11f
.ltorg

/* The pool getter inside proxy_select_slot is the sole new path to RAW frame+B8.
 * Native E0179214 zeroes the pair when recycling each 0x608-byte frame.
 * A missing slot leaves the stock direct route selected throughout the frame. */
.macro SLOT_SELECTED on_selected, raw_original, ordinary
    ldrb.w r0,[r4,#0x3c3]
    cmp r0,#10
    beq 2f
    cmp r0,#11
    bne 3f
2:
    push {r1,r2}
    ldrd r1,r2,[r4,#0xb8]
    orrs r1,r2
    pop {r1,r2}
    beq 4f
    ldr pc,=\on_selected
3:  ldr pc,=\ordinary
4:  ldr pc,=\raw_original
    .ltorg
.endm
.thumb_func
route_direct:
    SLOT_SELECTED 0xe01799c9,0xe01799af,0xe01799c9
.thumb_func
route_second:
    SLOT_SELECTED 0xe013f6e1,0xe013f6a7,0xe013f6e1

.global route_init,route_geometry,original_geometry
.thumb_func
route_init:
    push {r0-r3,r4,lr}
    bl proxy_prepare
    pop {r0-r3,r4,lr}
    push.w {r4,r5,r6,r7,r8,r9,r10,lr}
    mov r4,r1
    sub sp,sp,#0x48
    ldr pc,=0xe013e289
.ltorg
.thumb_func
original_geometry:
    push {r4,r5,r6,lr}
    ldrb r3,[r1,#0x13]
    cbz r3,1f
    cmp r3,#1
    ldr pc,=0xe017a7fd
1:  ldr pc,=0xe017a801
.ltorg

.section .boot,"ax",%progbits
.global copy_installer
.thumb_func
copy_installer:
 push {r0-r3,r12,lr}
 ldr r0,=0x00800d70
 ldr r1,=0x02127c00
 movw r2,#0x270
1:
 ldr r3,[r0],#4
 str r3,[r1],#4
 subs r2,#4
 bne 1b
 ldr r0,=0x008010e0
 ldr r1,=0x02127e70
 movw r2,#0x120
2:
 ldr r3,[r0],#4
 str r3,[r1],#4
 subs r2,#4
 bne 2b
 pop {r0-r3,r12,lr}
 movw r2,#0x4732
 bx lr
.ltorg

/* The frame source is now CVrm2 -> standalone OrcaCodec. Its output is not
 * the RAW-direct buffer's reduced-bit layout. Change only this controller's
 * auxiliary RAW manager request; native/non-target constructors are intact. */
.section .install,"ax",%progbits
.global route_allocator
.thumb_func
route_allocator:
 str r0,[sp,#0x1c]
 mov r0,sp
 ldr lr,=0xe03e16a9
 blx lr
 push {r0,r1,r2,lr}
 ldr r1,=0x02136000
 ldr r2,[r1,#24]
 cbz r2,4f
 cbz r0,4f
 ldrb r2,[r4,#0x13]
 subs r2,#10
 cmp r2,#1
 bhi 4f
 ldr r2,[r0,#0x100]
 str r2,[r1,#100]
 ldr r2,[r0,#0x104]
 str r2,[r1,#104]
 ldr r2,[r0,#0x114]
 str r2,[r1,#108]
4:
 pop {r0,r1,r2,lr}
 ldr lr,=0xe0179fd9
 ldr pc,=0xe0179fd9
.ltorg


.global route_reduction,original_reduction
.thumb_func
route_reduction:
 b proxy_reduction
.thumb_func
original_reduction:
 push {r4,r5,r6,lr}
 mov r4,r0
 mov r6,r2
 ldr r2,[r0,#0x10]
 ldr pc,=0xe0179e45
.ltorg
