#include "layout.h"
#define OG_CHECKSUM_CHAIN 0xfe1bc05au

static uint32_t word(const volatile uint8_t *bytes)
{
    return bytes[0] | (uint32_t)bytes[1] << 8 |
           (uint32_t)bytes[2] << 16 | (uint32_t)bytes[3] << 24;
}

uint32_t combined_s1_decode(void)
{
    const volatile uint8_t *record = (const volatile uint8_t *)0x800fe0;
    if (word(record) != 0x42434752u || word(record + 4) != 0x00200001u ||
        (word(record + 8) & 6u) == 6u || word(record + 8) > 55u || word(record + 12) != ~word(record + 8) ||
        word(record + 20) != 0x52474801u || word(record + 24) != 0xc800u) {
        return UINT32_MAX;
    }
    uint32_t crc = ~0u;
    for (uint32_t index = 0; index < 28; ++index) {
        crc ^= record[index];
        for (uint32_t bit = 0; bit < 8; ++bit) {
            crc = (crc >> 1) ^ (0xedb88320u & (0u - (crc & 1u)));
        }
    }
    return word(record + 28) == ~crc ? word(record + 8) : UINT32_MAX;
}

static void copy_words(uint32_t destination, uint32_t source, uint32_t length)
{
    volatile uint32_t *output = (volatile uint32_t *)destination;
    const volatile uint32_t *input = (const volatile uint32_t *)source;
    for (uint32_t index = 0; index < length / 4; ++index) {
        output[index] = input[index];
    }
}

uint32_t combined_s1_prepare(uint32_t mask)
{
    for(uint32_t address=0x2120000u;address<0x2128000u;address+=4)
        *(volatile uint32_t *)address=0;
    copy_words(0x2120000u, 0x809800u, 0x2000u);
    copy_words(0x2125e00u, 0x80b800u, 0x200u);
    copy_words(0x2126000u, 0x80ba00u, 0x200u);
    copy_words(0x2127000u, 0x80bc00u, 0xc00u);
    copy_words(0x213b000u, 0x801200u, 0x5000u);
    copy_words(PLAYBACK_RESIDENT, 0x806200u, 0x2000u);
    PLAYBACK_STATE->magic = PLAYBACK_MAGIC;
    PLAYBACK_STATE->stage = 0;
    /* The playback bank owns the displayed desqueeze selection. */
    *(volatile uint32_t *)0x2122e4cu = mask >> 3;
    PLAYBACK_STATE->mask = mask & 7u;
    PLAYBACK_STATE->error = 0;
    for (uint32_t address = 0x2120000u; address < 0x2140000u; address += 32) {
        __asm__ volatile("mcr p15,0,%0,c7,c10,1" :: "r"(address) : "memory");
    }
    uint32_t zero = 0;
    __asm__ volatile("dsb sy\nmcr p15,0,%0,c7,c1,0\ndsb sy\nisb sy"
                     :: "r"(zero) : "memory");
    if (mask & 2u) {
        *(volatile uint32_t *)0x800254 = 0x213b301;
        *(volatile uint32_t *)0x800128 = OG_CHECKSUM_CHAIN;
        __asm__ volatile("dmb sy" ::: "memory");
    }
    return (mask & 7u) >> 1;
}
