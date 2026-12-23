"""Compile and validate the shared movie menu."""
from pathlib import Path
import re
import shutil
import struct
import subprocess

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
TARGET_FLAGS = ["--target=aarch64-none-elf", "-ffixed-x18", "-mgeneral-regs-only",
                "-mno-outline-atomics", "-Oz", "-fno-vectorize", "-fno-slp-vectorize",
                "-fno-lto", "-ffreestanding", "-fPIC", "-fno-stack-protector",
                "-fno-unwind-tables", "-fno-asynchronous-unwind-tables", "-nostdlib"]
COMPONENTS = ['movie_size_readout', 'movie_size_list', 'movie_size_native', 'movie_size_text', 'movie_size_window', 'movie_meter', 'movie_fine']
IMPORTS = {"ogboot_selection": 0x7801b4, "ogboot_request_feature": 0x780394,
           "ogboot_rates_applied": 0x7841a0, "ogboot_native111_not_recording": 0x782c34,
           "og_size_prepare_list_v65": 0x783a5c, "og_size_primary_commit_admit_v65": 0x783eb8,
           "ogboot_native111_gui_pump_v65": 0x782eb4, "ogboot_normal_shutdown_gui": 0x782c94}
# Each replaced instruction is checked against the original destination.
CALLS = [(0x784630, 0x783a5c, "og_size_prepare_list", True),
         (0x784698, 0x783eb8, "og_size_primary_commit_admit", True),
         (0x78088c, 0x782c94, "movie_monitor_input", True),
         (0x780890, 0x782eb4, "ogboot_native111_gui_pump", True),
         (0x7808d8, 0x7805e4, "movie_monitor_rows", True),
         (0x783184, 0x784314, "ogboot_rate_observed", False),
         (0x783410, 0x784314, "ogboot_rate_observed", False)]

def symbols(path):
    result = {}
    for line in subprocess.check_output(["nm", "-P", "-S", path], text=True).splitlines():
        name, kind, *values = line.split()
        if kind in "TtRrBbDd" and len(values) == 2:
            result[name] = (kind, int(values[0],16), int(values[1],16))
    return result


def sections(path):
    data = path.read_bytes()
    offset, = struct.unpack_from("<Q",data,40)
    stride, count, index = struct.unpack_from("<3H",data,58)
    headers = [struct.unpack_from("<IIQQQQIIQQ",data,offset+i*stride) for i in range(count)]
    strings = headers[index][4]
    for name, kind, flags, address, start, length, *_ in headers:
        if flags & 2 and length:
            label = data[strings+name:data.index(0,strings+name)].decode()
            yield label, flags, address, bytes(length) if kind == 8 else data[start:start+length]

def check_target_object(path, expected_imports=("ogboot_selection", "ogboot_request_feature")):
    # Inspect the emitted code too. Aggregate copies can use SIMD even if loop
    # vectorization is disabled. Inspect operands only (addresses can look like d0).
    objdump = shutil.which("llvm-objdump") or "objdump"
    assembly = subprocess.check_output([objdump, "-d", "--no-show-raw-insn", path], text=True)
    instructions = re.findall(r"^\s*[\da-f]+:\s+(\S+)([^\n]*)$", assembly, re.MULTILINE)
    if not instructions:
        raise ValueError("No target instructions decoded")
    for mnemonic, operands in instructions:
        registers = operands.split("<", 1)[0].split("//", 1)[0]
        if mnemonic.startswith(".") or mnemonic == "<unknown>":
            raise ValueError(f"Undecoded instruction in target code: {mnemonic} {operands}")
        if re.search(r"\b(?:[xw]18|[bhsdqvz]\d+)\b", registers):
            raise ValueError(f"Reserved register in target code: {mnemonic} {operands.strip()}")
    symbols = subprocess.check_output(["nm", "-u", path], text=True)
    unresolved = {line.split()[-1] for line in symbols.splitlines() if line.strip()}
    if unresolved != set(expected_imports):
        raise ValueError(f"Unexpected target imports: {sorted(unresolved)}")
    print(f"PASS: {len(instructions)} target instructions and {len(unresolved)} imports", flush=True)

def branch(pc, target, link):
    delta = target - pc
    if delta % 4 or not -(1 << 27) <= delta < 1 << 27:
        raise ValueError("Branch out of range")
    return (0x94000000 if link else 0x14000000) | ((delta // 4) & 0x3ffffff)


def compile_menu(work, tc, *, main_dir=None, split_status=False, shared_functions=(),
                 editor_limit=0x7a4000, imports=IMPORTS):
    headers = ROOT / "project/v66_release/main/runtime"
    for header in ("ogboot_menu.h", "ogboot_rates.h"):
        shutil.copyfile(headers / header, work / header)
    source = main_dir or HERE / "main"
    inputs = [source / (name + ".c") for name in [*COMPONENTS, "menu"]]
    objects = []
    for src in inputs:
        obj = work / (src.stem + ".bc")
        subprocess.run([tc / "clang", *TARGET_FLAGS, "-mtune=cortex-a72", "-mcmodel=tiny",
                        "-flto", "-ffunction-sections", "-fdata-sections", "-fomit-frame-pointer",
                        "-std=c11", "-I", work, "-I", source, "-c", src, "-o", obj], check=True)
        objects.append(obj)
    target = work / "menu.elf"
    script = work / "menu.ld"
    bindings = [f"{n} = {a:#x};" for n, a in imports.items()]
    status_text = "*(.text.show_summary)" if split_status else ""
    status_text += " ".join("*(.text." + name + ")" for name in shared_functions)
    script.write_text("\n".join(bindings) + """
    SECTIONS {
    .shared 0x777800 : { *(.text.movie_monitor_rows) *(.text.movie_fine_commit) """ + status_text + """ *(.rodata*) }
    ASSERT(. <= 0x778000, "editor exceeds publisher allocation")
    . = 0x7a1a80;
    .text : { *(.text*) }
    .data : { *(.data*) *(.got*) }
    .bss : { *(.bss*) *(COMMON) }
    ASSERT(. <= """ + hex(editor_limit) + """, "native editor exceeds playback bank allocation")
    /DISCARD/ : { *(.eh_frame*) *(.comment*) *(.note*) } }
    """)
    linker = shutil.which("lld", path=str(tc)) or tc / "ld.lld"
    subprocess.run([linker, "-flavor", "gnu", "-T", script, "-e", "og_size_prepare_list",
                    "--no-undefined", "--fatal-warnings", "--gc-sections", "--save-temps",
                    "-Map=" + str(work / "menu.map"),
                    "--lto-O3", "-mllvm", "-enable-merge-functions", "-mllvm", "-enable-global-merge=false",
                    "-mllvm", "-homogeneous-prolog-epilog", "-mllvm", "-inline-threshold=2",
                    "-mllvm", "-machine-outliner-reruns=3",
                    *["--undefined=" + n for n in sorted({c[2] for c in CALLS})],
                    *objects, "-o", target], check=True)
    check_target_object(work / "menu.elf.lto.o", expected_imports=imports)
    return target
