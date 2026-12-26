.syntax unified
.cpu cortex-a9
.thumb
.section .entry,"ax"
.global install
.thumb_func
install:
    push {r4-r6,lr}
    bl gallery
    bl prepare
    pop {r4-r6,pc}

.global route
.thumb_func
route:
    ldr r12,[r2]
    cmp r12,#10
    bne 5f
    ldr r12,[r2,#4]
    cmp r12,#24
    bne 5f
    push {r3-r7,lr}
    mov r6,r0
    mov r4,r2
    mov r0,r2
    bl accept
    b.w release
5:  b.w inherited

/* Only the original TimedMeta allocation. r7 remains its nominal size. */
.global meta_entry
.thumb_func
meta_entry:
    subs r2,#0x98
    mov r0,r7
    str r6,[r5]
    ldr r3,[sp,#0x44]
    ldr r12,=0xe0435c45
    cmp r3,r12
    bne 1f
    /* The per-file RAW type arrives in r2:r3. FW132 E04246B0/B6
     * preserve these words in r8:r9. Keep DPRAW, C-RAW and unknown
     * high bits on the original path. */
    cmp.w r8,#0x100
    bne 1f
    cmp.w r9,#0
    bne 1f
    ldr r3,[sp,#0x58]
    bl acquire
    b 2f
1:  ldr r12,=0xe042eb0f
    blx r12
2:  ldr pc,=0xe0424727

.global xmp_entry
.thumb_func
xmp_entry:
    ldr r0,[sp]
    mov r1,r8
    bl edit_xmp
    ldr r0,[sp,#4]
    ldr r1,[sp]
    ldr.w r0,[r0,#0x57c]
    ldr r12,=0xe042d755
    blx r12
    ldr pc,=0xe04363db

.global finish_entry
.thumb_func
finish_entry:
    mov r3,r7
    mov r0,r4
    mov r1,r5
    ldr r12,=0xe0334499
    blx r12
    cmp.w r6,#0x100
    bne 3f
    cmp r7,#0
    bne 3f
    mov r0,r4
    mov r1,r5
    ldr r12,=0xe03357eb
    blx r12
    mov r1,r8
    bl finalize
3:  ldr pc,=0xe04366a7
.ltorg
