static int og_panel_frame(uintptr_t frame)
{
    if (!frame || (frame & 3) || READ(0x2131404) != 1 ||
        READ(0x213abc0) != 0x50424732) return 0;
    unsigned sampling = READ(0x213abc8) & ~1u; /* low bit is independent HQ */
#ifdef R19_ALL_OG
    if (sampling != 2 && sampling != 4) return 0;
#else
    if (sampling != 4) return 0;
#endif
    if (READ(0x213abe0) != 0) return 0;
    /* Use the output bits of this frame, as SetDispInfoPanel does. Bit 4
     * selects a second geometry writer which shares the resize work slot. */
    unsigned outputs = READ(frame + 0x10);
    if (outputs & 0x10) return 0;
    unsigned panel = outputs & 15;
    if (panel != 1 && panel != 3 && panel != 5 && panel != 9) return 0;
    /* E017AB72 admits the waveform resize by testing the complete handle.
     * This is a member of the current frame, independent of graph enable. */
    return (READ(frame + 0x90) || READ(frame + 0x94)) &&
           (READ(frame + 0x5c8) || READ(frame + 0x5cc));
}

