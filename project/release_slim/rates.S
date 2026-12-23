// Main FW 1.3.2. Canon can publish and focus the rate strip again after
// the parent handler has already applied the Full draft's disabled tint.
// Use the child choice callback inside the existing GUI batch. Only revisit
// a published high-rate item, so we never rebuild an incomplete list here.
.text
.global after_choice, tint_and_paint
after_choice:
    stp x29, x30, [sp,#-16]!
    bl focused_field
    cmp w0, #4
    b.ne summary
    bl frequency
    cmp w0, #1
    b.hi summary
    adrp x8, high_flags
    add x8, x8, :lo12:high_flags
    ldr w8, [x8,w0,uxtw #2]
    cmp w8, #1
    b.ne summary
    bl draw_rates
summary:
    ldp x29, x30, [sp],#16
    b show_summary

// draw_rates has resolved Full from the staged key. Its original tail
// supplies x0=chooser view, w1=first item, w2=disabled, x3=tint service.
// Invalidate only that chooser, leaving the enclosing batch to its owner.
tint_and_paint:
    stp x0, x30, [sp,#-16]!
    blr x3
    ldp x0, x30, [sp],#16
    b paint
