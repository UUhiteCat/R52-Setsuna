.syntax unified
.thumb
.section .entry,"ax"
.global combined_s1_entry
.thumb_func
combined_s1_entry:
    push.w {r0-r12,lr}
    mrs r0,apsr
    push {r0,r1}
    mrc p15,0,r0,c0,c0,5
    ands r0,r0,#15
    bne native
    bl combined_s1_decode
    cmn r0,#1
    beq native
    bl combined_s1_prepare
    cmp r0,#2
    beq vertical_startup
    cmp r0,#0
    beq regular_startup
    pop {r0,r1}
    msr apsr_nzcvqg,r0
    pop.w {r0-r12,lr}
    push.w {r0-r12,lr}
    ldr.w pc,og_target
regular_startup:
    pop {r0,r1}
    msr apsr_nzcvqg,r0
    pop.w {r0-r12,lr}
    ldr.w pc,regular_target
vertical_startup:
    pop {r0,r1}
    msr apsr_nzcvqg,r0
    pop.w {r0-r12,lr}
    ldr.w pc,vertical_target
native:
    pop {r0,r1}
    msr apsr_nzcvqg,r0
    pop.w {r0-r12,lr}
    ldr.w pc,native_target
.balign 4
og_target: .word 0x800005
regular_target: .word 0x801001
native_target: .word 0xe0100001
vertical_target: .word beta_vertical_start
