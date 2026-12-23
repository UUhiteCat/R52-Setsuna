.section .og.crop.entry,"ax"
.align 2
.global tm_entry
.type tm_entry,%function
tm_entry:
 /* The ROM callsite stub saved exactly these IP registers before jumping. */
 ldp x16,x17,[sp],#16
 bl tm_guard_prepare
 /* Native callee receives the ORIGINAL caller SP and every x0..x29 input.
  * Only LR points to our post-call landing, as a normal BL would require. */
 ldr x30,native_callee
 blr x30
.size tm_entry,.-tm_entry

.type tm_finish,%function
tm_finish:
 bl tm_guard_after
 /* These five original MOV instructions follow E1513AF8 and were displaced.
  * They do not change NZCV. The original callee result reached this point. */
 mov w4,#0
 mov x3,#0
 mov x2,#0
 mov x1,#0
 mov x0,#0
 stp x16,x17,[sp,#-16]!
 movz x30,#0x3afc
 movk x30,#0xe151,lsl #16
 ldr x16,callsite_landing
 br x16
.size tm_finish,.-tm_finish
.align 3
native_callee: .quad 0xe155f570
callsite_landing: .quad 0xe1513b08

.global tm_guard_prepare
.type tm_guard_prepare,%function
tm_guard_prepare:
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
 add x4,sp,#0x110
 bl fullheight_tm_prepare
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
.size tm_guard_prepare,.-tm_guard_prepare

.global tm_guard_after
.type tm_guard_after,%function
tm_guard_after:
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
 bl fullheight_tm_after_native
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
.size tm_guard_after,.-tm_guard_after


/* A bounded24-byte RAM shadow-page patch, NOT installed by this prototype. */
.section .og.callsite,"ax"
.align 2
.global tm_patch_callsite
.type tm_patch_callsite,%function
tm_patch_callsite:
 stp x16,x17,[sp,#-16]!
 movz x16, #:abs_g0_nc:tm_entry
 movk x16, #:abs_g1_nc:tm_entry
 br x16
 ldp x16,x17,[sp],#16
 .inst 0x14000001 /* B +4: landing branch at E1513B0C -> E1513B10 */
.size tm_patch_callsite,.-tm_patch_callsite

.text
.align 2
.global tm_length_entry0
.type tm_length_entry0,%function
tm_length_entry0:
 ldp x16,x17,[sp],#16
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
 mov w1,#0
 bl fullheight_tm_length
 cbz w0,.Lmiss0
 str x0,[sp,#0]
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
.Lmiss0:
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
 mov w0,w0
 mov x2,#12
 movz x1,#0x7400
 movk x1,#0xe16f,lsl #16
 stp x29,x30,[sp,#-0x30]!
 sub x1,x1,#0xc8
 stp x16,x17,[sp,#-16]!
 ldr x16,.Llanding0
 br x16
.align 3
.Llanding0: .quad 0xe0631390
.size tm_length_entry0,.-tm_length_entry0

.section .rodata.tm.lengthpatch,"a"
.align 2
.global tm_patch_length0
.type tm_patch_length0,%object
tm_patch_length0:
 stp x16,x17,[sp,#-16]!
 movz x16,#:abs_g0_nc:tm_length_entry0
 movk x16,#:abs_g1_nc:tm_length_entry0
 br x16
 ldp x16,x17,[sp],#16
 .inst 0x14000001
.size tm_patch_length0,.-tm_patch_length0

.text
.align 2
.global tm_length_entry1
.type tm_length_entry1,%function
tm_length_entry1:
 ldp x16,x17,[sp],#16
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
 mov w1,#1
 bl fullheight_tm_length
 cbz w0,.Lmiss1
 str x0,[sp,#0]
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
.Lmiss1:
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
 mov w0,w0
 mov x2,#12
 movz x1,#0x7400
 movk x1,#0xe16f,lsl #16
 stp x29,x30,[sp,#-0x30]!
 add x1,x1,#0x100
 stp x16,x17,[sp,#-16]!
 ldr x16,.Llanding1
 br x16
.align 3
.Llanding1: .quad 0xe0631450
.size tm_length_entry1,.-tm_length_entry1

.section .rodata.tm.lengthpatch,"a"
.align 2
.global tm_patch_length1
.type tm_patch_length1,%object
tm_patch_length1:
 stp x16,x17,[sp,#-16]!
 movz x16,#:abs_g0_nc:tm_length_entry1
 movk x16,#:abs_g1_nc:tm_length_entry1
 br x16
 ldp x16,x17,[sp],#16
 .inst 0x14000001
.size tm_patch_length1,.-tm_patch_length1

.text
.align 2
.global tm_length_entry2
.type tm_length_entry2,%function
tm_length_entry2:
 ldp x16,x17,[sp],#16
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
 mov w1,#2
 bl fullheight_tm_length
 cbz w0,.Lmiss2
 str x0,[sp,#0]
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
.Lmiss2:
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
 mov w0,w0
 mov x2,#12
 movz x1,#0x7400
 movk x1,#0xe16f,lsl #16
 stp x29,x30,[sp,#-0x30]!
 add x1,x1,#0x2c8
 stp x16,x17,[sp,#-16]!
 ldr x16,.Llanding2
 br x16
.align 3
.Llanding2: .quad 0xe0631510
.size tm_length_entry2,.-tm_length_entry2

.section .rodata.tm.lengthpatch,"a"
.align 2
.global tm_patch_length2
.type tm_patch_length2,%object
tm_patch_length2:
 stp x16,x17,[sp,#-16]!
 movz x16,#:abs_g0_nc:tm_length_entry2
 movk x16,#:abs_g1_nc:tm_length_entry2
 br x16
 ldp x16,x17,[sp],#16
 .inst 0x14000001
.size tm_patch_length2,.-tm_patch_length2
