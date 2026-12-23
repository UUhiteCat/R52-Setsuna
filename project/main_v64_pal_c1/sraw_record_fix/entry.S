.section .entry,"ax"
.align 2
.global sraw_record_after_entry
.type sraw_record_after_entry,%function
sraw_record_after_entry:
    /* Called inside the original tm_guard_after's 0x110-byte register save. */
    add x0,sp,#0x110
    b sraw_record_after
.size sraw_record_after_entry,.-sraw_record_after_entry
