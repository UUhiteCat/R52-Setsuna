"""Compile the V7.0 S1 startup gate and active monitor callbacks."""
import importlib.util
from pathlib import Path
import struct
import subprocess

from elftools.elf.elffile import ELFFile

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parent


def load(name, relative):
    spec = importlib.util.spec_from_file_location(name, PROJECT / relative)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def gate(zig, work, proxy_symbols):
    common = PROJECT / "s1_v6_display_c2"
    proxy = load("proxy_link", "og_proxy_reboot_c5/build.py")
    elf = work / "s1-gate.elf"
    subprocess.run([
        zig, "cc", "-target", "thumb-freestanding-eabi", "-mcpu=cortex_a9", "-mfloat-abi=soft",
        "-Oz", "-g", "-ffreestanding", "-fno-builtin", "-fno-stack-protector", "-fno-pie",
        "-fno-unwind-tables", "-fno-asynchronous-unwind-tables", "-nostdlib",
        "-Wl,--entry=combined_s1_entry", "-Wl,--no-gc-sections", "-I", common,
        "-Wl,--script=" + str(common / "gate.ld"), common / "gate.S", HERE / "s1_gate.c",
        "-o", elf,
    ], check=True)
    with elf.open("rb") as stream:
        image = bytearray(ELFFile(stream).get_section_by_name(".text").data())
    # The bootstrap returns the magic low half in r2 after installing the proxy.
    # This address carries the original movw r2,#0x4732 in the standalone gate.
    call = 0x800cf0
    patch = call - 0x800a00
    if len(image) > 0x370 or image[patch:patch + 4] != bytes.fromhex("44f23272"):
        raise ValueError("Unexpected S1 gate placement or bootstrap call site")
    image[patch:patch + 4] = proxy.thumb_call(call, proxy_symbols["copy_installer"])
    return image.ljust(0x370, b"\0")


def waveform(llvm, work):
    project = PROJECT / "v67_release/s1"
    obj, script, elf = (work / f"waveform.{suffix}" for suffix in ("o", "ld", "elf"))
    subprocess.run([
        llvm / "clang", "-target", "arm-none-eabi", "-mcpu=cortex-a9", "-mthumb", "-Oz",
        "-ffreestanding", "-fno-builtin", "-mfloat-abi=soft", "-fno-omit-frame-pointer", "-c",
        project / "waveform.c", "-o", obj,
    ], check=True)
    script.write_text("""inherited_lookup = 0x2139aa7;
movie_owns_panel = 0x2121a0b;
SECTIONS {
  .wave 0x2127480 : { *(.text*) *(.rodata*) }
  ASSERT(. <= 0x2127764, "waveform exceeds existing slot")
  /DISCARD/ : { *(.ARM.exidx*) *(.comment*) *(.ARM.attributes*) *(.note*) }
}
""", encoding="ascii")
    subprocess.run([llvm / "ld.lld", "-T", script, "-e", "waveform_lookup", obj, "-o", elf], check=True)
    with elf.open("rb") as stream:
        entry = ELFFile(stream).get_section_by_name(".wave").data()[:0x108]

    # Preserve the accepted stack frame of the private helper across Clang
    # releases. The public C entry still supplies its original arguments.
    center_obj, center_ld, center_elf = (work / f"center.{suffix}" for suffix in ("o", "ld", "elf"))
    subprocess.run([llvm / "clang", "--target=armv7a-none-eabi", "-mthumb", "-c",
                    HERE / "s1_waveform_center.S", "-o", center_obj], check=True)
    center_ld.write_text("""fitted_waveform_rows = 0x2127604;
narrow_waveform_heights = 0x2127754;
SECTIONS {
  .wave_center 0x2127588 : { *(.wave_center) }
  ASSERT(. == fitted_waveform_rows, "unexpected waveform helper size")
}
""", encoding="ascii")
    subprocess.run([llvm / "ld.lld", "-T", center_ld, "-e", "waveform_centered",
                    center_obj, "-o", center_elf], check=True)
    with center_elf.open("rb") as stream:
        center = ELFFile(stream).get_section_by_name(".wave_center").data()

    ratios = ((1, 1), (5, 4), (133, 100), (3, 2), (8, 5), (9, 5), (2, 1))
    rows, narrow = bytearray(), bytearray()
    for numerator, denominator in ratios:
        height = 2 * ((680 * denominator + numerator) // (2 * numerator))
        rows.extend(struct.pack("<12I", 1024, 682, 1024, 682, 1024, height, 1024, height,
                                0, 0, 0, (682 - height) // 2))
        narrow.extend(struct.pack("<H", 2 * ((540 * denominator + numerator) // (2 * numerator))))
    return entry + center + rows + narrow

def callbacks(llvm, work):
    monitor = load("s1_monitor_link", "v69_live_monitor/build.py")
    image = bytearray(0x9c)
    modules = [
        ("v69_live_monitor", "monitor_job", 0),
        ("v69_fine_display", "current_raw_waveform", 0x54),
    ]
    linked = {}
    for folder, entry, offset in modules:
        scratch = work / folder
        scratch.mkdir()
        symbols, sections = monitor.assemble(llvm, scratch, "peer", "thumbv7a-none-eabi",
                                            entry, ["monitor"], PROJECT / folder)
        chunk = sections["monitor"]
        if offset + len(chunk) > len(image) or any(image[offset:offset + len(chunk)]):
            raise ValueError("S1 monitor callback overlap")
        image[offset:offset + len(chunk)] = chunk
        linked.update(symbols)
    branch_pc = 0x212777a
    offset = branch_pc - 0x2127764
    before = bytearray(monitor.thumb_call(branch_pc, 0x2127480))
    after = bytearray(monitor.thumb_call(branch_pc, linked["current_raw_waveform"] & ~1))
    before[3] &= ~0x40
    after[3] &= ~0x40
    if image[offset:offset + 4] != before:
        raise ValueError("Unexpected S1 waveform lookup branch")
    image[offset:offset + 4] = after
    return image


def build(zig, llvm, work, proxy_symbols):
    work.mkdir()
    playback = load("s1_playback_link", "playback_v4_0_10/build_components.py")
    bank, _ = playback.build("sub", zig, work)
    installer = bytearray(bank[0x7000:0x7480])
    before = bytes.fromhex("5fea c071 04d1 46f6 0131 cef2 5601 05e0")
    after = bytes.fromhex("4bf6 8071 c0f2 1321 8a68 012a 2bd1 03e0")
    if installer[0x66:0x66 + len(before)] != before:
        raise ValueError("Unexpected S1 playback install dispatch")
    installer[0x66:0x66 + len(before)] = after
    movie = movie_monitor(llvm, work, bank[:0x2000])
    code = waveform(llvm, work).ljust(0x2e4, b"\0")
    return {
        "s1-gate.bin": gate(zig, work, proxy_symbols),
        "s1-movie-monitor.bin": movie,
        "s1-playback-trace.bin": bank[0x5e00:0x6000],
        "s1-playback-drop.bin": bank[0x6000:0x6200],
        "s1-playback-install.bin": installer,
        "s1-waveform.bin": code + callbacks(llvm, work),
        "s1-playback-rate.bin": bank[0x7800:0x7838],
    }


def movie_monitor(llvm, work, bank):
    obj, elf = work / "movie-monitor.o", work / "movie-monitor.elf"
    subprocess.run([llvm / "clang", "--target=arm-none-eabi", "-mcpu=cortex-a9", "-mthumb", "-c",
                    HERE / "s1_movie_monitor.S", "-o", obj], check=True)
    subprocess.run([llvm / "ld.lld", "-T", HERE / "s1_movie_monitor.ld", "-e", "monitor_movie_present",
                    obj, "-o", elf], check=True)
    with elf.open("rb") as stream:
        code = ELFFile(stream).get_section_by_name(".movie_panel").data()
    helper = load("s1_movie_calls", "og_proxy_reboot_c5/build.py")
    at = 0x43c
    if bank[at:at + 4] != helper.thumb_call(0x212043c, 0x2120eb6):
        raise ValueError("Unexpected S1 playback close call")
    bank[at:at + 4] = helper.thumb_call(0x212043c, 0x21219f2)
    if bank[0x1624:0x1628] != struct.pack("<I", 0x21210e1) or any(bank[0x1700:]):
        raise ValueError("Unexpected S1 playback layout slot")
    struct.pack_into("<I", bank, 0x1624, 0x2121701)
    bank[0x1700:0x2000] = code
    return bank
