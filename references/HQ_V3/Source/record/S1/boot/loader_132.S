.syntax unified
.thumb
movw r0,#44800
movt r0,#57360
mcr p15,0,r0,c12,c0,0
isb sy
movw r0,#8192
movt r0,#0
mov sp,r0
mrc p15,0,r5,c0,c0,5
ands r0,r5,#15
bne secondary
movw r0,#512
movt r0,#128
movw r1,#45056
movt r1,#531
movw r2,#20480
movt r2,#0
copy_resident:
ldr r3,[r0],#4
str r3,[r1],#4
subs r2,#4
bne copy_resident
mov r2,lr
movw r0,#45056
movt r0,#531
movw r1,#20480
movt r1,#0
bl clean
movw r0,#45056
movt r0,#531
movw r1,#20480
movt r1,#0
bl invalidate
mov lr,r2
b.w primary
.align 2
secondary:
ldr.w pc,[pc]
.word 3759144961
primary:
ldr.w pc,[pc]
.word 34844717
clean:
ldr.w pc,[pc]
.word 3762159205
invalidate:
ldr.w pc,[pc]
.word 3762159417
