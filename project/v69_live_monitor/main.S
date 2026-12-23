// FW 1.3.2, Main. The Fine callback has already classified its own requests.
.text
.global monitor_request, monitor_receipt, prepare_display
monitor_request:
    adrp x8, applied
    ldr w9, [x8, :lo12:applied]
    eor w9, w19, w9
    // A pending RAW/HQ change retains the original restart path.
    cbz w9, journal
    tst w9, #7
    b.ne journal
    ldr w9, [x8, :lo12:valid]
    cbz w9, journal
    stp x29, x30, [sp,#-16]!
    bl forget_geometry
    adrp x8, camera_video_cache
    str wzr, [x8, :lo12:camera_video_cache]
    lsr w9, w19, #3
    adrp x8, lens
    str w9, [x8, :lo12:lens]
    adr x8, lens_was_changed
    mov w9, #1
    str w9, [x8]
    mov w0, w19
    mov w1, w20
    bl mark_applied
    ldp x29, x30, [sp],#16
    mov w0, w19
    mov w1, w20
    b journal

monitor_receipt:
    cbnz x8, saved_receipt
    ldr w8, lens_was_changed
    cbnz w8, saved_receipt
    b ordinary_save

// The display consumer rebuilds the existing nine SM14 rows on a ratio change.
prepare_display:
    adrp x9, lens
    ldr w9, [x9, :lo12:lens]
    adr x10, prepared_mode
    ldr w11, [x10]
    cmp w9, w11
    b.eq 1f
    str w9, [x10]
    stp x0, x1, [sp,#-32]!
    stp x2, x30, [sp,#16]
    mov w0, w9
    bl prepare_rows
    ldp x2, x30, [sp,#16]
    ldp x0, x1, [sp],#32
1:  str x30, [sp,#-0x60]!
    b display_continue

.balign 4
prepared_mode: .word -1
lens_was_changed: .word 0

// Both existing senders share this tail after selecting their native slot.
// The 0x500-byte slot has room after the native 0x4b8-byte job.
.section .sender,"ax",%progbits
.global stamp_display_job
stamp_display_job:
    adrp x9, lens
    ldr w9, [x9, :lo12:lens]
    str w9, [x0,#0x4b8]
    mov w7, #0
    b send_continue
