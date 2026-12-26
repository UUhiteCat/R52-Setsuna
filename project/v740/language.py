"""Link Traditional Chinese using the addresses generated in the C4 source stage."""

import struct
import subprocess
import tempfile
from pathlib import Path
from elftools.elf.elffile import ELFFile
from project.v73_menu_i18n_c3 import catalog as c
from . import hant

HERE = Path(__file__).resolve().parent
BASE = 0x7B0000
START, END = 0x7B7228, 0x7B7E00


def off(addr):
    assert BASE <= addr < BASE + 32768
    return 0x140000 + addr - BASE


def tables(meta, image):
    assert c.TEXT.keys() == hant.TEXT.keys() and c.RESULT.keys() == hant.RESULT.keys()
    assert len(hant.TEXT) == 37 and len(hant.RESULT) == 20
    lines = []

    def label(key, value, pad=0):
        data = value.encode() + bytes(1)
        if pad:
            assert len(data) <= pad
        lines.append(f"tc_{key}: .byte " + ",".join(map(str, data.ljust(pad, b"\0"))))

    def table(key, items):
        lines.extend([".balign 8", f"tc_{key}: .quad " + ",".join(map(str, items))])

    for k, v in hant.TEXT.items():
        label(k, v, {"working": 11, "confirm": 8, "cancel": 7, "none": 14}.get(k, 0))
    sy = {k: int(v, 16) for k, v in meta["locale"]["symbols"].items()}
    by_addr = {sy["zh_" + k]: "tc_" + k for k in c.TEXT}
    for new, old, n, slots in [
        ("captions", "captions_zh", 4, {0, 3}),
        ("monitor_rows", "monitor_zh", 21, {1}),
        ("dgo_rows", "dgo_zh", 48, set(range(1, 48, 3))),
    ]:
        words = list(struct.unpack_from("<" + str(n) + "Q", image, off(sy[old])))
        assert {i for i, w in enumerate(words) if w in by_addr} == slots
        for i in slots:
            words[i] = by_addr[words[i]]
        table(new, words)
    items = []
    for a, v in hant.RESULT.items():
        label("msg_" + hex(a)[2:], v)
        items.extend([a, f"tc_msg_{a:x}"])
    table("results", items + [0, 0])
    return "\n".join(lines) + "\n"


def plan(meta, image, tmp):
    sites = {k: (reg, "tc_" + key) for k, (reg, addr, key) in c.LOAD.items()}
    sites.update(
        {
            0x3DD540: (9, "tc_captions"),
            0x780ABC: (14, "tc_monitor_rows"),
            0x3DD668: (2, "tc_off_canon"),
            0x3FBC60: (9, "tc_off_canon"),
            0x3D4628: (9, "tc_off_canon"),
        }
    )
    special = {0x3BB730: 8, 0x3D2260: 8, 0x3DD6D4: 11, 0x3D516C: 8, 0x7B32D0: 8}
    symbols = meta["locale"]["symbols"]
    link = [
        "result_search = 0x7b66ec;",
        "lut_view = 0x7b7e00;",
        "q_cache = 0x7b6864;",
        "length_loop = 0x7b6944;",
    ]
    gates = []
    edits = []
    for site in sorted(set(sites) | set(special)):
        entry = int(symbols[f"at_{site:x}"], 16)
        reg = special[site] if site in special else sites[site][0]
        pc = entry + (40 if site in {0x3DD668, 0x3FBC60, 0x3D4628, 0x3DD6D4, 0x7B32D0} else 36)
        sub, branch = struct.unpack_from("<II", image, off(pc) - 4)
        assert sub == 0x51003000 | (reg << 5) | reg and branch & 0xFF00001F == 0x35000000 | reg
        english = pc + (((branch >> 5) & 0x7FFFF) * 4)
        assert pc < english < 0x7B6978
        link.append(f"english_{site:x} = {english:#x};")
        if site in sites:
            gates.append(f"literal {site:x},{reg},{sites[site][1]}")
            link.append(f"resume_{site:x} = {pc + 8:#x};")
        edits.append((site, reg, pc, english))
    assert len(edits) == 36
    link.append(f"""SECTIONS {{
        . = {START:#x};
        .hant : {{ *(.hant) }}
        ASSERT(. <= {END:#x}, "Traditional strings overlap the option view")
        /DISCARD/ : {{ *(.comment*) *(.note*) *(.eh_frame*) }}
    }}""")
    for name, raw in [
        ("gates.inc", "\n".join(gates) + "\n"),
        ("text.inc", tables(meta, image)),
        ("hant.ld", "\n".join(link)),
    ]:
        (tmp / name).write_text(raw, encoding="ascii")
    return edits


def link(main, meta, llvm):
    assert __debug__ and not any(main[off(START) : off(END)])
    assert main[off(0x7B7200) : off(START)] == b"A:/CFG/R52SW1.CFG\0A:/CFG/R52SW0.CFG\0" + bytes(4)
    for site in meta["locale"]["sites"]:
        assert struct.unpack_from("<I", main, int(site["offset"], 16))[0] == int(site["after"], 16)
    with tempfile.TemporaryDirectory() as t:
        tmp = Path(t)
        gates = plan(meta, main, tmp)
        subprocess.run(
            [llvm / "clang", "--target=aarch64-none-elf", "-I.", "-c", HERE / "hant.S", "-o", "hant.o"],
            cwd=tmp,
            check=True,
        )
        subprocess.run(
            [
                llvm / "ld.lld",
                "-T",
                "hant.ld",
                "--no-undefined",
                "--entry=h_3bb730",
                "hant.o",
                "-o",
                "hant.elf",
            ],
            cwd=tmp,
            check=True,
        )
        with (tmp / "hant.elf").open("rb") as fp:
            elf = ELFFile(fp)
            assert [sec.name for sec in elf.iter_sections() if sec["sh_flags"] & 2 and sec["sh_size"]] == [
                ".hant"
            ]
            blob = elf.get_section_by_name(".hant").data()
            sy = {
                s.name: s["st_value"]
                for s in elf.get_section_by_name(".symtab").iter_symbols()
                if s.name.startswith(("h_", "tc_"))
            }
    assert len(blob) <= END - START
    data = bytearray(main)
    data[off(START) : off(START) + len(blob)] = blob
    for at, reg, pc, en in gates:
        to = sy[f"h_{at:x}"]
        assert START <= to < START + len(blob) and (to - pc) % 4 == 0 and 0 < to - pc < 0x100000
        struct.pack_into("<I", data, off(pc), 0x35000000 | (((to - pc) // 4) << 5) | reg)
    return bytes(data), dict(size=len(blob), gates=len(gates))
