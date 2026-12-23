.section .text.size_list,"ax"
.global og_size_list_wrapper
.type og_size_list_wrapper,%function
og_size_list_wrapper:
 sub sp,sp,#192
 stp x0,x1,[sp]
 stp x2,x3,[sp,#16]
 stp x4,x5,[sp,#32]
 stp x6,x7,[sp,#48]
 stp x8,x9,[sp,#64]
 stp x10,x11,[sp,#80]
 stp x12,x13,[sp,#96]
 stp x14,x15,[sp,#112]
 stp x16,x17,[sp,#128]
 stp x18,x30,[sp,#144]
 mrs x9,nzcv
 str x9,[sp,#160]
 mov x0,x23
 mov w1,w20
 add x2,sp,#176
 bl og_size_prepare_list
 ldp x23,x20,[sp,#176]
 ldr x9,[sp,#160]
 msr nzcv,x9
 ldp x0,x1,[sp]
 ldp x2,x3,[sp,#16]
 ldp x4,x5,[sp,#32]
 ldp x6,x7,[sp,#48]
 ldp x8,x9,[sp,#64]
 ldp x10,x11,[sp,#80]
 ldp x12,x13,[sp,#96]
 ldp x14,x15,[sp,#112]
 ldp x16,x17,[sp,#128]
 ldp x18,x30,[sp,#144]
 add sp,sp,#192
 add x21,x19,#8
 mov x1,x23
 mov x0,x21
 mov w2,#0
 ldr x16,copy_continue
 br x16
.align 3
copy_continue: .quad 0xe091ab60
.size og_size_list_wrapper,.-og_size_list_wrapper

.section .text.size_commit,"ax"
.global og_size_commit_wrapper
.type og_size_commit_wrapper,%function
og_size_commit_wrapper:
 stp x29,x30,[sp,#-16]!
 mov w0,w19
 bl og_size_primary_commit_admit
 cbz w0,commit_reject
 ldp x29,x30,[sp],#16
 mov w0,w19
 ldr x16,native_set_size
 blr x16
 mov w0,#0xd077
 cmp w20,w0
 ldr x16,commit_continue
 br x16
commit_reject:
 ldp x29,x30,[sp],#16
 ldr x16,commit_leave
 br x16
.align 3
native_set_size: .quad 0xe0b337c0
commit_continue: .quad 0xe091beb0
commit_leave: .quad 0xe091be84
.size og_size_commit_wrapper,.-og_size_commit_wrapper

.section .text.format_submit,"ax"
.global ogboot_format_submit_wrapper
.type ogboot_format_submit_wrapper,%function
ogboot_format_submit_wrapper:
 stp w2,w4,[sp,#0x48]
 stp x29,x30,[sp,#-16]!
 bl ogboot_format_submit
 ldp x29,x30,[sp],#16
 mov w6,w21
 mov w5,w20
 ldr x16,format_continue
 br x16
.align 3
format_continue: .quad 0xe0b30ca0
.size ogboot_format_submit_wrapper,.-ogboot_format_submit_wrapper
