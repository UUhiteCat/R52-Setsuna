"""Build V7.3.1 from source and local FW 1.3.2 segments or a verified cache. PC only."""
from pathlib import Path
import argparse
import hashlib
import importlib.util
import json
import os
import shutil
import subprocess
import sys
import tempfile
import zipfile

if __package__:
    from .fw132_cache import prepare
else:
    from fw132_cache import prepare

ROOT = Path(__file__).resolve().parents[1]
PROJECT = ROOT / 'project'
VERSION = 'V7.3.1'
ARCHIVE = 'R52_V7_3_1_FW132.zip'
PAIR = {
    'AUTOEXEC.BIN': '868d212674d6ff514462e953c470322b025b161a02f40a26976a4dab89473469',
    'S1_AUTOEXEC.BIN': 'b30884921cf538874ff7a2ba2d3308d4f43f1547ad56537c7fcc0af04540ecae',
}
STEPS = [f'v72_dgo_rc2_{i}' for i in range(15,21)] + ['v73_menu_i18n_c3', 'v73_menu_i18n_c4']


def digest(blob):
    return hashlib.sha256(blob).hexdigest()


def compile_pair(args, work):
    def run(script, *options):
        subprocess.run([sys.executable, '-B', '-X', 'utf8', script, *options], check=True,
                       cwd=ROOT, env=dict(os.environ, PYTHONDONTWRITEBYTECODE='1'))
    base = work / 'v70'
    run(ROOT/'tools/build_v70.py', '--main-image', args.main_image, '--diva-image', args.diva_image,
        '--zig', args.zig, '--llvm', args.llvm, '--out', base)
    for module in STEPS:
        dest = work / module
        options = ['--base', base, '--out', dest]
        if module != 'v73_menu_i18n_c4':
            options.extend(['--llvm', args.llvm])
        if module not in ('v72_dgo_rc2_16', 'v72_dgo_rc2_17', 'v73_menu_i18n_c4'):
            options.extend(['--main-image', args.main_image])
        if module == 'v72_dgo_rc2_15':
            options.extend(['--zig', args.zig])
        run(PROJECT/module/'build.py', *options)
        base = dest
    for name, pin in PAIR.items():
        if digest((base/name).read_bytes()) != pin:
            raise ValueError(f'Output differs from the tested V7.3-Lang-C4 pair: {name}')
    return base


def package(module, out, llvm):
    stage=PROJECT/'cfg_layout'
    def load_step(name):
        spec=importlib.util.spec_from_file_location('cfg2_'+name,stage/(name+'.py'))
        step=importlib.util.module_from_spec(spec)
        spec.loader.exec_module(step)
        return step
    cfg=module.parent/'cfg2'
    load_step('build').build(module,cfg,llvm)
    # CFG2 is the pinned intermediate. Only ship the final slim card tree.
    parent=module.parent/'dev-kit'
    parent.mkdir()
    load_step('package').package(cfg,parent)
    stage=PROJECT/'release_slim'
    final=module.parent/'slim-kit'
    load_step('package').package(parent,cfg,final,llvm)
    for name in ('manifest.json','SHA256SUMS.txt','slim.json',ARCHIVE):
        shutil.copyfile(final/name,out/name)
    shutil.copytree(final/'card-root',out/'card-root')
    expected=json.loads((ROOT/'release/V7.3.1.json').read_bytes())
    result=json.loads((out/'manifest.json').read_bytes())
    if any(expected[k]!=result[k] for k in ('version','runtime','firmware','files','empty_directories',
                                           'dgo_defaults','dgo_initially_enabled')):
        raise ValueError('CFG2 Slim4 card contents differ from the release')

def path(x):
    return Path(x).expanduser().resolve()


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--firmware', type=path,
                        help='directory containing R5213200.FIR, a verified segment input, or a local cache')
    parser.add_argument('--main-image', type=path, help='Legacy full Main segment, requires --diva-image')
    parser.add_argument('--diva-image', type=path, help='Legacy full Diva segment, requires --main-image')
    for name in ('zig', 'llvm', 'out'):
        parser.add_argument('--' + name, required=True, type=path)
    args = parser.parse_args()
    if not __debug__ or args.out.exists():
        parser.error('Run with assertions enabled. Choose a new output directory.')
    if args.main_image or args.diva_image:
        if args.firmware or not (args.main_image and args.diva_image):
            parser.error('Use either --firmware or both --main-image and --diva-image.')
    else:
        try:
            args.main_image = args.diva_image = prepare(args.firmware)
        except (OSError, ValueError, EOFError) as exc:
            parser.error(str(exc))
        print('Verified local V7.3.1 cache', args.main_image, flush=True)
    args.out.mkdir(parents=True)
    # Incomplete runtime intermediates must never land in the card image.
    with tempfile.TemporaryDirectory(prefix='v731-', dir=args.out) as tmp:
        module = compile_pair(args, Path(tmp))
        package(module, args.out, args.llvm)
