.syntax unified
.cpu cortex-a9
.thumb
.text
.global monitor_job, monitor_lookup, monitor_frame
.thumb_func
monitor_job:
    ldr.w r1, [r0,#0x4b8]
    ldr r2, =panel_mode
    str r1, [r2]
    b.w existing_job_callback

// Keep table preparation on the display side. The receiver above only
// publishes the current lens index. Playback calculates from that index.
.thumb_func
monitor_lookup:
    push {r0-r4,lr}
    bl refresh_rows
    pop.w {r0-r4,lr}
    b.w waveform_lookup
.thumb_func
monitor_frame:
    push {r0-r4,lr}
    bl refresh_rows
    pop.w {r0-r4,lr}
    b.w stock_frame
.thumb_func
refresh_rows:
    ldr r0, =panel_mode
    ldr r0, [r0]
    ldr r1, =panel_rows
    ldr r1, [r1]
    cmp r0, r1
    beq 1f
    b.w prepare_rows
1:  bx lr
.ltorg
