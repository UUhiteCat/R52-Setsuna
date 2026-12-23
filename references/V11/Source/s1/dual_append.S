.syntax unified
.thumb
.global _start, root_entry, ordinary_select, boot_return
.thumb_func
_start:
 push {r0-r7,lr}
 mrs r7, apsr
 push {r6,r7}

 ldr r0,=0xe08bd1d4
 ldr r1,=0x179e00
 movs r2,#12
 bl copy_words
 ldr r0,=0x179e00
 movw r1,#2732
 str r1,[r0,#4]
 movw r1,#2728
 str r1,[r0,#32]
 str r1,[r0,#40]
 ldr r0,=0x04018ac8
 ldr r1,=head_context_entry
 str r1,[r0]
 bic r0,r0,#31
 add r1,r0,#32
 bl clean_data
 ldr r0, =0xe08bd344
 ldr r1, =0x179800
 movw r2, #332
 bl copy_words
 ldr r0, =0x179800
 adr.w r4, playback_edits
 movw r5, #84
playback_edit_loop:
 ldrh r1,[r4],#2
 ldrh r2,[r4],#2
 ldrh r3,[r4],#2
 orr r2,r2,r3,lsl#16
 str r2, [r0,r1]
 subs r5,r5,#1
 bne playback_edit_loop
 ldr r0, =0x17569c
 ldr r1, =0x178200
 movs r2, #58
 bl copy_words
 ldr r0, =0x178200
 ldr r1, =0x178100
 movs r2, #58
 bl copy_words
 ldr r0, =0x178100
 movw r1, #4344
 str r1, [r0,#4]
 movw r1, #4331
 str r1, [r0,#20]
 movw r1, #2172
 str.w r1, [r0,#0xc4]
 movw r1, #2165
 str.w r1, [r0,#0xd4]
 ldr r0, =0x178200
 ldr r1, =0x178300
 movs r2, #58
 bl copy_words
 ldr r0, =0x178300
 movw r1, #5464
 str r1, [r0,#4]
 movw r1, #5451
 str r1, [r0,#20]
 ldr r0, =0x178090
 movs r1,#0
 str r1,[r0]
 str r1,[r0,#4]
 ldr r0, =0xe0315000
 ldr r1, =0x182000
 movw r2, #1024
 bl copy_words
 ldr r0, =0x1825d0
 ldr r1, =0xf000f8df
 str r1,[r0]
 ldr r1, =playback_geometry_entry
 str r1,[r0,#4]
 ldr r0, =0x183000
 ldr r1, =0xe0300756
 movw r2, #256
playback_l2_loop:
 str r1,[r0],#4
 add.w r1,r1,#4096
 subs r2,r2,#1
 bne playback_l2_loop
 ldr r0, =0x183054
 ldr r1, =0x182716
 str r1,[r0]
 ldr r0,=0x17f56c
 ldr r1,playback_gate_branch
 str r1,[r0]
 bic r0,r0,#31
 add r1,r0,#32
 bl clean_data
 ldr r0,=0x178080
 ldr r1,=0x179e40
 bl clean_data
 ldr r0,=0x182000
 ldr r1,=0x183400
 bl clean_data
 ldr r0,=0xdffc380c
 ldr r1,[r0]
 ldr r2,=0xe031d406
 cmp r1,r2
 bne playback_install_halt
 movs r1,#0
 str r1,[r0]
 mcr p15,0,r0,c7,c10,1
 dsb sy
 mcr p15,0,r1,c8,c3,0
 dsb sy
 ldr r1,=0x183001
 str r1,[r0]
 mcr p15,0,r0,c7,c10,1
 dsb sy
 mcr p15,0,r0,c8,c3,0
 mcr p15,0,r0,c7,c1,6
 mcr p15,0,r0,c7,c1,0
 dsb sy
 isb sy
 b playback_install_done
playback_install_halt:
 b playback_install_halt
playback_install_done:
 ldr r0,=0x178400
 movs r1,#0
 movw r2,#768
playback_snapshot_clear:
 str r1,[r0],#4
 subs r2,r2,#1
 bne playback_snapshot_clear
 ldr r0,=0x040083e8
 ldr r1,=0xf000f8df
 str r1,[r0]
 ldr r1,=playback_allocation_entry
 str r1,[r0,#4]
 bic r0,r0,#31
 add r1,r0,#32
 bl clean_data
 ldr r0,=0x04009820
 ldr r1,=0xf000f8df
 str r1,[r0]
 ldr r1,=playback_orca_geometry_entry
 str r1,[r0,#4]
 ldr r1,=0x8000f3af
 str r1,[r0,#8]
 bic r0,r0,#31
 add r1,r0,#32
 bl clean_data
 ldr r0,=0x04009d98
 ldr r1,=0xf000f8df
 str r1,[r0]
 ldr r1,=playback_pary_observer_entry
 str r1,[r0,#4]
 ldr r1,=0x8000f3af
 str r1,[r0,#8]
 bic r0,r0,#31
 add r1,r0,#64
 bl clean_data
 ldr r0, =0x178080
 movs r1,#1
 str r1,[r0]
 movs r1,#0
 str r1,[r0,#4]
 str r1,[r0,#8]
 str r1,[r0,#12]
 ldr r0,=0x179800
 ldr r1,=0x179e40
 bl clean_data
 ldr r0,=0x400007c
 ldr r1,=0xf000f8df
 str r1,[r0]
 ldr r1,=root_entry
 str r1,[r0,#4]
 ldr r0,=0x4000060
 ldr r1,=0x40000a0
 bl clean_data
 ldr r0,=0x17f574
 ldr r1,ordinary_branch
 str r1,[r0]
 bic r0,r0,#31
 add r1,r0,#32
 bl clean_data
 dsb sy
 mcr p15,0,r0,c7,c1,0
 dsb sy
 isb sy
 pop {r6,r7}
 msr apsr_nzcvqg,r7
 pop {r0-r7,lr}
boot_return:
 .inst.w 0xf000b800
.thumb_func
copy_words:
 ldr r3,[r0],#4
 str r3,[r1],#4
 subs r2,r2,#1
 bne copy_words
 bx lr
.thumb_func
clean_data:
 mcr p15,0,r0,c7,c10,1
 add r0,r0,#32
 cmp r0,r1
 blo clean_data
 bx lr
.thumb_func
root_entry:
 push.w {r0-r5,r12,lr}
 mrs r3,apsr
 push {r2,r3}
 movs r0,#0
 bl source3_context_geometry
 ldr r0,[sp,#8]
 movs r1,#1
 ldr r2,[r0,#0x28]
 cmp r2,#129
 beq select_sraw
 cmp r2,#131
 bne select_head
select_sraw:
 movs r1,#3
select_head:
 ldr r3,=0x178080
 str r2,[r3,#8]
 ldr r2,[r0,#0x2c]
 str r2,[r3,#12]
 str r1,[r3]
 ldr r2,[r3,#4]
 adds r2,r2,#1
 str r2,[r3,#4]
 ldr r2,=0x17a600
publish_head:
 ldr r3,=0x23fec
 str r2,[r3]
 dmb sy
 pop {r2,r3}
 msr apsr_nzcvqg,r3
 pop.w {r0-r5,r12,lr}
 push {r4,lr}
 mov r4,r0
 ldr r0,[r0,#0x34]
 cmp r0,#0
 ldr pc,=0x4000085
.thumb_func
ordinary_select:
 ldr r1,=0x17a000
 bx lr
.balign 4
ordinary_branch:
 .word 0
.ltorg
.balign 4
ordinary_edits:


.thumb_func
head_context_entry:
 /* Shared Head configuration gateway. RawPbMarsDec returns to04008B47. */
 push.w {r0-r5,r12,lr}
 mrs r3,apsr
 push {r2,r3}
 ldr r0,=0xdb48
 ldr r0,[r0]
 cmp r0,#3
 bne head_context_resume
 ldr r5,=0x17a600
 ldr r4,[sp,#36]
 ldr r1,=0x04008b47
 cmp r4,r1
 bne head_context_publish
 ldr r1,=0x178090
 ldr r2,[r1]
 cmp.w r2,#4096
 bne head_context_publish
 ldr r3,[r1,#4]
 movw r1,#2720
 cmp r3,r1
 bne head_context_publish
 ldr r5,=0x179e00
 ldr r1,=0x178720
 ldr r12,[r1]
 add.w r12,r12,#1
 str r12,[r1]
 mcr p15,0,r1,c7,c10,1
 dsb sy
 str r4,[r1,#4]
 str r0,[r1,#8]
 str r2,[r1,#12]
 str r3,[r1,#16]
 str r5,[r1,#20]
 ldr r0,[r5,#4]
 str r0,[r1,#24]
 ldr r0,[r5,#32]
 str r0,[r1,#28]
 mcr p15,0,r1,c7,c10,1
 dsb sy
 add.w r12,r12,#1
 str r12,[r1]
 mcr p15,0,r1,c7,c10,1
 dsb sy
head_context_publish:
 ldr r0,=0x23fec
 str r5,[r0]
 mcr p15,0,r0,c7,c10,1
 dsb sy
head_context_resume:
 pop {r2,r3}
 msr apsr_nzcvqg,r3
 pop.w {r0-r5,r12,lr}
 ldr pc,=0xe0566b01
.thumb_func
ordinary_context_gate:
 /* Original initializer LR is above its 20+76+24 byte stack frame. */
 ldr r1,[sp,#0x74]
 ldr r2,=0x04024a01
 cmp r1,r2
 beq ordinary_live_guard
 ldr r2,=0x04016579
 cmp r1,r2
 bne ordinary_factory
 push.w {r0-r3,r12,lr}
 movs r0,#1
 bl source3_context_geometry
 pop.w {r0-r3,r12,lr}
 ldr r1,=0x178090
 ldm r1,{r1,r2}
 cmp.w r1,#4096
 bne ordinary_factory
 movw r3,#2720
 cmp r2,r3
 bne ordinary_factory
 ldr r1,=0x179800
 str r1,[sp]
ordinary_factory:
 movs r0,#2
 bx lr
ordinary_live_guard:
 ldr pc,=0x17f59d
.thumb_func
playback_geometry_entry:
 /* File width/height are already parsed into native r8's file info. */
 push.w {r0-r3,r12,lr}
 ldr r0,[r8]
 ldr r1,[r8,#4]
 ldr r2,=0x178090
 stm r2,{r0,r1}
 movw r2,#2160
 cmp r1,r2
 bne playback_native_8k
 cmp.w r0,#4096
 beq playback_select_native
 b playback_geometry_done
playback_native_8k:
 movw r2,#4320
 cmp r1,r2
 bne playback_check_opengate
 cmp.w r0,#8192
 bne playback_geometry_done
playback_select_native:
 ldr r7,=0x178100
 b playback_geometry_done
playback_check_opengate:
 movw r2,#2720
 cmp r1,r2
 beq playback_opengate_size
 movw r2,#5440
 cmp r1,r2
 bne playback_geometry_done
 cmp.w r0,#8192
 bne playback_geometry_done
 ldr r7,=0x178300
 b playback_geometry_done
playback_opengate_size:
 cmp.w r0,#4096
 beq playback_select_opengate
 cmp.w r0,#8192
 bne playback_geometry_done
playback_select_opengate:
 ldr r7,=0x178200
playback_geometry_done:
 movs r0,#1
 bl source3_context_geometry
 pop.w {r0-r3,r12,lr}
 ldr.w r0,[r4,#0xfcc]
 ldr r1,[r7,#8]
 cmp r0,#0
 ldr pc,=0xe03155d9
.thumb_func
source3_context_geometry:
 push {r4,lr}
 mov r4,r0
 adr.w r1,source3_live_values
 cbz r0,source3_write_values
 ldr r2,=0x178090
 ldr r3,[r2]
 cmp.w r3,#4096
 bne source3_factory_playback
 ldr r3,[r2,#4]
 movw r2,#2720
 cmp r3,r2
 beq source3_write_values
source3_factory_playback:
 adr.w r1,source3_playback_values
source3_write_values:
 cmp r4,#0
 beq source3_publish_values
 mov r2,r1
 ldr r3,=0x178420
 movs r0,#6
source3_snapshot_loop:
 ldr r12,[r2],#4
 str r12,[r3],#4
 subs r0,r0,#1
 bne source3_snapshot_loop
 ldr r2,=0x178400
 ldr r3,[r2,#4]
 adds r3,r3,#1
 str r3,[r2,#4]
 ldr r3,=0x53525042
 str r3,[r2]
source3_publish_values:
 ldr r0,=0x04038964
 ldm r1!,{r2,r3}
 strd r2,r3,[r0]
 ldr r0,=0x040389b8
 ldm r1!,{r2,r3}
 strd r2,r3,[r0]
 ldr r2,[r1],#4
 str r2,[r0,#8]
 ldr r0,=0x24348
 ldr r2,[r1]
 str r2,[r0]
 bic r0,r0,#31
 add r1,r0,#32
 bl clean_data
 ldr r0,=0x04038960
 ldr r1,=0x040389e0
 bl clean_data
 ldr r0,=0x178400
 ldr r1,=0x178450
 bl clean_data
 dsb sy
 pop {r4,pc}
.thumb_func
playback_allocation_entry:
 push {r3,r4,r5,lr}
 cmp r0,#1
 bne playback_allocation_factory
 ldr r3,=0x178090
 ldr r4,[r3]
 cmp.w r4,#4096
 bne playback_allocation_factory
 ldr r4,[r3,#4]
 movw r5,#2720
 cmp r4,r5
 bne playback_allocation_factory
 movw r0,#5120
 str r0,[r1]
 ldr r3,=0x178440
 str r0,[r3]
 movw r0,#1376
 str r0,[r2]
 str r0,[r3,#4]
 mcr p15,0,r3,c7,c10,1
 dsb sy
 pop {r3,r4,r5,pc}
playback_allocation_factory:
 pop.w {r3,r4,r5,lr}
 push {r4,lr}
 cbnz r0,playback_allocation_nonzero
 ldr pc,=0x04008403
playback_allocation_nonzero:
 cmp r0,#1
 beq playback_allocation_native_sraw
 ldr pc,=0x040083f1
playback_allocation_native_sraw:
 ldr pc,=0x0400840f
.thumb_func
playback_orca_geometry_entry:
 ldr r0,[r5]
 push {r0,r3,r4,lr}
 ldr r3,=0x178460
 ldr r1,[r3]
 adds r1,r1,#1
 str r1,[r3]
 mcr p15,0,r3,c7,c10,1
 dsb sy
 ldr r0,=0x04038964
 ldm r0,{r1,r2}
 ldr r3,=0x1784c0
 stm r3!,{r1,r2}
 ldr r0,=0x040389b8
 ldm r0,{r1,r2}
 stm r3!,{r1,r2}
 ldr r1,[r0,#8]
 str r1,[r3],#4
 ldr r0,=0x24348
 ldr r1,[r0]
 str r1,[r3],#4
 ldr r0,=0xdf2c
 ldr r1,[r0]
 str r1,[r3],#4
 ldr r0,=0xdc24
 ldr r1,[r0]
 str r1,[r3]
 pop.w {r0,r3,r4,lr}
 ldr r1,=0x178090
 ldr r2,[r1,#4]
 ldr r1,[r1]
 cmp.w r1,#4096
 bne playback_orca_factory_size
 movw r1,#2720
 cmp r2,r1
 bne playback_orca_factory_size
 movw r1,#2048
 movw r2,#1360
 b playback_orca_size_ready
playback_orca_factory_size:
 movw r1,#4096
 movw r2,#2160
playback_orca_size_ready:
 push {r0,r3,r4,lr}
 ldr r3,=0x178448
 strd r1,r2,[r3]
 dmb sy
 push {r1,r2}
 ldr r0,=0x178440
 ldr r1,=0x1784e0
 bl clean_data
 dsb sy
 ldr r3,=0x178460
 ldr r4,[r3]
 adds r4,r4,#1
 str r4,[r3]
 mcr p15,0,r3,c7,c10,1
 dsb sy
 pop {r1,r2}
 pop.w {r0,r3,r4,lr}
 cmp r0,#0
 ldr pc,=0x0400982d
.thumb_func
playback_pary_observer_entry:
 /* Replay the native call with its original stack and argument registers. */
 ldr r1,[r4,#8]
 add r0,sp,#0x98
 adds r1,#0x40
 adr.w lr,playback_pary_return+1
 ldr pc,=0x04018b1c
playback_pary_return:
 push.w {r0-r7,r12,lr}
 mrs r7,apsr
 push {r6,r7}
 ldr r6,=0x178470
 ldr r0,[r6]
 adds r0,r0,#1
 str r0,[r6]
 mcr p15,0,r6,c7,c10,1
 dsb sy
 ldr r5,=0x178500
 movs r0,#0
 str r0,[r5,#8]
 ldr r0,[sp,#8]
 str r0,[r5,#12]
 ldr r0,=0x4db8
 ldr r4,[r0]
 str r4,[r5]
 ldr r0,=0x9bb0
 ldr r7,[r0]
 str r7,[r5,#4]
 cmp r4,#1
 bhi playback_pary_publish
 tst r7,#3
 bne playback_pary_publish
 ldr r0,=0x12c9000
 cmp r7,r0
 blo playback_pary_publish
 ldr r0,=0x213f578
 cmp r7,r0
 bhi playback_pary_publish
 mov r0,r7
 ldr r1,=0x178480
 movs r2,#12
 bl copy_words
 add r0,r7,#0x60
 ldr r1,=0x178510
 movs r2,#4
 bl copy_words
 addw r0,r7,#0x474
 ldr r1,=0x178520
 movs r2,#95
 bl copy_words
 ldr r0,=0x9bb0
 ldr r0,[r0]
 cmp r0,r7
 bne playback_pary_publish
 ldr r0,=0x4db8
 ldr r0,[r0]
 cmp r0,r4
 bne playback_pary_publish
 movs r0,#1
 str r0,[r5,#8]
playback_pary_publish:
 ldr r0,[sp,#24]
 bl playback_buffer_snapshot
 ldr r0,=0x178090
 ldr r1,=0x1786a0
 movs r2,#2
 bl copy_words
 ldr r0,=0x178480
 ldr r1,=0x1786c0
 bl clean_data
 dsb sy
 ldr r0,[r6]
 adds r0,r0,#1
 str r0,[r6]
 mcr p15,0,r6,c7,c10,1
 dsb sy
 pop {r6,r7}
 msr apsr_nzcvqg,r7
 pop.w {r0-r7,r12,lr}
 /* Native BLX returns here. Restore that LR and replay the last displaced LDR. */
 ldr lr,=0x04009da3
 ldr r1,[r4,#8]
 ldr pc,=0x04009da5
.thumb_func
playback_buffer_snapshot:
 /* r0 is the native RawPbOrca request; its frame packet is consumed next. */
 push {r3-r7,lr}
 mov r4,r0
 ldr r7,=0x178700
 ldr r6,[r7]
 cmp r6,#3
 blo playback_buffer_slot_ready
 movs r6,#3
playback_buffer_slot_ready:
 ldr r5,=0x178800
 add.w r5,r5,r6,lsl#9
 str r6,[r7,#4]
 ldr r0,[r7]
 adds r0,r0,#1
 str r0,[r7]
 str.w r0,[r5,#0x1e8]
 str.w r4,[r5,#0x1e0]
 ldr r0,[r4,#8]
 str.w r0,[r5,#0x1e4]
 adds r0,#0x58
 add r1,r5,#8
 movs r2,#24
 bl copy_words
 ldr r0,=0x178090
 mov r1,r5
 movs r2,#2
 bl copy_words
 ldr r0,=0x53e70
 add r1,r5,#0x68
 movs r2,#22
 bl copy_words
 ldr r0,=0x4a348
 add r1,r5,#0xc0
 movs r2,#16
 bl copy_words
 ldr r0,=0x49af0
 add.w r1,r5,#0x100
 movs r2,#16
 bl copy_words
 ldr r0,=0x49b50
 add.w r1,r5,#0x140
 movs r2,#8
 bl copy_words
 ldr r0,=0xdf04
 add.w r1,r5,#0x160
 movs r2,#32
 bl copy_words
 ldr r0,=0xdc24
 ldr r0,[r0]
 str.w r0,[r5,#0x1f0]
 ldr r0,=0xdf2c
 ldr r0,[r0]
 str.w r0,[r5,#0x1f4]
 ldr r0,=0x178470
 ldr r0,[r0]
 str.w r0,[r5,#0x1ec]
 mov r0,r5
 add.w r1,r5,#0x200
 bl clean_data
 mov r0,r7
 add r1,r7,#32
 bl clean_data
 dsb sy
 pop {r3-r7,pc}
.balign 4
source3_live_values:
 .word 5120,1376,2048,1360,0,0x179000
source3_playback_values:
 .word 10240,2176,4096,2160,4,0xe08c66cc
.balign 4
playback_gate_branch:
 .word 0
.ltorg
.balign 4
playback_edits:
 .hword 32, 1, 0
 .hword 40, 2048, 0
 .hword 60, 1248, 0
 .hword 64, 1472, 0
 .hword 132, 32426, 65533
 .hword 140, 3698, 65533
 .hword 160, 160, 0
 .hword 168, 188, 0
 .hword 192, 23368, 65535
 .hword 200, 16172, 65535
 .hword 220, 82, 0
 .hword 228, 96, 0
 .hword 252, 65162, 65535
 .hword 260, 65162, 65535
 .hword 264, 65162, 65535
 .hword 280, 10, 0
 .hword 288, 10, 0
 .hword 312, 1271, 0
 .hword 320, 1495, 0
 .hword 352, 1271, 0
 .hword 360, 1495, 0
 .hword 400, 1270, 0
 .hword 416, 1496, 0
 .hword 432, 1269, 0
 .hword 440, 1493, 0
 .hword 464, 1269, 0
 .hword 472, 1493, 0
 .hword 512, 1269, 0
 .hword 528, 1493, 0
 .hword 544, 160, 0
 .hword 552, 188, 0
 .hword 600, 160, 0
 .hword 608, 188, 0
 .hword 632, 160, 0
 .hword 640, 188, 0
 .hword 664, 1287, 0
 .hword 672, 1511, 0
 .hword 712, 1283, 0
 .hword 728, 1523, 0
 .hword 756, 160, 0
 .hword 764, 188, 0
 .hword 804, 160, 0
 .hword 820, 188, 0
 .hword 836, 82, 0
 .hword 844, 96, 0
 .hword 868, 82, 0
 .hword 876, 96, 0
 .hword 900, 165, 0
 .hword 908, 193, 0
 .hword 948, 164, 0
 .hword 964, 196, 0
 .hword 992, 82, 0
 .hword 1000, 96, 0
 .hword 1040, 82, 0
 .hword 1056, 96, 0
 .hword 1072, 10, 0
 .hword 1080, 10, 0
 .hword 1104, 175, 0
 .hword 1112, 175, 0
 .hword 1152, 90, 0
 .hword 1168, 104, 0
 .hword 1176, 80, 0
 .hword 1192, 74, 0
 .hword 1200, 2048, 0
 .hword 1204, 4096, 0
 .hword 1208, 1360, 0
 .hword 1212, 2720, 0
 .hword 1216, 1024, 0
 .hword 1220, 1024, 624
 .hword 1224, 736, 0
 .hword 1232, 2048, 0
 .hword 1252, 6, 0
 .hword 1256, 2048, 0
 .hword 1268, 1360, 0
 .hword 1276, 3, 0
 .hword 1280, 1360, 0
 .hword 1288, 2, 0
 .hword 1296, 0, 1
 .hword 1300, 2, 0
 .hword 1308, 33154, 1
 .hword 1312, 2048, 0
 .hword 1316, 4096, 0
 .hword 1320, 1360, 0
 .hword 1324, 2720, 0

