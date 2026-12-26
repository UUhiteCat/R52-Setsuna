"""Attach the battery caption to the existing V7.4.1 CtrlSrv client."""

import struct

from project.release_slim.build import where


def patch(main: bytearray, symbols: dict[str, int]):
    # V7.4.1's FW132 pages include both the property reader (model record)
    # and a normal three-argument property request (movie selection).
    for pos, expected in (
        (0x2A730, "e2d30091e1e3009140008052ff1f00f9fcb3cd97e01f40f903008052400000b4032840b9"),
        (0x21F30, "e1f3009182008052800380528000b07244d3e597"),
    ):
        if main[pos:pos + len(expected)//2] != bytes.fromhex(expected):
            raise ValueError("Unexpected FW132 property API")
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
