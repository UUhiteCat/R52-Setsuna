.section .length_dispatch,"ax"
.align 2
.macro LENGTH_ENTRY index
.global lowres_length\index
.type lowres_length\index,%function
lowres_length\index:
 stp x19,x30,[sp,#-16]!
 mov w19,#\index
 b lowres_length_dispatch
.size lowres_length\index,.-lowres_length\index
.endm
LENGTH_ENTRY 0
LENGTH_ENTRY 1
LENGTH_ENTRY 2
LENGTH_ENTRY 3
LENGTH_ENTRY 4
LENGTH_ENTRY 5
LENGTH_ENTRY 6

.type lowres_length_dispatch,%function
lowres_length_dispatch:
 mov w0,w19
 ldr x1,[sp]
 mov x2,x20
 ldr x3,[sp,#8]
 bl lowres_try_length
 cbnz x0,lowres_length_overridden
 adrp x16,lowres_old_length_entries
 add x16,x16,:lo12:lowres_old_length_entries
 ldr x16,[x16,x19,lsl #3]
 ldr x17,=0x102460
 ldr w0,[x17]
 ldp x19,x30,[sp],#16
 br x16
lowres_length_overridden:
 ldp x19,x30,[sp],#16
 ret
.size lowres_length_dispatch,.-lowres_length_dispatch
.ltorg
