.section .lowres.text,"ax"
.align 2
.global lowres_entry_regular
.type lowres_entry_regular,%function
lowres_entry_regular:
 ldr x16,=0x22d3d4
 ldr w16,[x16]
 sub w16,w16,#64
 cbnz w16,lowres_pass_regular
 ldp x16,x17,[sp],#16
 bl lowres_guard_regular
 add x1,sp,#0x38
 mov x2,#0x18
 mov x0,#0x11c4
 add x0,x22,x0
 ldr x30,native_memcpy
 blr x30
.size lowres_entry_regular,.-lowres_entry_regular
.type lowres_finish_regular,%function
lowres_finish_regular:
 mov x3,#0x11f4
 stp x16,x17,[sp,#-16]!
 movz x30,#0xc090
 movk x30,#0xe0c8,lsl #16
 ldr x16,landing_regular
 br x16
.size lowres_finish_regular,.-lowres_finish_regular
.global lowres_entry_cached
.type lowres_entry_cached,%function
lowres_entry_cached:
 ldr x16,=0x22d3d4
 ldr w16,[x16]
 sub w16,w16,#64
 cbnz w16,lowres_pass_cached
 ldp x16,x17,[sp],#16
 bl lowres_guard_cached
 add x1,sp,#0x48
 mov x2,#0x18
 mov x0,#0x11c4
 add x0,x22,x0
 ldr x30,native_memcpy
 blr x30
.size lowres_entry_cached,.-lowres_entry_cached
.type lowres_finish_cached,%function
lowres_finish_cached:
 mov x3,#0x11f4
 stp x16,x17,[sp,#-16]!
 movz x30,#0xc18c
 movk x30,#0xe0c8,lsl #16
 ldr x16,landing_cached
 br x16
.size lowres_finish_cached,.-lowres_finish_cached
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
 bl lowres_rect_prepare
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
GUARD lowres_guard_regular,0x38,w20
GUARD lowres_guard_cached,0x48,w19
GUARD lowres_guard_alternate,0x58,w20

.global lowres_entry_alternate
.type lowres_entry_alternate,%function
lowres_entry_alternate:
 ldp x16,x17,[sp],#16
 bl lowres_guard_alternate
 add x1,sp,#0x58
 mov x2,#0x18
 mov x0,#0x11c4
 add x0,x21,x0
 ldr x16,=0xe0c8c420
 br x16
.size lowres_entry_alternate,.-lowres_entry_alternate


lowres_pass_regular:
 adrp x16,lowres_old_view_entries
 add x16,x16,:lo12:lowres_old_view_entries
 ldr x16,[x16,#0]
 br x16

lowres_pass_cached:
 adrp x16,lowres_old_view_entries
 add x16,x16,:lo12:lowres_old_view_entries
 ldr x16,[x16,#8]
 br x16

.global lowres_getter_entry
.type lowres_getter_entry,%function
lowres_getter_entry:
 ldp x16,x17,[sp],#16
 stp x29,x30,[sp,#-32]!
 mrs x9,nzcv
 str x9,[sp,#16]
 bl lowres_choose_record
 ldr x9,[sp,#16]
 msr nzcv,x9
 ldp x29,x30,[sp],#32
 ldr x22,[x0]
 ldp x1,x0,[x22]
 ldr x2,[x22,#0x10]
 stp x1,x2,[x19,#0x48]
 ldr x16,=0xe150f3f0
 br x16
.size lowres_getter_entry,.-lowres_getter_entry
.ltorg

.global lowres_stream_getter_entry
.type lowres_stream_getter_entry,%function
lowres_stream_getter_entry:
 ldp x16,x17,[sp],#16
 stp x29,x30,[sp,#-48]!
 stp x0,x1,[sp,#16]
 str x2,[sp,#32]
 bl lowres_stream_native
 ldp x1,x2,[sp,#16]
 ldr x3,[sp,#32]
 bl lowres_choose_stream
 ldp x29,x30,[sp],#48
 ret
lowres_stream_native:
 stp x29,x30,[sp,#-48]!
 cmp w2,#2
 mov x29,sp
 stp x19,x20,[sp,#16]
 b.eq lowres_stream_type2
 mov w19,w0
 ldr x16,=0xe1522a48
 br x16
lowres_stream_type2:
 ldr x16,=0xe1522ad4
 br x16
.ltorg
