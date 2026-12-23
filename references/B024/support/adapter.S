// Offline owned SD templates; no firmware or persistent flash changes.
.section .text.sqr,"ax",@progbits
.balign 4
.global sqr_gui_start
.type sqr_gui_start, %function
sqr_gui_start:
.L_e051be50:
    stp x29, x30, [sp, #-0x40]!
.L_e051be54:
    mov x10, #0x17
.L_e051be58:
    mov x9, #0x19
.L_e051be5c:
    mov x7, #0x10
.L_e051be60:
    mov x6, #0x18
.L_e051be64:
    movk x10, #2, lsl #32
.L_e051be68:
    movk x9, #2, lsl #32
.L_e051be6c:
    mov x8, #0x12
.L_e051be70:
    movk x7, #3, lsl #32
.L_e051be74:
    movk x6, #3, lsl #32
.L_e051be78:
    mov x29, sp
.L_e051be7c:
    add x3, sp, #0x10
.L_e051be80:
    mov w5, #-1
.L_e051be84:
    mov w4, #0
.L_e051be88:
    mov w2, #0x82
.L_e051be8c:
    mov x1, #0x200000
.L_e051be90:
    adr x0, sqr_gui_complete
.L_e051be94:
.L_e051be98:
    stp x10, x9, [sp, #0x10]
.L_e051be9c:
    stp x8, x7, [sp, #0x20]
.L_e051bea0:
    stp x6, x6, [sp, #0x30]
.L_e051bea4:
    movz x16, #58016
    movk x16, #57450, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
.L_e051bea8:
    ldp x29, x30, [sp], #0x40
.L_e051beac:
    ret 
.size sqr_gui_start, .-sqr_gui_start
.global sqr_region_create
.type sqr_region_create, %function
sqr_region_create:
.L_e0b938f0:
    cbz x4, .L_e0b93960
.L_e0b938f4:
    stp x29, x30, [sp, #-0x50]!
.L_e0b938f8:
    cmn w2, w0
.L_e0b938fc:
    mov x7, #3
.L_e0b93900:
    mov x29, sp
.L_e0b93904:
    stp x19, x20, [sp, #0x10]
.L_e0b93908:
    mov w19, w2
.L_e0b9390c:
    stp x21, x22, [sp, #0x20]
.L_e0b93910:
    mov w22, w0
.L_e0b93914:
    b.mi .L_e0b9394c
.L_e0b93918:
    str x25, [sp, #0x40]
.L_e0b9391c:
    mov w20, w3
.L_e0b93920:
    mov w25, w1
.L_e0b93924:
    cmn w3, w1
.L_e0b93928:
    b.mi .L_e0b93948
.L_e0b9392c:
    cmp w2, #0
.L_e0b93930:
    stp x23, x24, [sp, #0x30]
.L_e0b93934:
    ccmp w3, #0, #4, ne
.L_e0b93938:
    mov w23, w6
.L_e0b9393c:
    ccmp w6, #5, #2, ne
.L_e0b93940:
    b.ls .L_e0b9396c
.L_e0b93944:
    ldp x23, x24, [sp, #0x30]
.L_e0b93948:
    ldr x25, [sp, #0x40]
.L_e0b9394c:
    mov x0, x7
.L_e0b93950:
    ldp x19, x20, [sp, #0x10]
.L_e0b93954:
    ldp x21, x22, [sp, #0x20]
.L_e0b93958:
    ldp x29, x30, [sp], #0x50
.L_e0b9395c:
    ret 
.L_e0b93960:
    mov x7, #3
.L_e0b93964:
    mov x0, x7
.L_e0b93968:
    ret 
.L_e0b9396c:
    mov x21, x4
.L_e0b93970:
    mov x24, x5
.L_e0b93974:
    mov x0, #0x50
.L_e0b93978:
    movz x16, #1568
    movk x16, #57528, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
    cbnz x0, .L_region_allocated
    mov x7, #3
    b .L_e0b93944
.L_region_allocated:
.L_e0b9397c:
    movz x2, #24576
    movk x2, #58063, lsl #16
    movk x2, #0, lsl #32
    movk x2, #0, lsl #48
.L_e0b93980:
    add x2, x2, #0x9e8
.L_e0b93984:
    mov x7, x0
.L_e0b93988:
    stp x2, xzr, [x0]
.L_e0b9398c:
    stp wzr, w22, [x0, #0x10]
.L_e0b93990:
    stp w25, w19, [x0, #0x18]
.L_e0b93994:
    str w20, [x0, #0x20]
.L_e0b93998:
    stp x21, x24, [x0, #0x28]
.L_e0b9399c:
    str w23, [x0, #0x38]
.L_e0b939a0:
    movz x16, #12016
    movk x16, #57529, lsl #16
    movk x16, #0, lsl #32
    movk x16, #0, lsl #48
    blr x16
.L_e0b939a4:
    mov x0, x7
.L_e0b939a8:
    ldp x19, x20, [sp, #0x10]
.L_e0b939ac:
    ldp x21, x22, [sp, #0x20]
.L_e0b939b0:
    ldp x23, x24, [sp, #0x30]
.L_e0b939b4:
    ldr x25, [sp, #0x40]
.L_e0b939b8:
    ldp x29, x30, [sp], #0x50
.L_e0b939bc:
    ret 
.size sqr_region_create, .-sqr_region_create
