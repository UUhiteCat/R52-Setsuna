"""Host-only final link of the 4K FINE colour and live-switch changes."""
import hashlib
from pathlib import Path
import struct
import subprocess
import tempfile

HERE=Path(__file__).resolve().parent
VERSION='V7.3.1-FINE-ALO-C2.1'
STAMP=0x178030
HANDLER='f6013107294b43cc3057319d3eacd6f1fae72ff4bd43a7d20826843153c6bd67'
PRIOR=bytes.fromhex('6802001289038052ea0680521f0100714911891a088109aa290d0010')
LIVE=bytes.fromhex('6802007289038052ea0680524911891a088109aa490d001034bd00b9')

def digest(blob):
    return hashlib.sha256(blob).hexdigest()

def require(ok,what):
    if not ok:
        raise ValueError(what)

def compile_code(llvm,name,entry):
    with tempfile.TemporaryDirectory() as tmp:
        obj,elf,raw=[Path(tmp)/(name+'.'+ext) for ext in ('o','elf','bin')]
        subprocess.run([llvm/'clang','--target=aarch64-none-elf','-c',HERE/(name+'.S'),'-o',obj],check=True)
        subprocess.run([llvm/'ld.lld','--no-undefined','-T',HERE/(name+'.ld'),'-e',entry,obj,'-o',elf],check=True)
        subprocess.run([llvm/'llvm-objcopy','-O','binary','--only-section=.text',elf,raw],check=True)
        return raw.read_bytes()

def identity(version,img,peer):
    return hashlib.sha256(version.encode()+img[:STAMP]+bytes(16)+img[STAMP+16:]+peer).digest()[:16]

def link(main,peer,llvm,fine,base,version):
    require(len(main)==0x198000 and len(peer)==0xc800,'pair size')
    require(main[STAMP:STAMP+16]==identity(base,main,peer),'parent pair')
    require(struct.unpack_from('<QQ',main,0xab818)==(0xe1254000,0x421000),'shadow binding')
    require(main[0x2c7b4:0x2c7bc].hex()=='613603b9c2000794','colour continuation')
    require(not any(main[0x350d0:0x35800]),'occupied HQ tail')
    require(main[0xb8a6c:0xb8a7c].hex()=='e80340f929ffff101f0109eb410e0054','confirmed request')
    require(main[0xb8a98:0xb8aa4].hex()=='28fd9fc8fd7bbfa96a6eff97','publication')
    require(main[0xb8cf4:0xb8cf8]==bytes(4) and main[0xb8f90:0xb8f98]==bytes(8),'live state')
    code=compile_code(llvm,'fine_alo','fine_alo')
    live=compile_code(llvm,'live','live_fine')
    require(len(code)==236 and digest(code)==HANDLER and live==LIVE,'linked text')
    data=bytearray(main)
    edits=[]
    def put(pos,old,new,reason):
        require(len(old)==len(new) and data[pos:pos+len(old)]==old==main[pos:pos+len(old)],reason)
        data[pos:pos+len(old)]=new
        edits.append(dict(cpu='Main',file_offset=hex(pos),size=len(old),name=reason,before=digest(old),after=digest(new)))
    dest=0x4130d0
    call=struct.pack('<III',0x52800001|((dest&65535)<<5),0x72a00001|((dest>>16)<<5),0xd63f0020)
    put(0x2c7a8,bytes.fromhex('e10300aae00314aa21204c39'),call,'frame colour input')
    put(0x350d0,bytes(len(code)),code,'FINE ALO')
    put(0xb8a7c,PRIOR,live,'live selection revision')
    put(0xab828,fine.page_hash(main[0x2c000:0x2d000])*2,fine.page_hash(data[0x2c000:0x2d000])*2,'colour identity')
    sums=fine.sampler_checksums(data)
    for at,a,b in zip((0xb20d0,0xb20e0),fine.sampler_checksums(main),sums):
        put(at,fine.checksum_words(a),fine.checksum_words(b),'HQ integrity')
    put(STAMP,main[STAMP:STAMP+16],identity(version,data,peer),'volume identity')
    return bytes(data),edits,[hex(i) for i in sums]
