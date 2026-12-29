"""Build a local R52 test card from the verified V7.4.1 card kit and Zig 0.13.0."""

import argparse
import hashlib
import json
from pathlib import Path
import sys
import zipfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from project.v742_dev.link import VERSION, link
from tools.verify_v731 import verify_startup
from tools.verify_v741 import verify as verify_base

ARCHIVE = "R52_V7_4_2_dev_FW132.zip"
UPGRADE = "R52_V7_4_2_dev_FW132_BINS.zip"
MAIN, PEER = "AUTOEXEC.BIN", "S1_AUTOEXEC.BIN"


def sha(data):
    return hashlib.sha256(data).hexdigest()


def check_kit(path, meta):
    if sha(path.read_bytes()) != meta["package_sha256"]:
        raise ValueError("Archive hash mismatch")
    with zipfile.ZipFile(path) as kit:
        if sorted(kit.namelist()) != sorted([*meta["files"], *meta["empty_directories"]]):
            raise ValueError("Unexpected card layout")
        for name, digest in meta["files"].items():
            if sha(kit.read(name)) != digest:
                raise ValueError(f"Card file mismatch {name}")
        for folder in meta["empty_directories"]:
            if kit.read(folder) or not kit.getinfo(folder).is_dir():
                raise ValueError(f"Expected empty directory {folder}")
        verify_startup(kit.read(MAIN), kit.read(PEER), VERSION)


def build(base, out, zig):
    if not __debug__ or out.exists():
        raise ValueError("Use a fresh output directory with Python assertions enabled")
    verify_base(base, contents_only=True)
    parent = json.loads((ROOT / "release/V7.4.1.json").read_bytes())
    with zipfile.ZipFile(base) as source:
        payload = {name: source.read(name) for name in source.namelist()}
    payload[MAIN], report = link(payload[MAIN], payload[PEER], zig)
    files = {name: sha(payload[name]) for name in parent["files"]}
    if [name for name in files if files[name] != parent["files"][name]] != [MAIN]:
        raise ValueError("Only the Main plugin should change")
    out.mkdir(parents=True)
    archive = out / ARCHIVE
    with zipfile.ZipFile(archive, "x") as kit:
        for name, data in payload.items():
            info = zipfile.ZipInfo(name, (2026, 1, 1, 0, 0, 0))
            kit.writestr(info, data, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
            target = out / "card-root" / name
            if info.is_dir():
                target.mkdir(parents=True, exist_ok=True)
            else:
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(data)
    digest = sha(archive.read_bytes())
    meta = dict(version=VERSION, runtime=VERSION, firmware=parent["firmware"],
                parent=parent["runtime"], hardware_tested=False, release=False, files=files,
                empty_directories=parent["empty_directories"], package=ARCHIVE,
                package_bytes=archive.stat().st_size, package_sha256=digest)
    check_kit(archive, meta)
    for name, doc in [("manifest.json", meta), ("slim.json", report)]:
        (out / name).write_text(json.dumps(doc, indent=2) + "\n", encoding="utf8", newline="\n")
    # Keep user profiles, calibration and audio on an existing card.
    upgrade = out / UPGRADE
    with zipfile.ZipFile(upgrade, "x") as kit:
        for name in (MAIN, PEER):
            kit.writestr(zipfile.ZipInfo(name), payload[name], compress_type=zipfile.ZIP_DEFLATED,
                         compresslevel=9)
    with zipfile.ZipFile(upgrade) as kit:
        if kit.namelist() != [MAIN, PEER] or any(kit.read(n) != payload[n] for n in kit.namelist()):
            raise ValueError("Invalid BIN-only archive")
    (out / "SHA256SUMS.txt").write_text(
        f"{digest}  {ARCHIVE}\n{sha(upgrade.read_bytes())}  {UPGRADE}\n",
        encoding="ascii", newline="\n")
    print("PASS", archive, digest)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--base", required=True, type=Path, help="V7.4.1 ZIP, official or locally built")
    parser.add_argument("--zig", required=True, type=Path, help="Path to Zig 0.13.0")
    parser.add_argument("--out", required=True, type=Path)
    args = parser.parse_args()
    build(args.base, args.out, args.zig.resolve(strict=True))
