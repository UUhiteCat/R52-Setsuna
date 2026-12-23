"""Render lantern.ico from the Crystal drawing in Main.xaml (Windows, WPF). No device or disk I/O beyond the files named.

python -B tools/installer/make_icon.py
"""
import argparse
import os
from pathlib import Path
import struct
import subprocess
import tempfile

HERE = Path(__file__).resolve().parent
SIZES = (16, 20, 24, 32, 40, 48, 64, 96, 128, 256)
PS = r"""
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationCore,WindowsBase,PresentationFramework
$markup = Get-Content -Raw -Encoding UTF8 -LiteralPath $env:CRYSTAL_XAML
$window = [Windows.Markup.XamlReader]::Parse($markup)
$crystal = $window.Resources['Crystal']
$tile = $window.Resources['BrandTile']
foreach ($size in $env:CRYSTAL_SIZES.Split(',')) {
    $s = [double]$size
    $visual = [Windows.Media.DrawingVisual]::new()
    $dc = $visual.RenderOpen()
    $inset = [Math]::Max(0.5, $s * 0.04)
    $radius = $s * 0.22
    $dc.DrawRoundedRectangle($tile, $null, [Windows.Rect]::new($inset, $inset, $s - 2*$inset, $s - 2*$inset), $radius, $radius)
    $art = if ($s -le 24) { $s * 0.88 } else { $s * 0.80 }
    $dc.DrawImage($crystal, [Windows.Rect]::new(($s - $art)/2, ($s - $art)/2, $art, $art))
    $dc.Close()
    $bmp = [Windows.Media.Imaging.RenderTargetBitmap]::new([int]$s, [int]$s, 96, 96, [Windows.Media.PixelFormats]::Pbgra32)
    $bmp.Render($visual)
    $enc = [Windows.Media.Imaging.PngBitmapEncoder]::new()
    $enc.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bmp))
    $fs = [IO.File]::Create((Join-Path $env:CRYSTAL_OUT "$size.png")); $enc.Save($fs); $fs.Close()
}
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--xaml', type=Path, default=HERE / 'Main.xaml')
    parser.add_argument('--out', type=Path, default=HERE / 'lantern.ico')
    args = parser.parse_args()
    with tempfile.TemporaryDirectory() as tmp:
        env = dict(os.environ, CRYSTAL_XAML=str(args.xaml.resolve(strict=True)), CRYSTAL_OUT=tmp,
                   CRYSTAL_SIZES=','.join(map(str, SIZES)))
        powershell = Path(os.environ['SystemRoot']) / 'System32/WindowsPowerShell/v1.0/powershell.exe'
        subprocess.run([str(powershell), '-NoProfile', '-NonInteractive', '-STA', '-Command', PS], env=env, check=True)
        images = [(size, (Path(tmp) / f'{size}.png').read_bytes()) for size in SIZES]
    header = struct.pack('<HHH', 0, 1, len(images))
    offset = 6 + 16 * len(images)
    entries, blobs = b'', b''
    for size, png in images:
        dim = 0 if size >= 256 else size
        entries += struct.pack('<BBBBHHII', dim, dim, 0, 0, 1, 32, len(png), offset + len(blobs))
        blobs += png
    args.out.write_bytes(header + entries + blobs)
    print(f'{args.out}  {len(images)} sizes  {args.out.stat().st_size} bytes')


if __name__ == '__main__':
    main()
