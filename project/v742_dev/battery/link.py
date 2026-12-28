"""Attach a private battery HUD to the existing V7.4.1 CtrlSrv client."""

import hashlib
import struct

from project.release_slim.build import where


bindings = {
    "battery_not_recording": 0x782C34,
}


def patch(main: bytearray, symbols: dict[str, int]):
    # Verify the FW132 property reader. This HUD never requests a change.
    expected = bytes.fromhex("e2d30091e1e3009140008052ff1f00f9fcb3cd97e01f40f903008052400000b4032840b9")
    if not main.startswith(expected, 0x2A730):
        raise ValueError("Unexpected FW132 property API")
    # V7.4.1 ogboot_native111_not_recording.
    for name, size, digest in (
        ("battery_not_recording", 96, "311aa995988dc7b0b59bfee0fb906932fc45fd140ac2a3b0a7491a4df4349cd4"),
    ):
        pos = where(bindings[name])[1]
        if hashlib.sha256(main[pos:pos + size]).hexdigest() != digest:
            raise ValueError(f"Unexpected V7.4.1 HUD helper: {name}")
    # temp_gui_complete prepares x0=bar_render_event and x1=NULL. Keep those
    # arguments and the original store of the returned client handle.
    pc = 0x7B35DC
    pos = where(pc)[1]
    # event() also checks bar_ui.client at 0x7b4a40. Verify both the
    # page-relative load and the publication immediately after the call.
    if main[pos - 36:pos + 8] != bytes.fromhex(
        "130000b0 801200f9 682245f9 080100b5 080a8252 1f2003d5"
        " 8032ff10 0817bc72 e1031faa 00013fd6 602205f9"
    ):
        raise ValueError("Unexpected V7.4.1 CtrlSrv registration")
    target = symbols["battery_install"]
    if target & 3 or not 0x3C6000 <= target < 0x3C7000:
        raise ValueError("Battery entry outside reserved page")
    struct.pack_into("<I", main, pos, 0x94000000 | (((target - pc) // 4) & 0x3FFFFFF))
