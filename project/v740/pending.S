// FW132. Enter only from the rejected preview-rate branch of the CP check.
// x0 = current movie owner, x1 = sampler key, x3 = private source,
// w13 = EIS, x15 = source epoch, x16 = current video context.
// No context or key stores. A matching window returns to the existing gate.
.section .pending,"ax"
.global pending
pending:
    cmp w9,#2
    b.ne reject
    cbnz w13,reject
    mov w10,#0xfc98
    movk w10,#0x40,lsl #16
    cmp x30,x10
    b.ne reject
    ldr x9,[sp,#0xb8]
    mov w10,#0x62b8
    movk w10,#0xe0c4,lsl #16
    cmp x9,x10
    b.ne reject
    ldr w9,[sp,#0xd0]
    cbnz w9,reject
    ldr x9,[sp,#0xf8]
    mov w10,#0x8edc
    movk w10,#0xe0c4,lsl #16
    cmp x9,x10
    b.ne reject
    ldr x9,[sp,#0x100]
    add x10,x0,#0x258
    cmp x9,x10
    b.ne reject
    mov w10,#0xabdc
    movk w10,#0x27,lsl #16
    ldr w9,[x10]
    cmp w9,#1
    b.ne reject
    ldr w9,[x10,#8]
    cmp w9,#1
    b.ne reject
    mov w10,#0x50
    movk w10,#0x28,lsl #16
    ldr w9,[x10]
    tbz w9,#1,reject
    ldr x9,[x0,#0x2e0]
    cmp x9,#1
    b.ne reject
    ldr w9,[x0,#0x154]
    cmp w9,#64
    b.ne reject
    ldr w9,[x0,#0x3a0]
    cmp w9,#1
    b.ne reject
    b verify_key

.section .check,"ax"
.global verify_key
verify_key:
    mov w10,#0xb450
    movk w10,#0x2d,lsl #16
    ldr w9,[x10,#8]
    cmp w9,#2
    b.ne reject
    ldr x10,[x10]
    cbz x10,reject
    add x10,x10,#408
    cmp x10,x16
    b.ne reject
    ldr w9,[x16,#0x64]
    cmp w9,#64
    b.ne reject
    ldr w9,[x16,#0x28]
    cbnz w9,reject
    ldr w9,[x16,#0x20]
    cbnz w9,reject
    ldr w9,[x16,#0x60]
    mov w10,#6000
    cmp w9,w10
    b.ne reject
    // Compare all 13 words to the native UHD 59.94 Log row on this FW.
    mov w10,#0xde14
    movk w10,#0xe183,lsl #16
    mov w9,#0
1:  ldr w11,[x1,x9]
    ldr w12,[x10,x9]
    cmp w11,w12
    b.ne reject
    add w9,w9,#4
    cmp w9,#52
    b.ne 1b
    // Existing matcher reads the current Movie68, not the saved template.
    stp x0,x1,[sp,#-32]!
    stp x13,x30,[sp,#16]
    add x0,x0,#0x258
    mov w1,#0x3f
    bl format
    mov w9,w0
    ldp x13,x30,[sp,#16]
    ldp x0,x1,[sp],#32
    cbz w9,reject
    b accepted
