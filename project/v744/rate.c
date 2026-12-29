/* Canon R5 Mark II 1.3.2. One policy for the highlighted row and the start request. */
#include <stdint.h>
#include "profile_rows.h"

typedef uint32_t U;
extern U raw_rate_level(void);

U raw_rate_mbps(U mbps, U binned8, U light, U level) {
    if (binned8) {
        switch (mbps) {
        case 2600: mbps = 1670; break;
        case 1670: mbps = 1050; break;
        case 1400: mbps = 875; break;
        case 1340: mbps = 840; break;
        }
    }
    if (light && level)
        for (U i=0; i<sizeof(profiles)/sizeof(profiles[0]); ++i)
            if (profiles[i][0]==mbps) return profiles[i][level];
    return mbps;
}

/* At E0E63F78 x19 owns the movie parameters, x0 the new 0x70-byte
 * request. The producer converts Light to 0 at params+4. The geometry
 * is the recorded buffer, independent of current preview and menu state. */
U *rate_submit(U *packet, const U *params) {
    U kind=((const uint8_t*)params)[0x26];
    if (kind==10 || kind==11) {
        U binned8=kind==10 && packet[1]==8224 && packet[2]==2744;
        packet[10]=raw_rate_mbps(packet[10], binned8, !params[1], raw_rate_level());
    }
    return packet;
}
