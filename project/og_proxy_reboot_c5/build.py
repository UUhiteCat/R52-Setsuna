"""Build S1 OG proxy routing in the existing 0xC00-byte playback bank copy."""
from pathlib import Path
import struct
import subprocess

HERE=Path(__file__).resolve().parent
FILE=0xc438
RAM=0x2127838
LIMIT=0xc800

def build_object(out, tools):
    out=Path(out);out.mkdir(parents=True,exist_ok=True)
    obj=[]
    for source in ('route.S','proxy.c'):
        o=out/(source+'.o')
        subprocess.run([str(tools/'clang.exe'),'--target=armv7a-none-eabi','-mcpu=cortex-a9',
           '-mthumb','-mfloat-abi=soft','-Oz','-ffreestanding','-fno-builtin','-fno-pic',
           '-fno-unwind-tables','-fno-asynchronous-unwind-tables','-fno-stack-protector',
           '-c',str(HERE/source),'-o',str(o)],check=True)
        obj.append(o)
    elf=out/'proxy.elf'
    subprocess.run([str(tools/'ld.lld.exe'),'-T',str(HERE/'proxy.ld'),*[str(x) for x in obj],
                    '-o',str(elf)],check=True)
    image=out/'proxy.bin'
    subprocess.run([str(tools/'llvm-objcopy.exe'),'-O','binary','--only-section=.text',str(elf),str(image)],check=True)
    subprocess.run([str(tools/'llvm-objcopy.exe'),'-O','binary','--only-section=.install',str(elf),str(out/'install.bin')],check=True)
    subprocess.run([str(tools/'llvm-objcopy.exe'),'-O','binary','--only-section=.boot',str(elf),str(out/'bootstrap.bin')],check=True)
    names=subprocess.check_output([str(tools/'llvm-nm.exe'),'-n',str(elf)],text=True)
    symbols={s[2]:int(s[0],16) for line in names.splitlines() if len(s:=line.split())==3}
    symbols['route_geometry']=symbols['proxy_geometry']
    assert image.stat().st_size<=LIMIT-FILE
    return image.read_bytes().ljust(LIMIT-FILE,b'\0'),symbols

def thumb_call(site,dest):
    delta=dest-site-4
    assert -0x1000000<=delta<0x1000000 and not delta%2
    s=(delta>>24)&1; i1=(delta>>23)&1;i2=(delta>>22)&1
    return struct.pack('<HH',0xf000|(s<<10)|((delta>>12)&1023),
                       0xd000|((1^i1^s)<<13)|((1^i2^s)<<11)|((delta>>1)&2047))
