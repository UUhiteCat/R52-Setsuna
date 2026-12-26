"""Link the lossless CR3 preview and per-shot metadata into the 1.3.2 Slim layout."""

from pathlib import Path
import hashlib
import importlib.util
import struct
import subprocess
import tempfile
from elftools.elf.elffile import ELFFile

HERE = Path(__file__).resolve().parent
PROJECT = HERE.parents[1]
VERSION = "V7.4.0-Slim"
STAMP = 0x178030
INPUTS = (
    "cd6259677b86f96402c48bc778c27a9cf9ebc09875a1d1c10c944ca5d215ab98",
    "67616fcc1bbe151e20aac34214720fbc00c133eed7cd00b7d466ab7061ce9449",
)
MAIN, PEER = "AUTOEXEC.BIN", "S1_AUTOEXEC.BIN"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def module(name, path):
    spec = importlib.util.spec_from_file_location(name, path)
    imported = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(imported)
    return imported


def compile_code(llvm):
    recipe = module("dgo_b3_recipe", HERE / "recipe.py")
    with tempfile.TemporaryDirectory() as tmp:
        directory = Path(tmp)
        recipe.gen(directory / "recipe.h")

        def assemble(tag, sources, opts):
            objects = []
            for src in sources:
                obj = directory / (src + ".o")
                extra = ["-mgeneral-regs-only"] if src == "sender.c" else []
                subprocess.run(
                    [
                        llvm / "clang",
                        *opts,
                        *extra,
                        "-ffreestanding",
                        "-fno-stack-protector",
                        "-ffunction-sections",
                        "-fdata-sections",
                        "-fno-builtin",
                        "-Oz",
                        "-Wall",
                        "-Werror",
                        "-I",
                        directory,
                        "-c",
                        HERE / src,
                        "-o",
                        obj,
                    ],
                    check=True,
                )
                objects.append(obj)
            elf = directory / (tag + ".elf")
            subprocess.run(
                [
                    llvm / "ld.lld",
                    "--gc-sections",
                    "--no-undefined",
                    "-T",
                    HERE / (tag + ".ld"),
                    *objects,
                    "-o",
                    elf,
                ],
                check=True,
            )
            with elf.open("rb") as f:
                obj = ELFFile(f)
                sections = {
                    s["sh_addr"]: s.data()
                    for s in obj.iter_sections()
                    if s["sh_flags"] & 2 and s["sh_size"]
                }
                symbols = {
                    s.name: s["st_value"]
                    for s in obj.get_section_by_name(".symtab").iter_symbols()
                    if s.name and not s.name.startswith("$") and isinstance(s["st_shndx"], int)
                }
                return sections, symbols

        return (
            assemble("main", ["sender.c", "gateway.S", "scale.c"], ["--target=aarch64-none-elf"]),
            assemble(
                "peer",
                ["peer.S", "peer.c"],
                ["--target=thumbv7a-none-eabi", "-mcpu=cortex-a9", "-mthumb", "-mfloat-abi=soft"],
            ),
        )


def offset(addr):
    if 0x3AF790 <= addr < 0x3FF790:
        return addr - 0x3AF790 + 0x148000
    if 0x7A0000 <= addr < 0x7A8000:
        return addr - 0x7A0000 + 0xB4000
    raise ValueError(f"Unexpected Main region {addr:#x}")


def link(main, peer, llvm):
    if not __debug__ or (sha(main), sha(peer)) != INPUTS:
        raise ValueError("Unexpected input to the V7.4.0 CR3 stage")
    check_file = PROJECT / "release_slim/s1_checks.py"
    if not check_file.is_file():
        check_file = PROJECT / "release_slim4/s1_checks.py"
    checks = module("dgo_s1_checks", check_file)
    checks.verify(peer)
    (m, ms), (s, ss) = compile_code(Path(llvm))
    assert set(m) == {0x7A6B00, 0x3CCC00, 0x3CED40} and ms["send_and_publish"] == 0x7A6B00
    assert set(s) == {0x213EC00, 0x213E120, 0x213F640, 0x213FB10} and ss["install"] == 0x213EC01
    a, b = bytearray(main), bytearray(peer)
    ma, sb = [], []

    def put(buf, at, data):
        assert 0 <= at <= len(buf) - len(data)
        buf[at : at + len(data)] = data
        (ma if buf is a else sb).append([at, len(data)])

    # This is the Slim transfer routine with four arguments, not the timing version.
    assert (
        sha(main[offset(0x3BCFD8) : offset(0x3BD0AC)])
        == "1d553ab4f48e6f59ebc6dc2a8ee6241c551db7f067833109ad10b2409e97365f"
    )
    assert not any(a[offset(0x7A6B00) : offset(0x7A7FFF) + 1])
    for addr, code in m.items():
        at = offset(addr)
        assert not any(a[at : at + len(code)])
        put(a, at, code)
    for addr, code in s.items():
        at = addr - 0x213B000 + 0x1200
        assert not any(b[at : at + len(code)])
        put(b, at, code)
    assert b[0xB732:0xB736] == bytes.fromhex("18f0fbfd") and b[0x7D74:0x7D78] == struct.pack(
        "<I", 0x2120141
    )
    put(b, 0xB732, bytes.fromhex("1cf065fe"))  # Thumb BL 0x2121f32 -> 0x213ec00
    put(b, 0x7D74, struct.pack("<I", ss["route"]))

    # Extend only the Slim map. It has 14 pages and 17 sites, with no release observer.
    desc = offset(0x3CC840)
    assert sha(a[desc : desc + 744]) == "0a5da25dd2385e7184fa1a40ea7ccb32e8c65993c513019d17982d31059f7a00"
    first = desc + 14 * 24
    assert a[first : first + 8] == struct.pack("<Q", 0xE0E79030) and not any(a[desc + 744 : desc + 792])
    site = struct.pack("<QQQ", 0xE0E64410, ms["choose_tw"], 0x790123F6)
    put(a, first, struct.pack("<QQQ", 0xE0E64000, 0x7A7000, 4) + bytes(a[first : first + 17 * 24]) + site)
    # Keep the worker's busy flag set until the independent preview has finished.
    words = {
        0x3BAB78: (0x91264021, 0x9126A021),
        0x3BAC54: (0xF10662BF, 0xF106C2BF),
        0x3BACA4: (0xF10030BF, 0xF10034BF),
        0x3BACB0: (0xF10038FF, 0xF1003CFF),
        0x3BACB8: (0xF10034BF, 0xF10038BF),
        0x3BACC0: (0x528001CA, 0x528001EA),
        0x3BC298: (0x940105D2, 0xD503201F),
        0x3BC2A0: (0x97FFFF5F, 0x94000000 | ((ms["send_and_publish"] - 0x3BC2A0) // 4)),
    }
    for addr, (old, new) in words.items():
        at = offset(addr)
        assert struct.unpack_from("<I", a, at)[0] == old
        put(a, at, struct.pack("<I", new))

    for name, at, code in checks.bindings(b):
        if name == "repair":
            put(b, at, code)
    checks.verify(b)
    stamp = hashlib.sha256(VERSION.encode() + a[:STAMP] + bytes(16) + a[STAMP + 16 :] + b).digest()[:16]
    put(a, STAMP, stamp)
    tw = dict(
        main=ms,
        peer=ss,
        mbytes={hex(k): len(v) for k, v in m.items()},
        sbytes={hex(k): len(v) for k, v in s.items()},
        changes=[ma, sb],
    )
    return bytes(a), bytes(b), dict(tw=tw, stamp=stamp.hex(), files={MAIN: sha(a), PEER: sha(b)})
