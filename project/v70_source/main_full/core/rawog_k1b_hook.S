.section .text.hook,"ax"
.align 2
.global rawog_ds_hook
.type rawog_ds_hook,%function
/* Entered from the patched first instructions of E0C41590 (w0 = lvcap). lvcap 54 (8K RAW 29.97p) is reported as the "DS path" class (2)
 * regardless of its sensor mode, and the first such query triggers the one-shot Radon sensor-map sync (C, guarded, never at boot).
 * The stock function clobbers every caller-saved register, so callers rely on nothing but x19+/sp; every other lvcap runs the displaced
 * stock instructions. */
rawog_ds_hook:
 cmp w0,#54
 b.ne 1f
 stp x29,x30,[sp,#-16]!
 mov x29,sp
 bl rawog_radon_sync_once
 ldp x29,x30,[sp],#16
 mov w0,#2
 ret
1:
 stp x29,x30,[sp,#-0x20]!
 mov x29,sp
 str x19,[sp,#0x10]
 mov x16,#0x159c
 movk x16,#0xe0c4,lsl #16
 br x16
.size rawog_ds_hook,.-rawog_ds_hook

.ltorg
