// R5 Mark II FW1.3.2, Slim2 Main, existing Card 1 bank.
// The list has already passed native postfilters. Validate every row against
// the original catalog, but enforce the Full rate limit on the *target*.
// At the normal footer a high target under Full still has no admission.
// Only an active Apply to Native/Binned may use the high-rate tuple.
.text
.global rate_policy, proxy_footer, ratio_wait, wait_state
rate_policy:
    mov w1, #2                     // validate other rows as catalog members
    cmp w22, w21                   // row ID vs target
    b.ne done
    cmp w19, #1                    // boot mode is Full
    b.ne done
    mov w1, #1
    ldr w10, [x24,#8]              // low rates keep the Full policy
    cmp w10, #6
    b.hs done
    ldr w10, [sp,#0xa0]            // saved x20: movie_fine_commit event
    cbnz w10, done                 // only the Apply and readback calls pass 0
    adr x11, editor
    ldr x10, [x11,#72]             // picker.submitting
    add x12, x11,#80               // &editor.request
    cmp x10, x12
    b.ne done
    ldr x10, [x12]
    cbz x10, done
    ldr x12, [x11]
    cmp x10, x12
    b.ne done
    ldr w10, [x11,#88]             // request.native
    cmp w10, w21
    b.ne done
    ldr w10, [x11,#28]             // source.staged_icon
    cmp w10, #4
    b.hs done
    and w10, w10, #1
    ldr w11, [x24,#4]
    cmp w10, w11
    cinc w1, w1, eq
done:
    b policy_continue

// The alternate stock main+proxy footer bypasses the normal footer for
// non-Fine menus. Do not let it submit a high RAW row under active Full.
proxy_footer:
    cbnz w8, fine_alias
    sub w8, w19, #8
    cmp w8, #1
    b.ls raw_high
    sub w8, w19, #71
    cmp w8, #3
    b.hi stock_proxy
raw_high:
    bl boot_mode
    cmp w0, #1
    b.eq proxy_reject
    b stock_proxy

// Only a live, already-applied ratio revision is eligible. The worker is
// single-owner; an unchanged pending restart or Fine save takes the old path.
// An unacknowledged request must not keep Record disabled indefinitely.
ratio_wait:
    ldr w8, lens_revision
    cbz w8, normal
    ldr w9, [sp,#12]
    cmp w8, w9
    b.ne normal
    ldr w9, [sp,#24]
    cbz w9, normal
    ldp x9, x10, [sp,#8]           // selection: request/rev and applied/rev
    cmp x9, x10
    b.ne normal
    adr x9, wait_state
    ldp w10, w11, [x9]
    cmp w8, w10
    csel w11, w11, wzr, eq
    cmp w11, #8                    // eight unchanged 100 ms worker passes
    b.hi stopped
    b.eq expire
    add w11, w11, #1
    stp w8, w11, [x9]
normal:
    ldr x8, [x19,#0x10]            // original idle_acquire, all checks intact
    b worker_continue
expire:
    add w11, w11, #1
    stp w8, w11, [x9]
    ldr x10, [x19]
    ldr w10, [x10,#12]            // guard revision, do not cancel a later one
    cmp w10, w8
    b.ne stopped
    b worker_release_failed         // withdraw own request via normal GUI pump
stopped:
    b worker_failed                 // no retries until another selection
.balign 8
wait_state: .word 0,0
