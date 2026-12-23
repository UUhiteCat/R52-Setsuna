/* FW132 V7.0 HQ wrappers recovered from the accepted application.
 * Addresses and callable boundaries come from its HQ placement manifest.
 * No native function body is stored here. */
.equ HQ_ARMED_CAPTURE,       0x443404
.equ NATIVE_SCHED_RESUME,    0xe0e4a54c
.equ VIEW_LOOKUP_FIRST,      0xe1414ac0
.equ VIEW_LOOKUP_SECOND,     0xe1414b10
.equ HQ_COMPUTE_VIEW,       0x410000
.equ GENERIC_VIEW_RESUME,   0x41a000
.equ INLINE_VIEW_RESUME,    0x41a080
.equ NATIVE_STAGE_RESUME,   0xe123bcac

.macro LOAD_ADDR reg, target
    movz \reg, #(\target & 0xffff)
    movk \reg, #(\target >> 16), lsl #16
.endm

.section .hq_scheduler, "ax", %progbits
.global hq_size_scheduler
.type hq_size_scheduler, %function
hq_size_scheduler:
    LOAD_ADDR x16, HQ_ARMED_CAPTURE
    ldr w16, [x16]
    cmp w16, #55
    b.ne .Lscheduler_resume
    cmp w0, #55
    b.ne .Lscheduler_resume
    cmp w1, #1
    b.ne .Lscheduler_resume
    cmp w2, #5
    ccmp w2, #3, #4, ne
    b.ne .Lscheduler_resume
    movz w2, #10
.Lscheduler_resume:
    mov w3, w0
    cmp w1, #3
    and w2, w2, #0xff
    LOAD_ADDR x16, NATIVE_SCHED_RESUME
    br x16
.size hq_size_scheduler, . - hq_size_scheduler

/* x0 is the current lookup context; x1 is the output record or its enclosing
 * object. Perform the matching native continuation first. Publish the HQ
 * member only after native success, preserving the continuation's NZCV. */
.macro VIEW_WRAPPER symbol, continuation, member_base
.global \symbol
.type \symbol, %function
\symbol:
    sub sp, sp, #0x140
    stp x29, x30, [sp]
    mov x29, sp
    stp x19, x20, [sp, #0x10]
    stp x21, x22, [sp, #0x20]
    stp x23, x24, [sp, #0x30]
    stp x0, x1, [sp, #0x40]
    stp x2, x3, [sp, #0x50]
    stp x4, x5, [sp, #0x60]
    stp x6, x7, [sp, #0x70]
    stp x8, x9, [sp, #0x80]
    stp x10, x11, [sp, #0x90]
    stp x12, x13, [sp, #0xa0]
    stp x14, x15, [sp, #0xb0]
    stp x16, x17, [sp, #0xc0]
    str x18, [sp, #0xd0]
    mrs x9, nzcv
    str x9, [sp, #0xd8]
    mov x19, x0
    mov x20, x1
    mov x0, x19
    LOAD_ADDR x16, VIEW_LOOKUP_FIRST
    blr x16
    mov x21, x0
    mov x0, x19
    LOAD_ADDR x16, VIEW_LOOKUP_SECOND
    blr x16
    mov x1, x0
    mov x0, x21
    LOAD_ADDR x16, HQ_COMPUTE_VIEW
    blr x16
    mov x21, x0
    ldp x0, x1, [sp, #0x40]
    ldp x2, x3, [sp, #0x50]
    ldp x4, x5, [sp, #0x60]
    ldp x6, x7, [sp, #0x70]
    ldp x8, x9, [sp, #0x80]
    ldp x10, x11, [sp, #0x90]
    ldp x12, x13, [sp, #0xa0]
    ldp x14, x15, [sp, #0xb0]
    ldp x16, x17, [sp, #0xc0]
    ldr x18, [sp, #0xd0]
    ldr x23, [sp, #0xd8]
    msr nzcv, x23
    LOAD_ADDR x30, \continuation
    blr x30
    mov x22, x0
    mrs x23, nzcv
    cbnz x22, .Lreturn\@
    cbz x21, .Lreturn\@
.if \member_base
    add x24, x20, #\member_base
.else
    mov x24, x20
.endif
    ldr w0, [x24, #0x2c]
    cmp w0, #55
    b.ne .Lreturn\@
    str w21, [x24, #0x2c]
.Lreturn\@:
    mov x0, x22
    msr nzcv, x23
    ldp x19, x20, [sp, #0x10]
    ldp x21, x22, [sp, #0x20]
    ldp x23, x24, [sp, #0x30]
    ldp x29, x30, [sp]
    add sp, sp, #0x140
    ret
.size \symbol, . - \symbol
.endm

.section .hq_generic_view, "ax", %progbits
VIEW_WRAPPER hq_generic_view, GENERIC_VIEW_RESUME, 0

.section .hq_inline_view, "ax", %progbits
VIEW_WRAPPER hq_inline_view, INLINE_VIEW_RESUME, 0x74

/* Mid-function hook after the native stage status in w0 is known. Preserve
 * volatile registers and flags while notifying the HQ stage handler. */
.section .hq_stage_gateway, "ax", %progbits
.global hq_stage_gateway
.type hq_stage_gateway, %function
hq_stage_gateway:
    cbnz w0, .Lstage_resume
    sub sp, sp, #0xb0
    stp x0, x1, [sp]
    stp x2, x3, [sp, #0x10]
    stp x4, x5, [sp, #0x20]
    stp x6, x7, [sp, #0x30]
    stp x8, x9, [sp, #0x40]
    stp x10, x11, [sp, #0x50]
    stp x12, x13, [sp, #0x60]
    stp x14, x15, [sp, #0x70]
    stp x16, x17, [sp, #0x80]
    mrs x9, nzcv
    stp x18, x9, [sp, #0x90]
    str x30, [sp, #0xa0]
    ldr x0, [x19, #0x10]
    mov x1, x20
    bl hq_stage_complete
    ldr x30, [sp, #0xa0]
    ldp x18, x9, [sp, #0x90]
    msr nzcv, x9
    ldp x0, x1, [sp]
    ldp x2, x3, [sp, #0x10]
    ldp x4, x5, [sp, #0x20]
    ldp x6, x7, [sp, #0x30]
    ldp x8, x9, [sp, #0x40]
    ldp x10, x11, [sp, #0x50]
    ldp x12, x13, [sp, #0x60]
    ldp x14, x15, [sp, #0x70]
    ldp x16, x17, [sp, #0x80]
    add sp, sp, #0xb0
.Lstage_resume:
    ldr w0, [x19, #0xfa8]
    ldr x2, [x19, #0xd30]
    ldr x1, [x19, #0xd38]
    LOAD_ADDR x16, NATIVE_STAGE_RESUME
    br x16
.size hq_stage_gateway, . - hq_stage_gateway
.space 0x200 - (. - hq_stage_gateway)
