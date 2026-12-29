/* FW132. Read this clip's number and grade in one pass. No file calls
 * or live menu inputs. A direct getter call must never draw a widget. */
#include <stdint.h>
typedef uint32_t U;
typedef uint64_t Q;
extern U raw_rate_mbps(U base, U binned, U light, U level);

#define PLAY(T, offset) (*(const volatile T *)(uintptr_t)(0x245b40u + (offset)))

static U overhead(U group, U frames, U samples)
{
    /* repi + timecode, four PCM channels (including final padding),
     * CRAW index, CTMD header and aligned CTMD samples. */
    return 140 + ((4 * group + 7) & ~7u) + 4 * group
           + 12 * samples + ((35567 * frames + 7) & ~7u);
}

static U recorded(U *grade)
{
    const U kbps = PLAY(U,0x424);
    const U original = kbps / 1000;
    const U size = PLAY(U,0x414);
    /* Canon's RAW and SRAW IDs from tag 1. Also reject AVC/HEVC and
     * unrecognised data before trying to infer any recording profile. */
    const U codec = PLAY(U,0x418);
    if ((size != 0x90 && size != 0x93) || codec == 1 || codec == 2 ||
        PLAY(uint8_t,0x1c) || PLAY(uint8_t,0x412) ||
        (kbps % 1000 && kbps % 1000 != 200))
        return original;
    const Q bytes = PLAY(Q,0xa8);
    const U n = PLAY(U,0x380);
    const U fps = PLAY(U,0x384);
    if (!n || n > 0xffffff || bytes > (1ULL << 44) ||
        bytes <= 2097152 || kbps != PLAY(U,0x424))
        return original;
    U p, q, g, light;
    switch (fps) {
    case 5994: p=60000; q=1001; g=30; light=size==0x90 ? 2600 : 840; break;
    case 5000: p=50; q=1; g=25; light=size==0x90 ? 2600 : 700; break;
    case 2997: p=30000; q=1001; g=15; light=size==0x90 ? 1670 : 420; break;
    case 2500: p=25; q=1; g=25; light=size==0x90 ? 1400 : 350; break;
    case 2400: p=24; q=1; g=12; light=size==0x90 ? 1340 : 330; break;
    case 2397:
    case 2398: p=24000; q=1001; g=12; light=size==0x90 ? 1340 : 330; break;
    default: return original;
    }
    /* 8K Binned Standard can carry 2600 even though the video is 1670.
     * There is no multiplier for Standard. Native SRAW Standard is unchanged. */
    U legacy = original == light || (size==0x90 && original==2600);
    if (!legacy && kbps%1000 != 200) return original;
    const U samples = 48000u * g * q / p;
    const U blocks = (n - 1) / g;
    const Q other = 2097152 + (Q)blocks * overhead(g,g,samples)
                          + overhead(g,n-blocks*g,samples);
    if (bytes<=other) return original;
    const Q divisor = (Q)125000 * q * n;
    const Q rate = ((bytes-other)*p + divisor/2) / divisor;
    if (rate<100 || rate>2800) return original;

    /* Only admit targets from the original cadence/quality family.
     * Noise in the estimate (audio, partial blocks, clip length) must not
     * silently select an arbitrary nearest rate on unknown material. */
    U best=original, distance=~0u, match=0;
    for (U binned=0; binned<=(size==0x90); ++binned) {
        for (U level=0; level<=(!legacy || original==light ? 3u : 0u); ++level) {
            U v=raw_rate_mbps(legacy ? original : light,binned,1,level);
            if (!legacy && v!=original) continue;
            U diff=rate>v ? (U)rate-v : v-(U)rate;
            if (diff<distance) { best=v; distance=diff; match=level; }
        }
    }
    if (n!=PLAY(U,0x380) || bytes!=PLAY(Q,0xa8) || size!=PLAY(U,0x414) ||
        fps!=PLAY(U,0x384) || kbps!=PLAY(U,0x424))
        return PLAY(U,0x424)/1000;
    if (distance>best || distance*100>best*3) return original;
    *grade=match;
    return best;
}

extern void playback_badge(uintptr_t view, U grade);
U playback_panel(uintptr_t view, U item, uintptr_t caller)
{
    U level=0;
    U rate=recorded(&level);
    if (caller==0xe09fcd08 && item==0xa3 && view>0x19 && !(view&1) &&
        view==*(const volatile uintptr_t *)0x2745d0)
        playback_badge(view, level);
    return rate;
}
