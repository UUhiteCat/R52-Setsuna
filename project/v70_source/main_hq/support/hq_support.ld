hq_0027f000 = 0x27f000;
hq_00403014 = 0x403014;
hq_004030ac = 0x4030ac;
hq_0040361c = 0x40361c;
hq_0040370c = 0x40370c;
hq_00403ac8 = 0x403ac8;
hq_00403c78 = 0x403c78;
hq_00403e34 = 0x403e34;
hq_00404000 = 0x404000;
hq_00404410 = 0x404410;
hq_00404570 = 0x404570;
hq_0040485c = 0x40485c;
hq_004048d8 = 0x4048d8;
hq_00404af0 = 0x404af0;
hq_00405b68 = 0x405b68;
hq_00406420 = 0x406420;
hq_00412edf = 0x412edf;
hq_00413000 = 0x413000;
hq_0041b78f = 0x41b78f;
hq_0041ee87 = 0x41ee87;
hq_007a4ab4 = 0x7a4ab4;
hq_e1833000 = 0xe1833000;
hq_e183b000 = 0xe183b000;
hq_e2ae4000 = 0xe2ae4000;
hq_e2dcc000 = 0xe2dcc000;
SECTIONS {
.hq_support_40000 0x400000 : { KEEP(*(.hq_support_40000)) }
.hq_support_47000 0x407000 : { KEEP(*(.hq_support_47000)) }
.hq_support_3f000 0x408000 : { KEEP(*(.hq_support_3f000)) }
.hq_support_3e000 0x409000 : { KEEP(*(.hq_support_3e000)) }
.hq_support_3b000 0x40a000 : { KEEP(*(.hq_support_3b000)) }
.hq_support_3a000 0x40d000 : { KEEP(*(.hq_support_3a000)) }
.hq_support_38000 0x40f000 : { KEEP(*(.hq_support_38000)) }
.hq_support_34000 0x412000 : { KEEP(*(.hq_support_34000)) }
.hq_support_30000 0x414000 : { KEEP(*(.hq_support_30000)) }
.hq_support_22000 0x417000 : { KEEP(*(.hq_support_22000)) }
.hq_support_2440c 0x41940c : { KEEP(*(.hq_support_2440c)) }
.hq_support_29000 0x41e000 : { KEEP(*(.hq_support_29000)) }
.hq_support_04000 0x438000 : { KEEP(*(.hq_support_04000)) }
.hq_support_0f000 0x443000 : { KEEP(*(.hq_support_0f000)) }
.hq_support_0f14c 0x44314c : { KEEP(*(.hq_support_0f14c)) }
.hq_support_36000 0x445000 : { KEEP(*(.hq_support_36000)) }
/DISCARD/ : { *(.comment*) *(.note*) }
}
