.syntax unified
.thumb
.section .rate.entry,"ax",%progbits
.global sraw_half_rate_entry
.thumb_func
sraw_half_rate_entry:
    /* E031838E is reached only by the native 50/59 integer-rate branches.
     * Admit full-height SRAW to that same native divisor2 decision.
     * Keep native frame IDs, clocks, audio and skip/receipt handling.
     */
    cmp r2,#5
    bne native_join
    cmp.w r1,#7680
    bhs native_half
    push {r0,r3}
    cmp.w r1,#4096
    bne restore_native
    ldr.w r0,[r4,#3276]
    movw r3,#2720
    cmp r0,r3
    pop {r0,r3}
    beq native_half
    b native_compare
restore_native:
    pop {r0,r3}
native_compare:
    cmp.w r1,#7680
native_join:
    ldr pc,=0xe031839b
native_half:
    ldr pc,=0xe0318399
.ltorg
