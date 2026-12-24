"""FW132 4K FINE icons. Link UI and clip metadata after the C2.1 colour stage."""
from pathlib import Path
import hashlib, struct, subprocess, tempfile

HERE=Path(__file__).resolve().parent
VERSION='V7.3.1-FINE-Icons-C3-Slim'
PRIOR='V7.3.1-FINE-ALO-C2.1-Slim'
PINS=('ea7bf1aec094c98ae3a680262dfd126e18620131e3670abe052b94c9df13d439',
      '5f8d298587dcb379e7f6131c5c3072cb4a356e1cc6a322052e61ba96c8a4b8a9')
FINAL=('34c6911f8b1ffe1fe2aea49f7ab82084b91dedd379d606f3b32fa58e71d6ff27',
       '53f0105171d63837ea0760bf7306f283f5a048cf1dffa8866fa263b837f28955')
STAMP=0x178030
def sha(b):return hashlib.sha256(b).hexdigest()
def require(ok,what):
    if not ok:raise ValueError(what)

def compile_parts(llvm,work):
    def assemble(name,sources,sections,thumb=False):
        target='thumbv7a-none-eabi' if thumb else 'aarch64-none-elf'
        objects=[]
        for source in sources:
            obj=work/(source+'.o')
            flags=[] if thumb else ['-Oz','-ffreestanding','-fno-builtin','-fno-stack-protector','-mgeneral-regs-only','-fno-unwind-tables']
            subprocess.run([llvm/'clang','--target='+target,*flags,'-Wall','-Werror','-c',HERE/source,'-o',obj],check=True)
            objects.append(obj)
        elf=work/(name+'.elf')
        subprocess.run([llvm/'ld.lld','--no-undefined','-T',HERE/(name+'.ld'),*objects,'-o',elf],check=True)
        syms={row[2]:int(row[0],16) for line in subprocess.check_output([llvm/'llvm-nm','-n',elf],text=True).splitlines()
              if len(row:=line.split())==3}
        chunks={}
        for section in sections:
            out=work/(name+section+'.bin')
            opts=['--only-section=.'+section] if section else []
            subprocess.run([llvm/'llvm-objcopy','-O','binary',*opts,elf,out],check=True)
            chunks[section]=out.read_bytes()
        return syms,chunks
    ui,live=assemble('icons',['icons.S','publish.c'],[''])
    tx,msg=assemble('send',['send.S'],['text'])
    sub,clip=assemble('clip',['clip.S'],['receive','stage','emit'],True)
    require((ui['publish_icons'],tx['apply_and_send'],sub['receive'],sub['seed'],sub['install_clip'],sub['emit_clip'])==
            (0x7a66b0,0x7a6a00,0x2120140,0x2120184,0x2121f30,0x21260e0),'unexpected icon symbols')
    return live[''],msg['text'],clip

def link(main,peer,llvm,identity):
    require((sha(main),sha(peer))==PINS and main[STAMP:STAMP+16]==identity(PRIOR,main,peer),'C2.1 inputs')
    with tempfile.TemporaryDirectory() as tmp:
        live,msg,clip=compile_parts(llvm,Path(tmp))
    img,sub=bytearray(main),bytearray(peer)
    changes=[]
    def edit(target,name,i,before,after):
        require(len(after)==len(before) and target[i:i+len(before)]==before,name)
        changes.append(dict(cpu='Main' if target is img else 'S1',name=name,file_offset=hex(i),size=len(before),
                            before=sha(before),after=sha(after)))
        target[i:i+len(after)]=after
    def bl(pc,to):
        require((to-pc)%4==0 and abs(to-pc)<(1<<27),'call range')
        return struct.pack('<I',0x94000000|(((to-pc)//4)&0x3ffffff))
    def thumb(pc,to):
        delta=to-pc-4
        require(delta%2==0 and abs(delta)<(1<<24),'thumb call range')
        sign=(delta>>24)&1
        hi=0xf000|(sign<<10)|((delta>>12)&1023)
        lo=0xd000|((1^sign^((delta>>23)&1))<<13)|((1^sign^((delta>>22)&1))<<11)|((delta>>1)&2047)
        return struct.pack('<HH',hi,lo)
    edit(img,'live FINE drawings',0xba400,bytes(1316),live)
    edit(img,'live display publisher',0x16c064,bl(0x3d37f4,0x3d4194),bl(0x3d37f4,0x7a66b0))
    edit(img,'applied FINE sender',0xbaa00,bytes(152),msg)
    edit(img,'live FINE commit',0xb8aa0,bl(0x7a4aa0,0x780448),bl(0x7a4aa0,0x7a6a00))
    for k,at,n in [('receive',0x9940,116),('stage',0xb730,128),('emit',0xbae0,244)]:
        edit(sub,'clip '+k,at,bytes(n),clip[k])
    edit(sub,'clip installer',0x7cf4,thumb(0x213aaf4,0x213ab2c),thumb(0x213aaf4,0x2121f30))
    edit(sub,'MVP dispatch',0x7d74,struct.pack('<I',0x213ab05),struct.pack('<I',0x2120141))
    edit(img,'volume identity',STAMP,main[STAMP:STAMP+16],identity(VERSION,img,sub))
    require((sha(img),sha(sub))==FINAL,'Icon build differs from released pair')
    return bytes(img),bytes(sub),changes
