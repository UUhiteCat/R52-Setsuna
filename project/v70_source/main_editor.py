"""Compile and compose the active V7.0 Main editor and monitoring regions."""
import argparse
import hashlib
import importlib.util
import os
from pathlib import Path
import struct
import subprocess
import sys
import tempfile

if __package__:
    from .fw132 import verified
else:
    from fw132 import verified

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parent
sys.path.insert(0, str(PROJECT / "v67_release"))
import build as core


def load(name, relative):
    spec = importlib.util.spec_from_file_location(name, PROJECT / relative)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


summary = load("fine_summary", "v68_fine_summary_c1/build_candidate.py")
monitor = load("monitor_build", "v69_live_monitor/build.py")
runtime = load("main_runtime", "v66_release/build_main_runtime.py")
playback = load("main_playback", "playback_v4_0_10/build_components.py")

RUNTIME_BASE = 0x780000
SHARED_BASE = 0x777800
PLAYBACK_BASE = 0x7a0000
REGIONS = {
    "main-runtime": (0x88000, 0x5000),
    "main-shared": (0xaf800, 0x800),
    "main-playback": (0xb4000, 0x8000),
}
EXPECTED = {
    "main-runtime": "0bcedd7333621e40dd57e72c44e6b64e5fdb8fa7152ff89d22363b332419cde0",
    "main-shared": "50328093490ff21f00d0d2fe2ab4e9a67c01c7c06c87692ad6c00fb1d794351e",
    "main-playback": "656952b0e621c2c222a0a31b0f35ad60be7e942dc91aa4333f761d1e188afbf9",
}


def link_geometry(llvm, work):
    source = PROJECT / "v69_fine_display"
    obj, elf, binary = (work / name for name in ("geometry.o", "geometry.elf", "geometry.bin"))
    subprocess.run([llvm / "clang", "--target=aarch64-none-elf", "-Oz", "-ffreestanding",
                    "-fno-builtin", "-mgeneral-regs-only", "-mno-outline-atomics",
                    "-c", source / "main.c", "-o", obj], check=True)
    subprocess.run([llvm / "ld.lld", "-T", source / "main.ld", "-e", "forget_video_geometry",
                    obj, "-o", elf], check=True)
    subprocess.run([llvm / "llvm-objcopy", "-O", "binary", "--only-section=.monitor", elf, binary], check=True)
    return binary.read_bytes()


def overlay(region, base, address, data, expected=None):
    start = address - base
    end = start + len(data)
    if not 0 <= start < end <= len(region):
        raise ValueError(f"Component exceeds region at {address:#x}")
    if expected is not None and region[start:end] != expected:
        raise ValueError(f"Unexpected input at {address:#x}")
    region[start:end] = data


def put_word(region, base, address, new, old):
    overlay(region, base, address, struct.pack("<I", new), struct.pack("<I", old))


def build(zig, llvm, rom, scratch):
    rom = verified(rom, summary.ROM_SHA)
    menu_dir = scratch / "menu"
    menu_dir.mkdir()
    imports = {**core.IMPORTS, "movie_original_dispatch": 0x78081c, "movie_fine_native_row": 0x7a4800}
    elf = core.compile_menu(
        menu_dir, llvm, main_dir=PROJECT / "v68_fine_summary_c1/main", split_status=True,
        shared_functions=("draw_focus",), editor_limit=0x7a4800, imports=imports,
    )
    menu_syms = core.symbols(elf)
    common = runtime.build(zig, llvm / "ld.lld")
    shared = bytearray(0x800)
    bank, _ = playback.build("main", zig, scratch)
    for name, _, address, data in core.sections(elf):
        if name == ".shared":
            overlay(shared, SHARED_BASE, address, data, bytes(len(data)))
        else:
            overlay(bank, PLAYBACK_BASE, address, data, bytes(len(data)))
    for pc, original, symbol, linked in core.CALLS:
        put_word(common, RUNTIME_BASE, pc, core.branch(pc, menu_syms[symbol][1], linked),
                 core.branch(pc, original, linked))
    native_row, _ = summary.native_row(menu_dir, llvm, rom, menu_syms["movie_fine_summary_items"][1])
    overlay(bank, PLAYBACK_BASE, 0x7a4800, native_row, bytes(len(native_row)))

    active = [
        ("v69_live_fine", "live_fine", "confirmed", "live", 0x7a4a00),
        ("v69_live_monitor", "main", "monitor_request", "monitor", 0x7a4c40),
        ("v69_gallery_og", "main", "stamp_transfer_slot", "monitor", 0x7a4d40),
        ("v69_gallery_channel", "main", "apply_and_publish", "monitor", 0x7a4d90),
    ]
    linked = {}
    for project, module, entry, section, address in active:
        directory = scratch / project
        directory.mkdir()
        symbols, sections = monitor.assemble(
            llvm, directory, module, "aarch64-none-elf", entry, [section], PROJECT / project
        )
        code = sections[section]
        overlay(bank, PLAYBACK_BASE, address, code, bytes(len(code)))
        linked[project] = symbols
    fine = linked["v69_live_fine"]
    monitor_syms = linked["v69_live_monitor"]
    gallery = linked["v69_gallery_channel"]

    put_word(shared, SHARED_BASE, 0x77797c, core.branch(0x77797c, fine["confirmed"], False), 0x39002109)
    put_word(bank, PLAYBACK_BASE, 0x7a25c0, core.branch(0x7a25c0, fine["after_size"], True),
             core.branch(0x7a25c0, 0x780394, True))
    put_word(common, RUNTIME_BASE, 0x780370, core.branch(0x780370, fine["confirmed_request"], True), 0x940004cd)
    put_word(common, RUNTIME_BASE, 0x781c94, core.branch(0x781c94, fine["saved_live_selection"], False), 0xf9400a68)
    overlay(bank, PLAYBACK_BASE, 0x7a4a78, monitor.branch(0x7a4a78, monitor_syms["monitor_request"], True),
            monitor.branch(0x7a4a78, 0x7816a4, True))
    put_word(bank, PLAYBACK_BASE, 0x7a4b78, core.branch(0x7a4b78, monitor_syms["monitor_receipt"], False), 0xb4000248)
    put_word(bank, PLAYBACK_BASE, 0x7a4c90, core.branch(0x7a4c90, gallery["apply_and_publish"], True),
             core.branch(0x7a4c90, 0x780448, True))
    geometry = link_geometry(llvm, scratch)
    if len(geometry) > 0xac:
        raise ValueError("Waku cleanup exceeds the existing slot")
    overlay(common, RUNTIME_BASE, 0x780fd8, geometry.ljust(0xac, b"\x00"))
    # Final V7.0 proxy revision: retain all owner distinctions while admitting
    # the Main+Proxy main editor. Keep the fixed layout of the existing C code.
    overlay(bank, PLAYBACK_BASE, 0x7a4134,
            struct.pack("<2I", 0xd503201f, 0x7100041f),
            struct.pack("<2I", 0x71000a9f, 0x7a411802))
    directory = scratch / "proxy_fine"
    directory.mkdir()
    symbols, sections = monitor.assemble(
        llvm, directory, "proxy_commit", "aarch64-none-elf", "proxy_main_commit",
        ["text"], HERE / "proxy_fine",
    )
    code = sections["text"]
    assert symbols["proxy_main_commit"] == 0x7a4e00 and len(code) == 112
    overlay(bank, PLAYBACK_BASE, 0x7a4e00, code, bytes(len(code)))
    result = {"main-runtime": common, "main-shared": shared, "main-playback": bank}
    for name, contents in result.items():
        if hashlib.sha256(contents).hexdigest() != EXPECTED[name]:
            raise ValueError(f"V7.0 {name} differs from reference")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--main-image", type=Path, required=True, help="Canonical FW132 Main segment")
    parser.add_argument("--llvm", type=Path, required=True, help="LLVM 23 toolchain bin directory")
    parser.add_argument("--zig", type=Path, required=True, help="Zig 0.13.0 executable")
    parser.add_argument("--out", type=Path, required=True, help="New host component output directory")
    args = parser.parse_args()
    llvm = args.llvm.resolve()
    os.environ["PATH"] = str(llvm) + os.pathsep + os.environ["PATH"]
    with tempfile.TemporaryDirectory() as scratch:
        artifacts = build(args.zig.resolve(), llvm, args.main_image.read_bytes(), Path(scratch))
    args.out.mkdir(parents=True, exist_ok=False)
    for name, data in artifacts.items():
        offset, size = REGIONS[name]
        if len(data) != size:
            raise ValueError(f"Unexpected size for {name}")
        (args.out / (name + ".bin")).write_bytes(data)
        print(f"{name}: file offset {offset:#x}, {len(data)} bytes, {hashlib.sha256(data).hexdigest()}")


if __name__ == "__main__":
    main()
