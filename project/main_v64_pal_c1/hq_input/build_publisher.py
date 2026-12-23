"""Assemble the inherited Main HQ publisher in its V6.4 / V6.6 placement."""
import argparse
import hashlib
from pathlib import Path

import keystone

HERE = Path(__file__).resolve().parent
ENTRY = 0x90b2000
SIZE = 0x2000
EXPECTED = "b203659732e81d2ac25bcb54b8a55978f279887094ed17815fdc2602ffb5a6d6"


def build():
    source = (HERE / "publisher.S").read_text(encoding="utf-8")
    checkpoint = "b.ne guard_before_copy\n"
    if source.count(checkpoint) != 1:
        raise ValueError("Expected one checkpoint in the HQ publisher source")
    prepared = source.replace(checkpoint, checkpoint + "bl #0x90b0000\n")
    assembler = keystone.Ks(keystone.KS_ARCH_ARM64, keystone.KS_MODE_LITTLE_ENDIAN)
    code = bytes(assembler.asm(prepared, addr=ENTRY)[0])
    if len(code) > SIZE:
        raise ValueError("HQ publisher exceeds its existing bank")
    blob = code.ljust(SIZE, b"\0")
    actual = hashlib.sha256(blob).hexdigest()
    if actual != EXPECTED:
        raise ValueError(f"HQ publisher differs from the registered V6.6 bytes: {actual}")
    return blob


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True, help="New host output file")
    args = parser.parse_args()
    data = build()
    args.out.parent.mkdir(parents=True, exist_ok=True)
    with args.out.open("xb") as stream:
        stream.write(data)
    print(f"{args.out}: {len(data)} bytes, {hashlib.sha256(data).hexdigest()}")


if __name__ == "__main__":
    main()
