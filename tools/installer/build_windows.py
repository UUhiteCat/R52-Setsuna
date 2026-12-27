"""Make a portable x64 WPF application with a private CPython 3.12 runtime."""
import argparse
import hashlib
import json
import os
from pathlib import Path
import struct
import subprocess
import sys
import tempfile
import zipfile

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
NAME = "CrazyLantern-R52-V7.4.3-Win64.exe"
BACKEND = (
    "tools/resolve_crm.py",
    "tools/installer/engine.py", "tools/installer/device_version.py",
    "tools/installer/card.py", "tools/installer/card_files.py", "tools/installer/card_diagnostics.py",
    "tools/card_boot.py", "tools/windows_volume.py", "tools/camera/bootdisk.py",
    "tools/camera/boot_flow.py", "tools/camera/boot_native.py",
    "tools/camera/usb/r5m2_service_check.py", "tools/camera/usb/wpd_probe.py",
    "tools/camera/usb/wpd_factory.py", "release/V7.4.3.json",
)


def prepare_runtime(py, runtime):
    prefix = Path(sys.base_prefix)
    lib = prefix / 'Lib'
    skip = set('site-packages idlelib tkinter turtledemo antigravity ensurepip test tests __pycache__ '
               'venv unittest lib2to3 pydoc_data http html wsgiref multiprocessing asyncio sqlite3 '
               'dbm xml xmlrpc curses msilib distutils'.split())
    module_zip = runtime.parent / "python312.zip"
    with zipfile.ZipFile(module_zip, 'w', zipfile.ZIP_DEFLATED) as z:
        for f in sorted(lib.rglob('*.py')):
            rel = f.relative_to(lib)
            if not skip.intersection(rel.parts):
                z.write(f, rel.as_posix())
    py.write(module_zip, module_zip.name)
    py.writestr('python312._pth', 'python312.zip\n.\n')
    for name in ('python.exe', 'python312.dll', 'vcruntime140.dll', 'vcruntime140_1.dll', 'LICENSE.txt'):
        py.write(prefix / name, name)
    for name in ('_ctypes.pyd','libffi-8.dll','select.pyd','unicodedata.pyd','_uuid.pyd',
                 '_bz2.pyd','_lzma.pyd','_socket.pyd','_decimal.pyd','_queue.pyd','_overlapped.pyd',
                 '_elementtree.pyd','pyexpat.pyd'):
        py.write(prefix / 'DLLs' / name, name)


def prepare_calibration(archive, licenses):
    from importlib import metadata
    notes = [(Path(sys.base_prefix)/'LICENSE.txt').read_text('utf8')]
    with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
        for name,version in [('numpy','2.5.3'),('rawpy','0.28.0')]:
            pkg=metadata.distribution(name)
            if pkg.version!=version:
                raise ValueError(f'Install {name}=={version} to package RAW decoding')
            if name=='numpy':
                # LibRaw imports the VC++ runtime by its original name. NumPy
                # also needs its wheel-specific alias; retain both on clean PCs.
                vc,=[p for p in pkg.files if p.match('numpy.libs/msvcp140-*.dll')]
                z.write(pkg.locate_file(vc),'rawpy/msvcp140.dll')
            for part in pkg.files:
                if part.parts[0] not in (name,name+'.libs',name+'-'+version+'.dist-info'):
                    continue
                if set(part.parts) & {'tests','__pycache__','test','examples'}:
                    continue
                path=Path(pkg.locate_file(part))
                if 'licenses' in part.parts or 'LICENSE' in part.name:
                    notes.append(str(part)+'\n'+path.read_text('utf8',errors='replace'))
                if part.suffix in ('.py','.pyd','.dll') or 'licenses' in part.parts:
                    z.write(path,part.as_posix())
        for name in ('DGOBLK.CFG','DGOLOW.CFG','DGOAPS.CFG'):
            relative='project/cfg_layout/defaults/'+name
            z.write(ROOT/relative,relative)
        for name in ('calibrate','complete','dark_profile','adaptive','optical_profile','low_profile'):
            z.write(ROOT/'tools/dgo'/(name+'.py'),'tools/dgo/'+name+'.py')
    notes.append('LibRaw 0.22.2 · https://www.libraw.org/ · LGPL 2.1 or CDDL 1.0')
    licenses.write_text('\n\n'.join(notes),encoding='utf8')


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument('--package', type=Path, required=True, help="V7.4.3 complete release ZIP")
    p.add_argument('--out', type=Path, required=True, help="PC output directory")
    args = p.parse_args()
    if os.name != 'nt' or sys.version_info[:2] != (3, 12) or struct.calcsize('P') != 8:
        raise SystemExit("Run with an x64 Windows Python 3.12 installation")
    from card_files import verify_package
    from make_chime import selection_chime
    verify_package(args.package, ROOT/'release/V7.4.3.json')
    args.out.mkdir(parents=True, exist_ok=True)
    exe = args.out.resolve() / NAME
    net = Path(os.environ["SystemRoot"])/'Microsoft.NET/Framework64/v4.0.30319'
    refs = ('System.dll','System.Core.dll','System.Xaml.dll','System.Web.Extensions.dll',
            'System.IO.Compression.dll','System.Drawing.dll','System.Windows.Forms.dll',
            'WPF/WindowsBase.dll','WPF/PresentationCore.dll','WPF/PresentationFramework.dll')
    with tempfile.TemporaryDirectory() as tmp:
        runtime = Path(tmp) / "runtime.zip"
        calibration=Path(tmp)/'calibration.zip'
        licenses=Path(tmp)/'licenses.txt'
        prepare_calibration(calibration,licenses)
        cue = Path(tmp) / "selection.wav"
        cue.write_bytes(selection_chime())
        with zipfile.ZipFile(runtime, 'w', zipfile.ZIP_DEFLATED, compresslevel=7) as z:
            prepare_runtime(z, runtime)
            for filename in BACKEND:
                z.write(ROOT/filename, filename)
            z.write(args.package, 'release/R52_V7_4_3_FW132.zip')
        command = [str(net/'csc.exe'),'/nologo','/target:winexe','/platform:x64','/optimize+',
                   '/codepage:65001','/utf8output','/out:'+str(exe),
                   '/win32manifest:app.manifest','/win32icon:lantern.ico',
                   '/resource:Main.xaml,layout', '/resource:English.json,english',
                   '/resource:../../docs/dgo/DGO-64-Checklist.png,plan_zh',
                   '/resource:../../docs/dgo/DGO-64-Checklist-en.png,plan_en',
                   '/resource:assets/portrait.png,portrait', '/resource:assets/T0000.png,winter',
                   '/resource:'+str(cue)+',selection',
                   '/resource:assets/Answer-Chamber-v2.mp3,answer','/resource:'+str(runtime)+',runtime',
                   '/resource:'+str(calibration)+',calibration','/resource:'+str(licenses)+',license',
                   *['/reference:'+str(net/r) for r in refs], 'App.cs', 'Host.cs', 'About.cs', 'Language.cs', 'Snowfall.cs','Calibration.cs','Resolve.cs']
        subprocess.run(command, check=True, cwd=HERE)
    digest = hashlib.sha256(exe.read_bytes()).hexdigest()
    (exe.parent/'SHA256SUMS.txt').write_text(f'{digest}  {NAME}\n',encoding='ascii',newline='\n')
    print(json.dumps({'file':str(exe),'bytes':exe.stat().st_size,'sha256':digest}))


if __name__ == '__main__':
    main()
