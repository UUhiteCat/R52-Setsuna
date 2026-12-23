.text
.global stamp_transfer_slot
stamp_transfer_slot:
    // x1 is the selected transport handle. x0 can describe a different
    // frame. Resolve the handle with the same converter as slot allocation.
    stp x1, x3, [sp,#-32]!
    stp x4, x30, [sp,#16]
    mov x0, x1
    ldr x16, =slot_cpu_address
    blr x16
    adrp x9, lens
    ldr w9, [x9,:lo12:lens]
    str w9, [x0,#0x4b8]
    ldp x4, x30, [sp,#16]
    ldp x1, x3, [sp],#32
    mov w7, #0
    ldr x16, =send_continue
    br x16
.ltorg
.section .sender,"ax",%progbits
    movz x16, #:abs_g0_nc:stamp_transfer_slot
    movk x16, #:abs_g1_nc:stamp_transfer_slot
    br x16
