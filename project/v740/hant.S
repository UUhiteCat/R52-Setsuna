/* FW132. Existing null/tag checks and property load run before every entry.
 * The incoming W register is the unsigned byte minus 12, known nonzero.
 * Reuse the old English continuation for everything except 13. Never
 * change flags in a selection gate. Some callers still consume a CSEL. */
.section .hant,"ax"
.macro gate id,reg
.global h_\id
h_\id:
    sub w\reg,w\reg,#1
    cbnz w\reg,english_\id
.endm

.macro literal id,reg,label
    gate \id,\reg
    adr x\reg,\label
    b resume_\id
.endm
#include "gates.inc"

/* The status tables keep each of the 16 original records in the same order. */
gate 3bb730,8
    ldr w8,=0x3bf438
    sub x0,x0,x8
    adr x8,tc_dgo_rows
    add x0,x0,x8
    ret
gate 3d2260,8
    adr x8,tc_results
    b result_search

/* Slot zero alone gets a new caption. Use the existing 17-entry view. */
gate 3dd6d4,11
    adr x11,lut_view
    mov x12,x0
    mov x0,x11
    mov w13,w10
1:  ldp x8,x9,[x12],#16
    ldr x14,[x12],#8
    stp x8,x9,[x11],#16
    str x14,[x11],#8
    subs w13,w13,#1
    b.ne 1b
    adr x11,tc_off_canon
    str x11,[x0,#8]
    b english_3dd6d4

/* Existing Q cache 0=English and 1=Simplified. Use 2 for Traditional. */
gate 3d516c,8
    mov w8,#2
    b q_cache

/* Same caption and Auto matching as in C3. Reuse its byte-count loop. */
gate 7b32d0,8
    cmp w2,#0x70
    b.ne 1f
    adr x4,tc_speed
    adr x8,tc_recover
    cmp w1,#0
    csel x4,x4,x8,eq
    b length_loop
1:  cbnz w1,english_7b32d0
    cmp w2,#0x1e4
    b.ne english_7b32d0
    ldrb w8,[x4]
    cmp w8,#65
    b.ne 2f
    adr x4,tc_auto
    b length_loop
2:  cmp w8,#60
    b.ne english_7b32d0
    ldrb w8,[x4,#1]
    cmp w8,#65
    b.ne english_7b32d0
    adr x4,tc_auto_edit
    b length_loop
.ltorg
#include "text.inc"
