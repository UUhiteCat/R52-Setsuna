.arch armv8-a+simd
.section .text.entries,"ax"
.global s16_guard_prepare_entry
.type s16_guard_prepare_entry,%function
s16_guard_prepare_entry:
 mov x17,#1
 b s16_guard_common
.size s16_guard_prepare_entry,.-s16_guard_prepare_entry
.global s16_guard_reset_entry
.type s16_guard_reset_entry,%function
s16_guard_reset_entry:
 mov x17,#2
 b s16_guard_common
.size s16_guard_reset_entry,.-s16_guard_reset_entry

/* Gateway already saved original x16/x17 in a 16-byte frame.
 * Full private frame: GPR 000..0f0, Q 100..2ff, NZCV/FPCR/FPSR 300..317,
 * entry tag 318. Original entry SP = current SP + 0x330.
 */
.type s16_guard_common,%function
s16_guard_common:
 sub sp,sp,#0x320
 stp x0,x1,[sp,#0x000]
 stp x2,x3,[sp,#0x010]
 stp x4,x5,[sp,#0x020]
 stp x6,x7,[sp,#0x030]
 stp x8,x9,[sp,#0x040]
 stp x10,x11,[sp,#0x050]
 stp x12,x13,[sp,#0x060]
 stp x14,x15,[sp,#0x070]
 stp x18,x19,[sp,#0x090]
 stp x20,x21,[sp,#0x0a0]
 stp x22,x23,[sp,#0x0b0]
 stp x24,x25,[sp,#0x0c0]
 stp x26,x27,[sp,#0x0d0]
 stp x28,x29,[sp,#0x0e0]
 str x30,[sp,#0x0f0]
 str x17,[sp,#0x318]
 add x16,sp,#0x320
 ldp x16,x17,[x16]
 stp x16,x17,[sp,#0x080]
 stp q0,q1,[sp,#0x100]
 stp q2,q3,[sp,#0x120]
 stp q4,q5,[sp,#0x140]
 stp q6,q7,[sp,#0x160]
 stp q8,q9,[sp,#0x180]
 stp q10,q11,[sp,#0x1a0]
 stp q12,q13,[sp,#0x1c0]
 stp q14,q15,[sp,#0x1e0]
 stp q16,q17,[sp,#0x200]
 stp q18,q19,[sp,#0x220]
 stp q20,q21,[sp,#0x240]
 stp q22,q23,[sp,#0x260]
 stp q24,q25,[sp,#0x280]
 stp q26,q27,[sp,#0x2a0]
 stp q28,q29,[sp,#0x2c0]
 stp q30,q31,[sp,#0x2e0]
 mrs x16,nzcv
 str x16,[sp,#0x300]
 mrs x16,fpcr
 str x16,[sp,#0x308]
 mrs x16,fpsr
 str x16,[sp,#0x310]
 ldr x0,[sp]
 ldr x1,[sp,#0x318]
 add x2,sp,#0x330
 ldr x3,[sp,#0x0f0]
 ldr x4,[sp,#0x300]
 bl s16_request_guard
.global s16_guard_after_helper
s16_guard_after_helper:
 ldr x16,[sp,#0x318]
 cmp x16,#1
 b.eq s16_guard_restore_prepare
 b s16_guard_restore_reset
.size s16_guard_common,.-s16_guard_common

.macro restore_complete
 ldp q0,q1,[sp,#0x100]
 ldp q2,q3,[sp,#0x120]
 ldp q4,q5,[sp,#0x140]
 ldp q6,q7,[sp,#0x160]
 ldp q8,q9,[sp,#0x180]
 ldp q10,q11,[sp,#0x1a0]
 ldp q12,q13,[sp,#0x1c0]
 ldp q14,q15,[sp,#0x1e0]
 ldp q16,q17,[sp,#0x200]
 ldp q18,q19,[sp,#0x220]
 ldp q20,q21,[sp,#0x240]
 ldp q22,q23,[sp,#0x260]
 ldp q24,q25,[sp,#0x280]
 ldp q26,q27,[sp,#0x2a0]
 ldp q28,q29,[sp,#0x2c0]
 ldp q30,q31,[sp,#0x2e0]
 ldr x16,[sp,#0x300]
 msr nzcv,x16
 ldr x16,[sp,#0x308]
 msr fpcr,x16
 ldr x16,[sp,#0x310]
 msr fpsr,x16
 ldp x0,x1,[sp,#0x000]
 ldp x2,x3,[sp,#0x010]
 ldp x4,x5,[sp,#0x020]
 ldp x6,x7,[sp,#0x030]
 ldp x8,x9,[sp,#0x040]
 ldp x10,x11,[sp,#0x050]
 ldp x12,x13,[sp,#0x060]
 ldp x14,x15,[sp,#0x070]
 ldp x16,x17,[sp,#0x080]
 ldp x18,x19,[sp,#0x090]
 ldp x20,x21,[sp,#0x0a0]
 ldp x22,x23,[sp,#0x0b0]
 ldp x24,x25,[sp,#0x0c0]
 ldp x26,x27,[sp,#0x0d0]
 ldp x28,x29,[sp,#0x0e0]
 ldr x30,[sp,#0x0f0]
 add sp,sp,#0x320
 ldp x16,x17,[sp],#0x10
.endm

s16_guard_restore_prepare:
 restore_complete
.global s16_guard_before_native_prepare
s16_guard_before_native_prepare:
 /* Original E0DBB7AC..E0DBB7C0, all six instructions. */
 stp x29,x30,[sp,#-0xc0]!
 mov x29,sp
 stp x19,x20,[sp,#0x10]
 str x21,[sp,#0x20]
 str x0,[sp,#0x38]
 mov w0,#0xa
 /* IP0 is an ordinary scalar call scratch at the native continuation. */
 movz x16,#0xb7c4
 movk x16,#0xe0db,lsl#16
 br x16

s16_guard_restore_reset:
 restore_complete
.global s16_guard_before_native_reset
s16_guard_before_native_reset:
 /* Original E0DBC1E8..E0DBC1F8, first five instructions. */
 stp x29,x30,[sp,#-0x50]!
 mov x29,sp
 stp x19,x20,[sp,#0x10]
 str x21,[sp,#0x20]
 str x0,[sp,#0x38]
 /* Relocate original BL E0D97074 without relocating its native LR.
  * The real function sees LR=E0DBC200 and returns straight to original ROM.
  * Its assertions, its stack frame and all native side effects stay native.
  */
 movz x30,#0xc200
 movk x30,#0xe0db,lsl#16
 movz x16,#0x7074
 movk x16,#0xe0d9,lsl#16
 br x16

.global s16_guard_fail_stop
.type s16_guard_fail_stop,%function
s16_guard_fail_stop:
 dmb sy
.global s16_guard_stop_loop
s16_guard_stop_loop:
 yield
 b s16_guard_stop_loop
.size s16_guard_fail_stop,.-s16_guard_fail_stop
