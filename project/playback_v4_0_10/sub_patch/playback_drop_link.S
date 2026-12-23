.syntax unified
.thumb
.section .drop.entry,"ax",%progbits
.global pb_drop_hook
.thumb_func
pb_drop_hook:
 push {r0-r3}
 ldr r0,=0x2125ee0
 ldr r1,[r0]
 cmp r1,#1
 bne native
 ldr.w r1,[r4,#1628]
 cmp r1,#0
 bne native
 ldr.w r1,[r4,#1624]
 cmp r1,#1
 bne native
 ldr.w r1,[r4,#3632]
 cmp r1,#0
 bne native
 ldr r1,[r4,#60]
 cmp r1,#0
 bne native
 ldr.w r1,[r4,#3460]
 cmp r1,#0
 bne native
 /* Guard the exact native 2 display ticks per video-frame timebase.
  * Native D1F8 uses floor(numerator/1000); these validated pairs reduce
  * exactly to due=display_base+floor(vsync/2), with no accumulated rounding.
  */
 ldr.w r1,[r4,#3280]
 movw r2,#30000
 cmp r1,r2
 bne native
 ldr.w r1,[r4,#1572]
 lsls r2,r2,#1
 cmp r1,r2
 bne native
 ldr.w r1,[r4,#3284]
 movw r2,#1000
 subs r1,r1,r2
 cmp r1,#1
 bhi native
 ldr.w r3,[r4,#1576]
 subs r3,r3,r2
 cmp r1,r3
 bne native
 ldr r1,[r4,#48]
 cmp r7,r1
 bls native
 ldr r1,[r4,#52]
 cmp r7,r1
 bhs native
 /* Startup/prefill has no running display clock. Preserve all its frames. */
 ldr.w r1,[r4,#1568]
 cmp r1,#0
 beq native
 ldr.w r2,[r4,#1556]
 subs r3,r7,r2
 bcc native
 adds r3,r3,r3
 bcs native
 adds r1,r1,#6
 bcs native
 /* Reserve three frame periods for the existing multi-stage pipeline.
  * This is time-to-deadline feedback, NOT a periodic frame-number filter.
  */
 cmp r3,r1
 bhi native
 subs r1,r1,#6
 ldr r0,[r0,#8]
 addw r0,r0,#4095
 lsrs r0,r0,#12
 lsls r0,r0,#12
 add.w r0,r0,#0x3000
 str r1,[r0,#24]
 str r2,[r0,#28]
 ldr r3,[r0,#16]
 adds r3,#1
 str r3,[r0,#16]
 str r7,[r0,#20]
 mcr p15,0,r0,c7,c10,1
 dsb sy
 pop {r0-r3}
 mov.w r9,#0
 ldr.w pc,skip_to
native:
 pop {r0-r3}
 ldr.w r0,[r4,#1628]
 mov.w r9,#0
 cmp r0,#2
 ldr.w pc,resume_to
 .balign 4
skip_to: .word 0xe031c075
resume_to: .word 0xe031c059
 .ltorg
