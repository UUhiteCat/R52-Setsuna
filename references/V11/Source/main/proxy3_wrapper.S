.text
.align 2
.global proxy3_entry_regular
.type proxy3_entry_regular,%function
proxy3_entry_regular:
 ldp x16,x17,[sp],#16
 bl proxy3_guard_regular
 add x1,sp,#0x38
 mov x2,#0x18
 mov x0,#0x11c4
 add x0,x22,x0
 ldr x30,native_memcpy
 blr x30
.size proxy3_entry_regular,.-proxy3_entry_regular
.type proxy3_finish_regular,%function
proxy3_finish_regular:
 mov x3,#0x11f4
 stp x16,x17,[sp,#-16]!
 movz x30,#0xc090
 movk x30,#0xe0c8,lsl #16
 ldr x16,landing_regular
 br x16
.size proxy3_finish_regular,.-proxy3_finish_regular
.global proxy3_entry_cached
.type proxy3_entry_cached,%function
proxy3_entry_cached:
 ldp x16,x17,[sp],#16
 bl proxy3_guard_cached
 add x1,sp,#0x48
 mov x2,#0x18
 mov x0,#0x11c4
 add x0,x22,x0
 ldr x30,native_memcpy
 blr x30
.size proxy3_entry_cached,.-proxy3_entry_cached
.type proxy3_finish_cached,%function
proxy3_finish_cached:
 mov x3,#0x11f4
 stp x16,x17,[sp,#-16]!
 movz x30,#0xc18c
 movk x30,#0xe0c8,lsl #16
 ldr x16,landing_cached
 br x16
.size proxy3_finish_cached,.-proxy3_finish_cached
.align 3
native_memcpy: .quad 0xe1485be0
landing_regular: .quad 0xe0c8c08c
landing_cached: .quad 0xe0c8c188

.macro GUARD name,offset,aspect
.global \name
.type \name,%function
\name:
 sub sp,sp,#0x110
 stp x0,x1,[sp,#0x00]
 stp x2,x3,[sp,#0x10]
 stp x4,x5,[sp,#0x20]
 stp x6,x7,[sp,#0x30]
 stp x8,x9,[sp,#0x40]
 stp x10,x11,[sp,#0x50]
 stp x12,x13,[sp,#0x60]
 stp x14,x15,[sp,#0x70]
 stp x16,x17,[sp,#0x80]
 stp x18,x19,[sp,#0x90]
 stp x20,x21,[sp,#0xa0]
 stp x22,x23,[sp,#0xb0]
 stp x24,x25,[sp,#0xc0]
 stp x26,x27,[sp,#0xd0]
 stp x28,x29,[sp,#0xe0]
 str x30,[sp,#0xf0]
 mrs x9,nzcv
 str x9,[sp,#0xf8]
 add x2,sp,#0x110
 add x0,x2,#\offset
 mov w1,\aspect
 mov w3,#\offset
 bl proxy3_prepare
 ldr x9,[sp,#0xf8]
 msr nzcv,x9
 ldp x0,x1,[sp,#0x00]
 ldp x2,x3,[sp,#0x10]
 ldp x4,x5,[sp,#0x20]
 ldp x6,x7,[sp,#0x30]
 ldp x8,x9,[sp,#0x40]
 ldp x10,x11,[sp,#0x50]
 ldp x12,x13,[sp,#0x60]
 ldp x14,x15,[sp,#0x70]
 ldp x16,x17,[sp,#0x80]
 ldp x18,x19,[sp,#0x90]
 ldp x20,x21,[sp,#0xa0]
 ldp x22,x23,[sp,#0xb0]
 ldp x24,x25,[sp,#0xc0]
 ldp x26,x27,[sp,#0xd0]
 ldp x28,x29,[sp,#0xe0]
 ldr x30,[sp,#0xf0]
 add sp,sp,#0x110
 ret
.size \name,.-\name
.endm
GUARD proxy3_guard_regular,0x38,w20
GUARD proxy3_guard_cached,0x48,w19

/* Position-independent24-byte templates for the two ROM shadow sites.
 * Their only PC-relative instruction is B+4 at the common landing slot. */
.section .rodata.proxy3.patches,"a"
.align 2
.global proxy3_patch_regular
.type proxy3_patch_regular,%object
proxy3_patch_regular:
 stp x16,x17,[sp,#-16]!
 movz x16,#:abs_g0_nc:proxy3_entry_regular
 movk x16,#:abs_g1_nc:proxy3_entry_regular
 br x16
 ldp x16,x17,[sp],#16
 .inst 0x14000001
.size proxy3_patch_regular,.-proxy3_patch_regular
.global proxy3_patch_cached
.type proxy3_patch_cached,%object
proxy3_patch_cached:
 stp x16,x17,[sp,#-16]!
 movz x16,#:abs_g0_nc:proxy3_entry_cached
 movk x16,#:abs_g1_nc:proxy3_entry_cached
 br x16
 ldp x16,x17,[sp],#16
 .inst 0x14000001
.size proxy3_patch_cached,.-proxy3_patch_cached
