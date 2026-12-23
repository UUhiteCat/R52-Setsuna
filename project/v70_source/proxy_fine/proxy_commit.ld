first_alias = 0x7a465a;
og_size_primary_commit_admit = 0x7a42fc;
ENTRY(proxy_main_commit)
SECTIONS {
 .text 0x7a4e00 : { *(.text*) }
 ASSERT(. <= 0x7a5000, "proxy commit exceeds the existing editor bank")
 /DISCARD/ : { *(.comment*) *(.note*) }
}
