"""Rebuild the frozen V6.6 20 KiB Main menu/runtime region from sources."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import struct
import subprocess
import tempfile

from elftools.elf.elffile import ELFFile

HERE = Path(__file__).resolve().parent
BASE = HERE.parent / "main_v64_pal_c1/runtime"
ROOT = HERE.parents[1]
ORIGIN = 0x780000
SIZE = 0x5000
EXPECTED_SHA = "9a14c9ca3c15ba8ec25a328dfc67f0be75d2cff4d9c8d86e0b5fa99ab07d56ab"
NAMES = (
    "monitor.c", "ogboot_menu.c", "waku_message.c", "standby_display.c", "ogboot_persistence.c",
    "ogboot_native111_io.c", "ogboot_restart.c", "ogboot_image_control.c", "ogboot_image_native111.c",
    "ogboot_service.c", "ogboot_native_guard.c", "ogboot_boot_bridge.c", "ogboot_rates.c", "size_wrappers.S",
)
EXPORTED_TO_OUTER_COMPONENTS = (
    "ogboot_image_boot_value", "ogboot_start_service", "ogboot_rates_applied", "ogboot_sm14_prepare",
    "ogboot_sm14_display", "og_size_list_wrapper", "og_size_commit_wrapper", "ogboot_format_submit_wrapper",
)
LINK_SCRIPT = """ENTRY(ogboot_menu_dispatch)
monitor_original_window = 0x73ea7c;
ogboot_display_rows = 0x74b800;
SECTIONS {
 . = 0x780000;
 .text : { monitor.o(.text.monitor_view .text.valid_rect) *(EXCLUDE_FILE(monitor.o) .text*) }
 .rodata : { *(.rodata*) }
 .data : { *(.data*) *(.got*) }
 .bss : { *(.bss*) *(COMMON) }
 /DISCARD/ : { monitor.o(.text*) *(.comment*) *(.eh_frame*) *(.note*) }
}
"""


def source(name, tmp):
    paths = (HERE / "main/runtime" / name, HERE / "v66_monitor" / name, BASE / name)
    for path in paths:
        if path.is_file():
            if path.parent == BASE:
                # Keep quoted includes in these inherited units bound to V6.6.
                return Path(shutil.copyfile(path, tmp / name))
            return path
    raise FileNotFoundError(name)


def link(zig, lld, tmp):
    flags = [
        "-target", "aarch64-freestanding-none", "-mcpu=generic+reserve_x18",
        "-mgeneral-regs-only", "-mno-outline-atomics", "-Oz", "-g", "-fno-vectorize",
        "-fno-slp-vectorize", "-fno-lto", "-ffreestanding", "-fPIC", "-fno-stack-protector",
        "-fno-unwind-tables", "-fno-asynchronous-unwind-tables", "-nostdlib",
        "-I", HERE / "v66_monitor", "-I", HERE / "main/runtime", "-I", HERE / "main",
    ]
    objects = []
    for name in NAMES:
        src = source(name, tmp)
        obj = tmp / (src.stem + ".o")
        per_file = ["-std=c11", "-Wall", "-Wextra", "-Werror"] if src.suffix == ".c" else []
        if name == "monitor.c":
            per_file += ["-ffunction-sections", "-fdata-sections"]
        subprocess.run([zig, "cc", *flags, *per_file, "-c", src, "-o", obj], check=True)
        objects.append(obj)
    script = tmp / "runtime.ld"
    script.write_text(LINK_SCRIPT, encoding="ascii")
    elf = tmp / "runtime.elf"
    subprocess.run([lld, "-T", script, "--gc-sections", "--no-undefined", "-O2",
                    *("--undefined=" + name for name in EXPORTED_TO_OUTER_COMPONENTS),
                    *objects, "-o", elf], check=True)
    return elf


def adr(reg, displacement, base_opcode):
    if not -(1 << 20) <= displacement < 1 << 20:
        raise ValueError("Address instruction is out of range")
    return base_opcode | ((displacement & 3) << 29) | (((displacement >> 2) & 0x7ffff) << 5) | reg


def adr_pair(reg, pc, address):
    return (0xd503201f, adr(reg, address - pc - 4, 0x10000000))


def page_pair(reg, pc, address, load):
    page = adr(reg, (address >> 12) - (pc >> 12), 0x90000000)
    low = address & 0xfff
    if load and low % 8:
        raise ValueError("Unaligned GOT entry")
    base = 0xf9400000 if load else 0x91000000
    second = base | ((low // 8 if load else low) << 10) | (reg << 5) | reg
    return page, second


def retain_release_relaxations(image, symbols):
    """Normalize five linker relaxations while retaining their C symbol bindings."""
    caption = ORIGIN + image.index(b"Anamorphic de-squeeze\0")
    for address, reg, target, got, use_got in (
        (0x780b70, 8, caption, None, False),
        (0x7816b8, 8, symbols["ogboot_store"], 0x784ab8, False),
        (0x781720, 24, symbols["ogboot_store"], 0x784ab8, False),
        (0x783728, 10, symbols["ogboot_native111_idle_acquire"], 0x784ae8, True),
        (0x783734, 9, symbols["ogboot_native111_idle_validate"], 0x784af0, True),
    ):
        if got and struct.unpack_from("<Q", image, got - ORIGIN)[0] != target:
            raise ValueError(f"Unexpected GOT symbol at {got:#x}")
        relaxed = adr_pair(reg, address, target)
        paged = page_pair(reg, address, got or target, got is not None)
        index = address - ORIGIN
        if struct.unpack_from("<2I", image, index) not in (relaxed, paged):
            raise ValueError(f"Unexpected relocation at {address:#x}")
        struct.pack_into("<2I", image, index, *(paged if use_got else relaxed))


def build(zig, lld):
    spec = json.loads((ROOT / "project/v70_source/main_runtime_layout.json").read_text(encoding="utf-8"))
    expected = {row["name"]: (int(row["address"], 16), row["bytes"]) for row in spec["ui_sections"]}
    with tempfile.TemporaryDirectory() as directory:
        out = link(zig, lld, Path(directory))
        with out.open("rb") as stream:
            elf = ELFFile(stream)
            allocated = {section.name: section for section in elf.iter_sections()
                         if section["sh_flags"] & 2 and section["sh_size"]}
            actual = {name: (section["sh_addr"], section["sh_size"]) for name, section in allocated.items()}
            if actual != expected:
                raise ValueError(f"V6.6 menu section layout differs: {actual}")
            image = bytearray(SIZE)
            for name, (address, length) in actual.items():
                index = address - ORIGIN
                image[index:index + length] = allocated[name].data()
            symbols = {symbol.name: symbol["st_value"] for symbol in elf.get_section_by_name(".symtab").iter_symbols()}
    retain_release_relaxations(image, symbols)
    digest = hashlib.sha256(image).hexdigest()
    if digest != EXPECTED_SHA:
        raise ValueError(f"V6.6 menu bytes differ from reference: {digest}")
    return image


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--zig", type=Path, required=True, help="Zig 0.13.0 executable")
    parser.add_argument("--lld", type=Path, required=True, help="LLVM 23 ld.lld executable")
    parser.add_argument("--out", type=Path, required=True, help="New host output file")
    args = parser.parse_args()
    data = build(args.zig.resolve(), args.lld.resolve())
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with args.out.open("xb") as stream:
        stream.write(data)
    print(f"{args.out}: {len(data)} bytes, {hashlib.sha256(data).hexdigest()}")


if __name__ == "__main__":
    main()
