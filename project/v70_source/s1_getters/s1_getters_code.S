/* V7.0 S1 conditional getters: recovered readable Thumb-2 source.
 * Fixed layout is position independent; installed pointers are dynamic-base + 1/0x41/0x81/0xc1.
 * Only instructions are reproduced here. Parameter records are named source data in getters_parameters.json.
 * Recovered against the accepted V7.0 artifact; build never reads an application BIN. */
.syntax unified
.cpu cortex-a9
.thumb
.section .getters,"ax",%progbits
.global getters_start
getters_start:

.org 0x0, 0
/* r0 = current job. Preserve r9/r10/r11, retain job, module base and complemented job as a call-context token. */
call_native_head:
    push.w {sb, sl, fp, lr} // +0x0000
    mov sb, r0 // +0x0004
    subw sl, pc, #8 // +0x0006
    mvn.w fp, sb // +0x000a
    movw ip, #0x5d7b // +0x000e
    movt ip, #0x401 // +0x0012
    blx ip // +0x0016
    pop.w {sb, sl, fp, pc} // +0x0018

.org 0x40, 0
/* Same call-context ABI around Canon direct-parameter lookup. */
call_native_direct:
    push.w {sb, sl, fp, lr} // +0x0040
    mov sb, r0 // +0x0044
    subw sl, pc, #0x48 // +0x0046
    mvn.w fp, sb // +0x004a
    movw ip, #0xf51f // +0x004e
    movt ip, #0x401 // +0x0052
    blx ip // +0x0056
    pop.w {sb, sl, fp, pc} // +0x0058

.org 0x80, 0
/* Replay the intercepted Canon head getter prologue, then choose a private head or its native fallback. */
intercept_head_lookup:
    push {lr} // +0x0080
    movs r1, #0x38 // +0x0082
    sub sp, #0x3c // +0x0084
    mov r0, sp // +0x0086
    movw ip, #0xffe5 // +0x0088
    movt ip, #0xe03d // +0x008c
    blx ip // +0x0090
    movw r0, #0xdb34 // +0x0092
    movt r0, #0 // +0x0096
    ldr r0, [r0, #0x14] // +0x009a
    bl head17_18_or_16 // +0x009c
    movw ip, #0x6b15 // +0x00a0
    movt ip, #0xe056 // +0x00a4
    bx ip // +0x00a8

.org 0xc0, 0
/* Replay the intercepted Canon direct getter prologue; store the selected table in the original native slot. */
intercept_direct_lookup:
    push {r4, r5, r6, r7, lr} // +0x00c0
    mov r6, r1 // +0x00c2
    sub sp, #0x94 // +0x00c4
    mov r4, r0 // +0x00c6
    movs r1, #0x20 // +0x00c8
    mov r0, sp // +0x00ca
    movw ip, #0xffe5 // +0x00cc
    movt ip, #0xe03d // +0x00d0
    blx ip // +0x00d4
    movs r1, #0x20 // +0x00d6
    add r0, sp, #0x70 // +0x00d8
    movw ip, #0xffe5 // +0x00da
    movt ip, #0xe03d // +0x00de
    blx ip // +0x00e2
    movs r1, #0x28 // +0x00e4
    add r0, sp, #0x20 // +0x00e6
    movw ip, #0xffe5 // +0x00e8
    movt ip, #0xe03d // +0x00ec
    blx ip // +0x00f0
    movs r1, #0x28 // +0x00f2
    add r0, sp, #0x48 // +0x00f4
    movw ip, #0xffe5 // +0x00f6
    movt ip, #0xe03d // +0x00fa
    blx ip // +0x00fe
    ldr r0, [r4, #0x14] // +0x0100
    bl direct17_18_or_16 // +0x0102
    movw r5, #0xdc48 // +0x0106
    movt r5, #0 // +0x010a
    str r0, [r5, #0x74] // +0x010e
    movw ip, #0xad63 // +0x0110
    movt ip, #0xe057 // +0x0114
    bx ip // +0x0118

.org 0x140, 0
/* Profile 16 is private only when the saved caller context and current job both match. */
head16_or_native:
    push {r0, r1, r2, r3, r4, lr} // +0x0140
    cmp r0, #0x10 // +0x0142
    bne.n L_0158 // +0x0144
    bl validate_call_context // +0x0146
    cmp r0, #1 // +0x014a
    bne.n L_0158 // +0x014c
    pop.w {r0, r1, r2, r3, r4, lr} // +0x014e
    addw r0, pc, #0x2ac // +0x0152
    bx lr // +0x0156
L_0158:
    pop.w {r0, r1, r2, r3, r4, lr} // +0x0158
    movw ip, #0x64e5 // +0x015c
    movt ip, #0xe058 // +0x0160
    bx ip // +0x0164

.org 0x180, 0
/* Same admission as head16, returning the private direct-parameter record. */
direct16_or_native:
    push {r0, r1, r2, r3, r4, lr} // +0x0180
    cmp r0, #0x10 // +0x0182
    bne.n L_0198 // +0x0184
    bl validate_call_context // +0x0186
    cmp r0, #1 // +0x018a
    bne.n L_0198 // +0x018c
    pop.w {r0, r1, r2, r3, r4, lr} // +0x018e
    addw r0, pc, #0x2ac // +0x0192
    bx lr // +0x0196
L_0198:
    pop.w {r0, r1, r2, r3, r4, lr} // +0x0198
    movw ip, #0x6765 // +0x019c
    movt ip, #0xe058 // +0x01a0
    bx ip // +0x01a4

.org 0x1c0, 0
/* Validate the token installed by call_native_head/direct; reject an unrelated caller. */
validate_call_context:
    subw r1, pc, #0x1c4 // +0x01c0
    cmp sl, r1 // +0x01c4
    bne.n L_01d4 // +0x01c6
    mvn.w r1, sb // +0x01c8
    cmp fp, r1 // +0x01cc
    bne.n L_01d4 // +0x01ce
    mov r0, sb // +0x01d0
    b.n matches_private43 // +0x01d2
L_01d4:
    movs r0, #0 // +0x01d4
    bx lr // +0x01d6

.org 0x200, 0
/* Genzo 0x43 / profile 16 with V7 breathing graph 0 or 1. All original tuple checks remain. */
matches_private43:
    cmp r0, #0 // +0x0200
    beq.n private43_no // +0x0202
    tst.w r0, #3 // +0x0204
    bne.n private43_no // +0x0208
    ldr r1, [r0, #0x28] // +0x020a
    cmp r1, #0x43 // +0x020c
    bne.n private43_no // +0x020e
    ldr r1, [r0, #0x2c] // +0x0210
    cmp r1, #0x10 // +0x0212
    bne.n private43_no // +0x0214
    ldr r1, [r0, #0x1c] // +0x0216
    cmp r1, #1 // +0x0218
    bhi.n private43_no // +0x021a
    ldr r1, [r0, #0x38] // +0x021c
    cmp r1, #0 // +0x021e
    bne.n private43_no // +0x0220
    ldr.w r1, [r0, #0x240] // +0x0222
    cmp r1, #1 // +0x0226
    bne.n private43_no // +0x0228
    ldr.w r1, [r0, #0x244] // +0x022a
    cmp r1, #0 // +0x022e
    bne.n private43_no // +0x0230
    b.w private43_rate_family // +0x0232
    movw r2, #0x176a // +0x0236
    cmp r1, r2 // +0x023a
    bne.n private43_no // +0x023c
L_023e:
    ldrb.w r1, [r0, #0x2bf] // +0x023e
    b.w accept_dci_or_uhd // +0x0242
L_0246:
    push {r0, lr} // +0x0246
    movs r1, #0x7f // +0x0248
    bl matches_seven_formats // +0x024a
    cmp r0, #0 // +0x024e
    pop.w {r0, lr} // +0x0250
    beq.n L_0266 // +0x0254
check_postdev:
    ldrb.w r1, [r0, #0x2e4] // +0x0256
    cmp r1, #5 // +0x025a
    bne.n private43_no // +0x025c
    movs r0, #1 // +0x025e
    bx lr // +0x0260
private43_no:
    movs r0, #0 // +0x0262
    bx lr // +0x0264
L_0266:
    b.w fallback_hdr_profile // +0x0266

.org 0x300, 0
/* Ordinary internal size IDs 3 and 5 identify DCI and UHD in this context. */
accept_dci_or_uhd:
    cmp r1, #5 // +0x0300
    beq.n L_0308 // +0x0302
    cmp r1, #3 // +0x0304
    bne.n L_030c // +0x0306
L_0308:
    b.w L_0246 // +0x0308
L_030c:
    b.w private43_no // +0x030c

.org 0x340, 0
/* Cross-check graph/profile pairing before the format-tuple matcher. */
classify_current_graph:
    cmp r3, #5 // +0x0340
    beq.n L_0384 // +0x0342
    cmp r3, #3 // +0x0344
    bne.n L_0388 // +0x0346
    push {r3} // +0x0348
    ldr r2, [r0, #0x28] // +0x034a
    subs r2, #0x43 // +0x034c
    cmp r2, #2 // +0x034e
    bhi.n L_037e // +0x0350
    ldr r3, [r0, #0x2c] // +0x0352
    subs r3, #0x10 // +0x0354
    cmp r3, r2 // +0x0356
    bne.n L_037e // +0x0358
    ldr r3, [r0, #0x1c] // +0x035a
    cmp r2, #0 // +0x035c
    beq.n L_0366 // +0x035e
    cmp r3, #1 // +0x0360
    bne.n L_037e // +0x0362
    b.n L_036a // +0x0364
L_0366:
    cmp r3, #1 // +0x0366
    bhi.n L_037e // +0x0368
L_036a:
    ldr r3, [r0, #0x38] // +0x036a
    cmp r3, #0 // +0x036c
    bne.n L_037e // +0x036e
    ldr.w r3, [r0, #0x32c] // +0x0370
    cmp r3, r2 // +0x0374
    bne.n L_037e // +0x0376
    pop {r3} // +0x0378
    b.w L_0e6c // +0x037a
L_037e:
    pop {r3} // +0x037e
    b.w format_no // +0x0380
L_0384:
    b.w L_0e6c // +0x0384
L_0388:
    b.w format_no // +0x0388

.org 0xe40, 0
/* Seven native format tuples; r1 is the accepted bit mask. Preserve all incoming work registers. */
matches_seven_formats:
    push.w {r1, r2, r3, r4, r5, r6, r7, r8, ip, lr} // +0x0e40
    cmp r0, #0 // +0x0e44
    beq.n format_no // +0x0e46
    tst.w r0, #3 // +0x0e48
    bne.n format_no // +0x0e4c
    add.w r4, r0, #0x2ac // +0x0e4e
    b.w format_rate_family // +0x0e52
    nop // +0x0e56
    cmp r3, r2 // +0x0e58
    bne.n format_no // +0x0e5a
    ldr r3, [r4, #4] // +0x0e5c
    movw r2, #0x176a // +0x0e5e
    cmp r3, r2 // +0x0e62
    bne.n format_no // +0x0e64
L_0e66:
    ldrb r3, [r4, #0x13] // +0x0e66
    b.w classify_current_graph // +0x0e68
L_0e6c:
    ldrb.w r3, [r4, #0x38] // +0x0e6c
    cmp r3, #5 // +0x0e70
    bne.n format_no // +0x0e72
    ldr r3, [r4, #0x34] // +0x0e74
    movw r2, #0xfffe // +0x0e76
    movt r2, #0xffff // +0x0e7a
    tst r3, r2 // +0x0e7e
    bne.n hdr_format_mask // +0x0e80
L_0e82:
    ldr r5, [r4, #8] // +0x0e82
    ldr r6, [r4, #0xc] // +0x0e84
    ubfx r6, r6, #0, #0x18 // +0x0e86
    addw r2, pc, #0x2c // +0x0e8a
    movs r7, #7 // +0x0e8e
L_0e90:
    ldr r3, [r2] // +0x0e90
    cmp r5, r3 // +0x0e92
    bne.n L_0eaa // +0x0e94
    ldr r3, [r2, #4] // +0x0e96
    cmp r6, r3 // +0x0e98
    bne.n L_0eaa // +0x0e9a
    ldr.w ip, [r2, #8] // +0x0e9c
    tst.w ip, r1 // +0x0ea0
    beq.n format_no // +0x0ea4
    mov r0, ip // +0x0ea6
    b.n format_return // +0x0ea8
L_0eaa:
    adds r2, #0xc // +0x0eaa
    subs r7, #1 // +0x0eac
    bne.n L_0e90 // +0x0eae
format_no:
    movs r0, #0 // +0x0eb0
format_return:
    pop.w {r1, r2, r3, r4, r5, r6, r7, r8, ip, pc} // +0x0eb2
    nop // +0x0eb6

.org 0xf10, 0
/* HDR/extended case keeps the inherited six-format bit mask. */
hdr_format_mask:
    cmp r3, #0x10 // +0x0f10
    beq.n L_0f18 // +0x0f12
    cmp r3, #0x11 // +0x0f14
    bne.n L_0f26 // +0x0f16
L_0f18:
    ldr.w r2, [r0, #0x364] // +0x0f18
    cmp r2, #1 // +0x0f1c
    bne.n L_0f26 // +0x0f1e
    movs r1, #0x3f // +0x0f20
    b.w L_0e82 // +0x0f22
L_0f26:
    b.w format_no // +0x0f26

.org 0xf40, 0
/* PAL 50 or NTSC 59.94 exact nominal/actual/system tuple. */
private43_rate_family:
    ldr.w r1, [r0, #0x2ac] // +0x0f40
    movw r2, #0x1770 // +0x0f44
    cmp r1, r2 // +0x0f48
    beq.n L_0f68 // +0x0f4a
    movw r2, #0x1388 // +0x0f4c
    cmp r1, r2 // +0x0f50
    bne.n L_0f80 // +0x0f52
    ldr.w r1, [r0, #0x2b0] // +0x0f54
    cmp r1, r2 // +0x0f58
    bne.n L_0f80 // +0x0f5a
    ldrb.w r1, [r0, #0x2e8] // +0x0f5c
    cmp r1, #1 // +0x0f60
    bne.n L_0f80 // +0x0f62
    b.w L_023e // +0x0f64
L_0f68:
    ldr.w r1, [r0, #0x2b0] // +0x0f68
    movw r2, #0x176a // +0x0f6c
    cmp r1, r2 // +0x0f70
    bne.n L_0f80 // +0x0f72
    ldrb.w r1, [r0, #0x2e8] // +0x0f74
    cmp r1, #0 // +0x0f78
    bne.n L_0f80 // +0x0f7a
    b.w L_023e // +0x0f7c
L_0f80:
    b.w private43_no // +0x0f80

.org 0x1a10, 0
/* Retained HDR profile 16/17 fallback check for the exact current job fields. */
fallback_hdr_profile:
    ldr.w r1, [r0, #0x2e0] // +0x1a10
    cmp r1, #0x10 // +0x1a14
    beq.n L_1a1c // +0x1a16
    cmp r1, #0x11 // +0x1a18
    bne.n L_1a50 // +0x1a1a
L_1a1c:
    ldr.w r1, [r0, #0x364] // +0x1a1c
    cmp r1, #1 // +0x1a20
    bne.n L_1a50 // +0x1a22
    ldr.w r1, [r0, #0x2b4] // +0x1a24
    movw r2, #0x103 // +0x1a28
    cmp r1, r2 // +0x1a2c
    bne.n L_1a50 // +0x1a2e
    ldr.w r1, [r0, #0x2b8] // +0x1a30
    ubfx r1, r1, #0, #0x18 // +0x1a34
    movw r2, #0xa02 // +0x1a38
    movt r2, #2 // +0x1a3c
    cmp r1, r2 // +0x1a40
    bne.n L_1a50 // +0x1a42
    ldrb.w r1, [r0, #0x2bf] // +0x1a44
    cmp r1, #5 // +0x1a48
    bne.n L_1a50 // +0x1a4a
    b.w check_postdev // +0x1a4c
L_1a50:
    b.w private43_no // +0x1a50

.org 0x1a60, 0
/* PAL/NTSC rate validation shared by the seven-format matcher. */
format_rate_family:
    ldr r3, [r4] // +0x1a60
    movw r2, #0x1770 // +0x1a62
    cmp r3, r2 // +0x1a66
    beq.n L_1a84 // +0x1a68
    movw r2, #0x1388 // +0x1a6a
    cmp r3, r2 // +0x1a6e
    bne.n L_1a9a // +0x1a70
    ldr r3, [r4, #4] // +0x1a72
    cmp r3, r2 // +0x1a74
    bne.n L_1a9a // +0x1a76
    ldrb.w r3, [r4, #0x3c] // +0x1a78
    cmp r3, #1 // +0x1a7c
    bne.n L_1a9a // +0x1a7e
    b.w L_0e66 // +0x1a80
L_1a84:
    ldr r3, [r4, #4] // +0x1a84
    movw r2, #0x176a // +0x1a86
    cmp r3, r2 // +0x1a8a
    bne.n L_1a9a // +0x1a8c
    ldrb.w r3, [r4, #0x3c] // +0x1a8e
    cmp r3, #0 // +0x1a92
    bne.n L_1a9a // +0x1a94
    b.w L_0e66 // +0x1a96
L_1a9a:
    b.w format_no // +0x1a9a

.org 0x1b00, 0
/* Profiles 17/18 select the existing head17 record, otherwise use profile16/native. */
head17_18_or_16:
    push {r0, r1, r2, r3, r4, lr} // +0x1b00
    cmp r0, #0x11 // +0x1b02
    beq.n L_1b36 // +0x1b04
    cmp r0, #0x12 // +0x1b06
    bne.n L_1b48 // +0x1b08
    movw r3, #0xbf94 // +0x1b0a
    movt r3, #0x213 // +0x1b0e
    ldr r3, [r3] // +0x1b12
    cmp r3, #0 // +0x1b14
    beq.n L_1b48 // +0x1b16
    tst.w r3, #3 // +0x1b18
    bne.n L_1b48 // +0x1b1c
    add.w r3, r3, #0xa00 // +0x1b1e
    orr r3, r3, #1 // +0x1b22
    blx r3 // +0x1b26
    cmp r0, #1 // +0x1b28
    bne.n L_1b48 // +0x1b2a
    pop.w {r0, r1, r2, r3, r4, lr} // +0x1b2c
    subw r0, pc, #0xb34 // +0x1b30
    bx lr // +0x1b34
L_1b36:
    bl matches_private44 // +0x1b36
    cmp r0, #1 // +0x1b3a
    bne.n L_1b48 // +0x1b3c
    pop.w {r0, r1, r2, r3, r4, lr} // +0x1b3e
    subw r0, pc, #0xb44 // +0x1b42
    bx lr // +0x1b46
L_1b48:
    pop.w {r0, r1, r2, r3, r4, lr} // +0x1b48
    b.w head16_or_native // +0x1b4c

.org 0x1b80, 0
/* Profile18 uses the separately allocated direct18 record; profile17 uses the embedded record. */
direct17_18_or_16:
    push {r0, r1, r2, r3, r4, lr} // +0x1b80
    cmp r0, #0x11 // +0x1b82
    beq.n L_1bbc // +0x1b84
    cmp r0, #0x12 // +0x1b86
    bne.n L_1bce // +0x1b88
    movw r3, #0xbf94 // +0x1b8a
    movt r3, #0x213 // +0x1b8e
    ldr r3, [r3] // +0x1b92
    cmp r3, #0 // +0x1b94
    beq.n L_1bce // +0x1b96
    tst.w r3, #3 // +0x1b98
    bne.n L_1bce // +0x1b9c
    add.w r3, r3, #0xa00 // +0x1b9e
    orr r3, r3, #1 // +0x1ba2
    blx r3 // +0x1ba6
    cmp r0, #1 // +0x1ba8
    bne.n L_1bce // +0x1baa
    pop.w {r0, r1, r2, r3, r4, lr} // +0x1bac
    movw r0, #0xbf94 // +0x1bb0
    movt r0, #0x213 // +0x1bb4
    ldr r0, [r0] // +0x1bb8
    bx lr // +0x1bba
L_1bbc:
    bl matches_private44 // +0x1bbc
    cmp r0, #1 // +0x1bc0
    bne.n L_1bce // +0x1bc2
    pop.w {r0, r1, r2, r3, r4, lr} // +0x1bc4
    subw r0, pc, #0xb8c // +0x1bc8
    bx lr // +0x1bcc
L_1bce:
    pop.w {r0, r1, r2, r3, r4, lr} // +0x1bce
    b.w direct16_or_native // +0x1bd2

.org 0x1c00, 0
/* Profile17 admission for private Genzo 0x44. */
matches_private44:
    push {r4, lr} // +0x1c00
    subw r1, pc, #0xc04 // +0x1c02
    sub.w r1, r1, #0x1000 // +0x1c06
    cmp sl, r1 // +0x1c0a
    bne.n L_1c7e // +0x1c0c
    mvn.w r1, sb // +0x1c0e
    cmp fp, r1 // +0x1c12
    bne.n L_1c7e // +0x1c14
    mov r0, sb // +0x1c16
    cmp r0, #0 // +0x1c18
    beq.n L_1c7e // +0x1c1a
    tst.w r0, #3 // +0x1c1c
    bne.n L_1c7e // +0x1c20
    ldr r1, [r0, #0x28] // +0x1c22
    movw r2, #0x44 // +0x1c24
    cmp r1, r2 // +0x1c28
    bne.n L_1c7e // +0x1c2a
    ldr r1, [r0, #0x2c] // +0x1c2c
    movw r2, #0x11 // +0x1c2e
    cmp r1, r2 // +0x1c32
    bne.n L_1c7e // +0x1c34
    ldr r1, [r0, #0x1c] // +0x1c36
    movw r2, #1 // +0x1c38
    cmp r1, r2 // +0x1c3c
    bne.n L_1c7e // +0x1c3e
    ldr r1, [r0, #0x38] // +0x1c40
    movw r2, #0 // +0x1c42
    cmp r1, r2 // +0x1c46
    bne.n L_1c7e // +0x1c48
    ldr.w r1, [r0, #0x240] // +0x1c4a
    movw r2, #1 // +0x1c4e
    cmp r1, r2 // +0x1c52
    bne.n L_1c7e // +0x1c54
    ldr.w r1, [r0, #0x244] // +0x1c56
    movw r2, #0 // +0x1c5a
    cmp r1, r2 // +0x1c5e
    bne.n L_1c7e // +0x1c60
    ldr.w r1, [r0, #0x32c] // +0x1c62
    movw r2, #1 // +0x1c66
    cmp r1, r2 // +0x1c6a
    bne.n L_1c7e // +0x1c6c
    movs r1, #0x7f // +0x1c6e
    bl matches_seven_formats // +0x1c70
    cmp r0, #0 // +0x1c74
    beq.n L_1c7e // +0x1c76
    movs r0, #1 // +0x1c78
    pop.w {r4, pc} // +0x1c7a
L_1c7e:
    movs r0, #0 // +0x1c7e
    pop.w {r4, pc} // +0x1c80

.org 0x1e00, 0
/* Profile18 admission for private Genzo 0x45; copied to direct18 + 0xa00 by the derivation routine. */
matches_private45:
    push {r4, lr} // +0x1e00
    movw r1, #0xbf80 // +0x1e02
    movt r1, #0x213 // +0x1e06
    ldr r1, [r1] // +0x1e0a
    cmp sl, r1 // +0x1e0c
    bne.n L_1e92 // +0x1e0e
    mvn.w r1, sb // +0x1e10
    cmp fp, r1 // +0x1e14
    bne.n L_1e92 // +0x1e16
    mov r0, sb // +0x1e18
    cmp r0, #0 // +0x1e1a
    beq.n L_1e92 // +0x1e1c
    tst.w r0, #3 // +0x1e1e
    bne.n L_1e92 // +0x1e22
    ldr r1, [r0, #0x28] // +0x1e24
    movw r2, #0x45 // +0x1e26
    cmp r1, r2 // +0x1e2a
    bne.n L_1e92 // +0x1e2c
    ldr r1, [r0, #0x2c] // +0x1e2e
    movw r2, #0x12 // +0x1e30
    cmp r1, r2 // +0x1e34
    bne.n L_1e92 // +0x1e36
    ldr r1, [r0, #0x1c] // +0x1e38
    movw r2, #1 // +0x1e3a
    cmp r1, r2 // +0x1e3e
    bne.n L_1e92 // +0x1e40
    ldr r1, [r0, #0x38] // +0x1e42
    movw r2, #0 // +0x1e44
    cmp r1, r2 // +0x1e48
    bne.n L_1e92 // +0x1e4a
    ldr.w r1, [r0, #0x240] // +0x1e4c
    movw r2, #1 // +0x1e50
    cmp r1, r2 // +0x1e54
    bne.n L_1e92 // +0x1e56
    ldr.w r1, [r0, #0x244] // +0x1e58
    movw r2, #0 // +0x1e5c
    cmp r1, r2 // +0x1e60
    bne.n L_1e92 // +0x1e62
    ldr.w r1, [r0, #0x32c] // +0x1e64
    movw r2, #2 // +0x1e68
    cmp r1, r2 // +0x1e6c
    bne.n L_1e92 // +0x1e6e
    movs r1, #0x7f // +0x1e70
    mov r3, sl // +0x1e72
    cmp r3, #0 // +0x1e74
    beq.n L_1e92 // +0x1e76
    tst.w r3, #3 // +0x1e78
    bne.n L_1e92 // +0x1e7c
    add.w r3, r3, #0xe40 // +0x1e7e
    orr r3, r3, #1 // +0x1e82
    blx r3 // +0x1e86
    cmp r0, #0 // +0x1e88
    beq.n L_1e92 // +0x1e8a
    movs r0, #1 // +0x1e8c
    pop.w {r4, pc} // +0x1e8e
L_1e92:
    movs r0, #0 // +0x1e92
    pop.w {r4, pc} // +0x1e94

.org 0x1f00, 0
/* Installer ABI: r4=getter module, r11=direct18 output. Copy profile17, clear tail, apply 31 parameter edits and copy profile18 admission code. */
derive_direct18:
    push {r5, r6, r7, lr} // +0x1f00
    mov r0, fp // +0x1f02
    mov r1, r4 // +0x1f04
    movw r2, #0x1040 // +0x1f06
    add r1, r2 // +0x1f0a
    movw r2, #0x272 // +0x1f0c
L_1f10:
    ldr r3, [r1], #4 // +0x1f10
    str r3, [r0], #4 // +0x1f14
    subs r2, #1 // +0x1f18
    bne.n L_1f10 // +0x1f1a
    movw r2, #0x18e // +0x1f1c
    movs r3, #0 // +0x1f20
L_1f22:
    str r3, [r0], #4 // +0x1f22
    subs r2, #1 // +0x1f26
    bne.n L_1f22 // +0x1f28
    mov r0, r4 // +0x1f2a
    movw r2, #0x1d00 // +0x1f2c
    add r0, r2 // +0x1f30
    movw r2, #0x1f // +0x1f32
L_1f36:
    ldr r3, [r0], #4 // +0x1f36
    ldr r6, [r0], #4 // +0x1f3a
    add r3, fp // +0x1f3e
    str r6, [r3] // +0x1f40
    subs r2, #1 // +0x1f42
    bne.n L_1f36 // +0x1f44
    mov r0, r4 // +0x1f46
    movw r2, #0x1e00 // +0x1f48
    add r0, r2 // +0x1f4c
    mov r1, fp // +0x1f4e
    add.w r1, r1, #0xa00 // +0x1f50
    movw r2, #0x35 // +0x1f54
L_1f58:
    ldr r3, [r0], #4 // +0x1f58
    str r3, [r1], #4 // +0x1f5c
    subs r2, #1 // +0x1f60
    bne.n L_1f58 // +0x1f62
    pop {r5, r6, r7, pc} // +0x1f64
