/* V7.0 Main early preparation, recovered as symbolic AArch64 assembly.
 * Entry is reached from the relocated HQ publisher in already-owned RAM.
 * Uses fixed release allocations. Keep the EL1 data/instruction cache ordering.
 * Selection records and the native-recognition placement retain their released ABI. */
.section .early, "ax", %progbits
.global combined_early_prepare
.type combined_early_prepare, %function
combined_early_prepare:
    movz w11, #0x8000
    movz w9, #0xe000
    mov x8, xzr
    movk w11, #0x908, lsl #16
    movk w9, #0x73, lsl #16
.Lcopy_recognition_bank:
    add x10, x11, x8
    add x12, x8, #8
    cmp x8, #0xff8
    add x10, x10, #0x36, lsl #12
    ldr x10, [x10]
    str x10, [x8, x9]
    mov x8, x12
    b.lo .Lcopy_recognition_bank
    movz w10, #0xdfc0
    movz w8, #0xdfc0
    movk w10, #0x73, lsl #16
    movk w8, #0x73, lsl #16
.Lclean_recognition_bank:
    add x8, x8, #0x40
    dc civac, x8
    add x12, x9, #0xfc0
    cmp x8, x12
    b.lo .Lclean_recognition_bank
    dsb sy
    mov x8, xzr
    movz w12, #0x914, lsl #16
    movz w13, #0x7b, lsl #16
.Lcopy_burst_bank:
    lsr x14, x8, #3
    ldr x15, [x8, x12]
    add x16, x8, #8
    str x15, [x8, x13]
    mov x8, x16
    cmp x14, #0xfff
    b.lo .Lcopy_burst_bank
    movz w8, #0xffc0
    movk w8, #0x79, lsl #16
    add x12, x8, #0x10, lsl #12
.Lclean_burst_bank:
    add x12, x12, #0x40
    dc civac, x12
    add x13, x8, #0x18, lsl #12
    cmp x12, x13
    b.lo .Lclean_burst_bank
    dsb sy
    mov x12, xzr
    movz w13, #0x7a, lsl #16

    /* Publish the combined playback and editor code before the original image initializer resumes. */
.Lcopy_playback_bank:
    add x14, x11, x12
    lsr x15, x12, #3
    add x16, x12, #8
    add x14, x14, #0x2c, lsl #12
    ldr x14, [x14]
    cmp x15, #0xfff
    str x14, [x12, x13]
    mov x12, x16
    b.lo .Lcopy_playback_bank
    movz w12, #0xffc0
    movk w12, #0x79, lsl #16
.Lclean_playback_bank:
    add x12, x12, #0x40
    dc civac, x12
    add x13, x8, #8, lsl #12
    cmp x12, x13
    b.lo .Lclean_playback_bank
    dsb sy
    mov x12, xzr
    movz w13, #0x78, lsl #16
.Lcopy_menu_bank:
    lsr x14, x12, #3
    ldr x15, [x12, x11]
    add x16, x12, #8
    str x15, [x12, x13]
    mov x12, x16
    cmp x14, #0x9ff
    b.lo .Lcopy_menu_bank
    movz w12, #0xffc0
    movk w12, #0x76, lsl #16
    orr x13, x12, #0x10000
.Lclean_menu_bank:
    add x13, x13, #0x40
    dc civac, x13
    add x14, x12, #0x15, lsl #12
    cmp x13, x14
    b.lo .Lclean_menu_bank
    dsb sy
    movz w15, #0xaff8
    mov x13, xzr
    movz w14, #0x75, lsl #16
    movk w15, #1, lsl #16
.Lcopy_shadow_sources:
    add x16, x11, x13
    add x17, x13, #8
    cmp x13, x15
    ldr x16, [x16, #0x5000]
    str x16, [x13, x14]
    mov x13, x17
    b.lo .Lcopy_shadow_sources
    movz w13, #0xafc0
    movk w13, #0x76, lsl #16
    sub x14, x13, #0x1b, lsl #12
.Lclean_shadow_sources:
    add x14, x14, #0x40
    dc civac, x14
    cmp x14, x13
    b.lo .Lclean_shadow_sources
    dsb sy
    movz w14, #0xb000
    mov x15, xzr
    movk w14, #0x76, lsl #16
.Lcopy_format_shadow:
    add x16, x11, x15
    add x17, x15, #8
    cmp x15, #0xff8
    add x16, x16, #0x34, lsl #12
    ldr x16, [x16]
    str x16, [x15, x14]
    mov x15, x17
    b.lo .Lcopy_format_shadow
    movz w15, #0xafc0
    movk w15, #0x76, lsl #16
.Lclean_format_shadow:
    add x15, x15, #0x40
    dc civac, x15
    add x16, x14, #0xfc0
    cmp x15, x16
    b.lo .Lclean_format_shadow
    dsb sy
    mov x14, xzr
    movz w15, #0x2, lsl #16
    movz w16, #0x77, lsl #16
.Lcopy_late_bank:
    lsr x17, x14, #3
    add x18, x11, x14
    add x0, x14, #8
    ldr x18, [x18, x15]
    cmp x17, #0xfff
    str x18, [x14, x16]
    mov x14, x0
    b.lo .Lcopy_late_bank
    movz w11, #0xffc0
    movk w11, #0x76, lsl #16
.Lclean_late_bank:
    add x11, x11, #0x40
    dc civac, x11
    add x14, x12, #8, lsl #12
    cmp x11, x14
    b.lo .Lclean_late_bank
    dsb sy
    mov x11, xzr
    movz w14, #0x74, lsl #16
    movz w15, #0xcff8
.Lzero_application_state:
    add x16, x11, #8
    cmp x11, x15
    str xzr, [x11, x14]
    mov x11, x16
    b.lo .Lzero_application_state
    sub x11, x13, #0x2b, lsl #12
    sub x13, x13, #0x1e, lsl #12
.Lclean_application_state:
    add x11, x11, #0x40
    dc civac, x11
    cmp x11, x13
    b.lo .Lclean_application_state
    dsb sy
    movz w15, #0x3108
    mov x11, xzr
    movk w15, #0x79, lsl #16
.Lzero_settings_state:
    add x13, x15, x11
    cmp x11, #0x3f8
    add x11, x11, #8
    sub x13, x13, #0x108
    str xzr, [x13]
    b.lo .Lzero_settings_state
    add x11, x12, #0x23, lsl #12
.Lclean_settings_state:
    add x11, x11, #0x40
    dc civac, x11
    add x12, x15, #0x2b8
    cmp x11, x12
    b.lo .Lclean_settings_state
    dsb sy
    movz w11, #0x1fe0
    mov x12, xzr
    movk w11, #0x900, lsl #16

    /* Copy the Main policy record to the shared settings workspace. */
.Lcopy_boot_record:
    add x13, x11, x12
    add x14, x15, x12
    cmp x12, #0x18
    ldur x13, [x13, #-0x20]
    add x12, x12, #8
    stur x13, [x14, #-8]
    b.lo .Lcopy_boot_record
    movz w12, #0x3100
    movz w13, #0x4752
    movz w14, #0x1
    movk w12, #0x79, lsl #16
    dc civac, x12
    movk w13, #0x4243, lsl #16
    dsb sy
    movk w14, #0x20, lsl #16
    ldur w12, [x15, #-8]
    cmp w12, w13
    movz w12, #0x8320
    movz w13, #0x8000
    movk w12, #0xedb8, lsl #16
    movk w13, #4, lsl #16
    b.ne .Ldefault_boot_selection
    ldur w16, [x15, #-4]
    cmp w16, w14
    b.ne .Ldefault_boot_selection
    ldr w16, [x15]
    movz w17, #0x6
    bics wzr, w17, w16
    b.eq .Ldefault_boot_selection
    ldr w16, [x15]
    cmp w16, #0x37
    b.hi .Ldefault_boot_selection
    ldr w16, [x15, #4]
    ldr w17, [x15]
    eor w16, w17, w16
    cmn w16, #1
    b.ne .Ldefault_boot_selection
    ldr w16, [x15, #0xc]
    movz w17, #0x4801
    movk w17, #0x5247, lsl #16
    cmp w16, w17
    b.ne .Ldefault_boot_selection
    ldr w16, [x15, #0x10]
    orr w17, w13, #0x100000
    cmp w16, w17
    b.ne .Ldefault_boot_selection
    ldr w16, [x15, #0x14]
    mov x17, xzr
    movn w18, #0x0

    /* Validate the bounded 28-byte configuration prefix using the existing CRC32 polynomial. */
.Lcheck_policy_crc_byte:
    add x0, x15, x17
    ldurb w0, [x0, #-8]
    eor w18, w18, w0
    movz w0, #0x8
.Lcheck_policy_crc_bit:
    sbfx w1, w18, #0, #1
    subs w0, w0, #1
    and w1, w1, w12
    eor w18, w1, w18, lsr #1
    b.ne .Lcheck_policy_crc_bit
    add x17, x17, #1
    cmp x17, #0x1c
    b.ne .Lcheck_policy_crc_byte
    eor w16, w18, w16
    cmn w16, #1
    b.eq .Lread_boot_selection
.Ldefault_boot_selection:
    mov w15, wzr
    mov w17, wzr
    mov w16, wzr

    /* Select the stock/Full OG or the matched Binned payload source. */
.Lselect_og_runtime:
    movz w10, #0x90c, lsl #16
    and w17, w17, #6
    mov x9, xzr
    add w10, w10, w15, lsl #18
    cmp w17, #4
    movz w17, #0x8000
    movk w17, #0x904, lsl #16
    orr w18, wzr, #0x3fff8
    csel w10, w10, w17, eq
    movz w17, #0x7c, lsl #16
.Lcopy_og_runtime:
    ldr x0, [x9, w10, uxtw]
    add x1, x9, #8
    cmp x9, x18
    str x0, [x9, x17]
    mov x9, x1
    b.lo .Lcopy_og_runtime
    add x8, x8, #0x20, lsl #12
    orr w9, wzr, #0x7fffc0
.Lclean_og_runtime:
    add x8, x8, #0x40
    dc civac, x8
    cmp x8, x9
    b.lo .Lclean_og_runtime
    movz w9, #0x3648
    dsb sy
    mov x8, xzr
    movk w9, #0x4349, lsl #16
    str w9, [x11]
    str w14, [x11, #4]
    str w15, [x11, #8]
    ldr w9, [x11, #8]
    mvn w9, w9
    str w9, [x11, #0xc]
    movz w9, #0xe903
    movk w9, #0x3b30, lsl #16
    str w16, [x11, #0x10]
    str w9, [x11, #0x14]
    movn w9, #0x0
    str w13, [x11, #0x18]

    /* Maintain the inherited HQ boolean policy record used by the sampler publisher. */
.Lderive_legacy_hq_crc_byte:
    ldrb w10, [x11, x8]
    eor w9, w9, w10
    movz w10, #0x8
.Lderive_legacy_hq_crc_bit:
    sbfx w13, w9, #0, #1
    subs w10, w10, #1
    and w13, w13, w12
    eor w9, w13, w9, lsr #1
    b.ne .Lderive_legacy_hq_crc_bit
    add x8, x8, #1
    cmp x8, #0x1c
    b.ne .Lderive_legacy_hq_crc_byte
    mvn w8, w9
    str w8, [x11, #0x1c]
    movz w8, #0x1fc0
    movk w8, #0x900, lsl #16
    dc civac, x8
    dsb sy
    ic ialluis
    dsb ish
    isb
    ret
.Lread_boot_selection:
    ldr w0, [x15]
    ldr w16, [x15, #8]
    and w17, w0, #7
    b .Lprepare_recognition_shadow
    mov w15, wzr
    b .Lselect_og_runtime

    /* V7.0 prepares the FINE recognition shadow for every valid boot selection. */
.Lprepare_recognition_shadow:
    and w15, w0, #1
    movz w0, #0x8000
    mov x18, xzr
    movk w0, #0xe155, lsl #16
.Lcopy_native_recognition_page:
    ldr x1, [x18, x0]
    add x2, x10, x18
    cmp x18, #0xff8
    sub x2, x2, #0xfc0
    add x18, x18, #8
    str x1, [x2]
    b.lo .Lcopy_native_recognition_page
    sub x18, x10, #1, lsl #12
.Lclean_native_recognition_page:
    add x18, x18, #0x40
    dc civac, x18
    cmp x18, x10
    b.lo .Lclean_native_recognition_page
    dsb sy
    mov x18, xzr

    /* Copy the already linked application redirection into the private shadow. */
.Lplace_recognition_redirection:
    add x0, x9, x18
    add x1, x10, x18
    add x18, x18, #4
    ldr w0, [x0, #0xff0]
    sub x1, x1, #0xbbc
    cmp x18, #0x10
    str w0, [x1]
    b.ne .Lplace_recognition_redirection
    movz w9, #0xd400
    movk w9, #0x73, lsl #16
    dc civac, x9
    dsb sy
    b .Lselect_og_runtime
.size combined_early_prepare, . - combined_early_prepare
.space 0x2000 - (. - combined_early_prepare)
