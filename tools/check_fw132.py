"""Offline cache regression. Pass the two-segment directory to include real inputs."""
from pathlib import Path
import argparse
import tempfile
from unittest.mock import patch

from fw132_cache import prepare, fw132


def rejected(func, *args):
    try:
        func(*args)
    except ValueError:
        return
    raise AssertionError(f"{func.__name__} accepted invalid input")


def check(tmp, source, fir):
    path = tmp / "local" / "v731-inputs.bin"
    main, diva = tmp / "main.bin", tmp / "diva.bin"
    bad_fir = tmp / "R5213200.FIR"
    bad_fir.write_bytes(b"wrong version")
    rejected(prepare, bad_fir, path)
    main.write_bytes(b"wrong version")
    rejected(prepare, main, path)
    diva.write_bytes(b"wrong segment")
    rejected(prepare, tmp, path)
    assert not path.exists()
    rejected(fw132.verified, bytes(fw132.CACHE_SIZE))
    print("PASS missing, wrong version and invalid cached inputs")
    if fir:
        fir_cache = prepare(fir.resolve(), path)
        assert fir_cache == path and len(fir_cache.read_bytes()) == fw132.CACHE_SIZE
        from_fir = fir_cache.read_bytes()
        assert prepare(fir.resolve().parent, path).read_bytes() == from_fir
        print("PASS original FW132 FIR and its directory produced the same verified local cache")
    if not source:
        return

    source = source.resolve()
    with patch("sys.stdin.isatty", return_value=True), patch("builtins.input", return_value=str(source)):
        assert prepare(None, path) == path
    good = path.read_bytes()
    assert len(good) == fw132.CACHE_SIZE
    full = {k: (source / (name + ".bin")).read_bytes() for k, name in fw132.NAMES.items()}
    views = {k: fw132.verified(good, k) for k in full}
    for k, start, size, _ in fw132.ranges():
        assert views[k][start:start+size] == full[k][start:start+size]
    rejected(fw132.verified, views[fw132.MAIN], fw132.DIVA)
    rejected(fw132.make_cache, full[fw132.DIVA], full[fw132.MAIN])
    rejected(fw132.make_cache, full[fw132.MAIN], b"wrong diva")
    rejected(views[fw132.MAIN].__getitem__, slice(0, fw132.SIZES[fw132.MAIN]))
    rejected(prepare, tmp, path)
    assert path.read_bytes() == good
    assert prepare(None, path) == path
    for name in ("main.bin", "diva.bin"):
        assert prepare(source / name, path) == path
    path.write_bytes(good[:-1] + bytes([good[-1] ^ 1]))
    rejected(prepare, None, path)
    assert prepare(source, path).read_bytes() == good
    assert prepare(path, tmp / "other.bin").read_bytes() == good
    print("PASS prompt, both filenames, directory, range fidelity, gaps, mismatched pairs, corruption and repair")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--firmware", type=Path, help="directory containing main.bin and diva.bin")
    parser.add_argument("--fir", type=Path, help="official R5213200.FIR")
    args = parser.parse_args()
    if not __debug__:
        parser.error("Use Python with assertions enabled")
    with tempfile.TemporaryDirectory() as tmp:
        check(Path(tmp), args.firmware, args.fir)
