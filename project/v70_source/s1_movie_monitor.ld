pb_file_closed = 0x2120eb7;
pb_aspect_entry = 0x21210e1;
SECTIONS {
    .movie_panel 0x2121700 : { *(.movie_panel) }
    ASSERT(SIZEOF(.movie_panel) == 0x900, "invalid S1 movie monitor extent")
    /DISCARD/ : { *(.ARM.attributes) *(.comment*) *(.note*) }
}
