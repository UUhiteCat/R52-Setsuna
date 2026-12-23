stp x29,x30,[sp,#-0x50]!
mov x29,sp
stp x19,x20,[sp,#0x10]
stp x21,x22,[sp,#0x20]
stp x23,x24,[sp,#0x30]
movz x16,#37316
movk x16,#57425,lsl #16
blr x16
mov x19,x0
mrs x0,CurrentEL
cmp x0,#4
b.ne failed_before_daif
mrs x0,TTBR0_EL1
movz x1,#33280
movk x1,#57340,lsl #16
cmp x0,x1
b.ne failed_before_daif
mrs x0,TTBR1_EL1
movz x1,#32768
movk x1,#57340,lsl #16
cmp x0,x1
b.ne failed_before_daif
mrs x0,TCR_EL1
movz x1,#13598
movk x1,#46375,lsl #16
movk x1,#1,lsl #32
cmp x0,x1
b.ne failed_before_daif
mrs x0,SCTLR_EL1
movz x1,#6205
movk x1,#197,lsl #16
cmp x0,x1
b.ne failed_before_daif
mrs x0,MAIR_EL1
movz x1,#17663
movk x1,#2060,lsl #16
movk x1,#4,lsl #32
cmp x0,x1
b.ne failed_before_daif
movz x0,#8192
movk x0,#2304,lsl #16
movz w1,#6144
movk w1,#1,lsl #16
mov w2,#0
mov w3,#0
source_integrity_loop:
ldr w4,[x0],#4
add w2,w2,w4
ror w3,w3,#5
add w4,w4,w1
eor w3,w3,w4
subs w1,w1,#1
b.ne source_integrity_loop
movz w4,#22796
movk w4,#21166,lsl #16
cmp w2,w4
b.ne failed_before_daif
movz w4,#51288
movk w4,#31286,lsl #16
cmp w3,w4
b.ne failed_before_daif
mrs x20,DAIF
msr DAIFSet,#15
movz x0,#4096
movk x0,#2305,lsl #16
movz x1,#24576
movk x1,#66,lsl #16
movz x2,#0
movk x2,#1,lsl #16
copy_ui:
ldr x3,[x0],#8
str x3,[x1],#8
subs x2,x2,#8
b.ne copy_ui
movz x0,#24576
movk x0,#66,lsl #16
movz x1,#24576
movk x1,#67,lsl #16
clean_ui:
dc civac,x0
add x0,x0,#64
cmp x0,x1
b.lo clean_ui
dsb sy
movz x0,#0
movk x0,#57340,lsl #16
movz x1,#17560
movk x1,#58084,lsl #16
movz x2,#33408
guard_before_copy:
ldr x3,[x0],#8
ldr x4,[x1],#8
cmp x3,x4
b.ne failed_after_daif
subs x2,x2,#8
b.ne guard_before_copy
movz x0,#8192
movk x0,#2304,lsl #16
movz x1,#24576
movk x1,#67,lsl #16
movz x2,#61440
copy_retained:
ldr x3,[x0],#8
str x3,[x1],#8
subs x2,x2,#8
b.ne copy_retained
movz x0,#4096
movk x0,#2306,lsl #16
movz x1,#20480
movk x1,#66,lsl #16
movz x2,#4096
copy_extra:
ldr x3,[x0],#8
str x3,[x1],#8
subs x2,x2,#8
b.ne copy_extra
movz x0,#20480
movk x0,#66,lsl #16
movz x1,#24576
movk x1,#66,lsl #16
clean_extra:
dc civac,x0
add x0,x0,#64
cmp x0,x1
b.lo clean_extra
dsb sy
movz x0,#8192
movk x0,#2306,lsl #16
movz x1,#28672
movk x1,#65,lsl #16
movz x2,#57344
copy_new_low:
ldr x3,[x0],#8
str x3,[x1],#8
subs x2,x2,#8
b.ne copy_new_low
movz x0,#28672
movk x0,#65,lsl #16
movz x1,#20480
movk x1,#66,lsl #16
clean_new_low:
dc civac,x0
add x0,x0,#64
cmp x0,x1
b.lo clean_new_low
dsb sy
movz x0,#0
movk x0,#2307,lsl #16
movz x1,#16384
movk x1,#65,lsl #16
movz x2,#12288
copy_eis_low:
ldr x3,[x0],#8
str x3,[x1],#8
subs x2,x2,#8
b.ne copy_eis_low
movz x0,#16384
movk x0,#65,lsl #16
movz x1,#28672
movk x1,#65,lsl #16
clean_eis_low:
dc civac,x0
add x0,x0,#64
cmp x0,x1
b.lo clean_eis_low
dsb sy
movz x0,#12288
movk x0,#2307,lsl #16
movz x1,#4096
movk x1,#65,lsl #16
movz x2,#12288
movk x2,#0,lsl #16
copy_job_stage_diag:
ldr x3,[x0],#8
str x3,[x1],#8
subs x2,x2,#8
b.ne copy_job_stage_diag
movz x0,#4096
movk x0,#65,lsl #16
movz x1,#16384
movk x1,#65,lsl #16
clean_job_stage_diag:
dc civac,x0
add x0,x0,#64
cmp x0,x1
b.lo clean_job_stage_diag
dsb sy
movz x0,#24576
movk x0,#2307,lsl #16
movz x1,#20480
movk x1,#68,lsl #16
movz x2,#1536
movk x2,#0,lsl #16
copy_eis2:
ldr x3,[x0],#8
str x3,[x1],#8
subs x2,x2,#8
b.ne copy_eis2
movz x0,#20480
movk x0,#68,lsl #16
movz x1,#22016
movk x1,#68,lsl #16
clean_eis2:
dc civac,x0
add x0,x0,#64
cmp x0,x1
b.lo clean_eis2
dsb sy
movz x0,#0
movk x0,#2308,lsl #16
movz x1,#0
movk x1,#64,lsl #16
movz x2,#32768
movk x2,#0,lsl #16
copy_pal_pages:
ldr x3,[x0],#8
str x3,[x1],#8
subs x2,x2,#8
b.ne copy_pal_pages
movz x0,#0
movk x0,#64,lsl #16
movz x1,#32768
movk x1,#64,lsl #16
clean_pal_pages:
dc civac,x0
add x0,x0,#64
cmp x0,x1
b.lo clean_pal_pages
dsb sy
movz x0,#61440
movk x0,#2307,lsl #16
movz x1,#32768
movk x1,#64,lsl #16
movz x2,#4096
movk x2,#0,lsl #16
copy_hdr_extra_page:
ldr x3,[x0],#8
str x3,[x1],#8
subs x2,x2,#8
b.ne copy_hdr_extra_page
movz x0,#32768
movk x0,#64,lsl #16
movz x1,#36864
movk x1,#64,lsl #16
clean_hdr_extra_page:
dc civac,x0
add x0,x0,#64
cmp x0,x1
b.lo clean_hdr_extra_page
dsb sy
movz x0,#57344
movk x0,#2307,lsl #16
movz x1,#36864
movk x1,#64,lsl #16
movz x2,#4096
movk x2,#0,lsl #16
copy_hdr_page:
ldr x3,[x0],#8
str x3,[x1],#8
subs x2,x2,#8
b.ne copy_hdr_page
movz x0,#36864
movk x0,#64,lsl #16
movz x1,#40960
movk x1,#64,lsl #16
clean_hdr_page:
dc civac,x0
add x0,x0,#64
cmp x0,x1
b.lo clean_hdr_page
dsb sy
movz x0,#45056
movk x0,#2307,lsl #16
movz x1,#40960
movk x1,#64,lsl #16
movz x2,#12288
movk x2,#0,lsl #16
copy_dci_eis_pages:
ldr x3,[x0],#8
str x3,[x1],#8
subs x2,x2,#8
b.ne copy_dci_eis_pages
movz x0,#40960
movk x0,#64,lsl #16
movz x1,#53248
movk x1,#64,lsl #16
clean_dci_eis_pages:
dc civac,x0
add x0,x0,#64
cmp x0,x1
b.lo clean_dci_eis_pages
dsb sy
movz x0,#40960
movk x0,#2307,lsl #16
movz x1,#53248
movk x1,#64,lsl #16
movz x2,#4096
movk x2,#0,lsl #16
copy_dci_page:
ldr x3,[x0],#8
str x3,[x1],#8
subs x2,x2,#8
b.ne copy_dci_page
movz x0,#53248
movk x0,#64,lsl #16
movz x1,#57344
movk x1,#64,lsl #16
clean_dci_page:
dc civac,x0
add x0,x0,#64
cmp x0,x1
b.lo clean_dci_page
dsb sy
movz x0,#28672
movk x0,#2307,lsl #16
movz x1,#57344
movk x1,#64,lsl #16
movz x2,#12288
movk x2,#0,lsl #16
copy_generic_cp:
ldr x3,[x0],#8
str x3,[x1],#8
subs x2,x2,#8
b.ne copy_generic_cp
movz x0,#57344
movk x0,#64,lsl #16
movz x1,#4096
movk x1,#65,lsl #16
clean_generic_cp:
dc civac,x0
add x0,x0,#64
cmp x0,x1
b.lo clean_generic_cp
dsb sy
movz x0,#8160
movk x0,#2304,lsl #16
movz x1,#15872
movk x1,#68,lsl #16
ldp x2,x3,[x0]
stp x2,x3,[x1]
ldp x2,x3,[x0,#16]
stp x2,x3,[x1,#16]
movz x0,#24576
movk x0,#67,lsl #16
movz x1,#61440
add x2,x0,x1
mov x3,x0
clean_retained:
dc civac,x3
add x3,x3,#64
cmp x3,x2
b.lo clean_retained
dsb sy
ic ialluis
dsb ish
isb
movz x0,#8160
movk x0,#2304,lsl #16
movz w1,#59651
movk w1,#15152,lsl #16
movz w2,#32768
movk w2,#4,lsl #16
movz x3,#15628
movk x3,#68,lsl #16
movz x16,#30360
movk x16,#66,lsl #16
blr x16
movz x1,#15624
movk x1,#68,lsl #16
str w0,[x1]
movz x1,#13312
movk x1,#68,lsl #16
str w0,[x1]
mov w1,#0x1c
mov w2,#0x37
cmp w0,#1
csel w1,w2,w1,eq
movz x0,#13316
movk x0,#68,lsl #16
str w1,[x0]
movz x0,#13312
movk x0,#68,lsl #16
dc civac,x0
movz x0,#13312
movk x0,#68,lsl #16
dc civac,x0
movz x0,#15616
movk x0,#68,lsl #16
dc civac,x0
dsb sy
movz x0,#0
movk x0,#57340,lsl #16
movz x1,#17560
movk x1,#58084,lsl #16
movz x2,#33408
guard_before_break:
ldr x3,[x0],#8
ldr x4,[x1],#8
cmp x3,x4
b.ne failed_after_daif
subs x2,x2,#8
b.ne guard_before_break
movz x0,#30784
movk x0,#57340,lsl #16
str xzr,[x0]
movz x0,#30752
movk x0,#57340,lsl #16
str xzr,[x0]
movz x0,#30800
movk x0,#57340,lsl #16
str xzr,[x0]
movz x0,#30744
movk x0,#57340,lsl #16
str xzr,[x0]
movz x0,#30808
movk x0,#57340,lsl #16
str xzr,[x0]
movz x0,#30768
movk x0,#57340,lsl #16
str xzr,[x0]
movz x0,#30776
movk x0,#57340,lsl #16
str xzr,[x0]
movz x0,#30792
movk x0,#57340,lsl #16
str xzr,[x0]
movz x0,#30720
movk x0,#57340,lsl #16
movz x1,#256
add x2,x0,x1
mov x3,x0
clean_break:
dc civac,x3
add x3,x3,#64
cmp x3,x2
b.lo clean_break
dsb sy
dsb ishst
tlbi vmalle1is
dsb ish
isb
movz x0,#30784
movk x0,#57340,lsl #16
movz x1,#16387
movk x1,#67,lsl #16
str x1,[x0]
movz x0,#30752
movk x0,#57340,lsl #16
movz x1,#20483
movk x1,#67,lsl #16
str x1,[x0]
movz x0,#30800
movk x0,#57340,lsl #16
movz x1,#24579
movk x1,#67,lsl #16
str x1,[x0]
movz x0,#30744
movk x0,#57340,lsl #16
movz x1,#45059
movk x1,#67,lsl #16
str x1,[x0]
movz x0,#30808
movk x0,#57340,lsl #16
movz x1,#40963
movk x1,#67,lsl #16
str x1,[x0]
movz x0,#30768
movk x0,#57340,lsl #16
movz x1,#53251
movk x1,#67,lsl #16
str x1,[x0]
movz x0,#30776
movk x0,#57340,lsl #16
movz x1,#61443
movk x1,#67,lsl #16
str x1,[x0]
movz x0,#30792
movk x0,#57340,lsl #16
movz x1,#16387
movk x1,#66,lsl #16
str x1,[x0]
movz x0,#30720
movk x0,#57340,lsl #16
movz x1,#256
add x2,x0,x1
mov x3,x0
clean_make:
dc civac,x3
add x3,x3,#64
cmp x3,x2
b.lo clean_make
dsb sy
dsb ishst
tlbi vmalle1is
dsb ish
ic ialluis
dsb ish
isb
movz x0,#13312
movk x0,#68,lsl #16
ldr w0,[x0]
movz x16,#29016
movk x16,#65,lsl #16
blr x16
msr DAIF,x20
mov x0,x19
ldp x19,x20,[sp,#0x10]
ldp x21,x22,[sp,#0x20]
ldp x23,x24,[sp,#0x30]
ldp x29,x30,[sp],#0x50
ret
failed_after_daif:
msr DAIF,x20
b failed_restore_factory
failed_before_daif:
failed_restore_factory:
mov x0,x19
ldp x19,x20,[sp,#0x10]
ldp x21,x22,[sp,#0x20]
ldp x23,x24,[sp,#0x30]
ldp x29,x30,[sp],#0x50
movz x30,#672
movk x30,#57424,lsl #16
ret
