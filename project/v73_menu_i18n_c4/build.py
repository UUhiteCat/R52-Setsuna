"""V7.3-Lang-C4: PC-only data update of two C3 LUT option literals."""
from pathlib import Path
import argparse, hashlib, json

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
VERSION = 'V7.3-Lang-C4'
PARENT = 'V7.3-Lang-C3'
PIN = '63d46988d1f2b215723630223e9c7fac22969909f8cb3f32f79baffdf7152345'
PEER = 'b30884921cf538874ff7a2ba2d3308d4f43f1547ad56537c7fcc0af04540ecae'
BANK = 0x7b0000
OFF_LABEL = ('Off', '关闭')
# Normal list, then the fallback option for an uninitialized LUT library.
LABELS = (0x3d5ee8, 0x3deba7)

def load(p):
    return json.loads(p.read_bytes())

def save(p, value):
    p.write_text(json.dumps(value, ensure_ascii=False, indent=2)+'\n', encoding='utf8', newline='\n')

def sha(blob):
    return hashlib.sha256(blob).hexdigest()

def build(out, source):
    assert __debug__ and not out.exists(), 'Use a fresh output directory'
    meta = load(source/'build.json')
    image = bytearray((source/'AUTOEXEC.BIN').read_bytes())
    peer = (source/'S1_AUTOEXEC.BIN').read_bytes()
    assert sha(image) == meta['files']['AUTOEXEC.BIN'] == PIN
    assert sha(peer) == meta['files']['S1_AUTOEXEC.BIN'] == PEER
    old = b'Off (Canon)\0'
    replacement = OFF_LABEL[0].encode().ljust(len(old), b'\0')
    assert image.count(old) == len(LABELS)
    edits = []
    for address in LABELS:
        pos = address - int(meta['reserved_ram'][0],16) + 0x148000
        assert image[pos:pos+len(old)] == old
        image[pos:pos+len(old)] = replacement
        edits.append(dict(address=hex(address),offset=hex(pos),reserved_bytes=len(old)))
    assert old not in image
    stamp = int(meta['volume']['stamp_offset'],16)
    assert image[stamp:stamp+16].hex() == meta['volume']['stamp']
    image[stamp:stamp+16] = bytes(16)
    key = hashlib.sha256(VERSION.encode()+image+peer).digest()[:16]
    image[stamp:stamp+16] = key
    meta['volume']['stamp'] = key.hex()
    meta.update(version=VERSION,base_version=PARENT,parent_main_sha256=PIN,
                lut_off=dict(english=OFF_LABEL[0],simplified=OFF_LABEL[1],edits=edits))
    meta['files']['AUTOEXEC.BIN'] = sha(image)
    out.mkdir(parents=True)
    (out/'AUTOEXEC.BIN').write_bytes(image)
    (out/'S1_AUTOEXEC.BIN').write_bytes(peer)
    for name in ('R52SW0.CFG','R52SW1.CFG'):
        data=(source/name).read_bytes()
        assert sha(data)==meta['files'][name]
        (out/name).write_bytes(data)
    save(out/'build.json',meta)
    print(VERSION,meta['files']['AUTOEXEC.BIN'],edits)

if __name__ == '__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--out',type=Path,required=True)
    p.add_argument('--base', type=Path, required=True)
    a=p.parse_args()
    build(a.out.resolve(),a.base.resolve())
