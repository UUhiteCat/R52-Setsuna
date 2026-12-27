"""Mark and restore the boot code fields on a 512-byte-sector exFAT volume.

Physical volume access requires --run. Image mode uses a regular host file
starting at the volume boot sector (no enclosing physical-disk partition table).
"""
import argparse
import base64
import binascii
from contextlib import contextmanager
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import struct

SECTOR = 512
REGION = 12 * SECTOR
SIZE = 2 * REGION
MARK = slice(122, 141)
MAGIC = b"BOOTDISKEOS_DEVELOP"
CHECKSUM_EXCLUDED = (106, 107, 112)
WRITE_ORDER = (12, 23, 0, 11)
ROOT = Path(__file__).resolve().parents[1]


def digest(data):
    return hashlib.sha256(data).hexdigest()


def checksum(data):
    value = 0
    for index, item in enumerate(data):
        if index not in CHECKSUM_EXCLUDED:
            value = (((value >> 1) | (value << 31)) + item) & 0xffffffff
    return struct.pack("<I", value) * (SECTOR // 4)


def volume_geometry(boot, expected_offset=None, partition_size=None):
    if (boot[3:11] != b"EXFAT   " or any(boot[11:64]) or
            boot[510:512] != b"\x55\xaa" or boot[104:106] != b"\x00\x01" or
            boot[108] != 9 or boot[109] > 16 or boot[110] != 1):
        raise ValueError("Expected exFAT 1.0 with 512-byte logical sectors and one FAT")
    part, length, fat, fat_length, heap, clusters, root, serial = struct.unpack_from("<QQ6I", boot, 64)
    if (not fat_length or fat < 24 or heap < fat + fat_length or not clusters or
            not 2 <= root < clusters + 2 or heap + (clusters << boot[109]) > length or
            fat_length * SECTOR < 4 * (clusters + 2)):
        raise ValueError("Invalid exFAT allocation geometry")
    if expected_offset is not None and part not in (0, expected_offset // SECTOR):
        raise ValueError("Boot sector partition offset does not match the Windows partition")
    if partition_size is not None and length * SECTOR > partition_size:
        raise ValueError("Boot sector describes more bytes than the partition")
    return dict(partition_sector=part, volume_sectors=length, fat=fat, fat_sectors=fat_length,
                heap=heap, clusters=clusters, sectors_per_cluster=1 << boot[109], root=root, serial=serial)


def regions(data, identity):
    if len(data) != SIZE:
        raise ValueError("Truncated exFAT boot regions")
    primary = volume_geometry(data[:SECTOR], identity.get("offset"), identity.get("partition_bytes"))
    backup = volume_geometry(data[REGION:REGION + SECTOR], identity.get("offset"), identity.get("partition_bytes"))
    if primary != backup:
        raise ValueError("Main and backup boot regions describe different volumes")
    return primary


def fix_checksums(data):
    output = bytearray(data)
    for base in (0, REGION):
        end = base + REGION - SECTOR
        output[end:end + SECTOR] = checksum(output[base:end])
    return bytes(output)


def check_boot(data, identity):
    geometry = regions(data, identity)
    for base in (0, REGION):
        for index in range(1, 9):
            end = base + (index + 1) * SECTOR
            if data[end - 4:end] != b"\x00\x00\x55\xaa":
                raise ValueError("Invalid exFAT extended boot sector signature")
    if data != fix_checksums(data):
        raise ValueError("Invalid exFAT boot-region checksum")
    return geometry


def fields(data):
    return (data[MARK], data[REGION + MARK.start:REGION + MARK.stop])


def with_fields(data, values):
    output = bytearray(data)
    output[MARK] = values[0]
    output[REGION + MARK.start:REGION + MARK.stop] = values[1]
    return fix_checksums(output)


def canonical(data):
    output = bytearray(data)
    for base in (0, REGION):
        for offset in CHECKSUM_EXCLUDED:
            output[base + offset] = 0
    return bytes(output)


def sector(data, index):
    offset = index * SECTOR
    return data[offset:offset + SECTOR]


def exact_write(handle, offset, contents):
    handle.seek(offset)
    if handle.write(contents) != len(contents):
        raise OSError(f"Short write at byte {offset}")
    handle.flush()


class BootRegionChanged(OSError):
    """A shared volume changed between the snapshot and a sector operation."""


def install_plan(current, target, handle, *, strict=False):
    if strict and (len(current) != SIZE or target != with_fields(current, (MAGIC, MAGIC))):
        raise ValueError("Shared access is limited to setting both Canon boot markers")
    changed = [index for index in WRITE_ORDER if sector(current, index) != sector(target, index)]
    if any(sector(current, i) != sector(target, i) and i not in changed for i in range(24)):
        raise ValueError("Planned edit extends beyond boot marker and checksums")
    # For explicitly confirmed shared access, compare even the mutable exFAT
    # flags before and after each sector. This narrows but cannot remove races.
    expected = bytearray(current) if strict else None
    for index in changed:
        if strict:
            handle.seek(0)
            if handle.read(SIZE) != expected:
                raise BootRegionChanged("Boot region changed before write")
        exact_write(handle, index * SECTOR, sector(target, index))
        if strict:
            expected[index * SECTOR:(index + 1) * SECTOR] = sector(target, index)
            handle.seek(0)
            if handle.read(SIZE) != expected:
                raise BootRegionChanged("Boot region changed during write")
    handle.seek(0)
    verified = handle.read(SIZE)
    matches = verified == target if strict else canonical(verified) == canonical(target)
    if not matches:
        raise OSError("Boot region readback differs. Keep the backup and run restore.")
    return changed, verified


def save_backup(path, boot, identity):
    record = {
        "schema": 1,
        "target": identity,
        "boot_regions_sha256": digest(boot),
        "boot_regions": base64.b64encode(boot).decode("ascii"),
    }
    with path.open("x", encoding="utf-8", newline="\n") as stream:
        json.dump(record, stream, indent=2, ensure_ascii=False)
        stream.write("\n")
        stream.flush()
        os.fsync(stream.fileno())


def load_backup(path, identity):
    record = json.loads(path.read_text(encoding="utf-8"))
    if record.get("schema") != 1 or record.get("target") != identity:
        raise ValueError("Backup belongs to a different card, partition or image")
    original = base64.b64decode(record["boot_regions"], validate=True)
    if digest(original) != record["boot_regions_sha256"]:
        raise ValueError("Backup hash mismatch")
    check_boot(original, identity)
    if any(MAGIC[:8] == value[:8] or MAGIC[8:] == value[8:] for value in fields(original)):
        raise ValueError("Backup already holds a Canon boot marker")
    return original


def restore_target(current, original, identity):
    # Allow an interrupted mark/restore. Each writable sector must equal the
    # original or intended marked sector, apart from mutable exFAT flags.
    if regions(current, identity) != regions(original, identity):
        raise ValueError("Card was reformatted or its boot geometry changed")
    original = canonical(original)
    marked = with_fields(original, (MAGIC, MAGIC))
    checked = canonical(current)
    for index in range(24):
        if sector(checked, index) not in (sector(original, index), sector(marked, index)):
            raise ValueError(f"Boot sector {index} no longer belongs to this backup")
    return with_fields(current, fields(original))


def backup_on_host(path, card_letter):
    resolved = path.resolve()
    if card_letter and resolved.drive.casefold() == (card_letter + ":").casefold():
        raise ValueError("Place the boot backup on the PC, outside the target card")
    if resolved.name in (".", ".."):
        raise ValueError("Expected a backup file")
    return resolved


@contextmanager
def open_image(path, write):
    path = path.resolve(strict=True)
    if not stat.S_ISREG(path.stat().st_mode):
        raise ValueError("The image must be a regular host file")
    with path.open("r+b" if write else "rb", buffering=0) as stream:
        attrs = os.fstat(stream.fileno())
        identity = {"mode": "image", "path": str(path), "file_bytes": attrs.st_size,
                    "device": attrs.st_dev, "inode": attrs.st_ino}

        class Image:
            seek = stream.seek
            read = stream.read
            write = stream.write

            @staticmethod
            def flush():
                os.fsync(stream.fileno())

        yield Image(), identity


def operation(args, handle, identity):
    handle.seek(0)
    current = handle.read(SIZE)
    if args.action == "restore":
        original = load_backup(args.backup, identity)
        target = restore_target(current, original, identity)
    else:
        geometry = check_boot(current, identity)
        if args.action == "inspect":
            return {"geometry": geometry, "bootdisk_fields": [f == MAGIC for f in fields(current)],
                    "sha256": digest(current)}
        if any(MAGIC[:8] == value[:8] or MAGIC[8:] == value[8:] for value in fields(current)):
            raise ValueError("This volume is already marked or partially marked. Use its original backup.")
        target = with_fields(current, (MAGIC, MAGIC))
        check_boot(target, identity)
        if args.run:
            save_backup(args.backup, current, identity)
    if not args.run:
        return {"offline": True, "planned_sectors": [i for i in WRITE_ORDER if sector(current, i) != sector(target, i)]}
    changed, verified = install_plan(current, target, handle)
    check_boot(verified, identity)
    return {"sectors_written": changed, "bootdisk_fields": [f == MAGIC for f in fields(verified)],
            "sha256": digest(verified), "backup": str(args.backup)}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("inspect", "mark", "restore"))
    location = parser.add_mutually_exclusive_group(required=True)
    location.add_argument("--drive", help="Windows exFAT card drive letter, e.g. H")
    location.add_argument("--image", type=Path, help="Local regular file containing a volume image")
    parser.add_argument("--run", action="store_true", help="Enable the requested live operation")
    parser.add_argument("--volume-id", help="Exact identity SHA256 printed by inspect --run")
    parser.add_argument("--backup", type=Path, help="Host backup JSON, required to mark or restore")
    args = parser.parse_args()

    if args.drive:
        args.drive = args.drive.rstrip(":").upper()
        if not re.fullmatch("[A-Z]", args.drive):
            parser.error("Expected a single Windows drive letter")
        if not args.run:
            print(json.dumps({"offline": True, "action": args.action, "drive": args.drive}))
            return
        if args.action != "inspect" and not args.volume_id:
            parser.error("Run inspect --run first and supply its --volume-id")
    if args.action != "inspect" and args.backup is None:
        parser.error("Specify a host --backup file")
    if args.backup:
        args.backup = backup_on_host(args.backup, args.drive)
        if args.image and args.backup == args.image.resolve():
            parser.error("The backup and volume image must be different files")

    try:
        write = args.run and args.action != "inspect"
        if args.image:
            medium = open_image(args.image, write)
        else:
            from windows_volume import open_volume
            medium = open_volume(args.drive, write, args.backup)
        with medium as (handle, identity):
            # Identity includes immutable filesystem geometry and serial, plus
            # the Windows partition identity or regular-file identity.
            handle.seek(0)
            geometry = regions(handle.read(SIZE), identity)
            identity["geometry"] = geometry
            volume_id = digest(json.dumps(identity, sort_keys=True).encode("utf-8"))
            if args.drive and write and args.volume_id != volume_id:
                raise ValueError("Windows target identity changed since inspect")
            report = operation(args, handle, identity)
        print(json.dumps({"action": args.action, "volume_id": volume_id, **report}))
    except (ValueError, TypeError, KeyError, OSError, binascii.Error) as exc:
        parser.exit(1, f"card_boot: {exc}\n")


if __name__ == "__main__":
    main()
