.section .frame_display.text,"ax"
.align 2
.global lowres_frame_record_entry
.type lowres_frame_record_entry,%function
lowres_frame_record_entry:
 ldp x16,x17,[sp],#16
 stp x29,x30,[sp,#-16]!
 mov x0,x19
 mov x1,x20
 ldr x2,[sp,#24]
 bl lowres_frame_choose_record
 mov x19,x0
 ldp x29,x30,[sp],#16
 /* Replay E062B088..94; original epilogue and48-byte memcpy follow. */
 mov x1,x19
 mov x0,x21
 ldp x19,x20,[sp,#0x10]
 mov x2,#0x30
 ldr x16,=0xe062b098
 br x16
.size lowres_frame_record_entry,.-lowres_frame_record_entry
.ltorg
