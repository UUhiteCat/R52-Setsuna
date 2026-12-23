// The existing menu apply callback has already installed the new Main ratio.
// Send its scalar over the native MVP control channel, independent of image jobs.
.text
.global apply_and_publish
apply_and_publish:
    stp x29, x30, [sp,#-48]!
    bl mark_applied
    str x0, [sp,#32]
    mov w8, #10
    mov w9, #12
    stp w8, w9, [sp,#16]
    adrp x8, lens
    ldr w8, [x8,:lo12:lens]
    str w8, [sp,#24]
    mov w0, #0x1034
    movk w0, #0x1161, lsl #16
    add x1, sp, #16
    mov w2, #12
    ldr x3, completion
    mov x4, #0
    mov x5, #0
    ldr x16, native_send
    blr x16
    ldr x0, [sp,#32]
    ldp x29, x30, [sp],#48
    ret
.balign 8
native_send: .quad 0xe1435750
completion: .quad 0xe1005f50
