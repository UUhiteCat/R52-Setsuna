SECTIONS { . = 0; .repair : { *(.repair) } /DISCARD/ : { *(.ARM.attributes) *(.comment*) *(.note*) } }
