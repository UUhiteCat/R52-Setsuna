/* V6.9 C5's existing Card 1, settings-worker and source-generation entries. */
movie_main_size = 0x7a1d9c;
request_mask = 0x780274;
stock_feature = 0x780394;
notify_store = 0x7816a4;
mark_applied = 0x780448;
admit_end = 0x777988;
confirmation = 0x7a4650;
legacy_continue = 0x777980;
epoch_continue = 0x4143c4;
worker_idle = 0x781d40;
worker_acquire = 0x781c98;
SECTIONS {
  /* After the V6.8 Fine summary row, before existing playback diagnostics. */
  .live 0x7a4a00 : { *(.text*) }
  ASSERT(. <= 0x7a5000, "Fine handler exceeds the existing playback bank interval")
}
