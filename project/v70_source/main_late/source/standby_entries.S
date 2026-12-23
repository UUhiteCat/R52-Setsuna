.section .lowres.text,"ax"
.align 2
.macro SAVE
 ldp x16,x17,[sp],#16
 sub sp,sp,#0xb0
 stp x0,x1,[sp]
 stp x2,x3,[sp,#0x10]
 stp x4,x5,[sp,#0x20]
 stp x6,x7,[sp,#0x30]
 stp x8,x9,[sp,#0x40]
 stp x10,x11,[sp,#0x50]
 stp x12,x13,[sp,#0x60]
 stp x14,x15,[sp,#0x70]
 stp x16,x17,[sp,#0x80]
 stp x18,x30,[sp,#0x90]
 mrs x9,nzcv
 str x9,[sp,#0xa0]
.endm
.macro RESTORE
 ldr x9,[sp,#0xa0]
 msr nzcv,x9
 ldp x0,x1,[sp]
 ldp x2,x3,[sp,#0x10]
 ldp x4,x5,[sp,#0x20]
 ldp x6,x7,[sp,#0x30]
 ldp x8,x9,[sp,#0x40]
 ldp x10,x11,[sp,#0x50]
 ldp x12,x13,[sp,#0x60]
 ldp x14,x15,[sp,#0x70]
 ldp x16,x17,[sp,#0x80]
 ldp x18,x30,[sp,#0x90]
 add sp,sp,#0xb0
.endm
.global standby_shape_entry
.type standby_shape_entry,%function
standby_shape_entry:
 SAVE
 mov x0,x1
 bl standby_choose_shape
 str x0,[sp,#8]
 RESTORE
 mov x0,#0x100000000
 str x0,[sp,#0x50]
 mov x7,#0x4c
 mov x6,#0x4f
 ldr x16,=0xe15195a8
 br x16
.size standby_shape_entry,.-standby_shape_entry
.global standby_windows_entry
.type standby_windows_entry,%function
standby_windows_entry:
 SAVE
 bl standby_choose_windows
 str x0,[sp]
 RESTORE
 add x2,x0,#0xe8
 add x1,sp,#0x40
 add x5,x0,#0x78
 add x17,x0,#0x120
 ldr x16,=0xe15193bc
 br x16
.size standby_windows_entry,.-standby_windows_entry
.ltorg
