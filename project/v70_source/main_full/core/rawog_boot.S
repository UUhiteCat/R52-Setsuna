.section .entry,"ax"
.align 3
.global rawog_boot
.type rawog_boot,%function
rawog_boot:
 stp x29,x30,[sp,#-80]!
 mov x29,sp
 /* Original initializer receives the original x0..x7 exactly once. */
 ldr x16,original_initializer
 blr x16
 stp x0,x1,[sp,#16]
 stp x2,x3,[sp,#32]
 stp x4,x5,[sp,#48]
 stp x6,x7,[sp,#64]
 bl fullheight_boot
 /* Keep the original initializer result and all callee-save registers. */
 ldp x0,x1,[sp,#16]
 ldp x2,x3,[sp,#32]
 ldp x4,x5,[sp,#48]
 ldp x6,x7,[sp,#64]
 ldp x29,x30,[sp],#80
 ret
.align 3
original_initializer: .quad 0xe145a8b0
.size rawog_boot,.-rawog_boot
