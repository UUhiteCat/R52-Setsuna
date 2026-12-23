"""CFG2 final link for the pinned V7.3.1 C4 plugin. PC only, never opens a device."""
from pathlib import Path
import argparse, hashlib, importlib.util, json, struct, subprocess, tempfile
from elftools.elf.elffile import ELFFile

HERE = Path(__file__).resolve().parent
VERSION = 'V7.3.1-CFG2'
BASE = '868d212674d6ff514462e953c470322b025b161a02f40a26976a4dab89473469'
PEER = 'b30884921cf538874ff7a2ba2d3308d4f43f1547ad56537c7fcc0af04540ecae'
# Each entry is either an ADR, or a dedicated ADRP/ADD pair. C4 is kept byte
# for byte as the build input. These are addresses in the plugin's private RAM.
REFS = {
    0x78479c:[0x78157c,0x781864], 0x7847aa:[0x781584,0x781844],
    0x4287f7:[0x4269e0,0x426cbc], 0x428804:[0x4269e8,0x426c9c],
    0x3bf5ec:[0x3bc9f0], 0x3bf603:[0x3c1d9c], 0x3bf61b:[0x3bae18,0x3bb5c8],
    0x3bf633:[0x3c1834], 0x3bf64b:[0x3ce554],
    0x3d5dea:[0x3d1834,0x3d1950], 0x3d5e10:[0x3d11b0],
    0x3d5e2a:[0x3d125c,0x3d12b8,0x3d1b10], 0x3d5e41:[0x3d1234,0x3d1b20],
    0x3d5eb3:[0x3d1ee0,0x3d25fc], 0x3d5ec9:[0x3d0af4,0x3d0c8c,0x3d1d88,0x3d1efc],
    0x3deb3f:[0x3de268,0x3de2a8,0x3de414], 0x3deb55:[0x3de23c,0x3de3f4],
}
BANKS=((0x3af790,0x50000,0x148000),(0x7b0000,0x8000,0x140000),
       (0x780000,0x5000,0x88000),(0x426000,0x10000,0x11000))

def off(a):
    for start,size,file in BANKS:
        if start<=a<start+size:
            return file+a-start
    raise ValueError(hex(a))

def sha(data):
    return hashlib.sha256(data).hexdigest()

def word(image, a):
    return struct.unpack_from('<I', image, off(a))[0]

def put(image,a,v):
    struct.pack_into('<I',image,off(a),v)

def location(image, site):
    op=word(image,site)
    assert op & 0x1f000000 == 0x10000000
    delta=((op>>29)&3) | ((op>>5)&0x7ffff)<<2
    if delta & 0x100000:
        delta-=0x200000
    if op>>31:
        add=word(image,site+4)
        reg=op&31
        assert add & 0xffc003ff == 0x91000000 | (reg<<5) | reg
        return (site&~4095)+(delta<<12)+((add>>10)&4095)
    return site+delta

def retarget(image,site,old,new):
    assert location(image,site)==old,hex(site)
    op=word(image,site)
    delta=new-site
    if op>>31:
        delta=(new>>12)-(site>>12)
        put(image,site+4,(word(image,site+4)&~0x3ffc00)|((new&4095)<<10))
    assert -(1<<20)<=delta<1<<20
    put(image,site,(op&0x9f00001f)|((delta&3)<<29)|(((delta>>2)&0x7ffff)<<5))
    assert location(image,site)==new

def audio(image,meta,llvm,out):
    # Recompile the original sound loader so the stack buffers, fixed path AND
    # directory scan all use the new prefix length.
    src=(HERE.parent/'v72_dgo_rc2_20/sound.c').read_text('utf8')
    assert src.count('?:/SOUND/')==3
    (out/'sound.c').write_text(src.replace('?:/SOUND/','?:/CFG/SOUND/'),encoding='utf8')
    def cmd(name,*args):
        subprocess.run([llvm/(name+'.exe'),*args],cwd=out,check=True)
    cmd('clang','--target=aarch64-none-elf','-Oz','-ffixed-x18','-mgeneral-regs-only','-mno-outline-atomics',
        '-ffreestanding','-fno-builtin','-fno-stack-protector','-fno-unwind-tables','-fno-pie',
        '-Wall','-Wextra','-Werror','-fstack-usage','-c','sound.c','-o','sound.o')
    cmd('ld.lld','--no-undefined','--entry=sound_tick','-T',HERE/'sound.ld','sound.o','-o','sound.elf')
    with (out/'sound.elf').open('rb') as f:
        e=ELFFile(f)
        assert e.header['e_entry']==int(meta['symbols']['sound_tick'],16)
        total=0
        for name,limit in (('.sound',0x3b0000),('.sound_open',0x3dce00)):
            sec=e.get_section_by_name(name)
            prev=next(s for s in meta['sections'] if s['name']==name)
            a=int(prev['address'],16)
            assert a==sec['sh_addr'] and a+sec.data_size<=limit
            assert not any(image[off(a)+prev['bytes']:off(limit)])
            image[off(a):off(limit)]=sec.data().ljust(limit-a,b'\0')
            total+=sec.data_size
            prev['bytes']=sec.data_size
        meta['sound'].update(path='CFG/SOUND/SHUTTER.WAV',code_bytes=total)

def path_for(old):
    name=old[3:]
    if name in ('AUTOEXEC.BIN','S1_AUTOEXEC.BIN'):
        return old
    if name.startswith('PHOTO_LUT/DGO'):
        name='DGO_CFG/'+name.split('/')[-1]
    return 'A:/CFG/'+name

def finalize_hq(image,original):
    # The HQ settings paths are in the bank verified before any plugin copy.
    # Use the existing HQ linker on the final bank, before hashing the volume ID.
    spec=importlib.util.spec_from_file_location('fine_build',HERE.parent/'v69_live_fine/build.py')
    fine=importlib.util.module_from_spec(spec)
    spec.loader.exec_module(fine)
    values=fine.sampler_checksums(image)
    slots=(0xb20d0,0xb20e0)
    for at,old,new in zip(slots,fine.sampler_checksums(original),values):
        if image[at:at+8]!=fine.checksum_words(old):
            raise ValueError('Unexpected HQ loader field at '+hex(at))
        image[at:at+8]=fine.checksum_words(new)
    return dict(range_start='0x2000',end_exclusive='0x48000',
                fields=list(map(hex,slots)),values=list(map(hex,values)))

def build(source,out,llvm):
    assert __debug__ and not out.exists()
    original=(source/'AUTOEXEC.BIN').read_bytes()
    image=bytearray(original)
    peer=(source/'S1_AUTOEXEC.BIN').read_bytes()
    meta=json.loads((source/'build.json').read_bytes())
    assert sha(image)==BASE and sha(peer)==PEER
    out.mkdir(parents=True)
    audio(image,meta,llvm,out)
    starts=[0x3dce00,0x7b7200]
    limits=[0x3dd000,0x7b7e00]
    cursor=starts.copy()
    paths={}
    used=set()
    for pos,(key,old) in enumerate(meta['volume']['paths'].items()):
        addr=int(key,16)
        ptr=0x3df2a8+pos*4
        assert word(image,ptr)==addr
        assert image[off(addr):].split(b'\0',1)[0]==old.encode()
        new=path_for(old)
        if new!=old:
            index=int(addr>=0x780000)
            target=cursor[index]
            data=new.encode()+b'\0'
            cursor[index]+=len(data)
            assert cursor[index]<=limits[index] and not any(image[off(target):off(target)+len(data)])
            image[off(target):off(target)+len(data)]=data
            for site in REFS[addr]:
                retarget(image,site,addr,target)
            # Only erase the drive prefix. The C compiler folds .BIN suffixes.
            image[off(addr):off(addr)+3]=bytes(3)
            put(image,ptr,target)
            used.add(addr)
            addr=target
        paths[hex(addr)]=new
    assert used==set(REFS) and len(paths)==20
    # Cache scan can open the same file twice, with a 32-byte header read
    # between opens. Keep the full 63-character filename. Use a free slot in
    # the existing scan stack frame after DirEntry, below validation scratch.
    for site,reg in [(0x3d0b24,8),(0x3d0c94,11),(0x3d0cd8,0),(0x3d0e7c,0)]:
        assert word(image,site)==0x910003e0+(0x64<<10)+reg
        put(image,site,0x910003e0+(0x180<<10)+reg)
    assert 0xb8+136<=0x180 and 0x180+23+64<=0xa8c
    for site,op in ((0x3d0b30,0x91000108),(0x3d0ca4,0xf100011f)):
        assert word(image,site)==op+(19<<10)
        put(image,site,op+(23<<10))
    for name,a,end in zip(('.cfg_paths','.cfg_settings'),starts,cursor):
        meta['sections'].append(dict(name=name,address=hex(a),bytes=end-a))
    meta['volume']['paths']=paths
    meta['hq_integrity']=finalize_hq(image,original)
    i=int(meta['volume']['stamp_offset'],16)
    assert image[i:i+16].hex()==meta['volume']['stamp']
    image[i:i+16]=bytes(16)
    image[i:i+16]=hashlib.sha256(VERSION.encode()+image+peer).digest()[:16]
    meta['volume']['stamp']=image[i:i+16].hex()
    meta.update(version=VERSION,base_version=meta['version'],parent_main_sha256=BASE)
    meta['files']['AUTOEXEC.BIN']=sha(image)
    meter=image[0x140000:0x148000]
    (out/'meter').mkdir()
    (out/'meter/payload.bin').write_bytes(meter)
    meta['meter']['payload_sha256']=sha(meter)
    (out/'AUTOEXEC.BIN').write_bytes(image)
    (out/'S1_AUTOEXEC.BIN').write_bytes(peer)
    for n in ('R52SW0.CFG','R52SW1.CFG'):
        data=(source/n).read_bytes()
        assert sha(data)==meta['files'][n]
        (out/n).write_bytes(data)
    (out/'build.json').write_text(json.dumps(meta,ensure_ascii=False,indent=2)+'\n',encoding='utf8')
    print(VERSION,sha(image),cursor)

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    for name in ('base','out','llvm'):
        p.add_argument('--'+name,required=True,type=Path)
    a=p.parse_args()
    build(a.base.resolve(),a.out.resolve(),a.llvm.resolve())
