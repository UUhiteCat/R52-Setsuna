"""Link the experimental UI into the project's verified V7.4.1 Slim pair."""

from pathlib import Path
import struct
import subprocess
import tempfile

from elftools.elf.elffile import ELFFile
from project.release_slim.build import where, require, sha
from project.v731_fine_alo_c21.fine_link import STAMP, identity
from tools.verify_v731 import verify_startup
from .battery import link as battery

HERE = Path(__file__).resolve().parent
VERSION = "V7.4.2-dev"
SECTIONS = {
    ".sound": (0x3AF800, 0x3B0000),
    ".sound_open": (0x3DCB00, 0x3DCE00),
    ".ui": (0x7B3A80, 0x7B49D0),
    ".menu_state": (0x3BDC60, 0x3BDFC0),
    ".battery": (0x3C6000, 0x3C7000),
    ".battery_controls": (0x3DFB00, 0x3E0000),
}


def compile_ui(zig):
    with tempfile.TemporaryDirectory() as work:
        def run(*args):
            subprocess.run([zig, *args], cwd=work, check=True)

        objects = []
        for name in ("sound", "menu", "battery/battery"):
            obj = Path(name).stem + ".o"
            run("cc", "-target", "aarch64-freestanding-none", "-mcpu=generic+reserve_x18",
                "-Oz", "-ffreestanding", "-fno-builtin", "-fno-pie", "-fno-stack-protector",
                "-mgeneral-regs-only", "-mno-outline-atomics", "-fno-unwind-tables",
                "-ffunction-sections", "-fdata-sections", "-Wall", "-Wextra", "-Werror",
                "-c", HERE / (name + ".c"), "-o", obj)
            objects.append(obj)
        defs = [f"--defsym={key}={value:#x}" for key, value in battery.bindings.items()]
        run("ld.lld", "--no-undefined", "-T", HERE / "main.ld", *defs, *objects, "-o", "ui.elf")
        with (Path(work) / "ui.elf").open("rb") as stream:
            elf = ELFFile(stream)
            symbols = {s.name: s["st_value"] for s in elf.get_section_by_name(".symtab").iter_symbols()
                       if s.name and s["st_info"]["bind"] == "STB_GLOBAL"}
            sections = {}
            for sec in elf.iter_sections():
                if sec["sh_flags"] & 2 and sec.data_size:
                    start, end = SECTIONS[sec.name]
                    require(start == sec["sh_addr"] and sec.data_size <= end - start, sec.name)
                    sections[sec.name] = sec.data()
            require(sections.keys() == SECTIONS.keys(), "Incomplete UI link")
            require(elf.header["e_entry"] == symbols["sound_tick"] == 0x3AF800, "Audio entry")
            return sections, symbols


def link(main, peer, zig):
    # build_v742_dev verifies the complete input archive against V7.4.1.json.
    sections, symbols = compile_ui(zig)
    image = bytearray(main)
    descriptor = where(0x3CC840)[1]
    for j in range(15):
        pa, = struct.unpack_from("<Q", main, descriptor + j * 24 + 8)
        require(pa != 0x3C6000, "Battery page still in DGO page table")
    state = where(symbols["sound_state"])[1]
    require(not any(main[state:state + 48]), "Occupied sound state")
    report = {}
    for name, blob in sections.items():
        start, end = SECTIONS[name]
        off = where(start)[1]
        size = end - start
        if name not in (".sound", ".sound_open"):
            require(not any(main[off:off + size]), f"Occupied {name}")
        image[off:off + size] = blob.ljust(size, b"\0")
        report[name] = dict(address=hex(start), bytes=len(blob), capacity=size, sha256=sha(blob))

    def branch(pc, opcode, before, after):
        def encode(target):
            require((target-pc) % 4 == 0 and abs(target-pc) < (1 << 27), "Branch range")
            return opcode | (((target-pc) // 4) & 0x3FFFFFF)
        pos = where(pc)[1]
        require(struct.unpack_from("<I", image, pos)[0] == encode(before), f"Call site {pc:#x}")
        struct.pack_into("<I", image, pos, encode(after))

    branch(0x3DEE44, 0x14000000, 0x3AF800, symbols["sound_tick"])
    branch(0x3D34EC, 0x94000000, symbols["photo_menu"], symbols["shutter_menu"])
    battery.patch(image, symbols)
    image[STAMP:STAMP+16] = identity(VERSION, image, peer)
    verify_startup(image, peer, VERSION)
    return bytes(image), dict(runtime=VERSION, sections=report, symbols=symbols)
