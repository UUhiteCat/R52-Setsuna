/* FW 1.3.2 Sub MovieDS RAW playback decoded-ring geometry.
 * Entry replaces 10 bytes at E031565E. R4=context, R5=raw pool,
 * R8=clip info. Metadata is active 8192x5440; encoded RAW is 8224x5464.
 * The recording startup can supply either native 4344 or OG 5464 here.
 * Select this clip's local descriptor independently of the recording mode.
 * Native pool is 313643008 bytes: THREE full-height RAW buffers fit;
 * four exceed it by 908544 bytes. Resource allocations are unchanged.
 * Link anywhere Thumb-accessible: all native jumps use literal addresses.
 */
.syntax unified
.thumb
.section .text.raw_ring_fix,"ax",%progbits
.balign 4
.global raw_ring_fix
.type raw_ring_fix,%function
.thumb_func
raw_ring_fix:
    push    {r1-r3, r6, r7, lr}
    mrs     r6, apsr
    movs    r7, #5

    ldrb.w  r0, [r4, #3227]
    cmp     r0, #5
    bne     .Lreplay
    ldr.w   r0, [r8]
    movw    r1, #8192
    cmp     r0, r1
    bne     .Lreplay
    ldr.w   r0, [r8, #4]
    movw    r1, #5440
    cmp     r0, r1
    beq     .Lfull_height
    movw    r1, #4320
    cmp     r0, r1
    beq     .Lvalidate_8k
    movw    r1, #2720
    cmp     r0, r1
    beq     .Lvalidate_8k
    b       .Lassert_visible_height
.Lfull_height:
    movs    r7, #3
.Lvalidate_8k:

    /* Identified OG clips must not fall through to undersized native slots. */
    ldr     r0, [r5, #28]
    movw    r1, #8224
    cmp     r0, r1
    bne     .Lassert_width
    ldr     r0, [r5, #32]
    movw    r1, #5464
    cmp     r0, r1
    beq     .Lheight_valid
    movw    r1, #4344
    cmp     r0, r1
    beq     .Lheight_valid
    movw    r1,#2744
    cmp     r0,r1
    bne     .Lassert_height
.Lheight_valid:
    ldr.w   r0, [r4, #1992]
    ldr     r1, [r5, #16]
    cmp     r0, r1
    bne     .Lassert_base_low
    ldr.w   r0, [r4, #1996]
    ldr     r1, [r5, #20]
    cmp     r0, r1
    bne     .Lassert_base_high
    ldr.w   r0, [r4, #2000]
    ldr     r1, .Lrequired_bytes
    cmp     r7, #3
    beq     .Lcheck_capacity
    ldr     r1, .Lrequired_stock_bytes
    ldr     r2,[r8,#4]
    movw    r3,#2720
    cmp     r2,r3
    bne     .Lcheck_capacity
    ldr     r1,.Lrequired_vertical_bytes
.Lcheck_capacity:
    cmp     r0, r1
    blo     .Lassert_capacity
    movw    r0, #4344
    cmp     r7, #3
    it      eq
    movweq  r0, #5464
    ldr     r2,[r8,#4]
    movw    r3,#2720
    cmp     r2,r3
    it      eq
    movweq  r0,#2744
    str     r0, [r5, #32]

.Lreplay:
    mov r0,r4
    ldr r12,=pb_file_kind
    blx r12
    mov r1,r4
    ldr r12,=0x2120201
    blx r12
    msr     apsr_nzcvqg, r6
    movs    r0, r7
    pop     {r1-r3, r6, r7, lr}
    /* Displaced native instructions, with count selected above. */
    mov.w   r12, #1
    mov     r7, r10
    mov     r1, r11
    ldr.w   pc, .Lresume

.Lassert_width:
    movw    r7, #0x5201
    b       .Lassert
.Lassert_height:
    movw    r7, #0x5202
    b       .Lassert
.Lassert_base_low:
    movw    r7, #0x5203
    b       .Lassert
.Lassert_base_high:
    movw    r7, #0x5204
    b       .Lassert
.Lassert_capacity:
    movw    r7, #0x5205
    b       .Lassert
.Lassert_visible_height:
    movw    r7, #0x5206
.Lassert:
    /* Same native status/assert path used by SetupMemory. No success return. */
    ldr     r12, .Lget_status
    blx     r12
    movs    r1, #0
    adr     r2, .Lassert_source
    mov     r3, r7
    ldr     r12, .Lnative_assert
    blx     r12
.Lassert_returned:
    b       .Lassert_returned

.balign 4
.Lrequired_bytes:
    .word   235913664 /* 3 * 8224 * 5464 * 14 / 8 */
.Lrequired_vertical_bytes:
    .word 197458240
.Lrequired_stock_bytes:
    .word   312594240 /* 5 * 8224 * 4344 * 14 / 8 */
.Lresume:
    .word   0xe0315669
.Lget_status:
    .word   0xe03e0035
.Lnative_assert:
    .word   0xdffcea48
.Lassert_source:
    .asciz  "OG13"
.balign 4
.size raw_ring_fix, .-raw_ring_fix
