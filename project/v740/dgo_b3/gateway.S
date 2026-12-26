.section .gateway,"ax"
.global choose_tw
choose_tw:
    strh w22,[sp,#0x90]
    stp wzr,wzr,[sp,#0x94]
    stp xzr,xzr,[sp,#0xa0]
    stp xzr,xzr,[sp,#0xb0]
    stp x0,x1,[sp,#-16]!
    mov x0,x1
    mov x1,x20
    ldr x2,[x19]
    ldr x2,[x2,#0x10]
    bl choose
    ldp x0,x1,[sp],#16
    ldr x16,=0xe0e64420
    br x16
.ltorg
