// The caller has its LR in the native stack frame. Fall through to its original BL.
.section .text.rate_entry,"ax",%progbits
.global rate_entry
.type rate_entry,%function
rate_entry:
    mov x1, x19
    bl rate_submit
    ldp x2, x3, [x19,#0x30]
    mov x5, #0
    mov x4, #0
    mov w1, #1
    movz x16,#0x3f88
    movk x16,#0xe0e6,lsl #16
    br x16
.size rate_entry,.-rate_entry

// E09FCCE0 keeps this panel's view/id in x21/w22. The original LR
// distinguishes the one caller from other contexts, including direct tests.
.section .text.playback_rate,"ax",%progbits
.global playback_rate
.type playback_rate,%function
playback_rate:
    mov x0,x21
    mov w1,w22
    mov x2,x30
    b playback_panel
.size playback_rate,.-playback_rate

// Temp source in the unused early image of the DGO E04 table and first shadow page.
// The normal installer overwrites that table completely after this copy.
.section .load_rate,"ax",%progbits
.global load_rate
load_rate:
    adr x8, source_rate
    movz x9,#0x7000
    movk x9,#0x3a,lsl #16
    mov x10,#0x2000
1:  ldr x11, [x8], #8
    str x11, [x9], #8
    subs x10,x10,#8
    b.ne 1b
    // x8 now points at the third temporary page. Initialise private
    // state and code before the existing publisher reclaims the source.
    sub x9,x9,#4,lsl #12
    mov x10,#0x1000
2:  ldr x11,[x8],#8
    str x11,[x9],#8
    subs x10,x10,#8
    b.ne 2b
    b copy_preview

// Icon.c already saved LR. Preserve its null lookup path, original stack
// slot, and all live registers across the two normal AAPCS64 calls.
.section .light_entry,"ax",%progbits
.global narrow_entry
.type narrow_entry,%function
narrow_entry:
    mov w0,w23
    ldr x16,=0xe0b90650
    blr x16
    cbz x0,3f
    mov w16,#0x814
    movk w16,#0x4000,lsl #16
    cmp w23,w16
    b.ne 2f
    mov x1,x19
    bl narrow_for
2:  str x0,[sp,#0x88]
    ldr x16,=0xe0b96630
    br x16
3:  str x0,[sp,#0x88]
    ldr x16,=0xe0b966a8
    br x16
.size narrow_entry,.-narrow_entry
.ltorg
