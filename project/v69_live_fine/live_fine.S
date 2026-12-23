// FW1.3.2 / V6.9 OG Proxy C5. Called inside the validated Card 1 SET path. The saved
// selection on the caller's stack carries the complete applied mask.
.text
.global confirmed, publish_epoch, prepare_record
confirmed:
    cmp w9, #16                     // NTSC owner range
    b.hi legacy_confirm
    bl movie_main_size
    cmp w0, w19                     // same native size, only sampling changes
    b.ne legacy_confirm_reload
    ldr w20, [sp, #0x10]
    eor w20, w20, #1
    mov w0, w20
    ldr w1, [sp,#0xc]
    bl fine_request
    b admit_end

// The stock poll has already matched the size, context and revision. The
// two Fine editor paths share the same request callback. PAL uses V6.9.
.global after_size
after_size:
    adr x9, confirmation
    ldrb w9, [x9,#8]
    cmp w9, #16
    b.hi stock_feature
    ldr w0, [sp,#0x18]
    eor w0, w0, #1
    ldr w1, [sp,#0x14]
fine_request:
    stp x29, x30, [sp,#-16]!
    mov w2, #1
    bl request_mask
after_request:
    ldp x29, x30, [sp],#16
    ret
legacy_confirm_reload:
    adr x8, confirmation
    ldrb w9, [x8,#11]
legacy_confirm:
    strb w9, [x8,#8]
    b legacy_continue

// This hook runs only after the ordinary request compare-and-swap succeeded.
// Set the runtime policy before notifying persistence or the GUI lock worker.
// Their existing save and release semantics remain in effect.
.global confirmed_request
confirmed_request:
    ldr x8, [sp]                    // original caller saved by request_mask
    adr x9, after_request
    cmp x8, x9
    b.ne notify_store
    and w8, w19, #1
    mov w9, #28
    mov w10, #55
    cmp w8, #0
    csel w9, w10, w9, ne
    orr x8, x8, x9, lsl #32
    adr x9, wanted_pair
    stlr x8, [x9]
    stp x29, x30, [sp, #-16]!
    bl mark_applied                 // publish runtime HQ policy and revision
    ldp x29, x30, [sp], #16
    mov w0, w19
    mov w1, w20
    b notify_store

// The current source is still protected by the odd writer generation.
// Publish the matching bit and capture route with one aligned store.
publish_epoch:
    stp x16, x17, [sp, #-16]!
    adr x16, wanted_pair
    ldar x16, [x16]
    cbz x16, 1f
    ldr x17, =0x443400
    stlr x16, [x17]
1:  ldp x16, x17, [sp], #16
.global epoch_store
epoch_store:
    stlr x11, [x10]
    b epoch_continue

// Normal Record's PrepMovieRec handler. Its mode-change reason bit 27
// defers the GUI's prepare-complete until the native change completion.
prepare_record:
    stp x29, x30, [sp, #-0x30]!
    mov x29, sp
    stp x19, x20, [sp, #16]
    mov x19, x0
    adr x16, wanted_pair
    ldar x16, [x16]
    cbz x16, 2f
    ldr w16, [x19,#0x2e4]
    cbz w16, 2f
    ldr x16, =0xe1413c40
    blr x16
    ldr w16, [x0,#0x250]
    ldrb w17, [x0,#0x25f]
    cmp w17, #3
    ccmp w17, #5, #4, ne
    mov w20, #5994
    ccmp w16, w20, #0, eq
    cset w20, eq
    ldr x16, =0xe1413cc0
    blr x16
    cbz w20, 2f
    mov x0, x19
    ldr x16, =0xe0c49b40
    blr x16
2:  mov x0, x19
    ldr x16, =0xe0c49a10
    br x16
.ltorg
// The worker already checked the journal and matched its durable revision.
// After a successful live save, further ticks must leave the GUI released.
// A new selection or an incomplete save still takes the full guarded path.
.global saved_live_selection
saved_live_selection:
    adr x8, wanted_pair
    ldar x8, [x8]
    cbz x8, need_guard
    ldr w8, [x19,#0x34]            // previous worker result: idle
    cmp w8, #2
    b.ne need_guard
    ldr w8, [x19,#0x80]            // paired image receipt valid
    cbz w8, need_guard
    ldr w8, [x19,#0x90]            // paired image error
    cbnz w8, need_guard
    ldr w8, [sp,#0x18]             // applied value valid
    cbz w8, need_guard
    ldr x8, [sp,#8]                // snapshot: requested mask and revision
    ldr x9, [sp,#0x10]             // snapshot: applied mask and revision
    cmp x8, x9
    b.ne need_guard
    ldp w9, w10, [x19,#0x84]       // image receipt: mask and revision
    orr x9, x9, x10, lsl #32
    cmp x8, x9
    b.eq worker_idle
need_guard:
    ldr x8, [x19,#0x10]            // original idle_acquire callback load
    b worker_acquire

// Card 1 resolution icon on initial presentation and cursor movement.
// Canon's renderer accepts 627 to draw the native cursor icon directly.
// Only use that rendering path for a published NTSC 60p Fine alias.
.global resolution_header
resolution_header:
    adr x8, confirmation
    ldrb w9, [x8,#10]              // first appended alias
    cbz w9, draw_size
    mov w10, #0x12c0
    movk w10, #0x11, lsl #16
    ldp w11, w12, [x10]
    cmp w12, #4
    b.ne draw_size
    cmp w11, #5
    ccmp w11, #8, #4, ne
    b.ne draw_size
    mov w10, #0xda60
    movk w10, #0x26, lsl #16
    ldr w11, [x10]
    cmp w11, #200
    b.hi draw_size
    add x10, x10, #8
    add x10, x10, x9, lsl #4
header_alias:
    cmp w9, w11
    b.hs draw_size
    ldr w12, [x10], #16
    add w9, w9, #1
    cmp w12, w0
    b.ne header_alias
    mov w0, #627
draw_size:
    mov w16, #0x97d0
    movk w16, #0xe091, lsl #16
    br x16
.balign 8
.global wanted_pair
wanted_pair: .quad 0
