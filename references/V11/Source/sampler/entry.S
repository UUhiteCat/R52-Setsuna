.arch armv8-a+simd
.include "layout.inc"
.include "save_restore.inc"
.section .sampler.entry,"ax"
.balign 16
.global sampler_entry,sampler_native_entry,sampler_native_returned
.type sampler_entry,%function
sampler_entry:
    ldp x16,x17,[sp],#16
    sub sp,sp,#0x340
    str x0,[sp,#0x320]
    str x30,[sp,#0x328]
    bl sampler_native_entry
sampler_native_returned:
    /* No postprocessor is reached until the original sampler returns. The
     * verified native function is a leaf with no SP-relative instructions. */
    sampler_save_state
    ldr x0,[sp,#0x320]
    ldr w1,[sp]
    ldr x2,[sp,#0x328]
    bl sampler_after_native
    sampler_restore_state
    ldr x30,[sp,#0x328]
    add sp,sp,#0x340
    ret
.size sampler_entry,.-sampler_entry

.balign 16
.type sampler_native_entry,%function
sampler_native_entry:
    /* Exact overwritten24B, with the original ADRP result supplied literally.
     * Continue through the original table scan, stores and RET. */
    ldr x1,.Ltable_page
    add x6,x1,#0x338
    ldr w4,[x0]
    mov x5,x0
    mov x2,x6
    mov w3,#0
    stp x16,x17,[sp,#-16]!
    ldr x16,.Lnative_bridge
    br x16
.balign 8
.Ltable_page: .quad 0xe183b000
.Lnative_bridge: .quad SAMPLER_NATIVE_BRIDGE
.size sampler_native_entry,.-sampler_native_entry
