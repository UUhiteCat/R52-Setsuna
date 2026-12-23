photo_service_tick = 0x3df2a0;
        volume_receipt = 0x3df7e0;
        sound_state = 0x3df600;
        SECTIONS {
          . = 0x3af800;
          .sound : { *(.text*) *(.rodata*) }
          ASSERT(. <= 0x3b0000, "sound overlaps DGO table")
          . = 0x3dcb00;
          .sound_open : { *(.sound_open) }
          ASSERT(. <= 0x3dce00, "finder overlaps auxiliary code")
          /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) }
        }
