"""Rebuild both legacy S1 startup images with locally supplied Diva code."""
from pathlib import Path
import re
import struct
import subprocess

from elftools.elf.elffile import ELFFile

HERE = Path(__file__).resolve().parent
ARCHIVE = HERE.parents[1] / "references/V11/Source/s1"
BOOT_SIZE = 0xa00


def link(llvm, script, obj, elf, section, entry):
    subprocess.run([llvm / "ld.lld", "-T", script, "-e", entry, obj, "-o", elf], check=True)
    with elf.open("rb") as stream:
        return ELFFile(stream).get_section_by_name(section).data()


def assemble(llvm, source, obj):
    subprocess.run([llvm / "clang", "--target=arm-none-eabi", "-mcpu=cortex-a9", "-mthumb", "-c",
                    source, "-o", obj], check=True)


def sum_words(data):
    return sum(word for word, in struct.iter_unpack("<I", data)) & 0xffffffff


def expanded_metadata(diva, first_gap, second_gap):
    image = bytearray(diva[:0x154] + first_gap + diva[0x154:0x278] + second_gap)
    if len(image) != 0x450:
        raise ValueError("Unexpected S1 metadata expansion size")
    return image


def standby_gaps(gap1, gap2):
    # Binned's first gap compresses sixteen pointers sharing RAM's 0x20000 base.
    pointers = tuple(value for value, in struct.iter_unpack("<I", gap1[0x4c:]))
    if len(pointers) != 16 or any(value >> 16 != 2 for value in pointers):
        raise ValueError("Invalid S1 metadata row pointer packing")
    first = gap1[:0x4c] + struct.pack("<16H", *(value & 0xffff for value in pointers))
    # The four indirect veneers share their first two words.
    if any(gap2[offset:offset + 8] != gap2[:8] for offset in (12, 24, 36)):
        raise ValueError("S1 metadata veneer shapes differ")
    second = gap2[:8] + b"".join(gap2[offset + 8:offset + 12] for offset in (0, 12, 24, 36)) + gap2[48:]
    return first, second


def binned_head(llvm, work, diva, first_gap, second_gap, runtime):
    changed = bytearray(second_gap)
    # Binned uses the 2744-line RAW record and 2731-line valid crop. The raw
    # materializer callback goes through the retained HQ heap initializer.
    changed[0x62:0x66] = bytes.fromhex("40f6b821")  # movw r1, #2744
    changed[0x68:0x6c] = bytes.fromhex("40f6ab21")  # movw r1, #2731
    struct.pack_into("<I", changed, 0x2c, 0x213b301)
    struct.pack_into("<I", changed, 0x148, 0x17f0e1)
    first_pack, second_pack = standby_gaps(first_gap, changed)
    metadata = expanded_metadata(diva, first_gap, changed)

    original = (ARCHIVE / "materializer.S").read_text(encoding="utf-8")
    tables = original.split("metadata_patch_values:\n", 1)[1]
    values, patch_list = tables.split("metadata_patches:\n", 1)
    patch_list = patch_list.split("gap1:\n", 1)[0]
    values = tuple(int(value) for value in re.findall(r"^\.hword (\d+)$", values, re.MULTILINE))
    for patch in re.findall(r"^\.hword (\d+)$", patch_list, re.MULTILINE):
        row = int(patch)
        struct.pack_into("<H", metadata, (row & 0x1ff) * 2, values[row >> 9])
    expected = sum_words(metadata + runtime)
    source = re.sub(r"(checksum_value:\s*\.word )\d+", rf"\g<1>{expected}", original)
    # Source sections are generated in the scratch directory. The historical
    # materializer can keep its existing PC-relative literal layout.
    inputs = {"gap1": first_pack, "gap2": second_pack, "runtime_data": runtime}
    for label, data in inputs.items():
        filename = label + ".bin"
        (work / filename).write_bytes(data)
        source, edits = re.subn(rf'({label}:\s*\.incbin )"[^"]+"', rf'\g<1>"{filename}"', source)
        if edits != 1:
            raise ValueError(f"Unexpected S1 materializer input {label}")
    asm = work / "materializer.S"
    asm.write_text(source, encoding="ascii")
    obj, elf = work / "materializer.o", work / "materializer.elf"
    subprocess.run([llvm / "clang", "--target=arm-none-eabi", "-mcpu=cortex-a9", "-mthumb",
                    "-c", asm, "-o", obj], cwd=work, check=True)
    image = link(llvm, ARCHIVE / "materializer.ld", obj, elf, ".text", "_start")
    if len(image) != 0x1600 or image[0x358:] != runtime:
        raise ValueError("S1 Binned materializer layout changed")
    return image[:BOOT_SIZE]


def build(llvm, diva, work, append):
    work.mkdir()
    objects = {}
    for part in ("full_head", "metadata", "runtime"):
        obj = work / (part + ".o")
        assemble(llvm, HERE / ("s1_legacy_" + part + ".S"), obj)
        objects[part] = obj
    stages = (
        ("full_head", "full_head", 0x800000),
        ("legacy_gap1", "metadata", 0x800154),
        ("legacy_gap2", "metadata", 0x800304),
        ("full_runtime", "runtime", 0x17f374),
        ("binned_runtime", "runtime", 0x17f358),
    )
    segments = {}
    for section, obj, address in stages:
        script, elf = work / (section + ".ld"), work / (section + ".elf")
        script.write_text(f"""s1_boot_gate = 0x800a01;
binned_profile_entry = 0x17fa01;
SECTIONS {{ .{section} {address:#x} : {{ *(.{section}) }} }}
""", encoding="ascii")
        segments[section] = link(llvm, script, objects[obj], elf, "." + section, section + "_entry")

    first, second = segments["legacy_gap1"], segments["legacy_gap2"]
    head = bytearray(segments["full_head"])
    metadata = expanded_metadata(diva, first, second)
    for address, value in struct.iter_unpack("<2H", head[0x12c:0x19c]):
        struct.pack_into("<H", metadata, address, value)
    struct.pack_into("<I", head, 0x128, sum_words(metadata + segments["full_runtime"]))
    full = head + first + second + segments["full_runtime"]
    if len(full) != BOOT_SIZE:
        raise ValueError("S1 Full OG materializer layout changed")
    binned = binned_head(llvm, work, diva, first, second, segments["binned_runtime"] + append)
    return bytes(full), binned
