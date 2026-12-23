/* The parent has already saved LR and x19-x22 and validated x8=PO,x9=AE.
 * Preserve the live caller-saved inputs. x10 carries the selected drive to
 * the original output store, w20 accumulates the unchanged guard mask. */
.section .drive_entry,"ax"
.global drive_entry
drive_entry:
    stp x8, x9, [sp, #-32]!
    str x1, [sp, #16]
    mov x0, x8
    mov x1, x9
    bl resolve_drive
    mov w10, w0
    lsr x11, x0, #32
    orr w20, w20, w11
    ldr x1, [sp, #16]
    ldp x8, x9, [sp], #32
    b drive_resume
