/* V7.0 S1 repair owned logic, recovered as readable Thumb-2 / ARM source.
 * The relocated Canon body and its 17 interworking veneers are generated from local FW132 Diva by s1_repair.py.
 * This file adds no new behavior, hooks, checks, synchronization or persistent writes. */
.syntax unified
.cpu cortex-a9
.section .repair,"ax",%progbits
.global repair_start
repair_start:

.thumb
.org 0x100, 0
/* Installer pointer is dynamic module base + 0x101. Mark existing module + 0x1c00 as entered, preserve r0/r1, then run the native clone. */
repair_entry:
    push {r0, r1} // +0x0100
    mov r0, pc // +0x0102
    movw r1, #0x1afa // +0x0104
    add r0, r1 // +0x0108
    movs r1, #1 // +0x010a
    str r1, [r0] // +0x010c
    pop {r0, r1} // +0x010e
    b.w native_clone_entry // +0x0110

.thumb
/* Anchors inside the native clone supplied by the source builder. */
.org 0x400, 0
native_clone_entry:
.org 0x4e4, 0
native_standard_continue:
.org 0x4ea, 0
native_private_continue:
.org 0x1000, 0
/* Continue the native clone through its existing private/ordinary continuations. r4 retains the native job. */
native_check_bridge:
    bl repair_enabled // +0x1000
    movw r5, #0x6120 // +0x1004
    mov.w r8, #1 // +0x1008
    cmp r0, #1 // +0x100c
    bne.n L_1014 // +0x100e
    b.w native_private_continue // +0x1010
L_1014:
    cmp r7, #0 // +0x1014
    b.w native_standard_continue // +0x1016

.thumb
.org 0x1080, 0
/* Original scoped clear operation. Retain the existing LDREX/STREX ownership comparison and native fallback; no new synchronization. */
native_clear_bridge:
    push {r1, r2, r3, lr} // +0x1080
    bl repair_enabled // +0x1082
    cmp r0, #1 // +0x1086
    bne.n L_10ae // +0x1088
    movw r2, #0x48cc // +0x108a
L_108e:
    ldrex r1, [r2] // +0x108e
    cmp r1, r4 // +0x1092
    bne.n L_10a6 // +0x1094
    movs r0, #0 // +0x1096
    strex r3, r0, [r2] // +0x1098
    cmp r3, #0 // +0x109c
    bne.n L_108e // +0x109e
    dmb sy // +0x10a0
    b.n L_10aa // +0x10a4
L_10a6:
    clrex // +0x10a6
L_10aa:
    movs r0, #0 // +0x10aa
    pop {r1, r2, r3, pc} // +0x10ac
L_10ae:
    movs r0, #0 // +0x10ae
    movw ip, #0x70b // +0x10b0
    movt ip, #0x400 // +0x10b4
    blx ip // +0x10b8
    pop {r1, r2, r3, pc} // +0x10ba

.thumb
.org 0x1100, 0
/* Read the inherited module enable word at +0x1200; remaining old checks are preserved at their existing addresses. */
repair_enabled:
    addw ip, pc, #0xfc // +0x1100
    ldr.w r0, [ip] // +0x1104
    cmp r0, #1 // +0x1108
    bne.n L_1110 // +0x110a
    b.w repair_current_context // +0x110c
L_1110:
    movs r0, #0 // +0x1110
    bx lr // +0x1112
    cmp r0, #0x4c // +0x1114
    beq.n L_1124 // +0x1116
    cmp r0, #0x43 // +0x1118
    bne.n L_1144 // +0x111a
    ldr r0, [r4, #0x2c] // +0x111c
    cmp r0, #0x10 // +0x111e
    bne.n L_1144 // +0x1120
    b.n L_112a // +0x1122
L_1124:
    ldr r0, [r4, #0x2c] // +0x1124
    cmp r0, #0x13 // +0x1126
    bne.n L_1144 // +0x1128
L_112a:
    ldr r0, [r4, #0x1c] // +0x112a
    cmp r0, #0 // +0x112c
    bne.n L_1144 // +0x112e
    ldr.w r0, [r4, #0x240] // +0x1130
    cmp r0, #1 // +0x1134
    bne.n L_1144 // +0x1136
    ldr.w r0, [r4, #0x244] // +0x1138
    cmp r0, #0 // +0x113c
    bne.n L_1144 // +0x113e
    movs r0, #1 // +0x1140
    bx lr // +0x1142
L_1144:
    movs r0, #0 // +0x1144
    bx lr // +0x1146

.thumb
.org 0x1300, 0
/* Admit the current private job and retain V7 breathing graph 0/1 behavior for Genzo43/profile16. */
repair_current_context:
    b.w select_current_profile // +0x1300
L_1304:
    cmp r0, #0 // +0x1304
    beq.n L_1368 // +0x1306
    tst.w r0, #3 // +0x1308
    bne.n L_1368 // +0x130c
    ldr r1, [r0, #0x28] // +0x130e
    cmp r1, #0x43 // +0x1310
    bne.n L_1368 // +0x1312
    ldr r1, [r0, #0x2c] // +0x1314
    cmp r1, #0x10 // +0x1316
    bne.n L_1368 // +0x1318
    ldr r1, [r0, #0x1c] // +0x131a
    cmp r1, #1 // +0x131c
    bhi.n L_1368 // +0x131e
    ldr r1, [r0, #0x38] // +0x1320
    cmp r1, #0 // +0x1322
    bne.n L_1368 // +0x1324
    ldr.w r1, [r0, #0x240] // +0x1326
    cmp r1, #1 // +0x132a
    bne.n L_1368 // +0x132c
    ldr.w r1, [r0, #0x244] // +0x132e
    cmp r1, #0 // +0x1332
    bne.n L_1368 // +0x1334
    b.w current_rate_family // +0x1336
    movw r2, #0x176a // +0x133a
    cmp r1, r2 // +0x133e
    bne.n L_1368 // +0x1340
L_1342:
    ldrb.w r1, [r0, #0x2bf] // +0x1342
    b.w check_size_before_repair // +0x1346
L_134a:
    push {r0, lr} // +0x134a
    movs r1, #0x7f // +0x134c
    bl matches_seven_formats // +0x134e
    cmp r0, #0 // +0x1352
    pop.w {r0, lr} // +0x1354
    beq.n L_136e // +0x1358
L_135a:
    ldrb.w r1, [r0, #0x2e4] // +0x135a
    cmp r1, #5 // +0x135e
    bne.n L_1368 // +0x1360
    movs r0, #1 // +0x1362
    pop {r1, r2} // +0x1364
    bx lr // +0x1366
L_1368:
    movs r0, #0 // +0x1368
    pop {r1, r2} // +0x136a
    bx lr // +0x136c
L_136e:
    b.w hdr_fallback // +0x136e

.thumb
.org 0x1500, 0
/* Retained HDR fallback tuple; success rejoins the existing postdev check. */
hdr_fallback:
    ldr.w r1, [r0, #0x2e0] // +0x1500
    cmp r1, #0x10 // +0x1504
    beq.n L_150c // +0x1506
    cmp r1, #0x11 // +0x1508
    bne.n L_1540 // +0x150a
L_150c:
    ldr.w r1, [r0, #0x364] // +0x150c
    cmp r1, #1 // +0x1510
    bne.n L_1540 // +0x1512
    ldr.w r1, [r0, #0x2b4] // +0x1514
    movw r2, #0x103 // +0x1518
    cmp r1, r2 // +0x151c
    bne.n L_1540 // +0x151e
    ldr.w r1, [r0, #0x2b8] // +0x1520
    ubfx r1, r1, #0, #0x18 // +0x1524
    movw r2, #0xa02 // +0x1528
    movt r2, #2 // +0x152c
    cmp r1, r2 // +0x1530
    bne.n L_1540 // +0x1532
    ldrb.w r1, [r0, #0x2bf] // +0x1534
    cmp r1, #5 // +0x1538
    bne.n L_1540 // +0x153a
    b.w L_135a // +0x153c
L_1540:
    b.w L_1368 // +0x1540

.thumb
.org 0x1580, 0
/* PAL50 / NTSC59.94 exact nominal, actual and system tuple. */
current_rate_family:
    ldr.w r1, [r0, #0x2ac] // +0x1580
    movw r2, #0x1770 // +0x1584
    cmp r1, r2 // +0x1588
    beq.n L_15a8 // +0x158a
    movw r2, #0x1388 // +0x158c
    cmp r1, r2 // +0x1590
    bne.n L_15c0 // +0x1592
    ldr.w r1, [r0, #0x2b0] // +0x1594
    cmp r1, r2 // +0x1598
    bne.n L_15c0 // +0x159a
    ldrb.w r1, [r0, #0x2e8] // +0x159c
    cmp r1, #1 // +0x15a0
    bne.n L_15c0 // +0x15a2
    b.w L_1342 // +0x15a4
L_15a8:
    ldr.w r1, [r0, #0x2b0] // +0x15a8
    movw r2, #0x176a // +0x15ac
    cmp r1, r2 // +0x15b0
    bne.n L_15c0 // +0x15b2
    ldrb.w r1, [r0, #0x2e8] // +0x15b4
    cmp r1, #0 // +0x15b8
    bne.n L_15c0 // +0x15ba
    b.w L_1342 // +0x15bc
L_15c0:
    b.w L_1368 // +0x15c0

.thumb
.org 0x1600, 0
/* Same rate-family discriminator for the format matcher. */
format_rate_family:
    ldr r3, [r4] // +0x1600
    movw r2, #0x1770 // +0x1602
    cmp r3, r2 // +0x1606
    beq.n L_1624 // +0x1608
    movw r2, #0x1388 // +0x160a
    cmp r3, r2 // +0x160e
    bne.n L_163a // +0x1610
    ldr r3, [r4, #4] // +0x1612
    cmp r3, r2 // +0x1614
    bne.n L_163a // +0x1616
    ldrb.w r3, [r4, #0x3c] // +0x1618
    cmp r3, #1 // +0x161c
    bne.n L_163a // +0x161e
    b.w L_1826 // +0x1620
L_1624:
    ldr r3, [r4, #4] // +0x1624
    movw r2, #0x176a // +0x1626
    cmp r3, r2 // +0x162a
    bne.n L_163a // +0x162c
    ldrb.w r3, [r4, #0x3c] // +0x162e
    cmp r3, #0 // +0x1632
    bne.n L_163a // +0x1634
    b.w L_1826 // +0x1636
L_163a:
    b.w format_no // +0x163a

.thumb
.org 0x1800, 0
/* Seven format tuples and caller-provided format bit mask; return matched bit or zero. */
matches_seven_formats:
    push.w {r1, r2, r3, r4, r5, r6, r7, r8, ip, lr} // +0x1800
    cmp r0, #0 // +0x1804
    beq.n format_no // +0x1806
    tst.w r0, #3 // +0x1808
    bne.n format_no // +0x180c
    add.w r4, r0, #0x2ac // +0x180e
    b.w format_rate_family // +0x1812
    nop // +0x1816
    cmp r3, r2 // +0x1818
    bne.n format_no // +0x181a
    ldr r3, [r4, #4] // +0x181c
    movw r2, #0x176a // +0x181e
    cmp r3, r2 // +0x1822
    bne.n format_no // +0x1824
L_1826:
    ldrb r3, [r4, #0x13] // +0x1826
    b.w check_size_before_format // +0x1828
L_182c:
    ldrb.w r3, [r4, #0x38] // +0x182c
    cmp r3, #5 // +0x1830
    bne.n format_no // +0x1832
    ldr r3, [r4, #0x34] // +0x1834
    movw r2, #0xfffe // +0x1836
    movt r2, #0xffff // +0x183a
    tst r3, r2 // +0x183e
    bne.n hdr_format_mask // +0x1840
L_1842:
    ldr r5, [r4, #8] // +0x1842
    ldr r6, [r4, #0xc] // +0x1844
    ubfx r6, r6, #0, #0x18 // +0x1846
    addw r2, pc, #0x2c // +0x184a
    movs r7, #7 // +0x184e
L_1850:
    ldr r3, [r2] // +0x1850
    cmp r5, r3 // +0x1852
    bne.n L_186a // +0x1854
    ldr r3, [r2, #4] // +0x1856
    cmp r6, r3 // +0x1858
    bne.n L_186a // +0x185a
    ldr.w ip, [r2, #8] // +0x185c
    tst.w ip, r1 // +0x1860
    beq.n format_no // +0x1864
    mov r0, ip // +0x1866
    b.n L_1872 // +0x1868
L_186a:
    adds r2, #0xc // +0x186a
    subs r7, #1 // +0x186c
    bne.n L_1850 // +0x186e
format_no:
    movs r0, #0 // +0x1870
L_1872:
    pop.w {r1, r2, r3, r4, r5, r6, r7, r8, ip, pc} // +0x1872
    nop // +0x1876

.thumb
.org 0x18d0, 0
/* Keep the inherited six-format HDR mask. */
hdr_format_mask:
    cmp r3, #0x10 // +0x18d0
    beq.n L_18d8 // +0x18d2
    cmp r3, #0x11 // +0x18d4
    bne.n L_18e6 // +0x18d6
L_18d8:
    ldr.w r2, [r0, #0x364] // +0x18d8
    cmp r2, #1 // +0x18dc
    bne.n L_18e6 // +0x18de
    movs r1, #0x3f // +0x18e0
    b.w L_1842 // +0x18e2
L_18e6:
    b.w format_no // +0x18e6

.thumb
.org 0x1900, 0
/* Size IDs 3/5 choose the DCI and UHD repair admission paths. */
check_size_before_repair:
    cmp r1, #5 // +0x1900
    beq.n L_190c // +0x1902
    cmp r1, #3 // +0x1904
    bne.n L_1910 // +0x1906
    b.w dci_repair_admission // +0x1908
L_190c:
    b.w L_134a // +0x190c
L_1910:
    b.w L_1368 // +0x1910

.thumb
.org 0x1940, 0
/* Same size classification before format matching. */
check_size_before_format:
    cmp r3, #5 // +0x1940
    beq.n L_194c // +0x1942
    cmp r3, #3 // +0x1944
    bne.n L_1950 // +0x1946
    b.w dci_format_admission // +0x1948
L_194c:
    b.w L_182c // +0x194c
L_1950:
    b.w format_no // +0x1950

.thumb
.org 0x1970, 0
/* DCI graph/profile validation before scoped repair, including the V7 breathing correction. */
dci_repair_admission:
    push {r3} // +0x1970
    ldr r2, [r0, #0x28] // +0x1972
    subs r2, #0x43 // +0x1974
    cmp r2, #2 // +0x1976
    bhi.n L_19a6 // +0x1978
    ldr r3, [r0, #0x2c] // +0x197a
    subs r3, #0x10 // +0x197c
    cmp r3, r2 // +0x197e
    bne.n L_19a6 // +0x1980
    ldr r3, [r0, #0x1c] // +0x1982
    cmp r2, #0 // +0x1984
    beq.n L_198e // +0x1986
    cmp r3, #1 // +0x1988
    bne.n L_19a6 // +0x198a
    b.n L_1992 // +0x198c
L_198e:
    cmp r3, #1 // +0x198e
    bhi.n L_19a6 // +0x1990
L_1992:
    ldr r3, [r0, #0x38] // +0x1992
    cmp r3, #0 // +0x1994
    bne.n L_19a6 // +0x1996
    ldr.w r3, [r0, #0x32c] // +0x1998
    cmp r3, r2 // +0x199c
    bne.n L_19a6 // +0x199e
    pop {r3} // +0x19a0
    b.w L_134a // +0x19a2
L_19a6:
    pop {r3} // +0x19a6
    b.w L_1368 // +0x19a8

.thumb
.org 0x19ac, 0
/* DCI graph/profile validation before format matching, including the V7 breathing correction. */
dci_format_admission:
    push {r3} // +0x19ac
    ldr r2, [r0, #0x28] // +0x19ae
    subs r2, #0x43 // +0x19b0
    cmp r2, #2 // +0x19b2
    bhi.n L_19e2 // +0x19b4
    ldr r3, [r0, #0x2c] // +0x19b6
    subs r3, #0x10 // +0x19b8
    cmp r3, r2 // +0x19ba
    bne.n L_19e2 // +0x19bc
    ldr r3, [r0, #0x1c] // +0x19be
    cmp r2, #0 // +0x19c0
    beq.n L_19ca // +0x19c2
    cmp r3, #1 // +0x19c4
    bne.n L_19e2 // +0x19c6
    b.n L_19ce // +0x19c8
L_19ca:
    cmp r3, #1 // +0x19ca
    bhi.n L_19e2 // +0x19cc
L_19ce:
    ldr r3, [r0, #0x38] // +0x19ce
    cmp r3, #0 // +0x19d0
    bne.n L_19e2 // +0x19d2
    ldr.w r3, [r0, #0x32c] // +0x19d4
    cmp r3, r2 // +0x19d8
    bne.n L_19e2 // +0x19da
    pop {r3} // +0x19dc
    b.w L_182c // +0x19de
L_19e2:
    pop {r3} // +0x19e2
    b.w format_no // +0x19e4

.thumb
.org 0x1a00, 0
/* Preserve caller r1/r2, dispatch private Genzo43/44/45, and match profile16/17/18. */
select_current_profile:
    push {r1, r2} // +0x1a00
    mov r0, r4 // +0x1a02
    cmp r0, #0 // +0x1a04
    beq.n L_1a8e // +0x1a06
    tst.w r0, #3 // +0x1a08
    bne.n L_1a8e // +0x1a0c
    ldr r1, [r0, #0x28] // +0x1a0e
    cmp r1, #0x44 // +0x1a10
    beq.n L_1a1c // +0x1a12
    cmp r1, #0x45 // +0x1a14
    beq.n L_1a94 // +0x1a16
    b.w L_1304 // +0x1a18
L_1a1c:
    cmp r0, #0 // +0x1a1c
    beq.n L_1a8e // +0x1a1e
    tst.w r0, #3 // +0x1a20
    bne.n L_1a8e // +0x1a24
    ldr r1, [r0, #0x28] // +0x1a26
    movw r2, #0x44 // +0x1a28
    cmp r1, r2 // +0x1a2c
    bne.n L_1a8e // +0x1a2e
    ldr r1, [r0, #0x2c] // +0x1a30
    movw r2, #0x11 // +0x1a32
    cmp r1, r2 // +0x1a36
    bne.n L_1a8e // +0x1a38
    ldr r1, [r0, #0x1c] // +0x1a3a
    movw r2, #1 // +0x1a3c
    cmp r1, r2 // +0x1a40
    bne.n L_1a8e // +0x1a42
    ldr r1, [r0, #0x38] // +0x1a44
    movw r2, #0 // +0x1a46
    cmp r1, r2 // +0x1a4a
    bne.n L_1a8e // +0x1a4c
    ldr.w r1, [r0, #0x240] // +0x1a4e
    movw r2, #1 // +0x1a52
    cmp r1, r2 // +0x1a56
    bne.n L_1a8e // +0x1a58
    ldr.w r1, [r0, #0x244] // +0x1a5a
    movw r2, #0 // +0x1a5e
    cmp r1, r2 // +0x1a62
    bne.n L_1a8e // +0x1a64
    ldr.w r1, [r0, #0x32c] // +0x1a66
    movw r2, #1 // +0x1a6a
    cmp r1, r2 // +0x1a6e
    bne.n L_1a8e // +0x1a70
    push {r4, lr} // +0x1a72
    movs r1, #0x7f // +0x1a74
    bl matches_seven_formats // +0x1a76
    cmp r0, #0 // +0x1a7a
    beq.n L_1a88 // +0x1a7c
    pop.w {r4, lr} // +0x1a7e
    movs r0, #1 // +0x1a82
    pop {r1, r2} // +0x1a84
    bx lr // +0x1a86
L_1a88:
    pop.w {r4, lr} // +0x1a88
    b.n L_1a8e // +0x1a8c
L_1a8e:
    movs r0, #0 // +0x1a8e
    pop {r1, r2} // +0x1a90
    bx lr // +0x1a92
L_1a94:
    cmp r0, #0 // +0x1a94
    beq.n L_1b06 // +0x1a96
    tst.w r0, #3 // +0x1a98
    bne.n L_1b06 // +0x1a9c
    ldr r1, [r0, #0x28] // +0x1a9e
    movw r2, #0x45 // +0x1aa0
    cmp r1, r2 // +0x1aa4
    bne.n L_1b06 // +0x1aa6
    ldr r1, [r0, #0x2c] // +0x1aa8
    movw r2, #0x12 // +0x1aaa
    cmp r1, r2 // +0x1aae
    bne.n L_1b06 // +0x1ab0
    ldr r1, [r0, #0x1c] // +0x1ab2
    movw r2, #1 // +0x1ab4
    cmp r1, r2 // +0x1ab8
    bne.n L_1b06 // +0x1aba
    ldr r1, [r0, #0x38] // +0x1abc
    movw r2, #0 // +0x1abe
    cmp r1, r2 // +0x1ac2
    bne.n L_1b06 // +0x1ac4
    ldr.w r1, [r0, #0x240] // +0x1ac6
    movw r2, #1 // +0x1aca
    cmp r1, r2 // +0x1ace
    bne.n L_1b06 // +0x1ad0
    ldr.w r1, [r0, #0x244] // +0x1ad2
    movw r2, #0 // +0x1ad6
    cmp r1, r2 // +0x1ada
    bne.n L_1b06 // +0x1adc
    ldr.w r1, [r0, #0x32c] // +0x1ade
    movw r2, #2 // +0x1ae2
    cmp r1, r2 // +0x1ae6
    bne.n L_1b06 // +0x1ae8
    push {r4, lr} // +0x1aea
    movs r1, #0x7f // +0x1aec
    bl matches_seven_formats // +0x1aee
    cmp r0, #0 // +0x1af2
    beq.n L_1b00 // +0x1af4
    pop.w {r4, lr} // +0x1af6
    movs r0, #1 // +0x1afa
    pop {r1, r2} // +0x1afc
    bx lr // +0x1afe
L_1b00:
    pop.w {r4, lr} // +0x1b00
    b.n L_1b06 // +0x1b04
L_1b06:
    movs r0, #0 // +0x1b06
    pop {r1, r2} // +0x1b08
    bx lr // +0x1b0a

.arm
.org 0x1d00, 0
/* Retained ARM-mode stage observer. Saves registers, captures declared native slots once per selected caller, then forwards to native event send. The V7 installer leaves this observer unarmed. */
dormant_stage_observer:
    push {r4, r5, r6, r7, r8, sb, sl, fp, ip, lr} // +0x1d00
    add r4, pc, #0x1f4 // +0x1d04
    movw r7, #0x2064 // +0x1d08
    movt r7, #0x1161 // +0x1d0c
    cmp r0, r7 // +0x1d10
    bne L_1dcc // +0x1d14
    movw r7, #0x4d99 // +0x1d18
    movt r7, #0x402 // +0x1d1c
    cmp lr, r7 // +0x1d20
    moveq r5, #0 // +0x1d24
    beq L_1d54 // +0x1d28
    movw r7, #0x5277 // +0x1d2c
    movt r7, #0x402 // +0x1d30
    cmp lr, r7 // +0x1d34
    moveq r5, #1 // +0x1d38
    beq L_1d54 // +0x1d3c
    movw r7, #0x582f // +0x1d40
    movt r7, #0x402 // +0x1d44
    cmp lr, r7 // +0x1d48
    moveq r5, #2 // +0x1d4c
    bne L_1dcc // +0x1d50
L_1d54:
    add r6, r4, #0xc0 // +0x1d54
    add r6, r6, r5, lsl #2 // +0x1d58
    ldrex r7, [r6] // +0x1d5c
    cmp r7, #0 // +0x1d60
    bne L_1dcc // +0x1d64
    mov r7, #1 // +0x1d68
    strex r8, r7, [r6] // +0x1d6c
    cmp r8, #0 // +0x1d70
    bne L_1dcc // +0x1d74
    sub sl, r4, #0x40 // +0x1d78
    add r4, r4, r5, lsl #6 // +0x1d7c
    movw r7, #0x4753 // +0x1d80
    movt r7, #0x3254 // +0x1d84
    str r7, [r4] // +0x1d88
    add r7, r5, #1 // +0x1d8c
    orr r7, r7, #0x10000 // +0x1d90
    str r7, [r4, #4] // +0x1d94
    str lr, [r4, #8] // +0x1d98
    mov r8, #0xc // +0x1d9c
    add sb, r4, #0xc // +0x1da0
L_1da4:
    ldr r6, [sl], #4 // +0x1da4
    ldr r6, [r6] // +0x1da8
    str r6, [sb], #4 // +0x1dac
    subs r8, r8, #1 // +0x1db0
    bne L_1da4 // +0x1db4
    mov r6, #0 // +0x1db8
    str r6, [r4, #0x3c] // +0x1dbc
    dmb ish // +0x1dc0
    mov r1, r4 // +0x1dc4
    mov r2, #0x40 // +0x1dc8
L_1dcc:
    clrex // +0x1dcc
    pop {r4, r5, r6, r7, r8, sb, sl, fp, ip, lr} // +0x1dd0
    ldr pc, [pc, #-4] // +0x1dd4
