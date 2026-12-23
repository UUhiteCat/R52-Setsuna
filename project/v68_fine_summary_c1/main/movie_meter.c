/* Display-only estimates from C043--C078. Native IDs are Canon's NTSC main RAW list.
 * Rates are decimal Mb/s. Storage uses the entire CRM file divided by track duration.
 */
#include "movie_meter.h"
#include "movie_size_native.h"

typedef uintptr_t View;
#define GUI(addr, type) ((type)(uintptr_t)(addr))
#define CALL0(addr) GUI(addr,unsigned (*)(void))()
/* Columns follow the measured format keys. These four NTSC cadences map to the
 * native rate keys 4, 6, 8 and 9. Empty pairs are unavailable formats. */
static const MovieMeterRate rates[][2][TEXT_SRAW_FULL] = {
    {{{0,0},{1860,28},{0,0},{1860,27},{0,0}},
     {{2600,27},{840,28},{2600,28},{840,27},{0,0}}},
    {{{2599,20},{930,19},{2599,19},{930,19},{2600,13}},
     {{1671,19},{420,19},{1670,19},{420,19},{1670,15}}},
    {{{2599,18},{751,17},{2483,18},{750,17},{2602,17}},
     {{1340,17},{330,17},{1340,17},{330,17},{1340,17}}},
    {{{2599,17},{740,18},{2481,18},{740,17},{2602,17}},
     {{1340,17},{330,18},{1340,17},{330,18},{1340,17}}}
};

const MovieMeterRate *movie_meter_preview(unsigned key,unsigned rate,unsigned quality)
{
    static const uint8_t cadence[]={0,4,1,4,2,3};
    if (rate-4>=sizeof cadence || key>=TEXT_FORMAT_COUNT || quality>1) return 0;
    if (cadence[rate-4]==4) return 0;
    /* Full SRAW has no calibrated clip yet. Use the matching 4K OG
     * cadence and compression as its provisional menu estimate. */
    if (key==TEXT_SRAW_FULL) key=TEXT_SRAW_BINNED;
    const MovieMeterRate *r=&rates[cadence[rate-4]][quality][key];
    return r->video_mbps ? r : 0;
}

static int card_one(void)
{
    unsigned route=movie_property(0x284);
    return movie_property(0x297)==0 && (route==2 || (route==0 && CALL0(0xe088c2f0)==1));
}

static unsigned card_seconds(unsigned mbps)
{
    /* Same readiness checks and two cached GUI getters as GetDriveFreeSize.
     * Avoid a filesystem query from a drawing or property callback. */
    if (GUI(0xe0656ea0,unsigned (*)(unsigned))(1)!=1 ||
        (GUI(0xe0656f30,unsigned (*)(unsigned))(1)&2)) return UINT32_MAX;
    unsigned cluster=GUI(0xe0657100,unsigned (*)(unsigned))(1);
    unsigned available=GUI(0xe0657170,unsigned (*)(unsigned))(1);
    if (!cluster || available==UINT32_MAX) return UINT32_MAX;
    uint64_t seconds=(uint64_t)cluster*available/(125000u*mbps);
    return seconds>359999 ? 359999 : (unsigned)seconds;
}

#define FORMAT GUI(0xe1484710,int (*)(char *,const char *,...))

/* Match Canon's parent-tab projection: resolution stays bright, rate needs
 * a matching resolution/rate row, quality needs the complete tuple.
 * Full sampling adds its established low-rate constraint to that list. */
static __attribute__((noinline)) unsigned compatible_tabs(unsigned key,unsigned cadence,unsigned quality)
{
    const volatile StockDialogRows *list=(const volatile StockDialogRows *)(uintptr_t)0x26da60;
    unsigned count=list->count, matched=0;
    if (count<=15) {
        for (unsigned i=0;i<count;++i) {
            const volatile OgSizeRow *row=&list->rows[i];
            if (key>=TEXT_RAW_FULL && row->rate_key<6) continue;
            if (row->resolution_key!=key%2 || row->rate_key!=cadence) continue;
            matched |= 1;
            if (row->quality_key==quality) matched |= 2;
        }
    }
    View owner=*(const volatile View *)0x26e6f8;
    View tabs=GUI(0xe089d3c0,View (*)(View))(owner);
    GUI(0xe0850d10,void (*)(View,unsigned,unsigned))(tabs,3,0);
    GUI(0xe0850d10,void (*)(View,unsigned,unsigned))(tabs,4,!(matched&1));
    GUI(0xe0850d10,void (*)(View,unsigned,unsigned))(tabs,6,!(matched&2));
    return matched;
}

int movie_meter_menu(View view,unsigned key,unsigned cadence,unsigned quality)
{
    /* The raster is the encoded active area. In particular 8K Binned
     * stores 8192x2720 with a 3:2 displayed field of view. */
    static const char raster[][15] = {
        "8192x4320 17:9", "4096x2160 17:9", "8192x2720 3:2",
        "4096x2720 3:2", "8192x5440 3:2", "4096x2720 3:2"
    };
    static const char fps[][7] = {"59.94p","50p","29.97p","25p","24p","23.98p"};
    if (key>=TEXT_FORMAT_COUNT) return 0;
    unsigned matched=compatible_tabs(key,cadence,quality);
    unsigned id=movie_raw_preview_id(key%2,cadence,quality);
    if (!(matched&2) || id==UINT32_MAX) {
        GUI(0xe09197d0,void (*)(unsigned))(key%2 ? 71 : 8);
        /* Stock status item 11 carries localized resource 0x1f44.
         * This is presentation only; the Full sampling choice stays disabled. */
        GUI(0xe0919b50,void (*)(unsigned))(1);
        return 1;
    }
    /* Update the parent Format tab from the same preview tuple. Canon's
     * icon helper changes the view property without committing a size. */
    GUI(0xe09197d0,void (*)(unsigned))(id);
    /* The first Format focus bypasses Canon's stock selection callback.
     * Rebuild the complete valid-size group even if item 11 is already hidden. */
    for (unsigned item=5; item<=11; ++item) {
        if (item!=6) GUI(0xe064de10,void (*)(View,unsigned,unsigned))(view,item,item!=11);
    }
    unsigned flag=GUI(0xe0b335d0,unsigned (*)(unsigned))(id);
    GUI(0xe095c920,void (*)(View,unsigned,unsigned,unsigned))(view,id,flag,6);
    GUI(0xe095c860,void (*)(View,unsigned))(view,7);
    GUI(0xe095c510,void (*)(View,unsigned,unsigned))(view,id,9);
    char caption[32];
    FORMAT(caption,"%s %s",raster[key],fps[cadence-4]);
    movie_title(view,5,caption);
    const MovieMeterRate *rate=movie_meter_preview(key,cadence,quality);
    unsigned seconds=UINT32_MAX;
    if (rate && card_one()) seconds=card_seconds(rate->video_mbps + rate->file_overhead_mbps);
    if (seconds==UINT32_MAX) {
        /* Canon calculates time for the previewed native ID and actual card route. */
        GUI(0xe095c5e0,void (*)(View,unsigned,unsigned,unsigned,unsigned))
            (view,0,id,movie_property(0x149),10);
        seconds=GUI(0xe095c9c0,unsigned (*)(unsigned))(id);
    } else {
        FORMAT(caption,"~%u Mbps",rate->video_mbps);
        movie_title(view,10,caption);
    }
    GUI(0xe095c870,void (*)(View,unsigned,unsigned))(view,seconds,8);
    return 1;
}
