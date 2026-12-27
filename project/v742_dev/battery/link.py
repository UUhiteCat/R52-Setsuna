"""Attach a private battery HUD to the existing V7.4.1 CtrlSrv client."""

import hashlib
import struct

from project.release_slim.build import where


bindings = {
    "battery_region_create": 0x7B122C,
    "battery_clip_fill": 0x7B34A0,
    "battery_not_recording": 0x782C34,
}


def patch(main: bytearray, symbols: dict[str, int]):
    # Verify the FW132 property reader. This HUD never requests a change.
    expected = bytes.fromhex("e2d30091e1e3009140008052ff1f00f9fcb3cd97e01f40f903008052400000b4032840b9")
    if not main.startswith(expected, 0x2A730):
        raise ValueError("Unexpected FW132 property API")
    # V7.4.1 helpers and ogboot_native111_not_recording.
    for name, size, digest in (
        ("battery_region_create", 268, "28965c82b62dd83553ad69387cec2d4de44631238926061404963c0ed635bf68"),
        ("battery_clip_fill", 140, "3795c6130822d2736f16d9abc66b9956fca1a334d79a21e2edd19ce7fcae91f0"),
        ("battery_not_recording", 96, "311aa995988dc7b0b59bfee0fb906932fc45fd140ac2a3b0a7491a4df4349cd4"),
    ):
        pos = where(bindings[name])[1]
        if hashlib.sha256(main[pos:pos + size]).hexdigest() != digest:
            raise ValueError(f"Unexpected V7.4.1 HUD helper: {name}")
    # temp_gui_complete prepares x0=bar_render_event and x1=NULL. Keep those
    # arguments and the original store of the returned client handle.
    pc = 0x7B35DC
    pos = where(pc)[1]
    if main[pos - 20:pos + 4] != bytes.fromhex("080a82521f2003d58032ff100817bc72e1031faa00013fd6"):
        raise ValueError("Unexpected V7.4.1 CtrlSrv registration")
    target = symbols["battery_install"]
    if target & 3 or not 0x3C6000 <= target < 0x3C7000:
        raise ValueError("Battery entry outside reserved page")
    struct.pack_into("<I", main, pos, 0x94000000 | (((target - pc) // 4) & 0x3FFFFFF))
