"""Compile V7.0 Binned OG startup, guards, sampler and profile regions."""
import json
from pathlib import Path
import re
import struct
import subprocess

from elftools.elf.elffile import ELFFile

from binned_pages import INPUT_MAP
from hq_pages import ROM_BASE, relative_branch

HERE = Path(__file__).resolve().parent
V11 = HERE.parents[1] / "references/V11/Source"
PAL = HERE.parent / "main_v64_pal_c1"
BANK_BASE = 0x7c0000
FILE_BASES = (0xc0000, 0x100000)
TABLES = {
    0xe1800000: (0x2000, "d7ec270a9bee8b65b8e7df7fe100289f682ca9defe269c40092f44273b320c3f"),
    0xe0c00000: (0x5000, "e70a8957158b3b22b7dbf64eda3119c51dfe71f9aa58f87c25f7cc9956b67f4d"),
    0xe2a00000: (0x7000, "dc337941e2da77fdd20508f4cc0bf529ff36a4f88768307e5da13e3107ddf010"),
    0xe1600000: (0xa000, "49e9deb54f53a44f4229225cb5bcb391f0e497306060020d0343714f4b0ed26e"),
    0xe0e00000: (0xd000, "f2d676d1e6b686e49acd294746c3c5472ac10ccb5411474b57f0aaecd488dd5e"),
    0xe1400000: (0x1c000, "f8f210435f536032120b5721ab4c3215abf91423971bfc7f0a5b5c94f8a1ac61"),
    0xe0600000: (0x1e000, "65b2302de9b589d89a8c032ba6b4ecd805a08bf925576c4ed694690d1501f24a"),
}
LAYOUT = {
    "startup": (0, 0xd00, "f3f2c968cd6d1ba8d3c05a00563a44895180270905f06820f4bcc4362aefc3e7"),
    "profiles": (0xd00, 0x300, "4887aae08e0ab42c7862a6787102114870bf7fa8dd3a8cf9653526e4316e0134"),
    "sampler-trap": (0x1800, 0x800, "362eb2f8391163440d868ad5314a28e463a56f7c7fa8938ecae053e383dc97e2"),
    "bootstrap-state": (0x4000, 0xd0, "48cb49867b6f2ca2a353a071957185e36d34b540ff5ef824ce8c941a43375448"),
    "record-runtime": (0x10000, 0x5000, "07220cdbc6e009197aaa2826c1d72e3bd9e8d348bf27536a01c492c1dcee5df9"),
    "record-state": (0x15000, 0x48, "cf318b03e3900fc7eb5a02011d82568a68608ee30057fb7fbbfa4e3c9943b594"),
    "sampler": (0x17000, 0x4c0, "454a9e4c68581350208d3d10826dcf76c406edea5758852193ac6a86de2bb0c5"),
    "sampler-publisher": (0x174c0, 0x440, "cdcfb2b29843850e9be46f55c2304111870bf1a7261f79f34a206d815f90b04b"),
    "radon": (0x17900, 0x700, "1ae176edaa3f9159727cb7d9d34e900c06c2c2fe4fdf6e14e4393969804263f8"),
    "request-guard": (0x20000, 0x1000, "e65cba984dda49564cea21bf729c5a334741f0147b221ba3176bd5bb72c392c6"),
    "request-publication-state": (0x23100, 0x50, "13810c1a428954ec361bde6ae8742e8fb9638e9b7f2f9c8aa140b445935865b6"),
    "lowres": (0x24000, 0x1000, "826e4cef35f91278a9c91b16c5fb006342637301968a20017f7f87627e453cec"),
    "lowres-feature-selector": (0x26000, 8, "bd74648714bac028b7d83b1154268606a2b11407e75b55b8492a62c90c629a1a"),
    "eva-observer": (0x28000, 0x1000, "b599c501000142e8346dbee13b5ca4cdb89bb51f78930722fd02e0b2c0635907"),
    "eva-fix": (0x2a000, 0x1000, "a79beb46bb99cbd18a062d6777d72d8eda54906336473748c44e26ebb40ccafc"),
    "eva-support": (0x2b000, 0x2000, "d9a08fe2fb8db793330a0baebd7159805bee44a5082abf3fde8e43a2a60ff2a7"),
    "eva-observer-bindings": (0x2f000, 0xb8, "b1a8afebd18d2a948339e02c542d3d8708f2fe0c57af4865ef00ff5ca6f9cd06"),
    "l4-prime": (0x30000, 0x2000, "0d3810d55e8da4c37542825f6a1a9d5b65421b693dbd6bcff74be2d40aaf65c6"),
    "sraw-finalize": (0x15100, 0x600, "f108cd5f80eadb0024bef20071911cb56a725df94ca315916011830b37b074c3"),
    "sampler-state": (0x15800, 0x10, "41acb9396bd173d0abcd8b525eeda91aff65e6233a45156ccdc510e577c22692"),
    "timing-state": (0x15900, 0x80, "d266937701c8f63f75440c0321c2f3f9ff42b26780c140aa3fb7f35d8da18260"),
    "timing-probe-index": (0x159c4, 4, "977d1a863cf97921a76b1f8414af65c7463cdab40d64c174cead35ad54c4ddb3"),
    "half-state": (0x15b00, 0x10, "c3bb2ab07d0d3d994f13b3daa62fe5672bddfe16319ac584b5ecd439ba446547"),
    "lowres-state": (0x26100, 0x28, "0e43f09929d19791698155338a4f2010a5796e702dd04ba6a9d66fd71898e0f4"),
    **{f"l3-{window:08x}": (offset, 0x1000, digest) for window, (offset, digest) in TABLES.items()},
}
C_FLAGS = ["-target", "aarch64-freestanding-none", "-Oz", "-ffreestanding", "-fno-builtin",
           "-fno-pie", "-fno-stack-protector", "-mgeneral-regs-only", "-mno-outline-atomics"]
WARNINGS = ["-Wall", "-Wextra", "-Werror"]
SAFE_FLAGS = ["-mstrict-align", "-fno-strict-aliasing", "-fno-vectorize", "-fno-slp-vectorize",
              "-fno-lto", *WARNINGS]
ELF_FLAGS = ["-target", "aarch64-freestanding-none", "-O", "ReleaseSmall", "-fno-strip", "-fno-entry"]


def read_sections(elf, origin, size):
    code = bytearray(size)
    with elf.open("rb") as stream:
        for section in ELFFile(stream).iter_sections():
            if not section["sh_flags"] & 2 or section["sh_type"] == "SHT_NOBITS" or not section["sh_size"]:
                continue
            start = section["sh_addr"] - origin
            end = start + section["sh_size"]
            if not 0 <= start < end <= size:
                raise ValueError(f"Binned code crosses its region: {section.name} in {elf.name}")
            code[start:end] = section.data()
    return code


def compile_objects(zig, work, sources, flags, includes):
    work.mkdir()
    objects = []
    for source in sources:
        obj = work / (source.name + ".o")
        subprocess.run([zig, "cc", *C_FLAGS, *flags, *includes, "-c", source, "-o", obj], check=True)
        objects.append(obj)
    return objects


def compile_startup(zig, work):
    project = V11 / "main"
    source = project / "sources"
    objects = compile_objects(
        zig, work, [source / name for name in ("rawog_boot.S", "rawog_b5464_main.c", "rawog_k1b_hook.S")],
        ["-ffunction-sections", "-mstrict-align", "-fno-omit-frame-pointer", *WARNINGS],
        ["-I", source, "-I", project / "generated"],
    )
    elf = work / "core.elf"
    subprocess.run([zig, "build-exe", *ELF_FLAGS, "--export=rawog_boot", "-T", project / "base.ld",
                    "-femit-bin=" + str(elf), *objects], check=True)
    core = read_sections(elf, BANK_BASE, 0x2000)
    at = 0x20
    if core[at:at + 4] != relative_branch(BANK_BASE + at, 0x7c01a4, link=True):
        raise ValueError("Binned startup call no longer targets its base initializer")
    # The V7.0 bank routes through the guarded S16 image publisher.
    core[at:at + 4] = relative_branch(BANK_BASE + at, 0x7d26d0, link=True)
    return {"startup": core[:0xd00], "sampler-trap": core[0x1800:0x2000]}


def compile_extra(zig, work, folder, names, linker, name, flags):
    offset, size, _ = LAYOUT[name]
    objects = compile_objects(zig, work, [folder / source for source in names], flags, ["-I", folder])
    elf = work / (name + ".elf")
    subprocess.run([zig, "build-exe", *ELF_FLAGS, "-z", "max-page-size=4096", "-T", folder / linker,
                    "-femit-bin=" + str(elf), *objects], check=True)
    return read_sections(elf, BANK_BASE + offset, size)


def compile_record_runtime(zig, rom, work):
    work.mkdir()
    project = V11 / "main"
    source = project / "sources"
    archived_build = V11 / "main_build"
    native_at = 0xe0e11de0 - ROM_BASE
    (work / "half-native-entry.bin").write_bytes(rom[native_at:native_at + 12])
    modules = [
        project / "proxy3_main.c", project / "proxy3_wrapper.S",
        archived_build / "tonemap_main_with_eva_trace.c", project / "tonemap_wrapper.S",
        source / "scoped_rect.c", project / "generated/pair_binding.c",
        archived_build / "request_guard_publisher_with_actual60.c",
        HERE / "s16_half_install.S", HERE / "og60_timing_publish.S", HERE / "og60_half_component.S",
    ]
    flags = ["-ffunction-sections", "-mstrict-align", "-fno-omit-frame-pointer", *WARNINGS]
    includes = ["-I", source, "-I", project / "generated", "-I", PAL / "lower_request_guard", "-I", work]
    objects = compile_objects(zig, work / "obj", modules, flags, includes)
    script = (archived_build / "module_guard.ld").read_text(encoding="utf-8")
    script = script.replace(" . = 0x7d5000;", " .half 0x7d4100 : { KEEP(*(.half_code)) } :code\n . = 0x7d5000;")
    linker = work / "record.ld"
    linker.write_text(script, encoding="ascii")
    elf = work / "record.elf"
    subprocess.run([zig, "build-exe", *ELF_FLAGS, "--export=s16_image_boot", "-z", "max-page-size=4096",
                    "-T", linker, "-femit-bin=" + str(elf), *objects], check=True)
    origin = 0x7d0000
    image = read_sections(elf, origin, 0x5000)
    at = 0x3d10
    before = relative_branch(origin + at, 0x7d1298, link=True)
    if image[at:at + 4] != before:
        raise ValueError("Unexpected Binned finalize call")
    image[at:at + 4] = relative_branch(origin + at, 0x7d5100, link=True)
    bindings = json.loads(INPUT_MAP.read_text(encoding="utf-8"))
    inherited_pair = bytes.fromhex(bindings["S1_template_sha256"])
    if len(inherited_pair) != 32:
        raise ValueError("Expected the 32-byte Binned pairing identifier")
    image[0x4010:0x4030] = inherited_pair
    return image


def published_states():
    # These records encode the deterministic initialized page mappings and
    # function references in the two serialized V7.0 runtime banks.
    request = struct.pack("<4I4Q8I", 0x53314742, 0x53313601, 4, 0,
                          0xe0dbb703, 0xe0dbc703, 0x7e1703, 0x7e2703,
                          1, 1, 1, 1, 0, 0, 0, 0)
    observer = struct.pack("<2I4Q", 0x4556414f, 1, 0x7eb000, 0x7eb304, 0x7eb368, 0x7d0000)
    counts = (3, 41, 2, 4)
    checksums = (0x7408b06f, 0x575a5b3f, 0xe8a3429a, 0x675a34c5)
    boot = struct.pack("<4I16Q16I", 0x474f4152, 0x9e, 4, 0,
                       4, 0xdffc8200, 0xdffc8000, 0x1b527351e, 0xc5183d, 0x4080c44ff, 0, 0xdffc7003,
                       0xe0c00701, 0xe2a00701, 0xe1800701, 0xe1600701, 0x7c5003, 0x7c7003, 0x7c2003, 0x7ca003,
                       *counts, *counts, *checksums, *checksums)
    timing = struct.pack("<8I4Q16I", 0x36544d47, 4, 2, 0, 0, 0, 40, 0, 0xe193a703, 0x7d6703, 0, 0,
                         *([0] * 8), 0x716, 0x17c, 0x59c, 0x6c, 0x17c, 0x296, 0x6c, 0x2582)
    return {
        "bootstrap-state": boot,
        "record-state": struct.pack("<12I", 0x334d5850, 0x53313601, 4, *([0] * 7), 2048, 1360).ljust(0x48, b"\0"),
        "request-publication-state": request,
        "lowres-feature-selector": struct.pack("<Q", 0x7d0000),
        "lowres-state": struct.pack("<6I2Q", 0x4c524249, 4, 0, 1, 1, 0, 0xe0c45703, 0x7e5703),
        "sampler-state": struct.pack("<4I", 0x504d4153, 0x42365202, 1, 4),
        "timing-state": timing,
        "timing-probe-index": struct.pack("<I", 39),
        "half-state": struct.pack("<4I", 0x36464153, 0x53364802, 1, 1),
        "eva-observer-bindings": observer.ljust(0xb8, b"\0"),
    }


def assemble_resident(zig, rom, work):
    work.mkdir()
    for phase, va in (("activation", 0xe0c45380), ("event", 0xe0c45c9c)):
        at = va - ROM_BASE
        (work / f"lowres-native-{phase}.bin").write_bytes(rom[at:at + 24])
    native_callback = 0xe155e210 - ROM_BASE
    (work / "eva-rawpost-native.bin").write_bytes(rom[native_callback:native_callback + 0xf8])
    guard_sites = (0xe0dc3988, 0xe0dc398c, 0xe0dc39a0, 0xe0dc39a4,
                   *(base + delta for base in (0xe0d94298, 0xe0d943d0, 0xe0da339c, 0xe0da3fd8,
                                                0xe0da4410, 0xe0d9e874) for delta in range(0, 24, 4)))
    guards = b"".join(rom[site - ROM_BASE:site - ROM_BASE + 4] for site in guard_sites)
    (work / "l4-native-guards.bin").write_bytes(guards)
    sections = {
        "lowres": ("binned_lowres", 0x7e4000),
        "eva-observer": ("binned_observer", 0x7e8000),
        "eva-fix": ("binned_eva_fix", 0x7ea000),
        "l4-prime": ("binned_l4_prime", 0x7f0000),
    }
    objects = compile_objects(zig, work / "obj", [HERE / (section + ".S") for section, _ in sections.values()],
                              [], ["-I", work])
    linker = work / "resident.ld"
    content = [
        "lowres_feature_enabled = 0x7e6000;", "lowres_status = 0x7e6020;",
        "eva_observer_state = 0x7ef000;", "eva_packet_archive = 0x7ef400;",
        "binned_eva_geometry_live = 0x7c1000;", "binned_eva_fix_status = 0x7ef200;",
        "binned_eva_fix_binding_007ef000 = 0x7ef000;", "binned_eva_fix_binding_007ea458 = 0x7ea458;",
        "binned_eva_fix_binding_0022d000 = 0x22d000;",
        "SECTIONS {",
        *(f"  .{section} {address:#x} : {{ KEEP(*(.{section})) }}" for section, address in sections.values()),
        "}",
    ]
    linker.write_text("\n".join(content) + "\n", encoding="ascii")
    elf = work / "resident.elf"
    subprocess.run([zig, "build-exe", *ELF_FLAGS, "-T", linker, "-femit-bin=" + str(elf), *objects], check=True)
    with elf.open("rb") as stream:
        image = ELFFile(stream)
        return {name: image.get_section_by_name("." + section).data() for name, (section, _) in sections.items()}


def profiles(rom):
    def read(address, size):
        offset = address - ROM_BASE
        return rom[offset:offset + size]

    native = struct.unpack("<9Q", read(0xe2a8faa8, 72))
    source = (V11 / "main/sources/rawog_b5464_edits.h").read_text(encoding="utf-8")
    changes = [(int(address, 16), int(old), int(new)) for address, old, new in re.findall(
        r"\{(0x[0-9a-fA-F]+)(?:ull)?,\s*(\d+)u,\s*(\d+)u\}", source
    )]
    bank = bytearray()
    for slot, size in ((0, 216), (1, 96), (2, 96), (4, 112), (6, 24), (7, 64)):
        address = native[slot] if slot else 0xe2a90b98
        profile = bytearray(read(address, size))
        for changed, old, new in changes:
            if not address <= changed < address + size:
                continue
            offset = changed - address
            if struct.unpack_from("<I", profile, offset)[0] != old:
                raise ValueError(f"Unexpected SRAW profile word at {changed:#x}")
            struct.pack_into("<I", profile, offset, new)
        if slot == 0:
            struct.pack_into("<I", profile, 4, 1)
        if slot == 1:
            for index, height in ((3, 1360), (11, 680), (19, 340)):
                struct.pack_into("<I", profile, index * 4, height)
        bank.extend(bytes(-len(bank) % 16))
        bank.extend(profile)
    return bank.ljust(0x300, b"\0")


def build(zig, rom, work):
    work.mkdir()
    chunks = compile_startup(zig, work / "startup")
    chunks["profiles"] = profiles(rom)
    chunks["record-runtime"] = compile_record_runtime(zig, rom, work / "record")
    chunks.update(published_states())
    chunks.update(assemble_resident(zig, rom, work / "resident"))
    items = (
        ("sampler", V11 / "sampler", ("entry.S", "sampler.c"), "component.ld",
         ["-mstrict-align", "-ffunction-sections", *WARNINGS]),
        ("sampler-publisher", V11, ("sampler_publisher.c",), "sampler_publisher.ld",
         ["-mstrict-align", "-ffunction-sections", *WARNINGS]),
        ("radon", PAL / "vertical_timing", ("radon_sync.c",), "radon.ld", ["-g", *SAFE_FLAGS]),
        ("request-guard", PAL / "lower_request_guard", ("entries.S", "request_guard.c"),
         "request_guard.ld", SAFE_FLAGS),
        ("eva-support", V11 / "support_variant", ("logger.c", "publisher.c", "c7_resident.c",
                                                 "chase.c", "chase_entry.S"), "support.ld", SAFE_FLAGS),
    )
    for name, folder, sources, linker, flags in items:
        chunks[name] = compile_extra(zig, work / name, folder, sources, linker, name, flags)
    eva = struct.pack("<8I8Q", 0x45565350, 0x53314501, 4, 0, 0xf, 0, 1, 0, 0x7d0000, 0x7de003,
                      0xe060b703, 0xe0625703, 0xe0627703, 0x7ee703, 0x7ed703, 0x7e7703)
    chunks["eva-support"][0x1f00:0x1f80] = eva.ljust(0x80, b"\0")

    repair = PAL / "sraw_record_fix"
    elf = work / "sraw-finalize.elf"
    subprocess.run([zig, "cc", *C_FLAGS, "-g", "-nostdlib", "-Wl,--no-gc-sections",
                    "-Wl,--entry=sraw_record_after_entry", "-Wl,--script=" + str(repair / "repair.ld"),
                    repair / "entry.S", repair / "repair.c", "-o", elf], check=True)
    chunks["sraw-finalize"] = read_sections(elf, 0x7d5100, 0x600)
    pages = {row["va"]: row["pa"] for row in json.loads(INPUT_MAP.read_text(encoding="utf-8"))["vertical_pages"]}
    for window in TABLES:
        entries = [pages.get(va, va) | 0x703 for va in range(window, window + 0x200000, 0x1000)]
        chunks[f"l3-{window:08x}"] = struct.pack("<512Q", *entries)

    files, layout = {}, {}
    for bank, base in enumerate(FILE_BASES):
        for section, contents in chunks.items():
            filename = f"binned{bank}-{section}.bin"
            offset, size, digest = LAYOUT[section]
            files[filename] = contents
            layout[filename] = (base + offset, size, digest)
    return files, layout
