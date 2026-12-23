"""Generate the two V7.0 default card configuration records on the host."""
import argparse
import hashlib
import json
from pathlib import Path
import struct
import zlib

ROOT = Path(__file__).resolve().parents[1]
NAMES = ("R52SW0.CFG", "R52SW1.CFG")
MAGIC = 0x46434752
FORMAT = 0x00200001


def defaults():
    """Native RAW 17:9, HQ off, de-squeeze off, with both journal slots valid."""
    records = {}
    for slot, name in enumerate(NAMES):
        prefix = struct.pack("<7I", MAGIC, FORMAT, slot, 0, 0, 0, slot ^ 0xffffffff)
        records[name] = prefix + struct.pack("<I", zlib.crc32(prefix))
    manifest = json.loads((ROOT / "release/manifest.json").read_text(encoding="utf-8"))
    for name, data in records.items():
        if hashlib.sha256(data).hexdigest() != manifest["files"][name]:
            raise ValueError(f"{name} differs from the V7.0 reference")
    return records


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True, help="New directory on the PC")
    out = parser.parse_args().out
    records = defaults()
    out.mkdir(parents=True, exist_ok=False)
    for name, data in records.items():
        (out / name).write_bytes(data)
        print(f"{name}: {len(data)} bytes, {hashlib.sha256(data).hexdigest()}")


if __name__ == "__main__":
    main()
