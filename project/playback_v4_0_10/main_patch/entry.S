.section .entry,"ax"
.global playback_profile_entry
.type playback_profile_entry,%function
playback_profile_entry:
    stp x29,x30,[sp,#-16]!
    mov x29,sp
    ldr x16,=0xe151b530
    blr x16
    bl playback_select_profile
    ldp x29,x30,[sp],#16
    mov x1,#0
    ldr x0,=0xe0631de0
    ldr x16,=0xe0631fa4
    br x16
.ltorg

/* E061BEF0: before Canon selects Ohy buffers for the first RAW develop job. */
.global playback_pool_entry
.type playback_pool_entry,%function
playback_pool_entry:
    stp x29,x30,[sp,#-32]!
    stp x0,x1,[sp,#16]
    bl playback_fix_main_pool
    ldp x0,x1,[sp,#16]
    ldp x29,x30,[sp],#32
    stp x29,x30,[sp,#-0xb0]!
    ldr x2,=0xe2c2f0f0
    mov x29,sp
    ldr x16,=0xe061bf00
    br x16
.ltorg

/* Observe decode submission, then replay the exact native prologue. */
.global playback_decode_trace_entry
.type playback_decode_trace_entry,%function
playback_decode_trace_entry:
    stp x29,x30,[sp,#-32]!
    str x0,[sp,#16]
    bl playback_trace2_decode
    ldr x0,[sp,#16]
    ldp x29,x30,[sp],#32
    sub sp,sp,#0x50
    stp x29,x30,[sp,#0x20]
    add x29,sp,#0x20
    stp x19,x20,[sp,#0x30]
    ldr x16,=0xe1007290
    br x16
.ltorg

/* Only a bad marker takes the diagnostic path. Original arguments and
 * native check instructions, size errors, assertions and returns remain. */
.global playback_check_trace_entry
.type playback_check_trace_entry,%function
playback_check_trace_entry:
    stp x29,x30,[sp,#-48]!
    stp x0,x1,[sp,#16]
    str x2,[sp,#32]
    bl playback_trace2_check
    ldr x2,[sp,#32]
    ldp x0,x1,[sp,#16]
    ldp x29,x30,[sp],#48
    stp x29,x30,[sp,#-16]!
    rev16 w0,w0
    and w0,w0,#0xffffffef
    mov x29,sp
    ldr x16,=0xe13be2d0
    br x16
.ltorg

/* Same native assertion at E13BE330, with its original message and line453.
 * A valid scoped diagnostic replaces only the source filename string. */
.global playback_assert_trace_entry
.type playback_assert_trace_entry,%function
playback_assert_trace_entry:
    stp x29,x30,[sp,#-16]!
    bl playback_trace2_assert_source
    mov x1,x0
    ldp x29,x30,[sp],#16
    ldr x0,=0xe2c7f238
    mov w2,#453
    ldr x16,=0xe13be330
    br x16
.ltorg

/* Native GRAPHICS_StartMoviePlay entry. The original prologue is replayed
 * verbatim; the original function performs all IPC/waits and returns status. */
.global playback_start_trace_entry
.type playback_start_trace_entry,%function
playback_start_trace_entry:
    stp x29,x30,[sp,#-64]!
    mov x29,sp
    stp x0,x1,[sp,#16]
    bl playback_trace_enter
    str w0,[sp,#32]
    ldp x0,x1,[sp,#16]
    bl playback_start_native
    str x0,[sp,#40]
    ldr w1,[sp,#32]
    bl playback_trace_return
    ldr x0,[sp,#40]
    ldp x29,x30,[sp],#64
    ret
playback_start_native:
    stp x29,x30,[sp,#-112]!
    mov w4,w1
    mov w3,w0
    mov x29,sp
    ldr x16,=0xe064b330
    br x16
.ltorg

/* E1007260: finish the native DecSetParam epilogue, then call the original
 * header memcpy and snapshot its actual result before returning to Canon. */
.global playback_header_copy_entry
.type playback_header_copy_entry,%function
playback_header_copy_entry:
    ldp x19,x20,[sp,#16]
    stp w4,w2,[x3,#12]
    mov w2,w2
    ldp x29,x30,[sp],#32
    stp x29,x30,[sp,#-32]!
    mov x29,sp
    ldr x16,=0xe1485be0
    blr x16
    str x0,[sp,#16]
    bl playback_capture_geometry
    ldr x0,[sp,#16]
    ldp x29,x30,[sp],#32
    ret
.ltorg
