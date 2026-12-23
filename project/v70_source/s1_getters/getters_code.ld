SECTIONS { . = 0; .getters : { *(.getters) } /DISCARD/ : { *(.ARM.attributes) *(.comment*) *(.note*) } }
