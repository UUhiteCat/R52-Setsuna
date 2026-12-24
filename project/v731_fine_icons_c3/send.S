// R5 Mark II 1.3.2. Only the accepted live FINE choice in confirmed_request.
// Preserve the original apply call, result and all nonvolatile registers.
// No per-frame work. The same UI channel and completion as the ratio sender.
.text
.global apply_and_send
apply_and_send:
    stp x29,x30,[sp,#-48]!
    bl mark_applied
    str x0,[sp,#32]
    cbz w0,done
    adr x8,applied
    ldar w9,[x8]
    cmp w9,w19
    b.ne done
    ldr w10,[x8,#4]
    cmp w10,w20
    b.ne done
    ldr w10,[x8,#8]
    cbz w10,done
    and w9,w9,#1
    movk w9,#0x4649,lsl #16
    mov w8,#10
    mov w10,#16
    stp w8,w10,[sp,#16]
    adr x8,lens
    ldr w8,[x8]
    stp w8,w9,[sp,#24]
    mov w0,#0x1034
    movk w0,#0x1161,lsl #16
    add x1,sp,#16
    mov w2,#16
    ldr x3,completion
    mov x4,#0
    mov x5,#0
    ldr x16,native_send
    blr x16
done:
    ldr x0,[sp,#32]
    ldp x29,x30,[sp],#48
    ret
.balign 8
native_send: .quad 0xe1435750
completion: .quad 0xe1005f50
