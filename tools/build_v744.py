"""Build the FW132 V7.4.4 release from source using the verified local input."""
import argparse
from pathlib import Path
import sys
import tempfile
import zipfile
if __package__:
    from . import build_v731 as stages, build_v743 as parent
    from .verify_v744 import verify
else:
    import build_v731 as stages, build_v743 as parent
    from verify_v744 import verify

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT))
from project.v744.link import MAIN,PEER,upgrade,pack,sha,save
from project.v741.link import verify_link
from project.release_slim import s1_checks
import json

def build(args):
    expected=json.loads((ROOT/'release/V7.4.4.json').read_bytes())
    archive=expected['package']
    assert expected['runtime']=='V7.4.4-Slim' and archive=='R52_V7_4_4_FW132.zip'
    out=args.out
    out.mkdir(parents=True)
    with tempfile.TemporaryDirectory(prefix='v744-',dir=out) as temp:
        work=Path(temp)
        module=stages.compile_pair(args,work)
        slim=work/'base'
        slim.mkdir()
        stages.package(module,slim,args.llvm)
        initial=work/'prior'
        initial.mkdir()
        parent.package(module,slim,initial,args.llvm)
        package=initial/parent.ARCHIVE
        with zipfile.ZipFile(package) as z:
            main,peer,changes=upgrade(z.read(MAIN),z.read(PEER),args.llvm,work,'Slim',s1_checks,verify_link)
        files=pack(package,out,main,peer,archive)
    verify(out/archive,contents_only=True)
    for name,blob in files.items():
        path=out/'card-root'/name
        path.parent.mkdir(parents=True,exist_ok=True)
        path.write_bytes(blob)
    digest=sha((out/archive).read_bytes())
    save(out/'manifest.json',dict(expected,package_sha256=digest,package_bytes=(out/archive).stat().st_size))
    save(out/'slim.json',dict(runtime=expected['runtime'],changes=changes,stamp=main[0x178030:0x178040].hex(),
                              files={MAIN:sha(main),PEER:sha(peer)}))
    (out/'SHA256SUMS.txt').write_bytes((digest+'  '+archive+'\n').encode('ascii'))
    print(expected['runtime'],out/archive,digest)

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--firmware',type=stages.path,help='FW132 directory, FIR or verified local cache')
    p.add_argument('--main-image',type=stages.path)
    p.add_argument('--diva-image',type=stages.path)
    for name in ('zig','llvm','out'):
        p.add_argument('--'+name,type=stages.path,required=True)
    a=p.parse_args()
    if not __debug__ or a.out.exists():
        p.error('Use a new output directory and enable assertions.')
    if a.main_image or a.diva_image:
        if a.firmware or not (a.main_image and a.diva_image):
            p.error('Use --firmware or both --main-image and --diva-image.')
    else:
        try:
            a.main_image=a.diva_image=stages.prepare(a.firmware)
        except (OSError,ValueError,EOFError) as e:
            p.error(str(e))
    build(a)
if __name__=='__main__':
    main()
