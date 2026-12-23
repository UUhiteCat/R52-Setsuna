.syntax unified
.thumb
.section .text.pb_aspect_entry,"ax",%progbits
.global pb_aspect_entry
.thumb_func
pb_aspect_entry:
    /* Native E0317400 computes display rectangles from this pair only.
     * Keep decoded/visible file dimensions untouched; vertical binning has
     * twice the vertical pixel extent, represented here as4096:2720.
     */
    push.w {r0-r11,lr}
    movs r7,#0
    sub sp,#12
    mov r8,r3
    mov r6,r0
    mov r10,r7
    mrs r12,apsr
    str r12,[sp,#8]
    ldr r12,=0x2125ee0
    ldr r12,[r12]
    cmp r12,#3
    bne aspect_native
    ldr r12,[r0]
    cmp.w r12,#8192
    bne aspect_native
    ldr r12,[r0,#4]
    movw r7,#2720
    cmp r12,r7
    bne aspect_restore_counter
    ldr r6,=vertical_display_aspect
aspect_restore_counter:
    movs r7,#0
aspect_native:
    ldr r12,[sp,#8]
    msr apsr_nzcvqg,r12
    ldr pc,=0xe031740f
.balign 4
vertical_display_aspect: .word 4096,2720
.ltorg
.section .text.pb_orca_entry,"ax",%progbits
.global pb_orca_entry
.thumb_func
pb_orca_entry:
    push.w {r0-r3,r12,lr}
    bl pb_orca_dimensions
    uxth r1,r0
    lsr r2,r0,#16
    str r1,[sp,#4]
    str r2,[sp,#8]
    pop.w {r0-r3,r12,lr}
    ldr r0,[r5]
    cmp r0,#0
    ldr pc,=0x0400982d
.ltorg
.section .text.pb_overlay_init_hook,"ax",%progbits
.balign 4
.global pb_overlay_init_hook
.type pb_overlay_init_hook,%function
.thumb_func
pb_overlay_init_hook:
    push.w {r0-r12,lr}
    mrs r1,apsr
    push {r1,r2}
    bl pb_overlay_prepare
    pop {r1,r2}
    msr apsr_nzcvqg,r1
    pop.w {r0-r12,lr}
    ldr.w pc,.Lnative_overlay_init
.balign 4
.Lnative_overlay_init: .word 0x4004a85
.size pb_overlay_init_hook,.-pb_overlay_init_hook

.section .text.pb_file_close_hook,"ax",%progbits
.balign 4
.global pb_file_close_hook
.type pb_file_close_hook,%function
.thumb_func
pb_file_close_hook:
    push {r4,lr}
    mov r4,r0
    bl .Lnative_close_trampoline
    /* Canon cleanup has completed; preserve its result and caller registers. */
    push.w {r0-r3,r12,lr}
    mrs r1,apsr
    push {r1,r2}
    mov r0,r4
    bl pb_file_closed
    pop {r1,r2}
    msr apsr_nzcvqg,r1
    pop.w {r0-r3,r12,lr}
    pop {r4,pc}
.Lnative_close_trampoline:
    /* Displaced native entry at E03158D6, including its CMP flags. */
    push {r4-r6,lr}
    mov r4,r0
    ldr.w r0,[r0,#1776]
    cmp r0,#0
    ldr.w pc,.Lnative_close_resume
.balign 4
.Lnative_close_resume: .word 0xe03158e1
.size pb_file_close_hook,.-pb_file_close_hook

.section .text.pb_display_stop_hook,"ax",%progbits
.balign 4
.global pb_display_stop_hook
.type pb_display_stop_hook,%function
.thumb_func
pb_display_stop_hook:
    push.w {r0-r3,r12,lr}
    mrs r0,apsr
    push {r0,r1}
    mov r0,r4
    mov r1,r5
    bl pb_display_stop_snapshot
    pop {r0,r1}
    msr apsr_nzcvqg,r0
    pop.w {r0-r3,r12,lr}
    /* Replay exactly E031D4C4..E031D4CB, including original flags. */
    str r6,[sp]
    movs r3,#0
    ldr r0,[r4,#16]
    movs r2,#5
    ldr.w pc,.Ldisplay_stop_resume
.balign 4
.Ldisplay_stop_resume: .word 0xe031d4cd
.size pb_display_stop_hook,.-pb_display_stop_hook

.section .text.pb_display_empty_hook,"ax",%progbits
.balign 4
.global pb_display_empty_hook
.type pb_display_empty_hook,%function
.thumb_func
pb_display_empty_hook:
    push {r0-r3}
    mrs r2,apsr
    ldr.w r0,[r4,#1560]
    cmp r5,r0
    bne .Lempty_native
    ldr.w r0,[r4,#3060]
    cmp r0,#3
    bhi .Lempty_native
    add.w r0,r4,r0,lsl #6
    ldr.w r1,[r0,#2804]
    cmp r1,r5
    bne .Lempty_native
    ldr.w r0,[r0,#2800]
    cmp r0,#5
    bne .Lempty_native
    msr apsr_nzcvqg,r2
    pop {r0-r3}
    /* The already displayed frame still meets the native deadline. Use the
     * original frame callback/tick path. Do not release/submit a buffer. */
    ldr.w pc,.Lempty_hold_resume
.Lempty_native:
    msr apsr_nzcvqg,r2
    pop {r0-r3}
    /* Exact E031D4B8..E031D4BF replay, with its ADR resolved to original ROM. */
    str r5,[sp]
    movs r1,#38
    ldrb r0,[r4,#4]
    ldr r2,.Lempty_log_string
    ldr.w pc,.Lempty_native_resume
.balign 4
.Lempty_hold_resume: .word 0xe031d55d
.Lempty_native_resume: .word 0xe031d4c1
.Lempty_log_string: .word 0xe031d7f0
.size pb_display_empty_hook,.-pb_display_empty_hook

.section .text.pb_display_tick_hook,"ax",%progbits
.balign 4
.global pb_display_tick_hook
.type pb_display_tick_hook,%function
.thumb_func
pb_display_tick_hook:
    push.w {r0-r3,r12,lr}
    mrs r1,apsr
    push {r1,r2}
    bl pb_display_tick_sample
    pop {r1,r2}
    msr apsr_nzcvqg,r1
    pop.w {r0-r3,r12,lr}
    /* Exact E031D1F8..E031D1FF replay. */
    push.w {r2-r12,lr}
    mov r4,r0
    movs r0,#0
    ldr.w pc,.Ldisplay_tick_resume
.balign 4
.Ldisplay_tick_resume: .word 0xe031d201
.size pb_display_tick_hook,.-pb_display_tick_hook

/* Replaces only native successful free-slot pointer construction at C110.
 * R0 is the free slot; R4 the real context. Other registers are preserved.
 * Ordinary clips replay native construction; OG permits <=2 upstream owners.
 */
.section .text.pb_admission_hook,"ax",%progbits
.balign 4
.global pb_admission_hook
.type pb_admission_hook,%function
.thumb_func
pb_admission_hook:
    add.w r6,r4,r0,lsl #4
    add.w r6,r6,#2704
    push {r0-r3}
    ldr r0,.Ladmit_scope
    ldr r0,[r0]
    cmp r0,#1
    bne .Ladmit_done
    addw r0,r4,#2708
    movs r1,#3
    movs r2,#0
.Ladmit_loop:
    ldr r3,[r0],#16
    subs r3,r3,#2
    cmp r3,#2
    it cc
    addcc r2,r2,#1
    subs r1,r1,#1
    bne .Ladmit_loop
    cmp r2,#2
    it cs
    movcs r6,#0
.Ladmit_done:
    pop {r0-r3}
    ldr.w pc,.Ladmit_resume
.balign 4
.Ladmit_scope: .word 0x2125ee0
.Ladmit_resume: .word 0xe031c10b
.size pb_admission_hook,.-pb_admission_hook
