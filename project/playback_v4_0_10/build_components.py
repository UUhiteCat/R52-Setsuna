"""Build the two archived V4-0.10 playback components from source."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tempfile

from elftools.elf.elffile import ELFFile

HERE = Path(__file__).resolve().parent
COMPONENTS = {
    "main": {
        "start": 0x7a0000,
        "entry": "playback_profile_entry",
        "flags": ["-target", "aarch64-freestanding-none", "-mgeneral-regs-only", "-ffixed-x18",
                  "-mno-outline-atomics"],
        "sources": ["entry.S", "profile.c", "pool_fix.c", "trace.c", "fault_trace.c", "install.c"],
    },
    "sub": {
        "start": 0x2120000,
        "entry": "raw_ring_fix",
        "flags": ["-target", "thumb-freestanding-eabi", "-mcpu=cortex_a9", "-mfloat-abi=soft", "-mfpu=none",
                  "-fno-unwind-tables", "-fno-asynchronous-unwind-tables", "-fno-vectorize", "-fno-slp-vectorize",
                  "-ffunction-sections", "-fdata-sections"],
        "sources": ["head_file_scope.S", "sraw_half_rate_link.S", "raw_ring_fix_scoped.S",
                    "sub_playback_scope.c", "sub_playback_scope.S", "playback_drop_link.S", "install.c"],
    },
}


def build(kind, zig, scratch):
    component = COMPONENTS[kind]
    directory = HERE / (kind + "_patch")
    manifest = json.loads((directory / "BUILD.json").read_text(encoding="utf-8"))
    elf = scratch / (kind + ".elf")
    subprocess.run([
        zig, "cc", *component["flags"], "-Oz", "-g", "-ffreestanding", "-fno-builtin",
        "-fno-stack-protector", "-fno-pie", "-fno-lto", "-nostdlib",
        "-Wl,--entry=" + component["entry"], "-Wl,--no-gc-sections",
        "-Wl,--script=" + str(directory / "module.ld"),
        *(directory / name for name in component["sources"]), "-o", elf,
    ], check=True)
    payload = bytearray(0x8000)
    with elf.open("rb") as stream:
        obj = ELFFile(stream)
        for section in obj.iter_sections():
            if not section["sh_flags"] & 2 or not section["sh_size"]:
                continue
            size = section["sh_size"]
            start = section["sh_addr"] - component["start"]
            if section["sh_type"] == "SHT_NOBITS" or not 0 <= start < start + size <= len(payload):
                raise ValueError(f"Unexpected section in {kind} playback: {section.name}")
            payload[start:start + size] = section.data()
    digest = hashlib.sha256(payload).hexdigest()
    if digest != manifest["payload_sha256"]:
        raise ValueError(f"{kind} playback payload mismatch: {digest}")
    return payload, digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--zig", type=Path, required=True, help="Zig 0.13.0 executable")
    parser.add_argument("--out", type=Path, required=True, help="New host directory for component outputs")
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as directory:
        rebuilt = {kind: build(kind, args.zig.resolve(), Path(directory)) for kind in COMPONENTS}
    args.out.mkdir(parents=True, exist_ok=False)
    for kind, (payload, digest) in rebuilt.items():
        output = args.out / (kind + "-payload.bin")
        output.write_bytes(payload)
        print(f"{output}: {len(payload)} bytes, {digest}")


if __name__ == "__main__":
    main()
