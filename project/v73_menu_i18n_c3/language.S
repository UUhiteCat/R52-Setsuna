/* Main FW1.3.2. Called only by our V7.3 UI, never by a property setter.
 * GUI property index 0x296, layout byte 4*0x296. The model may be absent
 * early in startup. LDR/CBZ/SUB preserve NZCV across the caller's CSEL.
 * The drawing subsystem's transient language override is deliberately unused.
 */
.text
.macro zh_or r,other
    ldr w\r, =0x255650
    ldr x\r,[x\r]
    cbz x\r,\other
    tbnz x\r,#0,\other
    ldr x\r,[x\r]
    cbz x\r,\other
    tbnz x\r,#0,\other
    ldrb w\r,[x\r,#0xa58]
    sub w\r,w\r,#12
    cbnz w\r,\other
.endm
.macro pick site,reg,en,zh
.global at_\site
at_\site:
    zh_or \reg,1f
    adr x\reg,\zh
    b next_\site
1:  ldr w\reg,=\en
    b next_\site
.endm

/* Generated from the text catalog. Only loads in the visible menu are
 * replaced. Each one defines precisely its original destination register. */
#include "selectors.inc"
.ltorg

/* Native option rows are 24 bytes. Return an immutable parallel view of
 * the same DGO pair chosen by the existing state machine. */
.global at_3bb730
at_3bb730:
    zh_or 8,1f
    ldr w8,=0x3bf438
    sub x0,x0,x8
    adr x8,dgo_zh
    add x0,x0,x8
1:  ret

/* Translate the status at GUI delivery, not in the file service. Look up
 * only built-in pointers, never compare user files by name or contents. */
.global at_3d2260
at_3d2260:
    zh_or 8,2f
    adr x8,results_zh
1:  ldp x9,x10,[x8],#16
    cbz x9,2f
    cmp x0,x9
    b.ne 1b
    mov x0,x10
2:  ret

/* The ready and not-ready native option queries. Leave the LUT storage
 * service and its application model untouched. Copy at most 17 options. */
.global at_3dd6d4
at_3dd6d4:
    csel x0,x9,x8,eq
    zh_or 11,2f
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
    adr x11,zh_off_canon
    str x11,[x0,#8]
2:  b next_3dd6d4

/* Slot zero appears independently in the menu summary, list and Q.
 * Other slots use the original name pointer, even for English-like names. */
.macro name site,reg,base,idx
.global at_\site
at_\site:
    cbnz w\idx,1f
    zh_or \reg,2f
    adr x\reg,zh_off_canon
    b next_\site
1:  ldr x\reg,[x\base,#0x1228]
    b next_\site
2:  ldr w\reg,=0x3d5ee8
    b next_\site
.endm
name 3dd668,2,8,0
name 3fbc60,9,9,21
name 3d4628,9,9,21

/* Existing Q widgets can survive a language switch. On a language change
 * reuse the original title update block, invalidate the strip once, and
 * let the original painter update the chosen item. No repeated painting. */
.global at_3d516c
at_3d516c:
    zh_or 8,1f
    mov w8,#1
    b 2f
1:  mov w8,#0
2:  adr x10,q_language
    ldrb w11,[x10]
    b.ne 3f
    cmp w11,w8
    b.ne 4f
    b next_3d516c
4:  strb w8,[x10]
    ldr w10,=0x3debcc
    mov w11,#1
    str w11,[x10]
    mov x19,x0
    ldr w21,=0xe064d8d0
    b q_title
3:  strb w8,[x10]
    b q_new

/* Do not split a multibyte filename at the existing 26-byte Q limit.
 * The original code appends up to three dots and one NUL. */
.global at_3d4644
at_3d4644:
1:  ldrb w11,[x9,w8,uxtw]
    and w11,w11,#0xc0
    cmp w11,#0x80
    b.ne 2f
    cbz w8,2f
    sub w8,w8,#1
    b 1b
2:  ldrb w9,[x9,w8,uxtw]
    b next_3d4644

/* B024 inlines English caption lengths in two paths. The common text
 * submit receives the replacement and its byte count including NUL. */
.global at_7b32d0
at_7b32d0:
    str x30,[sp,#-64]!
    zh_or 8,4f
    cmp w2,#0x70
    b.ne 1f
    adr x4,zh_speed
    adr x8,zh_recover
    cmp w1,#0
    csel x4,x4,x8,eq
    b 3f
1:  cbnz w1,4f
    cmp w2,#0x1e4
    b.ne 4f
    ldrb w8,[x4]
    cmp w8,#65
    b.ne 2f
    adr x4,zh_auto
    b 3f
2:  cmp w8,#60
    b.ne 4f
    ldrb w8,[x4,#1]
    cmp w8,#65
    b.ne 4f
    adr x4,zh_auto_edit
3:  mov w5,#0
5:  ldrb w8,[x4,w5,uxtw]
    add w5,w5,#1
    cbnz w8,5b
4:  b next_7b32d0
.ltorg

/* FW132 ListView descriptors store row id, span and disabled as separate
 * words. W29 holds the precomputed boolean and W9 is already 1 here.
 * Keep the one-row span even in a full slot list or an empty library.
 * The original STP at 0x3fc1b0 still supplies id and span after this. */
.global at_3fc1a8
at_3fc1a8:
    str w29,[sp,#0x68]
    b next_3fc1a8

/* The zero-slot branch used to copy the five-letter brand summary.
 * Point the common NUL terminator at the start of the second column.
 * The label in column one and the E/S/C formatting of real slots stay. */
.global at_3fbd0c
at_3fbd0c:
    mov x9,x20
    b finish_empty_summary

/* Unified immutable text catalog and stock-compatible option tables. */
#include "strings.inc"
.section .l10n_state,"aw",%nobits
.balign 8
.global lut_view, q_language
lut_view: .space 408
q_language: .space 1
