.section .sampler_dispatch,"ax"
.balign 16
.global beta_sampler_dispatch, beta_hq_sampler_tail
beta_sampler_dispatch:
    /* The patched native entry saved x16/x17. Preserve the original LR/SP
     * seen by the HQ sampler's caller checks. Non-RAW enters the complete
     * HQ mux (416600), including current-context/EIS/CP qualification.
     */
    ldr w16,[x0,#8]
    cmp w16,#10
    b.eq vertical_raw
    cmp w16,#11
    b.eq vertical_raw
    ldp x16,x17,[sp],#16
    ldr x16,hq_sampler
    br x16
vertical_raw:
    ldr x16,vertical_sampler
    br x16
.balign 8
hq_sampler: .quad 0x416600
vertical_sampler: .quad 0x7d7000

.balign 16
beta_hq_sampler_tail:
    /* The HQ trampoline replayed the first12 native bytes. V11 occupies24
     * bytes at that entry, so replay the remaining native12 here.
     */
    mov x5,x0
    mov x2,x6
    mov w3,#0
    ldr x16,native_sampler_continue
    br x16
.balign 8
native_sampler_continue: .quad 0xe0c60228
