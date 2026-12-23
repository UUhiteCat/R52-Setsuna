"""Build the V7.0 HQ menu and the retained native-entry gateways."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys

if __package__:
    from .fw132 import verified
else:
    from fw132 import verified

from elftools.elf.elffile import ELFFile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
UPSTREAM = (ROOT / "references/HQ_V3/Source/record" /
            "Main/runtime")
sys.path.insert(0, str(UPSTREAM))
from native_gateways import assemble, build_gateway

ROM_BASE = 0xe0500000
ORIGIN = 0x426000
SIZE = 0x5000
SOURCES = (
    "hq60_menu.c", "hq60_persistence.c", "hq60_native111_io.c", "hq60_restart.c",
    "hq60_image_control.c", "hq60_image_native111.c", "hq60_service.c", "hq60_native_guard.c",
    "hq60_boot_bridge.c",
)
SCRIPT = """ENTRY(hq60_menu_dispatch)
SECTIONS {
    . = 0x426000;
    .text : { *(.text*) }
    .rodata : { *(.rodata*) }
    .data : { *(.data*) *(.got*) }
    .bss : { *(.bss*) *(COMMON) }
    /DISCARD/ : { *(.comment*) *(.eh_frame*) *(.note*) }
}
"""


def build(zig, rom, work):
    target = json.loads((UPSTREAM / "build/build.json").read_text(encoding="utf-8"))
    rom = verified(rom, target["rom_sha256"])
    work.mkdir(parents=True)
    script, elf = work / "hq_menu.ld", work / "hq_menu.elf"
    script.write_text(SCRIPT, encoding="ascii")
    subprocess.run([
        zig, "cc", "-target", "aarch64-freestanding-none", "-mcpu=generic+reserve_x18",
        "-mgeneral-regs-only", "-mno-outline-atomics", "-Oz", "-g", "-fno-vectorize",
        "-fno-slp-vectorize", "-fno-lto", "-std=c11", "-Wall", "-Wextra", "-Werror", "-ffreestanding",
        "-fPIC", "-fno-stack-protector", "-fno-unwind-tables", "-fno-asynchronous-unwind-tables",
        "-nostdlib", "-Wl,--no-gc-sections", "-Wl,--entry=hq60_menu_dispatch",
        "-Wl,--script=" + str(script), "-Wl,--no-undefined",
        *(UPSTREAM / name for name in SOURCES), "-o", elf,
    ], check=True)
    image = bytearray(SIZE)
    sections = {}
    with elf.open("rb") as stream:
        program = ELFFile(stream)
        entry = program.header["e_entry"]
        for section in program.iter_sections():
            if not section["sh_flags"] & 2 or not section["sh_size"]:
                continue
            address = section["sh_addr"]
            at = address - ORIGIN
            length = section["sh_size"]
            end = at + length
            if not 0 <= at < end <= len(image):
                raise ValueError(f"Unknown HQ UI section {section.name}")
            image[at:end] = section.data()
            sections[section.name] = (address, length)
    expected = {r["name"]: (int(r["address"], 16), r["bytes"]) for r in target["sections"]}
    if sections != expected or entry != int(target["symbols"]["hq60_menu_dispatch"], 16):
        raise ValueError("V7.0 HQ menu link layout differs")

    for hook in target["hooks"]:
        site, address = int(hook["site"], 16), int(hook["address"], 16)
        off = site - ROM_BASE
        original = rom[off:off + 16]
        if hashlib.sha256(original).hexdigest() != hook["original16_sha256"]:
            raise ValueError(f"Native hook entry differs at {site:#x}")
        piece = build_gateway(site, address, entry, original, hook["mode"], integer_only=True)
        at, count = address - ORIGIN, hook["bytes"]
        code = piece["code"]
        if len(code) != count or hashlib.sha256(code).hexdigest() != hook["sha256"]:
            raise ValueError(f"Regenerated HQ gateway differs at {site:#x}")
        if not 0 <= at <= at + count <= len(image) or any(image[at:at + count]):
            raise ValueError(f"Incorrect placement for HQ gateway at {site:#x}")
        image[at:at + count] = code
    # Preserve the register-save words that the accepted page contains in
    # the alignment gaps immediately before these gateways.
    save_words = assemble("stp x0,x1,[sp]; stp x2,x3,[sp,#16]; stp x4,x5,[sp,#32]", 0)
    for start, stop in ((0x2e34, 0x2e40), (0x3668, 0x3670), (0x37d8, 0x37e0),
                        (0x393c, 0x3940), (0x3a9c, 0x3aa0), (0x3d98, 0x3da0), (0x4058, 0x4060)):
        if any(image[start:stop]):
            raise ValueError("HQ gateway alignment overlaps loaded code")
        image[start:stop] = save_words[-(stop - start):]
    return image
