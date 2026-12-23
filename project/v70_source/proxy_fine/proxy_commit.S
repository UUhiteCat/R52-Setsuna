/* FW1.3.2 native Main+Proxy SET continuation at E091BF54.
 * w19 = resolved main size; w21 = original focused field / SET event.
 * Reuse the existing FINE admission only when this main catalog has aliases.
 * The native secondary lookup/set chain must still run after the main setter.
 */
.text
.balign 4
.global proxy_main_commit
.type proxy_main_commit,%function
proxy_main_commit:
    stp x29, x30, [sp, #-16]!
    adr x8, first_alias
    ldrb w8, [x8]
    cbz w8, native_main
    mov w0, w19
    bl og_size_primary_commit_admit
    cbz w0, reject
native_main:
    mov w0, w19
    ldr x16, main_setter
    blr x16
    mov w0, w19
    ldr x16, proxy_lookup
    blr x16
    ldp x29, x30, [sp], #16
    ldr x16, native_continue
    br x16
reject:
    ldp x29, x30, [sp], #16
    ldr x16, native_leave
    br x16
.balign 8
main_setter: .quad 0xe0b337c0
proxy_lookup: .quad 0xe0b33d50
native_continue: .quad 0xe091bf64
native_leave: .quad 0xe091be84
.size proxy_main_commit, .-proxy_main_commit
