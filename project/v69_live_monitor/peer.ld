existing_job_callback = 0x21397cd;
panel_mode = 0x2122e4c;
panel_rows = 0x2122004;
prepare_rows = 0x2121d0f;
waveform_lookup = 0x2127481;
stock_frame = 0x2139ddd;
SECTIONS {
  .monitor 0x2127764 : { *(.text*) }
  ASSERT(. <= 0x2127800, "monitor overlaps S1 rate callback")
  /DISCARD/ : { *(.ARM.exidx*) }
}
