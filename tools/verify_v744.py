"""Verify a V7.4.4 card archive offline with the Python standard library."""

import argparse
import hashlib
import json
from pathlib import Path
import zipfile

if __package__:
    from .verify_v731 import verify_startup as verify_common
else:
    from verify_v731 import verify_startup as verify_common

ROOT = Path(__file__).resolve().parents[1]
VERSION = "V7.4.4-Slim"


def verify_startup(main, peer):
    if len(main) != 0x198000 or len(peer) != 0xC800:
        raise ValueError("Incorrect startup file size")
    verify_common(main, peer, VERSION)
    if peer[0xae28:0xae2c]!=bytes.fromhex('b4e533e0') or peer[0xae38:0xae3c]!=bytes.fromhex('b11f1202'):
        raise ValueError('Invalid CRM finalization binding')
    if main[0xb0024:0xb0028]!=bytes.fromhex('08008ad2') or b'CFG/RAWRATE.CFG' not in main[0x148870:0x14b870]:
        raise ValueError('Invalid RAW rate bank')
    if peer[0x4e0c:0x4e20].hex() != "ddf8001018290dd1116806290ad15168082907d1":
        raise ValueError("Unexpected S1 message routing")
    if main[0x10b0:0x10b4].hex() != "000088d2" or main[0xb0000:0xb0004].hex() != "0c6a0214":
        raise ValueError("DGO preview memory layout mismatch")
    bank = main[0xb0800:0xb2000]+main[0xb2800:0xb4000]+bytes(4096)
    if hashlib.sha256(bank).hexdigest() != "12dfca163a92b429719593f706910838815e8f239324f1b91e49a11d5c4eeb0c":
        raise ValueError("Sound menu code mismatch")
    if (
        b'c:CameraProfile="Camera Standard"' not in peer[0x4320:0x4600]
        or b"DGO RAW" not in peer[0x4320:0x4600]
    ):
        raise ValueError("Incorrect DGO RAW profile data")
    if peer[0xB732:0xB736] != bytes.fromhex("1cf065fe") or peer[0x7D74:0x7D78] != bytes.fromhex("0dec1302"):
        raise ValueError("Incorrect S1 metadata routing")
    if peer[0x6DAA:0x6DAE] != bytes.fromhex("00bf00bf"):
        raise ValueError("Unexpected EVF selection code")
    if "相片 LUT".encode("utf8") + bytes(1) not in main[0x147228:0x147E00]:
        raise ValueError("Missing Traditional Chinese menu")
    if main[0x47B08:0x47B0C] != bytes.fromhex("c8010054"):
        raise ValueError("Unexpected FINE initial-rate branch")


def verify(path, contents_only=False):
    meta = json.loads((ROOT / "release/V7.4.4.json").read_bytes())
    if (meta["runtime"], meta["firmware"], meta["version"]) != (VERSION, "1.3.2", "V7.4.4"):
        raise ValueError("Unexpected release manifest")
    files, dirs = meta["files"], meta["empty_directories"]
    voices = json.loads((ROOT/"project/v742/sounds.json").read_bytes())["sounds"]
    sound_files = {"CFG/SOUND/"+v["name"]:v["sha256"] for v in voices}
    if len(files)!=40 or dirs or len(sound_files)!=7 or sound_files!={k:v for k,v in files.items() if k.startswith("CFG/SOUND/")}:
        raise ValueError("Unexpected sound kit")
    if files.get('CFG/RAWRATE.CFG') != hashlib.sha256(bytes(4)).hexdigest():
        raise ValueError('Unexpected initial RAW quality multiplier')
    if not contents_only and hashlib.sha256(path.read_bytes()).hexdigest() != meta["package_sha256"]:
        raise ValueError("Archive SHA-256 differs from the release")
    with zipfile.ZipFile(path) as z:
        if sorted(z.namelist()) != sorted([*files, *dirs]):
            raise ValueError("Unexpected archive entries or duplicate names")
        for name in dirs:
            entry = z.getinfo(name)
            if not entry.is_dir() or entry.file_size:
                raise ValueError(name)
        for name, pin in files.items():
            if hashlib.sha256(z.read(name)).hexdigest() != pin:
                raise ValueError(name)
        verify_startup(z.read("AUTOEXEC.BIN"), z.read("S1_AUTOEXEC.BIN"))
    print(
        "PASS", path.name, len(files), "files", "contents only" if contents_only else "archive and contents"
    )


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument(
        "--contents-only", action="store_true", help="Accept different ZIP compression with identical files"
    )
    args = parser.parse_args()
    verify(args.archive, args.contents_only)
