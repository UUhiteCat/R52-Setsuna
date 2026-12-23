"""Input selection for the local V7.3.1 build. Python standard library only."""
from pathlib import Path
import os
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "project/v70_source"))
import fw132

CACHE = ROOT / "local/firmware/fw132/v731-inputs.bin"


def _read_source(source):
    if source.is_dir():
        folder = source
        fir = folder / "R5213200.FIR"
        if fir.is_file():
            if __package__:
                from .fw132_fir import extract
            else:
                from fw132_fir import extract
            return fw132.make_cache(*extract(fir))
        if not (folder / "main.bin").is_file() and not (folder / "diva.bin").is_file():
            raise ValueError(f"目录中未找到 R5213200.FIR: {folder}")
    elif source.suffix.lower() == ".fir":
        if __package__:
            from .fw132_fir import extract
        else:
            from fw132_fir import extract
        return fw132.make_cache(*extract(source))
    elif not source.is_file():
        raise ValueError(f"找不到输入文件或目录 {source}")
    elif source.name.lower() in ("main.bin", "diva.bin"):
        folder = source.parent
    else:
        if source.stat().st_size != fw132.CACHE_SIZE:
            raise ValueError("请指定同目录的 main.bin 和 diva.bin 之一，或已生成的 v731-inputs.bin。")
        data = source.read_bytes()
        fw132.check_cache(data)
        return data

    files = [folder / "main.bin", folder / "diva.bin"]
    for path in files:
        if not path.is_file():
            raise ValueError(f"缺少 {path.name}，请将两个 FW 1.3.2 分段放在同一目录。")
    return fw132.make_cache(*(p.read_bytes() for p in files))


def prepare(source, cache=CACHE):
    """Verify the input before replacing any previous local cache."""
    if source is None:
        if cache.is_file():
            fw132.check_cache(cache.read_bytes())
            return cache
        if (cache.parent / "main.bin").is_file() or (cache.parent / "diva.bin").is_file():
            source = cache.parent
        elif sys.stdin.isatty():
            answer = input("请提供存放 R5213200.FIR 的目录路径\n> ")
            if answer.strip():
                source = Path(answer.strip().strip("\"'")).expanduser().resolve()
        if source is None:
            raise ValueError("首次构建请用 --firmware 指定存放 R5213200.FIR 的目录。")

    data = _read_source(source)
    cache.parent.mkdir(parents=True, exist_ok=True)
    if cache.is_file() and cache.read_bytes() == data:
        return cache
    with tempfile.TemporaryDirectory(dir=cache.parent) as tmp:
        part = Path(tmp) / cache.name
        part.write_bytes(data)
        os.replace(part, cache)
    return cache
