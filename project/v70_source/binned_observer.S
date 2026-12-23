// EVA native-entry gateways and resident bounded monitor callbacks.
.arch armv8-a+simd
.section .binned_observer,"ax"
s16_eva_init_entry:
    mov      x17, #1
    b        s16_eva_common
s16_eva_reparam_entry:
    mov      x17, #2
    b        s16_eva_common
s16_eva_source_entry:
    mov      x17, #3
    b        s16_eva_common
s16_eva_complete_entry:
    mov      x17, #4
    b        s16_eva_common
s16_eva_ds_source_entry:
    mov      x17, #5
    b        s16_eva_common
s16_eva_common:
    sub      sp, sp, #0x440
    stp      x0, x1, [sp]
    stp      x2, x3, [sp, #0x10]
    stp      x4, x5, [sp, #0x20]
    stp      x6, x7, [sp, #0x30]
    stp      x8, x9, [sp, #0x40]
    stp      x10, x11, [sp, #0x50]
    stp      x12, x13, [sp, #0x60]
    stp      x14, x15, [sp, #0x70]
    stp      x16, x17, [sp, #0x80]
    stp      x18, x19, [sp, #0x90]
    stp      x20, x21, [sp, #0xa0]
    stp      x22, x23, [sp, #0xb0]
    stp      x24, x25, [sp, #0xc0]
    stp      x26, x27, [sp, #0xd0]
    stp      x28, x29, [sp, #0xe0]
    str      x30, [sp, #0xf0]
    stp      q0, q1, [sp, #0x100]
    stp      q2, q3, [sp, #0x120]
    stp      q4, q5, [sp, #0x140]
    stp      q6, q7, [sp, #0x160]
    stp      q8, q9, [sp, #0x180]
    stp      q10, q11, [sp, #0x1a0]
    stp      q12, q13, [sp, #0x1c0]
    stp      q14, q15, [sp, #0x1e0]
    stp      q16, q17, [sp, #0x200]
    stp      q18, q19, [sp, #0x220]
    stp      q20, q21, [sp, #0x240]
    stp      q22, q23, [sp, #0x260]
    stp      q24, q25, [sp, #0x280]
    stp      q26, q27, [sp, #0x2a0]
    stp      q28, q29, [sp, #0x2c0]
    stp      q30, q31, [sp, #0x2e0]
    mrs      x16, nzcv
    str      x16, [sp, #0x300]
    mrs      x16, fpcr
    str      x16, [sp, #0x308]
    mrs      x16, fpsr
    str      x16, [sp, #0x310]
    str      x17, [sp, #0x318]
    str      x30, [sp, #0x320]
    add      x16, sp, #0x440
    ldp      x16, x17, [x16]
    stp      x16, x17, [sp, #0x80]
    ldr      x0, [sp, #0x318]
    ldr      x1, [sp]
    ldr      x2, [sp, #8]
    ldr      x3, [sp, #0x320]
    add      x4, sp, #0x330
    bl       s16_eva_observer_before
    ldr      x0, [sp, #0x318]
    cmp      x0, #1
    b.eq     prepare_private_geometry
    cmp      x0, #2
    b.ne     route_native_entry
prepare_private_geometry:
    ldr      x1, [sp]
    ldr      x2, [sp, #8]
    add      x3, sp, #0x430
    mov      x16, #0xa000
    movk     x16, #0x7e, lsl #16
    blr      x16
    str      x0, [sp, #0x420]
    mov      x5, x0
    add      x0, sp, #0x330
    ldr      x1, [sp, #0x318]
    ldr      x2, [sp]
    ldr      x3, [sp, #8]
    add      x4, sp, #0x430
    bl       s16_eva_observer_fix_note
    ldr      x0, [sp, #0x420]
    cmp      w0, #1
    b.ne     route_native_entry
    add      x0, sp, #0x430
    str      x0, [sp, #8]
route_native_entry:
    ldr      x16, [sp, #0x318]
    cmp      x16, #1
    b.eq     invoke_init
    cmp      x16, #2
    b.eq     invoke_reparam
    cmp      x16, #3
    b.eq     invoke_source
    cmp      x16, #4
    b.eq     invoke_complete
    b        invoke_ds_source
invoke_init:
    ldp      q0, q1, [sp, #0x100]
    ldp      q2, q3, [sp, #0x120]
    ldp      q4, q5, [sp, #0x140]
    ldp      q6, q7, [sp, #0x160]
    ldp      q8, q9, [sp, #0x180]
    ldp      q10, q11, [sp, #0x1a0]
    ldp      q12, q13, [sp, #0x1c0]
    ldp      q14, q15, [sp, #0x1e0]
    ldp      q16, q17, [sp, #0x200]
    ldp      q18, q19, [sp, #0x220]
    ldp      q20, q21, [sp, #0x240]
    ldp      q22, q23, [sp, #0x260]
    ldp      q24, q25, [sp, #0x280]
    ldp      q26, q27, [sp, #0x2a0]
    ldp      q28, q29, [sp, #0x2c0]
    ldp      q30, q31, [sp, #0x2e0]
    ldr      x16, [sp, #0x300]
    msr      nzcv, x16
    ldr      x16, [sp, #0x308]
    msr      fpcr, x16
    ldr      x16, [sp, #0x310]
    msr      fpsr, x16
    ldp      x0, x1, [sp]
    ldp      x2, x3, [sp, #0x10]
    ldp      x4, x5, [sp, #0x20]
    ldp      x6, x7, [sp, #0x30]
    ldp      x8, x9, [sp, #0x40]
    ldp      x10, x11, [sp, #0x50]
    ldp      x12, x13, [sp, #0x60]
    ldp      x14, x15, [sp, #0x70]
    ldp      x16, x17, [sp, #0x80]
    ldp      x18, x19, [sp, #0x90]
    ldp      x20, x21, [sp, #0xa0]
    ldp      x22, x23, [sp, #0xb0]
    ldp      x24, x25, [sp, #0xc0]
    ldp      x26, x27, [sp, #0xd0]
    ldp      x28, x29, [sp, #0xe0]
    ldr      x30, [sp, #0xf0]
    adr      x30, s16_eva_native_return
    mov      x3, x0
    mov      x2, x1
    mov      w4, #1
    add      x0, x0, #0xdf0
    ldr      x1, [x3]
    str      w4, [x3, #0xdf0]
    mov      x16, #0x5558
    movk     x16, #0xe062, lsl #16
    br       x16
invoke_reparam:
    ldp      q0, q1, [sp, #0x100]
    ldp      q2, q3, [sp, #0x120]
    ldp      q4, q5, [sp, #0x140]
    ldp      q6, q7, [sp, #0x160]
    ldp      q8, q9, [sp, #0x180]
    ldp      q10, q11, [sp, #0x1a0]
    ldp      q12, q13, [sp, #0x1c0]
    ldp      q14, q15, [sp, #0x1e0]
    ldp      q16, q17, [sp, #0x200]
    ldp      q18, q19, [sp, #0x220]
    ldp      q20, q21, [sp, #0x240]
    ldp      q22, q23, [sp, #0x260]
    ldp      q24, q25, [sp, #0x280]
    ldp      q26, q27, [sp, #0x2a0]
    ldp      q28, q29, [sp, #0x2c0]
    ldp      q30, q31, [sp, #0x2e0]
    ldr      x16, [sp, #0x300]
    msr      nzcv, x16
    ldr      x16, [sp, #0x308]
    msr      fpcr, x16
    ldr      x16, [sp, #0x310]
    msr      fpsr, x16
    ldp      x0, x1, [sp]
    ldp      x2, x3, [sp, #0x10]
    ldp      x4, x5, [sp, #0x20]
    ldp      x6, x7, [sp, #0x30]
    ldp      x8, x9, [sp, #0x40]
    ldp      x10, x11, [sp, #0x50]
    ldp      x12, x13, [sp, #0x60]
    ldp      x14, x15, [sp, #0x70]
    ldp      x16, x17, [sp, #0x80]
    ldp      x18, x19, [sp, #0x90]
    ldp      x20, x21, [sp, #0xa0]
    ldp      x22, x23, [sp, #0xb0]
    ldp      x24, x25, [sp, #0xc0]
    ldp      x26, x27, [sp, #0xd0]
    ldp      x28, x29, [sp, #0xe0]
    ldr      x30, [sp, #0xf0]
    adr      x30, s16_eva_native_return
    stp      x29, x30, [sp, #-0x30]!
    mov      x3, x0
    mov      x29, sp
    str      x21, [sp, #0x20]
    ldr      x21, [x3]
    stp      x19, x20, [sp, #0x10]
    mov      x16, #0x5578
    movk     x16, #0xe062, lsl #16
    br       x16
invoke_source:
    ldp      q0, q1, [sp, #0x100]
    ldp      q2, q3, [sp, #0x120]
    ldp      q4, q5, [sp, #0x140]
    ldp      q6, q7, [sp, #0x160]
    ldp      q8, q9, [sp, #0x180]
    ldp      q10, q11, [sp, #0x1a0]
    ldp      q12, q13, [sp, #0x1c0]
    ldp      q14, q15, [sp, #0x1e0]
    ldp      q16, q17, [sp, #0x200]
    ldp      q18, q19, [sp, #0x220]
    ldp      q20, q21, [sp, #0x240]
    ldp      q22, q23, [sp, #0x260]
    ldp      q24, q25, [sp, #0x280]
    ldp      q26, q27, [sp, #0x2a0]
    ldp      q28, q29, [sp, #0x2c0]
    ldp      q30, q31, [sp, #0x2e0]
    ldr      x16, [sp, #0x300]
    msr      nzcv, x16
    ldr      x16, [sp, #0x308]
    msr      fpcr, x16
    ldr      x16, [sp, #0x310]
    msr      fpsr, x16
    ldp      x0, x1, [sp]
    ldp      x2, x3, [sp, #0x10]
    ldp      x4, x5, [sp, #0x20]
    ldp      x6, x7, [sp, #0x30]
    ldp      x8, x9, [sp, #0x40]
    ldp      x10, x11, [sp, #0x50]
    ldp      x12, x13, [sp, #0x60]
    ldp      x14, x15, [sp, #0x70]
    ldp      x16, x17, [sp, #0x80]
    ldp      x18, x19, [sp, #0x90]
    ldp      x20, x21, [sp, #0xa0]
    ldp      x22, x23, [sp, #0xb0]
    ldp      x24, x25, [sp, #0xc0]
    ldp      x26, x27, [sp, #0xd0]
    ldp      x28, x29, [sp, #0xe0]
    ldr      x30, [sp, #0xf0]
    adr      x30, s16_eva_native_return
    stp      x29, x30, [sp, #-0x30]!
    mov      x29, sp
    str      x19, [sp, #0x10]
    mov      x19, x0
    add      x0, sp, #0x20
    ldr      x1, [x19]
    mov      x16, #0x5678
    movk     x16, #0xe062, lsl #16
    br       x16
invoke_complete:
    ldp      q0, q1, [sp, #0x100]
    ldp      q2, q3, [sp, #0x120]
    ldp      q4, q5, [sp, #0x140]
    ldp      q6, q7, [sp, #0x160]
    ldp      q8, q9, [sp, #0x180]
    ldp      q10, q11, [sp, #0x1a0]
    ldp      q12, q13, [sp, #0x1c0]
    ldp      q14, q15, [sp, #0x1e0]
    ldp      q16, q17, [sp, #0x200]
    ldp      q18, q19, [sp, #0x220]
    ldp      q20, q21, [sp, #0x240]
    ldp      q22, q23, [sp, #0x260]
    ldp      q24, q25, [sp, #0x280]
    ldp      q26, q27, [sp, #0x2a0]
    ldp      q28, q29, [sp, #0x2c0]
    ldp      q30, q31, [sp, #0x2e0]
    ldr      x16, [sp, #0x300]
    msr      nzcv, x16
    ldr      x16, [sp, #0x308]
    msr      fpcr, x16
    ldr      x16, [sp, #0x310]
    msr      fpsr, x16
    ldp      x0, x1, [sp]
    ldp      x2, x3, [sp, #0x10]
    ldp      x4, x5, [sp, #0x20]
    ldp      x6, x7, [sp, #0x30]
    ldp      x8, x9, [sp, #0x40]
    ldp      x10, x11, [sp, #0x50]
    ldp      x12, x13, [sp, #0x60]
    ldp      x14, x15, [sp, #0x70]
    ldp      x16, x17, [sp, #0x80]
    ldp      x18, x19, [sp, #0x90]
    ldp      x20, x21, [sp, #0xa0]
    ldp      x22, x23, [sp, #0xb0]
    ldp      x24, x25, [sp, #0xc0]
    ldp      x26, x27, [sp, #0xd0]
    ldp      x28, x29, [sp, #0xe0]
    ldr      x30, [sp, #0xf0]
    adr      x30, s16_eva_native_return
    stp      x29, x30, [sp, #-0x20]!
    mov      x29, sp
    str      x19, [sp, #0x10]
    mov      x19, x0
    cbnz     x0, .Lbinned_observer_474
    mov      x16, #0xbca0
    movk     x16, #0xe060, lsl #16
    br       x16
.Lbinned_observer_474:
    mov      w1, #1
    mov      x16, #0xbc78
    movk     x16, #0xe060, lsl #16
    br       x16
invoke_ds_source:
    ldp      q0, q1, [sp, #0x100]
    ldp      q2, q3, [sp, #0x120]
    ldp      q4, q5, [sp, #0x140]
    ldp      q6, q7, [sp, #0x160]
    ldp      q8, q9, [sp, #0x180]
    ldp      q10, q11, [sp, #0x1a0]
    ldp      q12, q13, [sp, #0x1c0]
    ldp      q14, q15, [sp, #0x1e0]
    ldp      q16, q17, [sp, #0x200]
    ldp      q18, q19, [sp, #0x220]
    ldp      q20, q21, [sp, #0x240]
    ldp      q22, q23, [sp, #0x260]
    ldp      q24, q25, [sp, #0x280]
    ldp      q26, q27, [sp, #0x2a0]
    ldp      q28, q29, [sp, #0x2c0]
    ldp      q30, q31, [sp, #0x2e0]
    ldr      x16, [sp, #0x300]
    msr      nzcv, x16
    ldr      x16, [sp, #0x308]
    msr      fpcr, x16
    ldr      x16, [sp, #0x310]
    msr      fpsr, x16
    ldp      x0, x1, [sp]
    ldp      x2, x3, [sp, #0x10]
    ldp      x4, x5, [sp, #0x20]
    ldp      x6, x7, [sp, #0x30]
    ldp      x8, x9, [sp, #0x40]
    ldp      x10, x11, [sp, #0x50]
    ldp      x12, x13, [sp, #0x60]
    ldp      x14, x15, [sp, #0x70]
    ldp      x16, x17, [sp, #0x80]
    ldp      x18, x19, [sp, #0x90]
    ldp      x20, x21, [sp, #0xa0]
    ldp      x22, x23, [sp, #0xb0]
    ldp      x24, x25, [sp, #0xc0]
    ldp      x26, x27, [sp, #0xd0]
    ldp      x28, x29, [sp, #0xe0]
    ldr      x30, [sp, #0xf0]
    adr      x30, s16_eva_native_return
    stp      x29, x30, [sp, #-0xa0]!
    mov      w1, #1
    mov      x29, sp
    stp      x19, x20, [sp, #0x10]
    mov      x20, x0
    ldr      x19, [x0]
    mov      x16, #0x74c8
    movk     x16, #0xe062, lsl #16
    br       x16
s16_eva_native_return:
    stp      x0, x1, [sp]
    stp      x2, x3, [sp, #0x10]
    stp      x4, x5, [sp, #0x20]
    stp      x6, x7, [sp, #0x30]
    stp      x8, x9, [sp, #0x40]
    stp      x10, x11, [sp, #0x50]
    stp      x12, x13, [sp, #0x60]
    stp      x14, x15, [sp, #0x70]
    stp      x16, x17, [sp, #0x80]
    stp      x18, x19, [sp, #0x90]
    stp      x20, x21, [sp, #0xa0]
    stp      x22, x23, [sp, #0xb0]
    stp      x24, x25, [sp, #0xc0]
    stp      x26, x27, [sp, #0xd0]
    stp      x28, x29, [sp, #0xe0]
    str      x30, [sp, #0xf0]
    stp      q0, q1, [sp, #0x100]
    stp      q2, q3, [sp, #0x120]
    stp      q4, q5, [sp, #0x140]
    stp      q6, q7, [sp, #0x160]
    stp      q8, q9, [sp, #0x180]
    stp      q10, q11, [sp, #0x1a0]
    stp      q12, q13, [sp, #0x1c0]
    stp      q14, q15, [sp, #0x1e0]
    stp      q16, q17, [sp, #0x200]
    stp      q18, q19, [sp, #0x220]
    stp      q20, q21, [sp, #0x240]
    stp      q22, q23, [sp, #0x260]
    stp      q24, q25, [sp, #0x280]
    stp      q26, q27, [sp, #0x2a0]
    stp      q28, q29, [sp, #0x2c0]
    stp      q30, q31, [sp, #0x2e0]
    mrs      x16, nzcv
    str      x16, [sp, #0x300]
    mrs      x16, fpcr
    str      x16, [sp, #0x308]
    mrs      x16, fpsr
    str      x16, [sp, #0x310]
    ldr      x1, [sp]
    add      x0, sp, #0x330
    bl       s16_eva_observer_after
    ldp      q0, q1, [sp, #0x100]
    ldp      q2, q3, [sp, #0x120]
    ldp      q4, q5, [sp, #0x140]
    ldp      q6, q7, [sp, #0x160]
    ldp      q8, q9, [sp, #0x180]
    ldp      q10, q11, [sp, #0x1a0]
    ldp      q12, q13, [sp, #0x1c0]
    ldp      q14, q15, [sp, #0x1e0]
    ldp      q16, q17, [sp, #0x200]
    ldp      q18, q19, [sp, #0x220]
    ldp      q20, q21, [sp, #0x240]
    ldp      q22, q23, [sp, #0x260]
    ldp      q24, q25, [sp, #0x280]
    ldp      q26, q27, [sp, #0x2a0]
    ldp      q28, q29, [sp, #0x2c0]
    ldp      q30, q31, [sp, #0x2e0]
    ldr      x16, [sp, #0x300]
    msr      nzcv, x16
    ldr      x16, [sp, #0x308]
    msr      fpcr, x16
    ldr      x16, [sp, #0x310]
    msr      fpsr, x16
    ldp      x0, x1, [sp]
    ldp      x2, x3, [sp, #0x10]
    ldp      x4, x5, [sp, #0x20]
    ldp      x6, x7, [sp, #0x30]
    ldp      x8, x9, [sp, #0x40]
    ldp      x10, x11, [sp, #0x50]
    ldp      x12, x13, [sp, #0x60]
    ldp      x14, x15, [sp, #0x70]
    ldp      x16, x17, [sp, #0x80]
    ldp      x18, x19, [sp, #0x90]
    ldp      x20, x21, [sp, #0xa0]
    ldp      x22, x23, [sp, #0xb0]
    ldp      x24, x25, [sp, #0xc0]
    ldp      x26, x27, [sp, #0xd0]
    ldp      x28, x29, [sp, #0xe0]
    ldr      x30, [sp, #0xf0]
    ldr      x30, [sp, #0x320]
    add      sp, sp, #0x450
    ret
s16_eva_observer_tm_capture:
    sub      sp, sp, #0x320
    stp      x0, x1, [sp]
    stp      x2, x3, [sp, #0x10]
    stp      x4, x5, [sp, #0x20]
    stp      x6, x7, [sp, #0x30]
    stp      x8, x9, [sp, #0x40]
    stp      x10, x11, [sp, #0x50]
    stp      x12, x13, [sp, #0x60]
    stp      x14, x15, [sp, #0x70]
    stp      x16, x17, [sp, #0x80]
    stp      x18, x19, [sp, #0x90]
    stp      x20, x21, [sp, #0xa0]
    stp      x22, x23, [sp, #0xb0]
    stp      x24, x25, [sp, #0xc0]
    stp      x26, x27, [sp, #0xd0]
    stp      x28, x29, [sp, #0xe0]
    str      x30, [sp, #0xf0]
    stp      q0, q1, [sp, #0x100]
    stp      q2, q3, [sp, #0x120]
    stp      q4, q5, [sp, #0x140]
    stp      q6, q7, [sp, #0x160]
    stp      q8, q9, [sp, #0x180]
    stp      q10, q11, [sp, #0x1a0]
    stp      q12, q13, [sp, #0x1c0]
    stp      q14, q15, [sp, #0x1e0]
    stp      q16, q17, [sp, #0x200]
    stp      q18, q19, [sp, #0x220]
    stp      q20, q21, [sp, #0x240]
    stp      q22, q23, [sp, #0x260]
    stp      q24, q25, [sp, #0x280]
    stp      q26, q27, [sp, #0x2a0]
    stp      q28, q29, [sp, #0x2c0]
    stp      q30, q31, [sp, #0x2e0]
    mrs      x16, nzcv
    str      x16, [sp, #0x300]
    mrs      x16, fpcr
    str      x16, [sp, #0x308]
    mrs      x16, fpsr
    str      x16, [sp, #0x310]
    bl       s16_eva_observer_tm_capture_c
    ldp      q0, q1, [sp, #0x100]
    ldp      q2, q3, [sp, #0x120]
    ldp      q4, q5, [sp, #0x140]
    ldp      q6, q7, [sp, #0x160]
    ldp      q8, q9, [sp, #0x180]
    ldp      q10, q11, [sp, #0x1a0]
    ldp      q12, q13, [sp, #0x1c0]
    ldp      q14, q15, [sp, #0x1e0]
    ldp      q16, q17, [sp, #0x200]
    ldp      q18, q19, [sp, #0x220]
    ldp      q20, q21, [sp, #0x240]
    ldp      q22, q23, [sp, #0x260]
    ldp      q24, q25, [sp, #0x280]
    ldp      q26, q27, [sp, #0x2a0]
    ldp      q28, q29, [sp, #0x2c0]
    ldp      q30, q31, [sp, #0x2e0]
    ldr      x16, [sp, #0x300]
    msr      nzcv, x16
    ldr      x16, [sp, #0x308]
    msr      fpcr, x16
    ldr      x16, [sp, #0x310]
    msr      fpsr, x16
    ldp      x0, x1, [sp]
    ldp      x2, x3, [sp, #0x10]
    ldp      x4, x5, [sp, #0x20]
    ldp      x6, x7, [sp, #0x30]
    ldp      x8, x9, [sp, #0x40]
    ldp      x10, x11, [sp, #0x50]
    ldp      x12, x13, [sp, #0x60]
    ldp      x14, x15, [sp, #0x70]
    ldp      x16, x17, [sp, #0x80]
    ldp      x18, x19, [sp, #0x90]
    ldp      x20, x21, [sp, #0xa0]
    ldp      x22, x23, [sp, #0xb0]
    ldp      x24, x25, [sp, #0xc0]
    ldp      x26, x27, [sp, #0xd0]
    ldp      x28, x29, [sp, #0xe0]
    ldr      x30, [sp, #0xf0]
    add      sp, sp, #0x320
    ret
s16_readout_done_entry:
    sub      sp, sp, #0x320
    stp      x0, x1, [sp]
    stp      x2, x3, [sp, #0x10]
    stp      x4, x5, [sp, #0x20]
    stp      x6, x7, [sp, #0x30]
    stp      x8, x9, [sp, #0x40]
    stp      x10, x11, [sp, #0x50]
    stp      x12, x13, [sp, #0x60]
    stp      x14, x15, [sp, #0x70]
    stp      x16, x17, [sp, #0x80]
    stp      x18, x19, [sp, #0x90]
    stp      x20, x21, [sp, #0xa0]
    stp      x22, x23, [sp, #0xb0]
    stp      x24, x25, [sp, #0xc0]
    stp      x26, x27, [sp, #0xd0]
    stp      x28, x29, [sp, #0xe0]
    str      x30, [sp, #0xf0]
    stp      q0, q1, [sp, #0x100]
    stp      q2, q3, [sp, #0x120]
    stp      q4, q5, [sp, #0x140]
    stp      q6, q7, [sp, #0x160]
    stp      q8, q9, [sp, #0x180]
    stp      q10, q11, [sp, #0x1a0]
    stp      q12, q13, [sp, #0x1c0]
    stp      q14, q15, [sp, #0x1e0]
    stp      q16, q17, [sp, #0x200]
    stp      q18, q19, [sp, #0x220]
    stp      q20, q21, [sp, #0x240]
    stp      q22, q23, [sp, #0x260]
    stp      q24, q25, [sp, #0x280]
    stp      q26, q27, [sp, #0x2a0]
    stp      q28, q29, [sp, #0x2c0]
    stp      q30, q31, [sp, #0x2e0]
    mrs      x16, nzcv
    str      x16, [sp, #0x300]
    mrs      x16, fpcr
    str      x16, [sp, #0x308]
    mrs      x16, fpsr
    str      x16, [sp, #0x310]
    add      x16, sp, #0x320
    ldp      x16, x17, [x16]
    stp      x16, x17, [sp, #0x80]
    mov      w0, #2
    ldr      x1, [sp]
    mov      x16, #0xa800
    movk     x16, #0x7e, lsl #16
    blr      x16
    ldp      q0, q1, [sp, #0x100]
    ldp      q2, q3, [sp, #0x120]
    ldp      q4, q5, [sp, #0x140]
    ldp      q6, q7, [sp, #0x160]
    ldp      q8, q9, [sp, #0x180]
    ldp      q10, q11, [sp, #0x1a0]
    ldp      q12, q13, [sp, #0x1c0]
    ldp      q14, q15, [sp, #0x1e0]
    ldp      q16, q17, [sp, #0x200]
    ldp      q18, q19, [sp, #0x220]
    ldp      q20, q21, [sp, #0x240]
    ldp      q22, q23, [sp, #0x260]
    ldp      q24, q25, [sp, #0x280]
    ldp      q26, q27, [sp, #0x2a0]
    ldp      q28, q29, [sp, #0x2c0]
    ldp      q30, q31, [sp, #0x2e0]
    ldr      x16, [sp, #0x300]
    msr      nzcv, x16
    ldr      x16, [sp, #0x308]
    msr      fpcr, x16
    ldr      x16, [sp, #0x310]
    msr      fpsr, x16
    ldp      x0, x1, [sp]
    ldp      x2, x3, [sp, #0x10]
    ldp      x4, x5, [sp, #0x20]
    ldp      x6, x7, [sp, #0x30]
    ldp      x8, x9, [sp, #0x40]
    ldp      x10, x11, [sp, #0x50]
    ldp      x12, x13, [sp, #0x60]
    ldp      x14, x15, [sp, #0x70]
    ldp      x16, x17, [sp, #0x80]
    ldp      x18, x19, [sp, #0x90]
    ldp      x20, x21, [sp, #0xa0]
    ldp      x22, x23, [sp, #0xb0]
    ldp      x24, x25, [sp, #0xc0]
    ldp      x26, x27, [sp, #0xd0]
    ldp      x28, x29, [sp, #0xe0]
    ldr      x30, [sp, #0xf0]
    add      sp, sp, #0x330
    stp      x29, x30, [sp, #-0x20]!
    mov      x29, sp
    str      x19, [sp, #0x10]
    mov      x19, x0
    cbnz     x0, .Lbinned_observer_944
    mov      x16, #0xb8a8
    movk     x16, #0xe060, lsl #16
    br       x16
.Lbinned_observer_944:
    mov      w1, #1
    mov      x16, #0xb888
    movk     x16, #0xe060, lsl #16
    br       x16
s16_eva_observer_bind:
    mov      x8, x0
    mov      w0, #1
    cbz      x8, .Lbinned_observer_988
    cbz      x1, .Lbinned_observer_988
    cbz      x2, .Lbinned_observer_988
    cbz      x3, .Lbinned_observer_988
    adrp     x9, eva_observer_state
    ldr      w9, [x9]
    cbnz     w9, .Lbinned_observer_984
    adrp     x9, eva_observer_state
    ldr      w9, [x9, #4]
    cbz      w9, .Lbinned_observer_98c
.Lbinned_observer_984:
    mov      w0, #2
.Lbinned_observer_988:
    ret
.Lbinned_observer_98c:
    nop
    adr      x9, eva_observer_state
    mov      w0, wzr
    str      x8, [x9, #8]
    mov      w8, #1
    str      x1, [x9, #0x10]
    str      x2, [x9, #0x18]
    str      x3, [x9, #0x20]
    str      w8, [x9, #4]
    mov      w8, #0x414f
    movk     w8, #0x4556, lsl #16
    stlr     w8, [x9]
    ret
s16_eva_observer_fix_note:
    sub      w8, w1, #3
    cmn      w8, #2
    b.lo     .Lbinned_observer_ad8
    ldr      w8, [x0]
    cbz      w8, .Lbinned_observer_ad8
    sub      sp, sp, #0x90
    mov      x8, xzr
    add      x9, sp, #8
    str      x30, [sp, #0x80]
.Lbinned_observer_9e4:
    str      wzr, [x9, x8]
    add      x8, x8, #4
    cmp      x8, #0x78
    b.ne     .Lbinned_observer_9e4
    mov      w9, #1
    mov      w10, #3
    mov      x8, xzr
    stp      w9, w10, [sp, #8]
    lsr      x10, x5, #0x20
    ldp      w11, w9, [x0, #8]
    stp      w5, w10, [sp, #0x18]
    stp      w11, w1, [sp, #0x10]
    ldp      w10, w11, [x0, #0x10]
    stp      w9, w10, [sp, #0x20]
    mov      w9, #-1
    stp      w11, w9, [sp, #0x28]
    lsr      x9, x2, #0x20
    stp      w2, w9, [sp, #0x30]
    ldp      x10, x9, [x0, #0x28]
    lsr      x11, x10, #0x20
    stp      w10, w11, [sp, #0x38]
    lsr      x10, x9, #0x20
    stp      w9, w10, [sp, #0x40]
    lsr      x9, x3, #0x20
    lsr      x10, x4, #0x20
    stp      w3, w9, [sp, #0x48]
    add      x9, sp, #8
    stp      w4, w10, [sp, #0x50]
.Lbinned_observer_a54:
    add      x10, x0, x8
    ldrh     w11, [x10, #0x70]
    ldrh     w10, [x10, #0x72]
    orr      w10, w11, w10, lsl #16
    add      x11, x9, x8
    add      x8, x8, #4
    cmp      x8, #0x10
    str      w10, [x11, #0x50]
    b.ne     .Lbinned_observer_a54
    cmp      w5, #1
    b.ne     .Lbinned_observer_ab4
    add      x9, sp, #8
    mov      x8, xzr
    add      x9, x9, #0x60
.Lbinned_observer_a8c:
    add      x10, x4, x8
    ldrh     w11, [x10]
    ldrh     w10, [x10, #2]
    orr      w10, w11, w10, lsl #16
    str      w10, [x9, x8]
    add      x8, x8, #4
    cmp      x8, #0x10
    b.ne     .Lbinned_observer_a8c
    mov      w8, #1
    str      w8, [sp, #0x78]
.Lbinned_observer_ab4:
    mov      w8, #0x3602
    add      x1, sp, #8
    mov      w0, #7
    movk     w8, #0x5331, lsl #16
    mov      w2, #0x1e
    str      w8, [sp, #0x7c]
    bl       packet
    ldr      x30, [sp, #0x80]
    add      sp, sp, #0x90
.Lbinned_observer_ad8:
    ret
packet:
    sub      sp, sp, #0x60
    stp      x22, x21, [sp, #0x40]
    mov      x21, x1
    mov      w1, w0
    stp      x20, x19, [sp, #0x50]
    mov      w19, w2
    adrp     x8, eva_observer_state
    add      x8, x8, #0x70
    stp      x30, x27, [sp, #0x10]
    stp      x26, x25, [sp, #0x20]
    stp      x24, x23, [sp, #0x30]
.Lbinned_observer_b08:
    ldxr     w9, [x8]
    add      w20, w9, #1
    stxr     w9, w20, [x8]
    cbnz     w9, .Lbinned_observer_b08
    mov      w22, #0x9dc5
    movk     w22, #0x811c, lsl #16
    cbz      w19, .Lbinned_observer_b48
    mov      w9, #0x193
    mov      w8, w19
    mov      x10, x21
    movk     w9, #0x100, lsl #16
.Lbinned_observer_b34:
    ldr      w11, [x10], #4
    subs     x8, x8, #1
    eor      w11, w11, w22
    mul      w22, w11, w9
    b.ne     .Lbinned_observer_b34
.Lbinned_observer_b48:
    adrp     x8, eva_observer_state
    add      w9, w19, #5
    mov      w10, #0x300
    ldr      w13, [x8, #0xa8]
    adrp     x8, eva_observer_state
    add      x8, x8, #0xb0
    adrp     x11, eva_observer_state
    add      x11, x11, #0xa8
.Lbinned_observer_b68:
    cmp      w13, #0x300
    b.hi     .Lbinned_observer_c04
    mov      w12, w13
    sub      w13, w10, w13
    cmp      w9, w13
    b.hi     .Lbinned_observer_c04
    ldxr     w13, [x11]
    cmp      w13, w12
    b.ne     .Lbinned_observer_ba4
    add      w14, w12, w9
    stxr     w15, w14, [x11]
    cmp      w15, #0
    csetm    w14, eq
    tbz      w14, #0, .Lbinned_observer_b68
    b        .Lbinned_observer_bb0
.Lbinned_observer_ba4:
    mov      w14, wzr
    clrex
    tbz      w14, #0, .Lbinned_observer_b68
.Lbinned_observer_bb0:
    nop
    adr      x8, eva_packet_archive
    add      x8, x8, w12, uxtw #2
    str      wzr, [x8]
    str      w20, [x8, #4]
    str      w1, [x8, #8]
    str      w19, [x8, #0xc]
    str      w22, [x8, #0x10]
    cbz      w19, .Lbinned_observer_bf0
    add      x9, x8, #0x14
    mov      w10, w19
    mov      x11, x21
.Lbinned_observer_be0:
    ldr      w12, [x11], #4
    subs     x10, x10, #1
    str      w12, [x9], #4
    b.ne     .Lbinned_observer_be0
.Lbinned_observer_bf0:
    mov      w9, #0x4150
    movk     w9, #0x4556, lsl #16
    stlr     w9, [x8]
    adrp     x8, eva_observer_state
    add      x8, x8, #0xac
.Lbinned_observer_c04:
    ldxr     w9, [x8]
    add      w9, w9, #1
    stxr     w10, w9, [x8]
    cbnz     w10, .Lbinned_observer_c04
    adrp     x8, eva_observer_state
    mov      w0, w20
    mov      w2, w19
    ldr      x8, [x8, #0x10]
    blr      x8
    mov      w23, w0
    cbz      w19, .Lbinned_observer_c94
    mov      x24, xzr
    mov      w25, w19
    mov      x26, sp
    adrp     x27, eva_observer_state
.Lbinned_observer_c40:
    mov      x8, xzr
    stp      xzr, xzr, [sp]
.Lbinned_observer_c48:
    add      x9, x24, x8
    cmp      x9, x25
    b.hs     .Lbinned_observer_c68
    ldr      w9, [x21, x8, lsl #2]
    str      w9, [x26, x8, lsl #2]
    add      x8, x8, #1
    cmp      x8, #4
    b.ne     .Lbinned_observer_c48
.Lbinned_observer_c68:
    ldr      x8, [x27, #8]
    mov      w0, w20
    mov      w1, w24
    ldp      w2, w3, [sp]
    ldp      w4, w5, [sp, #8]
    blr      x8
    add      x24, x24, #4
    and      w23, w0, w23
    add      x21, x21, #0x10
    cmp      x24, x25
    b.lo     .Lbinned_observer_c40
.Lbinned_observer_c94:
    adrp     x8, eva_observer_state
    mov      w0, w20
    mov      w1, w19
    ldr      x8, [x8, #0x18]
    mov      w2, w22
    blr      x8
    and      w0, w0, w23
    ldp      x20, x19, [sp, #0x50]
    ldp      x22, x21, [sp, #0x40]
    ldp      x24, x23, [sp, #0x30]
    ldp      x26, x25, [sp, #0x20]
    ldp      x30, x27, [sp, #0x10]
    add      sp, sp, #0x60
    ret
s16_eva_observer_before:
    stp      x30, x21, [sp, #-0x20]!
    stp      x20, x19, [sp, #0x10]
    mov      x20, x1
    mov      w19, w0
    cmp      w0, #5
    str      wzr, [x4]
    b.ne     .Lbinned_observer_d00
    mov      w8, #0xa800
    mov      w0, #1
    mov      x1, x20
    movk     w8, #0x7e, lsl #16
    blr      x8
    b        .Lbinned_observer_d0c
.Lbinned_observer_d00:
    sub      w8, w19, #6
    cmn      w8, #5
    b.lo     .Lbinned_observer_dec
.Lbinned_observer_d0c:
    nop
    adr      x21, eva_observer_state
    mov      w9, #0x414f
    ldar     w8, [x21]
    movk     w9, #0x4556, lsl #16
    cmp      w8, w9
    b.ne     .Lbinned_observer_dec
    adrp     x8, eva_observer_state
    ldr      w8, [x8, #4]
    cmp      w8, #1
    b.ne     .Lbinned_observer_dec
    adrp     x8, eva_observer_state
    ldr      x8, [x8, #0x20]
    cbz      x8, .Lbinned_observer_dec
    adrp     x9, eva_observer_state
    ldr      x9, [x9, #8]
    cbz      x9, .Lbinned_observer_dec
    adrp     x9, eva_observer_state
    ldr      x9, [x9, #0x10]
    cbz      x9, .Lbinned_observer_dec
    adrp     x9, eva_observer_state
    ldr      x9, [x9, #0x18]
    cbz      x9, .Lbinned_observer_dec
    blr      x8
    cbz      w0, .Lbinned_observer_dec
    mov      w8, #0xbd10
    movk     w8, #0xe193, lsl #16
    ldr      w8, [x8]
    cmp      w8, #0x10
    b.ne     .Lbinned_observer_dec
    cmp      w19, #4
    b.ne     .Lbinned_observer_db0
    mov      w8, #0xd3d4
    movk     w8, #0x22, lsl #16
    ldr      w8, [x8]
    cmp      w8, #0x36
    b.ne     .Lbinned_observer_dec
.Lbinned_observer_da0:
    sub      w8, w19, #1
    add      x8, x21, w8, uxtw #2
    ldr      wzr, [x8, #0x28]
    b        .Lbinned_observer_dec
.Lbinned_observer_db0:
    cbz      x20, .Lbinned_observer_dec
    ldr      x8, [x20]
    cbz      x8, .Lbinned_observer_dec
    ldr      w8, [x8, #0x460]
    cmp      w8, #0x36
    b.ne     .Lbinned_observer_dec
    cmp      w19, #1
    b.ne     .Lbinned_observer_da0
    adrp     x3, eva_observer_state
    add      x3, x3, #0x74
    mov      w0, #0x36
    mov      w1, #0x10
    mov      w2, #1
    bl       s16_c7_level1
    b        .Lbinned_observer_da0
.Lbinned_observer_dec:
    ldp      x20, x19, [sp, #0x10]
    ldp      x30, x21, [sp], #0x20
    ret
s16_eva_observer_after:
    ldr      w9, [x0]
    cbz      w9, .Lbinned_observer_f10
    sub      sp, sp, #0x90
    mov      x8, x0
    ldr      w0, [x0, #4]
    stp      x30, x19, [sp, #0x80]
    str      x1, [x8, #0x68]
    and      w9, w0, #0xfffffffe
    cmp      w9, #4
    b.eq     .Lbinned_observer_e44
    ldr      x11, [x8, #0x20]
    mov      x9, xzr
    add      x10, x8, #0x80
    add      x11, x11, #0xe00
.Lbinned_observer_e30:
    ldr      w12, [x11, x9]
    str      w12, [x10, x9]
    add      x9, x9, #4
    cmp      x9, #0x24
    b.ne     .Lbinned_observer_e30
.Lbinned_observer_e44:
    mov      x9, xzr
    mov      x10, sp
.Lbinned_observer_e4c:
    str      wzr, [x10, x9]
    add      x9, x9, #4
    cmp      x9, #0x80
    b.ne     .Lbinned_observer_e4c
    ldp      w11, w12, [x8, #8]
    mov      w10, #1
    mov      x9, xzr
    stp      w10, w10, [sp]
    stp      w11, w12, [sp, #8]
    ldp      w10, w11, [x8, #0x10]
    ldp      w12, w13, [x8, #0x18]
    stp      w10, w11, [sp, #0x10]
    orr      w11, w13, #0x80000000
    stp      w12, w11, [sp, #0x18]
    ldp      x10, x11, [x8, #0x20]
    lsr      x12, x10, #0x20
    stp      w10, w12, [sp, #0x20]
    lsr      x10, x11, #0x20
    ldr      x12, [x8, #0x30]
    add      x8, x8, #0x80
    stp      w11, w10, [sp, #0x28]
    lsr      x10, x12, #0x20
    stp      w12, w10, [sp, #0x30]
    lsr      x10, x1, #0x20
    stp      w1, w10, [sp, #0x38]
    mov      x10, sp
.Lbinned_observer_eb4:
    ldr      w11, [x8, x9]
    add      x12, x10, x9
    add      x9, x9, #4
    cmp      x9, #0x24
    str      w11, [x12, #0x40]
    b.ne     .Lbinned_observer_eb4
    mov      x1, sp
    mov      w2, #0x19
    sub      w19, w0, #1
    bl       packet
    nop
    adr      x8, eva_observer_state
    cmp      w0, #0
    add      x8, x8, w19, uxtw #2
    add      x9, x8, #0x40
    add      x8, x8, #0x58
    csel     x8, x8, x9, eq
.Lbinned_observer_ef8:
    ldxr     w9, [x8]
    add      w9, w9, #1
    stxr     w10, w9, [x8]
    cbnz     w10, .Lbinned_observer_ef8
    ldp      x30, x19, [sp, #0x80]
    add      sp, sp, #0x90
.Lbinned_observer_f10:
    ret
s16_eva_observer_tm_capture_c:
    str      x30, [sp, #-0x30]!
    stp      x22, x21, [sp, #0x10]
    nop
    adr      x8, eva_observer_state
    stp      x20, x19, [sp, #0x20]
    mov      w9, #0x414f
    ldar     w8, [x8]
    movk     w9, #0x4556, lsl #16
    cmp      w8, w9
    b.ne     .Lbinned_observer_fd4
    adrp     x8, eva_observer_state
    ldr      w8, [x8, #4]
    cmp      w8, #1
    b.ne     .Lbinned_observer_fd4
    adrp     x8, eva_observer_state
    ldr      x8, [x8, #0x20]
    cbz      x8, .Lbinned_observer_fd4
    adrp     x9, eva_observer_state
    ldr      x9, [x9, #8]
    cbz      x9, .Lbinned_observer_fd4
    adrp     x9, eva_observer_state
    ldr      x9, [x9, #0x10]
    cbz      x9, .Lbinned_observer_fd4
    adrp     x9, eva_observer_state
    ldr      x9, [x9, #0x18]
    cbz      x9, .Lbinned_observer_fd4
    mov      x19, x3
    mov      x20, x2
    mov      x21, x1
    mov      x22, x0
    blr      x8
    cbz      w0, .Lbinned_observer_fd4
    mov      w8, #0xbd10
    movk     w8, #0xe193, lsl #16
    ldr      w8, [x8]
    cmp      w8, #0x10
    b.ne     .Lbinned_observer_fd4
    mov      w8, #0xd3d4
    movk     w8, #0x22, lsl #16
    ldr      w8, [x8]
    cmp      w8, #0x36
    b.ne     .Lbinned_observer_fd4
    cbz      x22, .Lbinned_observer_fd4
    cbz      x21, .Lbinned_observer_fd4
    cbz      x20, .Lbinned_observer_fd4
    cbz      x19, .Lbinned_observer_fd4
    adrp     x8, eva_observer_state
    ldr      wzr, [x8, #0x3c]
.Lbinned_observer_fd4:
    ldp      x20, x19, [sp, #0x20]
    ldp      x22, x21, [sp, #0x10]
    ldr      x30, [sp], #0x30
    ret
s16_c7_level1:
    mov      w4, #0xc400
    movk     w4, #0x7e, lsl #16
    br       x4

    .org 0x1000
