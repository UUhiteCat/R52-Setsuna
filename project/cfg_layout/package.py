"""Construct a CFG2 card tree in a fresh PC output directory."""
import argparse
import hashlib
import importlib.util
import json
from pathlib import Path
import shutil
import zipfile

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
ARCHIVE='R52_V7_3_1_FW132.zip'
PAIR={'AUTOEXEC.BIN':'8dab53af75f97865f965fe8313ee4690cf3f417a658210494ed1c2e6b637402f',
      'S1_AUTOEXEC.BIN':'b30884921cf538874ff7a2ba2d3308d4f43f1547ad56537c7fcc0af04540ecae'}
DEFAULTS=('DGO28.TBL','DGOBLK.CFG','DGOLOW.CFG','DGOAPS.CFG','DGORAW.CFG')


def sha(b):
    return hashlib.sha256(b).hexdigest()


def package(module,out):
    spec=importlib.util.spec_from_file_location('assets',ROOT/'project/v71_photo_lut/assets.py')
    assets=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(assets)
    card=out/'card-root'
    cfg=card/'CFG'
    assets.build(cfg)
    (cfg/'SOUND').mkdir()
    (cfg/'DGO_CFG').mkdir()
    for name in PAIR:
        shutil.copyfile(module/name,card/name)
    for name in ('R52SW0.CFG','R52SW1.CFG'):
        shutil.copyfile(module/name,cfg/name)
    for name in DEFAULTS:
        shutil.copyfile(HERE/'defaults'/name,cfg/'DGO_CFG'/name)
    files={p.relative_to(card).as_posix():sha(p.read_bytes()) for p in sorted(card.rglob('*')) if p.is_file()}
    if (any(files[k]!=v for k,v in PAIR.items()) or len(files)!=32 or
            {p.name for p in card.iterdir()}!=set(PAIR)|{'CFG'} or
            len(list((cfg/'PHOTO_LUT/Library').glob('*.cube')))!=16):
        raise ValueError('Invalid CFG2 tree or unexpected runtime')
    archive=out/ARCHIVE
    with zipfile.ZipFile(archive,'x') as z:
        for name in ['CFG/SOUND/',*files]:
            info=zipfile.ZipInfo(name,(2026,12,19,0,0,0))
            info.external_attr=(0o40755<<16|0x10) if info.is_dir() else (0o100644<<16)
            z.writestr(info,b'' if info.is_dir() else (card/name).read_bytes(),
                       compress_type=zipfile.ZIP_DEFLATED,compresslevel=9)
    with zipfile.ZipFile(archive) as z:
        if z.testzip() or any(sha(z.read(k))!=v for k,v in files.items()):
            raise ValueError('Card ZIP differs from its manifest')
    digest=sha(archive.read_bytes())
    report=dict(version='V7.3.1',firmware='1.3.2',runtime='V7.3.1-CFG2',package=ARCHIVE,
                package_sha256=digest,package_bytes=archive.stat().st_size,files=files,
                empty_directories=['CFG/SOUND/'],dgo_defaults=['CFG/DGO_CFG/'+n for n in DEFAULTS],
                dgo_initially_enabled=False,hardware_scope='CFG2. DGO output confirmed across 28 ISO settings on EOS R5 Mark II FW 1.3.2 with electronic first curtain and L drive.')
    (out/'manifest.json').write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n',encoding='utf8',newline='\n')
    (out/'SHA256SUMS.txt').write_text(digest+'  '+ARCHIVE+'\n',encoding='ascii',newline='\n')
    expected=HERE/'manifest.json'
    if expected.exists() and json.loads(expected.read_bytes())['files']!=files:
        raise ValueError('Payload differs from the CFG2 reference')
    print(archive,len(files),archive.stat().st_size,digest)


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--module',type=Path,required=True)
    p.add_argument('--out',type=Path,required=True)
    args=p.parse_args()
    args.out.mkdir(parents=True,exist_ok=False)
    package(args.module,args.out)
