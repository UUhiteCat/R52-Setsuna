"""Link the V7.0 S1 common gate, geometry and ordered MVP receiver."""
from pathlib import Path
import subprocess

from elftools.elf.elffile import ELFFile

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parent
V6 = PROJECT / "s1_v6_display_c2"
DATA_SLOTS = {
    "opengate_geometry": (0x11e4, 232),
    "native_geometry": (0x12cc, 232),
    ".L__const.source3_geometry.live": (0x13b4, 24),
    ".L__const.source3_geometry.native": (0x13cc, 24),
    ".L__const.source3_geometry.fullheight": (0x13e4, 24),
    "playback_postdev16_fullheight": (0x13fc, 240),
    "playback_fullheight_sraw": (0x14ec, 1328),
    "display_isolation_install.before": (0x1a1c, 10),
    "display_isolation_install.getter_before": (0x1a26, 10),
    "native_evf": (0x1a30, 96),
    "native_lcd": (0x1a90, 48),
    "display_isolate_record.expanded": (0x1ac0, 48),
}


def gates(llvm, work):
    obj, elf = work / "gates.o", work / "gates.elf"
    subprocess.run([llvm / "clang", "--target=arm-none-eabi", "-mcpu=cortex-a9", "-mthumb", "-c",
                    HERE / "s1_common_code.S", "-o", obj], check=True)
    subprocess.run([llvm / "ld.lld", "-T", HERE / "s1_common_code.ld",
                    "-e", "playback_before_kernel", obj, "-o", elf], check=True)
    with elf.open("rb") as stream:
        return ELFFile(stream).get_section_by_name(".common_code").data()


def geometry(zig, work):
    evf = PROJECT / "evf_v65_c7"
    paths = [
        *(V6 / name for name in ("entries.S", "install.c", "context.c", "beta_head_chain.c")),
        evf / "display_isolation.c", evf / "display_entry.S",
    ]
    elf = work / "geometry.elf"
    subprocess.run([
        zig, "cc", "-target", "thumb-freestanding-eabi", "-mcpu=cortex_a9", "-mfloat-abi=soft",
        "-Oz", "-g", "-ffreestanding", "-fno-builtin", "-fno-stack-protector", "-fno-pie",
        "-fno-unwind-tables", "-fno-asynchronous-unwind-tables", "-nostdlib", "-I", V6,
        "-Wl,--entry=playback_before_kernel", "-Wl,--no-gc-sections",
        "-Wl,--script=" + str(V6 / "common.ld"), *paths, "-o", elf,
    ], check=True)
    with elf.open("rb") as stream:
        parsed = ELFFile(stream)
        data = {}
        for name, (offset, size) in DATA_SLOTS.items():
            sym, = parsed.get_section_by_name(".symtab").get_symbol_by_name(name)
            section = parsed.get_section(sym["st_shndx"])
            at = sym["st_value"] - section["sh_addr"]
            if sym["st_size"] != size or not 0 <= at < at + size <= section["sh_size"]:
                raise ValueError(f"Unexpected S1 geometry record {name}")
            data[offset] = section.data()[at:at + size]
        return data


def mvp(llvm, work):
    project = PROJECT / "v69_gallery_channel"
    objects = []
    for source in ("peer.S", "peer.c"):
        obj = work / (source + ".o")
        subprocess.run([llvm / "clang", "--target=thumbv7a-none-eabi", "-mcpu=cortex-a9", "-mthumb",
                        "-Oz", "-ffreestanding", "-fno-builtin", "-c", project / source, "-o", obj], check=True)
        objects.append(obj)
    elf = work / "mvp.elf"
    subprocess.run([llvm / "ld.lld", "-T", project / "peer.ld", "-e", "install_mvp_entry",
                    *objects, "-o", elf], check=True)
    with elf.open("rb") as stream:
        return ELFFile(stream).get_section_by_name(".monitor").data()


def build(zig, llvm, work):
    work.mkdir()
    image = bytearray(0x2000)
    code = gates(llvm, work)
    if len(code) != 0x11e4:
        raise ValueError("S1 common gate extent changed")
    image[:len(code)] = code
    for offset, data in geometry(zig, work).items():
        image[offset:offset + len(data)] = data
    receiver = mvp(llvm, work)
    if len(receiver) > 0x100:
        raise ValueError("S1 MVP receiver crosses its resident slot")
    image[0x1af0:0x1af0 + len(receiver)] = receiver
    return image
