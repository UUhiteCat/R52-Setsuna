#include "movie_size_native.h"

void ogboot_normal_shutdown_gui(uintptr_t packet);

void movie_monitor_input(uintptr_t packet)
{
    movie_fine_observe_input(packet);
    ogboot_normal_shutdown_gui(packet);
}

/* The upstream dispatch checks the ready state and passes the native rows
 * after construction. Keep its page-5 monitor location in both layouts. */
int movie_monitor_rows(unsigned page, volatile OGBOOTRow rows[7])
{
    const unsigned monitor_id = 0x48510003u;
    if (page != 5 || !rows) return 0;
    unsigned slot;
    if (rows[0].func == 344 && rows[1].func == 54) slot = 2;
    else if (rows[0].func == 54 && rows[1].func == 300) slot = 4;
    else return 0;
    if (rows[slot].func != 1 && rows[slot].func != monitor_id) return 0;
    rows[slot] = (OGBOOTRow){monitor_id, (uint16_t)(9 + slot), 0};
    return 1;
}
