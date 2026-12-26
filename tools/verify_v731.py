"""Check the V7.3.1 complete card archive offline, without extracting files."""
import argparse
import hashlib
import json
from pathlib import Path
import runpy
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def verify_startup(main, peer, runtime='V7.3.1-FINE-Icons-C3-Slim'):
    """Check the final linked image, including the stage before plugin startup."""
    s1 = runpy.run_path(str(ROOT/'project/release_slim/s1_checks.py'))
    s1['verify'](peer)
    fine = runpy.run_path(str(ROOT/'project/v69_live_fine/build.py'))
    page = fine['page_hash'](main[0x2c000:0x2d000])
    if main[0xab828:0xab830] != page*2:
        raise ValueError('Outdated FINE colour page identity')
    checks = fine['sampler_checksums'](main)
    for pos, value in zip((0xb20d0, 0xb20e0), checks):
        if main[pos:pos+8] != fine['checksum_words'](value):
            raise ValueError(f'Outdated HQ payload checksum at {pos:#x}')
    if main[0xc0000:0x100000] != main[0x100000:0x140000]:
        raise ValueError('Binned banks diverged')
    value = int.from_bytes(fine['page_hash'](main[0xc0000:0x100000]),'little')
    for offset, expected in [(0xa8c1c,0x5280000b | ((value&65535)<<5)),
                             (0xa8c20,0x72a0000b | ((value>>16)<<5))]:
        if int.from_bytes(main[offset:offset+4],'little') != expected:
            raise ValueError('Outdated Binned payload checksum')
    if b'PL10 ' in main or b'Y4G ' in main:
        raise ValueError('Developer event logging in release image')
    stamp = 0x178030
    image = main[:stamp] + bytes(16) + main[stamp+16:]
    if main[stamp:stamp+16] != hashlib.sha256(runtime.encode('ascii') + image + peer).digest()[:16]:
        raise ValueError('Incorrect Slim volume stamp')


def verify(path, contents_only=False):
    meta = json.loads((ROOT/'release/V7.3.1.json').read_bytes())
    if meta['runtime'] != 'V7.3.1-FINE-Icons-C3-Slim':
        raise ValueError('Expected C3 Slim release manifest')
    files, dirs = meta['files'], meta['empty_directories']
    with zipfile.ZipFile(path) as z:
        names = sorted(z.namelist())
        if names != sorted([*files, *dirs]):
            raise ValueError('Unexpected archive entries or duplicate names')
        if not contents_only and hashlib.sha256(path.read_bytes()).hexdigest() != meta['package_sha256']:
            raise ValueError('Archive SHA-256 differs from the release')
        for n in dirs:
            if not z.getinfo(n).is_dir() or z.getinfo(n).file_size:
                raise ValueError(n)
        for n,pin in files.items():
            if hashlib.sha256(z.read(n)).hexdigest() != pin:
                raise ValueError(n)
        verify_startup(z.read('AUTOEXEC.BIN'), z.read('S1_AUTOEXEC.BIN'))
    print('PASS', path.name, len(files), 'files', 'contents only' if contents_only else 'archive and contents')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('archive',type=Path)
    parser.add_argument('--contents-only',action='store_true',help='Allow different ZIP compression with identical files')
    args=parser.parse_args()
    verify(args.archive,args.contents_only)
