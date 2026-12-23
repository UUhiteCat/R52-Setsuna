"""Run host-only tests with generated exFAT regions and the V7.0 asset."""
import argparse
import json
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import zipfile

import build_cfg
import card_boot as card

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent


def invoke(tool, *args, expected=0):
    result = subprocess.run([sys.executable, "-X", "utf8", str(HERE / tool), *map(str, args)],
                            text=True, encoding="utf-8", capture_output=True)
    if result.returncode != expected:
        raise RuntimeError(f"{tool} returned {result.returncode}: {result.stderr}")
    return json.loads(result.stdout) if result.stdout.lstrip().startswith("{") else None


def fixture():
    block = bytearray(card.REGION)
    block[0:11] = b"\xeb\x76\x90EXFAT   "
    struct.pack_into("<QQ6I", block, 64, 2048, 4096, 24, 12, 36, 250, 5, 0xf07a1372)
    block[104:113] = b"\x00\x01\x02\x00\x09\x04\x01\x80\x11"
    block[122:141] = b"original boot bytes"
    block[510:512] = b"\x55\xaa"
    for sector in range(1, 9):
        end = (sector + 1) * card.SECTOR
        block[end - 4:end] = b"\x00\x00\x55\xaa"
    backup = bytearray(block)
    backup[106:108] = b"\x00\x00"
    backup[112] = 0xff
    return card.fix_checksums(block + backup) + b"outside boot area"


def test_card(root):
    image, backup = root / "card.img", root / "boot.json"
    original = fixture()
    image.write_bytes(original)
    assert invoke("card_boot.py", "mark", "--drive", "H")["offline"]
    assert invoke("card_boot.py", "mark", "--image", image, "--backup", backup)["offline"]
    assert image.read_bytes() == original and not backup.exists()
    assert invoke("card_boot.py", "inspect", "--image", image)["bootdisk_fields"] == [False, False]
    report = invoke("card_boot.py", "mark", "--image", image, "--backup", backup, "--run")
    assert report["sectors_written"] == list(card.WRITE_ORDER)
    marked = image.read_bytes()
    assert marked[card.SIZE:] == original[card.SIZE:]
    assert invoke("card_boot.py", "inspect", "--image", image)["bootdisk_fields"] == [True, True]
    invoke("card_boot.py", "mark", "--image", image, "--backup", backup, "--run", expected=1)
    assert image.read_bytes() == marked

    wrong = root / "other.img"
    wrong.write_bytes(marked)
    invoke("card_boot.py", "restore", "--image", wrong, "--backup", backup, "--run", expected=1)
    assert wrong.read_bytes() == marked

    report = invoke("card_boot.py", "restore", "--image", image, "--backup", backup, "--run")
    assert report["sectors_written"] == list(card.WRITE_ORDER)
    assert image.read_bytes() == original
    assert invoke("card_boot.py", "restore", "--image", image, "--backup", backup, "--run")["sectors_written"] == []
    # Reproduce a loss of power just after each committed sector.
    for count in range(1, len(card.WRITE_ORDER) + 1):
        interrupted = bytearray(original)
        for index in card.WRITE_ORDER[:count]:
            interrupted[index * card.SECTOR:(index + 1) * card.SECTOR] = card.sector(marked, index)
        interrupted[112] = 19  # Changed during normal host use, outside the checksum.
        image.write_bytes(interrupted)
        invoke("card_boot.py", "restore", "--image", image, "--backup", backup, "--run")
        restored = image.read_bytes()
        assert restored[112] == 19
        assert card.canonical(restored) == card.canonical(original)

    # Same card/path with a new FS serial behaves as a newly formatted volume.
    changed = bytearray(original[:card.SIZE])
    for base in (0, card.REGION):
        changed[base + 100] ^= 1
    changed = card.fix_checksums(changed) + original[card.SIZE:]
    image.write_bytes(changed)
    invoke("card_boot.py", "restore", "--image", image, "--backup", backup, "--run", expected=1)
    assert image.read_bytes() == changed
    # A corrupted but otherwise identifiable exFAT volume may not be marked.
    damaged = bytearray(original)
    damaged[144] ^= 1
    image.write_bytes(damaged)
    invoke("card_boot.py", "mark", "--image", image, "--backup", root / "bad.json", "--run", expected=1)
    assert not (root / "bad.json").exists() and image.read_bytes() == damaged


def test_package(path, records):
    manifest = json.loads((ROOT / "release/manifest.json").read_text(encoding="utf-8"))
    assert card.digest(path.read_bytes()) == manifest["package_sha256"]
    with zipfile.ZipFile(path) as archive:
        assert archive.testzip() is None
        assert sorted(archive.namelist()) == sorted(manifest["files"])
        for name, identity in manifest["files"].items():
            data = archive.read(name)
            assert card.digest(data) == identity
            if name in records:
                assert data == records[name]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--package", type=Path, help="Optional frozen V7.0 ZIP on the host")
    args = parser.parse_args()
    for script in ROOT.glob("tools/**/*.py"):
        compile(script.read_bytes(), str(script), "exec")
    for action in ("status", "enable", "disable"):
        assert invoke("camera/bootdisk.py", action)["offline"]
    assert invoke("camera/probe.py", "--s1")["offline"]
    with tempfile.TemporaryDirectory() as temporary:
        root = Path(temporary)
        test_card(root)
        invoke("build_cfg.py", "--out", root / "cfg")
        records = build_cfg.defaults()
        assert all((root / "cfg" / name).read_bytes() == data for name, data in records.items())
    if args.package:
        test_package(args.package, records)
    print(json.dumps({"cfg": "two byte-identical records",
                      "exfat": "synthetic mark, restore, interrupted restore, wrong target and corruption",
                      "bootdisk": "three offline actions and probe", "package_checked": bool(args.package),
                      "physical_io": False}))


if __name__ == "__main__":
    main()
