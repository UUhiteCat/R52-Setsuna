.syntax unified
.thumb
.section .text.pb_head_file_scope,"ax",%progbits
.global pb_head_file_scope
.thumb_func
pb_head_file_scope:
    push.w {r0-r3,r12,lr}
    mrs r3,apsr
    push {r2,r3}
    ldr r0,=0xdb48
    ldr r0,[r0]
    cmp r0,#3
    bne head_continue
    ldr r0,[sp,#28]
    ldr r1,=0x04008b47
    cmp r0,r1
    bne head_live
    ldr r0,=0x2125e80
    ldr r1,[r0]
    ldr r2,=0x50423344
    cmp r1,r2
    bne head_live
    ldr r1,[r0,#20]
    cmp r1,#5
    bne head_live
    ldr r1,[r0,#12]
    cmp.w r1,#4096
    bne head_live
    ldr r1,[r0,#16]
    movw r2,#2160
    cmp r1,r2
    bne head_og
    ldr r2,=0xe08bd1d4
    b head_publish
head_og:
    movw r2,#2720
    cmp r1,r2
    bne head_live
    ldr r2,=pb_file_sraw_head
    b head_publish
head_live:
    ldr r2,=0x2125eb0
    ldr r2,[r2]
head_publish:
    ldr r0,=0x23fec
    str r2,[r0]
    mcr p15,0,r0,c7,c10,1
    dsb sy
head_continue:
    pop {r2,r3}
    msr apsr_nzcvqg,r3
    pop.w {r0-r3,r12,lr}
    push {r0,r1}
    ldr r0,=0x2125eac
    ldr r0,[r0]
    str r0,[sp,#4]
    pop {r0,pc}
.ltorg
