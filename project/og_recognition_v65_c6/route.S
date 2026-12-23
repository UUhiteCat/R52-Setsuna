/* FW1.3.2 RawPost recognition-port setup, between the stock filter setup
 * and the remainder of the stock constructor. x19 is its live context. */
.section .route_entry,"ax"
.global recognition_route_entry
recognition_route_entry:
    ldr x0, [x29, #8]
    bl recognition_route_for_init
    ldr x16, =0xe159ab60
    blr x16
    ldr x16, =0xe159abd0
    blr x16
    ldr w0, [x19, #0x4c]
    ldr x16, =0xe1558414
    br x16
    .ltorg
