.syntax unified
.cpu cortex-a9
.thumb
.text
.global current_raw_waveform
.thumb_func
current_raw_waveform:
    ldr ip, =0xe017aa2f
    cmp r3, ip
    bne 1f
    cbz r1, 1f
    // Native FrameInfo contains this frame's Movie68 at +0x3b0.
    // Compression kinds 10 and 11 are RAW/SRAW; FINE is ordinary movie.
    ldrb.w ip, [r1,#0x3c3]
    sub.w ip, ip, #10
    cmp ip, #1
    bls 1f
    b.w inherited_lookup
1:  b.w waveform_lookup
.ltorg
