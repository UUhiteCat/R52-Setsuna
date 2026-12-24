.syntax unified
.cpu cortex-a9
.thumb
// Movie playback flags, S1 FW132. Entry ABI is that of E04C50F0.
// The event dispatcher passes Ctrl, not the command length, in r3.
// Use the original dispatcher's packet pointer. Only command 10 belongs
// to us. Its header distinguishes the two fixed private packet formats.
.section .receive,"ax"
.global receive
.thumb_func
receive:
    push {r3-r7,lr}
    mov r6,r0
    ldr r0,[r2]
    mov r4,r2
    cmp r0,#10
    bne stock
    ldr r1,[r4,#4]
    cmp r1,#12
    beq lens
    cmp r1,#16
    bne finish
    ldr r1,=clip_state
    str r3,[r1,#56]
    ldr r0,[r4,#12]
    ldr r2,=0x46490000
    subs r0,r0,r2
    cmp r0,#1
    bhi finish
    str r0,[r1]
    ldr r2,[r1,#8]
    adds r2,#1
    str r2,[r1,#8]
finish:
    b.w release_packet
lens:
    b.w apply_lens
stock:
    b.w stock_dispatch
.ltorg
