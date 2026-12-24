// FW 1.3.2, frame colour input. x0 = Book, x20 = frame, x22 = LV.
// No stores, calls, stack frame or flag changes. Return x0=frame, w1=ALO.
// Both recording families must match the current frame and the output.
// No CP, gamma, codec, bitrate, crop, HDR or stabilisation condition.
.text
.balign 4
.global fine_alo
.type fine_alo,%function
fine_alo:
    mov     w1, #0x3400
    movk    w1, #0x44, lsl #16
    ldr     w1, [x1]
    sub     w1, w1, #1
    cbnz    w1, original
    ldr     w1, [x22, #0x64]
    sub     w1, w1, #55
    cbnz    w1, original
    ldr     w1, [x22, #0x6c]
    cbnz    w1, original
    ldrb    w1, [x0, #0x25f]
    sub     w1, w1, #3
    cbz     w1, rate
    sub     w1, w1, #2
    cbnz    w1, original
rate:
    ldrb    w1, [x0, #0x288]
    cbnz    w1, pal
    ldr     w1, [x22, #4]
    cbnz    w1, original
    ldr     w1, [x22, #0x28]
    cbnz    w1, original
    ldr     w1, [x22, #0x60]
    sub     w1, w1, #1, lsl #12
    sub     w1, w1, #1904
    cbnz    w1, original
    ldr     w1, [x0, #0x24c]
    sub     w1, w1, #1, lsl #12
    sub     w1, w1, #1904
    cbnz    w1, original
    ldr     w1, [x0, #0x250]
    sub     w1, w1, #1, lsl #12
    sub     w1, w1, #1898
    cbnz    w1, original
off:
    mov     w1, #3
    mov     x0, x20
    ret
pal:
    sub     w1, w1, #1
    cbnz    w1, original
    ldr     w1, [x22, #4]
    sub     w1, w1, #1
    cbnz    w1, original
    ldr     w1, [x22, #0x28]
    sub     w1, w1, #1
    cbnz    w1, original
    ldr     w1, [x22, #0x60]
    sub     w1, w1, #1, lsl #12
    sub     w1, w1, #904
    cbnz    w1, original
    ldr     w1, [x0, #0x24c]
    sub     w1, w1, #1, lsl #12
    sub     w1, w1, #904
    cbnz    w1, original
    ldr     w1, [x0, #0x250]
    sub     w1, w1, #1, lsl #12
    sub     w1, w1, #904
    cbz     w1, off
original:
    ldrb    w1, [x0, #0x308]
    mov     x0, x20
    ret
.size fine_alo,.-fine_alo
