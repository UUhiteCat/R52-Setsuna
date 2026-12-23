.syntax unified
.cpu cortex-a9
.thumb
.text
.global install_mvp_entry
.thumb_func
install_mvp_entry:
    // Enter by B, not BL: the caller uses lr as its lookup-page address.
    push {r0-r3,r12,lr}
    bl install_mvp
    pop.w {r0-r3,r12,lr}
    dsb sy
    b.w install_continue

.global monitor_mvp_dispatch
.thumb_func
monitor_mvp_dispatch:
    // Reproduce the native dispatcher prologue. Preserve every old command.
    push {r3-r7,lr}
    mov r6, r0
    ldr r0, [r2]
    mov r4, r2
    cmp r0, #10
    bne 1f
    ldr r0, [r4,#8]
    ldr r1, =0x2122e4c
    str r0, [r1]
    // Rejoin the existing packet release, retaining token and queue ownership.
    ldr pc, =0xe04c514b
1:  ldr pc, =0xe04c50f9
.ltorg
