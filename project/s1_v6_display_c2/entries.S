.syntax unified
.thumb
.section .text.startup,"ax",%progbits
.global playback_before_kernel, playback_after_heap, playback_after_og
.thumb_func
playback_before_kernel:
    push.w {r0-r12,lr}
    mrs r0,apsr
    push {r0,r1}
    bl playback_install
    pop {r0,r1}
    msr apsr_nzcvqg,r0
    pop.w {r0-r12,lr}
    ldr pc,=0xe037f518
.thumb_func
playback_after_og:
    push.w {r0-r12,lr}
    mrs r0,apsr
    push {r0,r1}
    bl playback_install
    pop {r0,r1}
    msr apsr_nzcvqg,r0
    pop.w {r0-r12,lr}
    ldr pc,=0x8001e1
.thumb_func
playback_after_heap:
    push.w {r0-r12,lr}
    mrs r0,apsr
    push {r0,r1}
    ldr r0,=0x0213abc0
    ldr r0,[r0,#8]
    tst r0,#1
    beq heap_done
    bl beta_hq_install
heap_done:
    bl pb_port_install
    cmp r0,#1
    beq playback_port_ready
    ldr r0,=0x213abc0
    movs r1,#0xd3
    str r1,[r0,#12]
    mcr p15,0,r0,c7,c10,1
    dsb sy
    cpsid if
playback_port_failed:
    wfe
    b playback_port_failed
playback_port_ready:
    bl display_isolation_install
    pop {r0,r1}
    msr apsr_nzcvqg,r0
    pop.w {r0-r12,pc}
.ltorg

.global beta_vertical_start
.thumb_func
beta_vertical_start:
    /* The resident gateway survives replacement of the temporary load image.
     * Both HQ and common resident payloads were copied before this entry.
     */
    push.w {r0-r12,lr}
    mrs r0,apsr
    push {r0,r1}
    ldr r0,=0x808200
    ldr r1,=0x800000
    movw r2,#1408
vertical_copy:
    ldr r3,[r0],#4
    str r3,[r1],#4
    subs r2,r2,#1
    bne vertical_copy
    ldr r0,=0x800000
    ldr r1,=0x801600
vertical_clean:
    mcr p15,0,r0,c7,c10,1
    adds r0,r0,#32
    cmp r0,r1
    blo vertical_clean
    dsb sy
    movs r0,#0
    mcr p15,0,r0,c7,c1,0
    dsb sy
    isb sy
    pop {r0,r1}
    msr apsr_nzcvqg,r0
    pop.w {r0-r12,lr}
    ldr pc,=0x800001
.ltorg

.global playback_allocation_entry, playback_orca_geometry_entry
.thumb_func
playback_allocation_entry:
    push.w {r0-r3,r12,lr}
    cmp r0,#1
    bne allocation_factory
    bl playback_is_fullheight_sraw
    cmp r0,#0
    beq allocation_factory
    pop.w {r0-r3,r12,lr}
    movw r0,#10240
    str r0,[r1]
    movw r0,#2752
    str r0,[r2]
    bx lr
allocation_factory:
    pop.w {r0-r3,r12,lr}
    push {r4,lr}
    cbnz r0,allocation_nonzero
    ldr pc,=0x04008403
allocation_nonzero:
    cmp r0,#1
    beq allocation_native_sraw
    ldr pc,=0x040083f1
allocation_native_sraw:
    ldr pc,=0x0400840f
.thumb_func
playback_orca_geometry_entry:
    push.w {r0-r3,r12,lr}
    bl playback_is_fullheight_sraw
    cmp r0,#0
    pop.w {r0-r3,r12,lr}
    beq orca_factory
    movw r1,#4096
    movw r2,#2720
    b orca_continue
orca_factory:
    movw r1,#4096
    movw r2,#2160
orca_continue:
    ldr r0,[r5]
    cmp r0,#0
    ldr pc,=0x0400982d
.ltorg

.global playback_postdev16_entry
.thumb_func
playback_postdev16_entry:
    push {r1,r2,r3,lr}
    mrs r3,apsr
    ldr r1,=0x0213abc0
    ldr r2,[r1,#24]
    cmp.w r2,#4096
    bne keep_postdev_selector
    ldr r2,[r1,#28]
    movw r1,#2720
    cmp r2,r1
    it eq
    moveq r0,#16
keep_postdev_selector:
    msr apsr_nzcvqg,r3
    pop.w {r1,r2,r3,lr}
    str r0,[sp]
    movs r5,#0
    strd r5,r4,[sp,#4]
    ldr pc,=0x04008df9
.ltorg

.section .text.entries,"ax",%progbits
.global playback_geometry_entry, playback_live_entry, playback_ordinary_entry
.thumb_func
playback_geometry_entry:
    push.w {r0-r3,r12,lr}
    ldr r0,[r8]
    ldr r1,[r8,#4]
    mov r2,r7
    bl playback_geometry_for_file
    mov r7,r0
    pop.w {r0-r3,r12,lr}
    ldr.w r0,[r4,#0xfcc]
    ldr r1,[r7,#8]
    cmp r0,#0
    ldr pc,=0xe03155d9
.thumb_func
playback_live_entry:
    push.w {r0-r3,r12,lr}
    bl playback_enter_live
    pop.w {r0-r3,r12,lr}
    push {r4,lr}
    mov r4,r0
    ldr r0,[r0,#0x34]
    cmp r0,#0
    ldr pc,=0x04000085
.thumb_func
playback_ordinary_entry:
    ldr r12,=0x04016579
    cmp lr,r12
    beq playback_ordinary_init
    ldr r12,=0x04024a01
    cmp lr,r12
    bne ordinary_native
    ldr r12,=0x0213abc0
    ldr r12,[r12,#8]
    tst r12,#2
    beq ordinary_native
    ldr pc,=0x17f52d
ordinary_native:
    ldr pc,=0xe0579c4d
.thumb_func
playback_ordinary_init:
    /* Native E0579C4C..E0579C69, with the file-specific profile selection
     * following the original getter. This entry is only used by RawPb.
     */
    push {r4-r7,lr}
    mov r7,r1
    sub sp,sp,#0x4c
    mov r4,r0
    ldr r5,=0xe03dffe5
    movs r1,#0x20
    add r0,sp,#0x2c
    blx r5
    movs r1,#0x28
    add r0,sp,#4
    blx r5
    ldr r0,[r4,#0x14]
    ldr r5,=0xe0586631
    blx r5
    mrs r5,apsr
    push.w {r0-r3,r6,r12}
    ldr r1,[r4,#0x14]
    bl playback_ordinary_profile
    str r0,[sp]
    pop.w {r0-r3,r6,r12}
    msr apsr_nzcvqg,r5
    ldr pc,=0xe0579c6b
.ltorg
