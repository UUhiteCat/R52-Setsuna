"""Link the S1 Binned V7.0 profile and playback startup callbacks."""
from pathlib import Path
import subprocess

from elftools.elf.elffile import ELFFile

HERE = Path(__file__).resolve().parent
SOURCES = HERE.parents[1] / "references/V11/Source/s1"


def append(llvm, work, thumb_call):
    work.mkdir()
    obj, elf = work / "binned-entry.o", work / "binned-entry.elf"
    subprocess.run([llvm / "clang", "--target=arm-none-eabi", "-mcpu=cortex-a9", "-mthumb", "-c",
                    SOURCES / "dual_append.S", "-o", obj], check=True)
    subprocess.run([llvm / "ld.lld", "-T", SOURCES / "dual_append.ld", obj, "-o", elf], check=True)
    with elf.open("rb") as stream:
        parsed = ELFFile(stream)
        code = bytearray(parsed.get_section_by_name(".text").data())
        symbols = parsed.get_section_by_name(".symtab")
        names = {name: symbols.get_symbol_by_name(name)[0]["st_value"] & ~1 for name in (
            "boot_return", "ordinary_branch", "ordinary_select", "playback_gate_branch", "ordinary_context_gate",
        )}
    boot = names["boot_return"]
    branch = bytearray(thumb_call(boot, 0x8001e0))
    branch[3] &= ~0x40
    for at, before, replacement in (
        (boot, bytes.fromhex("00f000b8"), branch),
        (names["ordinary_branch"], bytes(4), thumb_call(0x17f574, names["ordinary_select"])),
        (names["playback_gate_branch"], bytes(4), thumb_call(0x17f56c, names["ordinary_context_gate"])),
    ):
        offset = at - 0x17fa00
        if code[offset:offset + 4] != before:
            raise ValueError(f"Invalid S1 Binned branch placeholder at {at:#x}")
        code[offset:offset + 4] = replacement
    return code.ljust(0xc00, b"\0")
