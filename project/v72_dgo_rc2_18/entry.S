/* RC2.18. The two short branches are inside the existing private Main
 * module. At the EVF site x16 is scratch both before and after the call.
 * All original live inputs and flags are restored at E0E57A00. */
.section .handoff,"ax"
.global evf_repeat
evf_repeat:
    ldr w0, [x1, #0x14]
    cbnz w0, .Lresume
    mov w0, #1
    ldr w16, [x20, #0xe8]
    eor w16, w16, #2
    cbnz w16, .Lstore
    ldr w16, [x1, #0x84]
    eor w16, w16, #1
    cbnz w16, .Lstore
    /* Save the original post-GetIMG context only for a pending repeat. */
    stp x1, x30, [sp, #-144]!
    stp x2, x3, [sp, #16]
    stp x4, x5, [sp, #32]
    stp x6, x7, [sp, #48]
    stp x8, x9, [sp, #64]
    stp x10, x11, [sp, #80]
    stp x12, x13, [sp, #96]
    stp x14, x15, [sp, #112]
    mrs x16, nzcv
    stp x16, x17, [sp, #128]
    mov x0, x19
    bl preserve_request
    ldp x16, x17, [sp, #128]
    msr nzcv, x16
    ldp x14, x15, [sp, #112]
    ldp x12, x13, [sp, #96]
    ldp x10, x11, [sp, #80]
    ldp x8, x9, [sp, #64]
    ldp x6, x7, [sp, #48]
    ldp x4, x5, [sp, #32]
    ldp x2, x3, [sp, #16]
    ldp x1, x30, [sp], #144
    mov w16, w0
    mov w0, #1
    cbnz w16, .Lresume
.Lstore:
    str w0, [x20, #0xe8]
.Lresume:
    movz x16, #0x7a00
    movk x16, #0xe0e5, lsl #16
    br x16

/* Original first-release code has saved LR. Keep native pressure handling,
 * battery check, ShootBlock, shutter-up cancellation and existing slot 12. */
.global first_ready
first_ready:
    cbnz w8, .Lpressure
    bl first_needs_ae
    cbnz w0, .Ldefer
    b first_continue
.Ldefer:
    b first_register
.Lpressure:
    b first_pressure
.global retry_ready
retry_ready:
    bl room_again
    cbz w0, .Lcheck
    sub x0, x20, x19
    bl ae_retry
    tbnz w0, #31, .Lexpired
.Lcheck:
    b retry_continue
.Lexpired:
    b retry_timeout
