.section .entry,"ax"
.global combined_main_entry
.type combined_main_entry,%function
combined_main_entry:
 stp x29,x30,[sp,#-80]!
 mov x29,sp
 bl v6_initial_task
 stp x0,x1,[sp,#16]
 stp x2,x3,[sp,#32]
 stp x4,x5,[sp,#48]
 stp x6,x7,[sp,#64]
 bl combined_main_install
 cbnz w0,1f
 bl combined_boot_assert
1:
 bl playback_port_install
 cbnz w0,2f
 bl combined_boot_assert
2:
 bl lowres_install
 cbnz w0,3f
 bl combined_boot_assert
3:
 ldp x0,x1,[sp,#16]
 ldp x2,x3,[sp,#32]
 ldp x4,x5,[sp,#48]
 ldp x6,x7,[sp,#64]
 ldp x29,x30,[sp],#80
 ret
