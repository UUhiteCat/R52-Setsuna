"""Add optional boot-card electronic shutter audio to the verified FW132 RC2.19 pair."""
from pathlib import Path
import argparse,hashlib,json,struct,subprocess
from elftools.elf.elffile import ELFFile
import sys
HERE=Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent/'v70_source'))
from fw132 import verified
VERSION='V7.2-DGO-RC2.20'
PARENT='V7.2-DGO-RC2.19'
PIN='c6e3d53845c25edc387666e34befb2da74c39d3c791707701f33582a7830a138'
PEER='b30884921cf538874ff7a2ba2d3308d4f43f1547ad56537c7fcc0af04540ecae'
STAMP=0x3df7c0
AUDIO=0x3af800
FINDER=0x3dcb00
STATUS=0x3df600
BRANCH=0x3dee44
def off(a):return a-0x3af790+0x148000
def sha(data):return hashlib.sha256(data).hexdigest()
def load(p):return json.loads(p.read_bytes())
def save(p,doc):p.write_text(json.dumps(doc,ensure_ascii=False,indent=2)+'\n',encoding='utf8',newline='\n')
def main():
    p=argparse.ArgumentParser()
    for n in ('llvm','out','main-image'):p.add_argument('--'+n,required=True,type=Path)
    p.add_argument('--base',type=Path,required=True)
    a=p.parse_args();base=a.base.resolve();out=a.out.resolve();llvm=a.llvm.resolve()
    assert __debug__ and not out.exists(), 'Use a fresh output directory'
    b=bytearray((base/'AUTOEXEC.BIN').read_bytes());s1=(base/'S1_AUTOEXEC.BIN').read_bytes()
    meta=load(base/'build.json')
    assert sha(b)==meta['files']['AUTOEXEC.BIN']==PIN and sha(s1)==PEER
    rom=verified(a.main_image.read_bytes())
    assert rom.unpack_from('<QQIII',0xe17fe238-0xe0500000)==(0xe17fe720,5444,24,16,1)
    assert rom.unpack_from('<II',0xe17fe3d8-0xe0500000)==(1,3)
    assert not any(b[off(AUDIO):off(0x3b0000)]) and not any(b[off(STATUS):off(STATUS+48)])
    assert b[off(STAMP):off(STAMP)+16].hex()==meta['volume']['stamp']
    assert struct.unpack_from('<I',b,off(BRANCH))[0]==0x14000117
    assert meta['symbols']['photo_service_tick']=='0x3df2a0' and meta['symbols']['volume_receipt']=='0x3df7e0'
    assert int(meta['gateway_region_end'],16)<=FINDER and not any(b[off(FINDER):off(0x3dd000)])
    out.mkdir(parents=True)
    def run(*cmd):subprocess.run([llvm/(cmd[0]+'.exe'),*cmd[1:]],cwd=out,check=True)
    (out/'sound.ld').write_text(f"""
        photo_service_tick = 0x3df2a0;
        volume_receipt = 0x3df7e0;
        sound_state = {STATUS:#x};
        SECTIONS {{
          . = {AUDIO:#x};
          .sound : {{ *(.text*) *(.rodata*) }}
          ASSERT(. <= 0x3b0000, "sound overlaps DGO table")
          . = {FINDER:#x};
          .sound_open : {{ *(.sound_open) }}
          ASSERT(. <= 0x3dd000, "finder overlaps auxiliary code")
          /DISCARD/ : {{ *(.comment*) *(.note*) *(.eh_frame*) }}
        }}
    """,encoding='utf8')
    run('clang','--target=aarch64-none-elf','-Oz','-ffixed-x18','-mgeneral-regs-only','-mno-outline-atomics',
        '-ffreestanding','-fno-builtin','-fno-stack-protector','-fno-unwind-tables','-fno-pie','-Wall','-Wextra','-Werror',
        '-fstack-usage','-c',HERE/'sound.c','-o','sound.o')
    run('ld.lld','--no-undefined','--entry=sound_tick','-T','sound.ld','sound.o','-o','sound.elf')
    with (out/'sound.elf').open('rb') as f:
        elf=ELFFile(f)
        assert [s.name for s in elf.iter_sections() if s['sh_flags']&2 and s['sh_size']]==['.sound','.sound_open']
        s=elf.get_section_by_name('.sound');data=s.data()
        assert s['sh_addr']==AUDIO and 0<len(data)<=0x3b0000-AUDIO
        fsec=elf.get_section_by_name('.sound_open')
        finder=fsec.data()
        assert fsec['sh_addr']==FINDER and 0<len(finder)<=0x3dd000-FINDER
        entry=elf.header['e_entry']
        assert AUDIO<=entry<AUDIO+len(data)
    b[off(AUDIO):off(AUDIO)+len(data)]=data
    b[off(FINDER):off(FINDER)+len(finder)]=finder
    meta['sections'].extend([dict(name='.sound',address=hex(AUDIO),bytes=len(data)),
                             dict(name='.sound_open',address=hex(FINDER),bytes=len(finder)),
                             dict(name='.sound_state',address=hex(STATUS),bytes=48)])
    meta['symbols'].update(sound_tick=hex(entry),sound_open=hex(FINDER),sound_state=hex(STATUS))
    struct.pack_into('<I',b,off(BRANCH),0x14000000|(((entry-BRANCH)//4)&0x3ffffff))
    meta['sound']=dict(branch=hex(BRANCH),original_target='0x3df2a0',table_pointer='0x27af10',index=3,
        path='SOUND/SHUTTER.WAV',owner='OGSettings',pcm_limit=96000,scratch=6144,timeout_ticks=30,
        rate=24000,bits=16,channels=1,unique_wav=True,code_bytes=len(data)+len(finder),heap_on_missing=0)
    b[off(STAMP):off(STAMP)+16]=bytes(16)
    stamp=hashlib.sha256(VERSION.encode()+b+s1).digest()[:16]
    b[off(STAMP):off(STAMP)+16]=stamp;meta['volume']['stamp']=stamp.hex()
    meta.update(version=VERSION,base_version=PARENT,parent_main_sha256=PIN)
    meta['files']['AUTOEXEC.BIN']=sha(b)
    (out/'AUTOEXEC.BIN').write_bytes(b);(out/'S1_AUTOEXEC.BIN').write_bytes(s1)
    for name in ('R52SW0.CFG','R52SW1.CFG'):
        data=(base/name).read_bytes()
        assert sha(data)==meta['files'][name];(out/name).write_bytes(data)
    meter=b[0x140000:0x148000];assert sha(meter)==meta['meter']['payload_sha256']
    (out/'meter').mkdir();(out/'meter/payload.bin').write_bytes(meter)
    save(out/'build.json',meta);print(VERSION,sha(b),meta['sound'])
if __name__=='__main__':main()
