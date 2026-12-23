"""Build RC2.16 on the frozen, verified RC2.15 artifact. No card or camera I/O."""
import argparse,hashlib,json,struct,subprocess,re
from pathlib import Path
from elftools.elf.elffile import ELFFile
HERE=Path(__file__).resolve().parent
VERSION='V7.2-DGO-RC2.16'
PARENT='V7.2-DGO-RC2.15'
PIN='92c5f9ee33e28aaadba90a675a71495496a880b777bc302db267f263ee924f10'
PEER='b30884921cf538874ff7a2ba2d3308d4f43f1547ad56537c7fcc0af04540ecae'
START=0x3dee00
STAMP=0x3df7c0
STATE=0x3df7e0
END=0x3df800
ENTRY=0x3d3580
def off(va):return 0x148000+va-0x3af790
def sha(data):return hashlib.sha256(data).hexdigest()
def load(p):return json.loads(p.read_bytes())
def save(p,d):p.write_text(json.dumps(d,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
def path_table(b):
    names=['AUTOEXEC.BIN','S1_AUTOEXEC.BIN','R52SW0.CFG','R52SW1.CFG']
    photo=['Cache/','Library/','DGO28.TBL','DGOBLK.CFG','DGORAW.CFG','DGOLOW.CFG','DGOAPS.CFG',
           'PLUTXFER.BIN','PHOTO_LUT.CAT','PLPF0.CFG','PLPF1.CFG','PLQ0.CFG','PLQ1.CFG']
    banks=[(0x88000,0x780000,0x5000,names),(0x148000,0x3af790,0x50000,['PHOTO_LUT/'+n for n in photo]),
           (0x11000,0x426000,0x10000,['AUTOEXEC.BIN','HQ600.CFG','HQ601.CFG'])]
    rows={}
    for start,addr,size,expected in banks:
        found=list(re.finditer(rb'A:/[^\0]{1,60}\0',b[start:start+size]))
        assert sorted(f[0][3:-1].decode() for f in found)==sorted(expected)
        for f in found:rows[hex(addr+f.start())]=f[0][:-1].decode()
    assert len(rows)==20 and len(list(re.finditer(b'A:/',b)))==20
    return rows
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--llvm',type=Path,required=True);p.add_argument('--out',type=Path,required=True)
    p.add_argument('--base',type=Path,required=True)
    a=p.parse_args();base=a.base.resolve();out=a.out.resolve();llvm=a.llvm.resolve()
    assert __debug__ and not out.exists(), 'Use a fresh output directory'
    meta=load(base/'build.json');b=bytearray((base/'AUTOEXEC.BIN').read_bytes());peer=(base/'S1_AUTOEXEC.BIN').read_bytes()
    assert sha(b)==PIN and sha(peer)==PEER and len(b)==0x198000 and len(peer)==0xc800
    assert not any(b[off(START):off(END)]) and int(meta['symbols']['photo_service_tick'],16)==ENTRY
    assert b[off(ENTRY):off(ENTRY)+4]==bytes.fromhex('fe0f1ef8')
    assert struct.unpack_from('<Q',b,0x8ab04)[0]==ENTRY
    rows=path_table(b);assert rows['0x78478c']=='A:/AUTOEXEC.BIN' and rows['0x784779']=='A:/S1_AUTOEXEC.BIN'
    out.mkdir(parents=True)
    (out/'paths.h').write_text('#define MAIN_PATH 0x78478cul\n#define S1_PATH 0x784779ul\n'
        f'#define MAIN_BYTES {len(b)}u\n#define STAMP_OFFSET {off(STAMP)}u\n'
        'static const uint32_t paths[]={'+','.join(rows)+'};\n')
    # One non-PC-relative entry instruction is replayed at the start of this
    # trampoline. All remaining parent instructions run at their original PC.
    (out/'resume.S').write_text('.section .resume,"ax"\n.global photo_service_tick\nphoto_service_tick:\n'
        ' str x30,[sp,#-32]!\n b tick_next\n')
    links={'tick_next':hex(ENTRY+4),'original_service_tick':meta['symbols']['original_service_tick'],
        'photo_card_crc':meta['symbols']['photo_card_crc'],'volume_stamp':hex(STAMP),
        'volume_receipt':hex(STATE),'og_image_io':'0x784a68','loaded_control':'0x793100','fio_init_complete':'0x784b90'}
    (out/'volume.ld').write_text('\n'.join(f'{k} = {val};' for k,val in links.items())+
        '\nSECTIONS { . = 0x3dee00; .volume : { *(.text*) *(.resume) *(.rodata*) }'
        ' ASSERT(. <= 0x3df7c0, "aux overflow") /DISCARD/ : { *(.comment*) *(.note*) *(.eh_frame*) } }\n')
    def run(*args):subprocess.run([llvm/(args[0]+'.exe'),*args[1:]],cwd=out,check=True)
    run('clang','--target=aarch64-none-elf','-Oz','-ffixed-x18','-mgeneral-regs-only','-ffreestanding','-fno-builtin',
        '-fno-stack-protector','-fno-unwind-tables','-fno-pie','-Wall','-Wextra','-Werror','-I.', '-c',HERE/'volume.c','-o','volume.o')
    run('clang','--target=aarch64-none-elf','-c','resume.S','-o','resume.o')
    run('ld.lld','--no-undefined','--entry=volume_tick','-T','volume.ld','volume.o','resume.o','-o','volume.elf')
    with (out/'volume.elf').open('rb') as f:
        elf=ELFFile(f);section=elf.get_section_by_name('.volume');code=section.data()
        assert section['sh_addr']==START and len(code)<=STAMP-START
        assert [s.name for s in elf.iter_sections() if s['sh_flags']&2 and s['sh_size']]==['.volume']
        labels={s.name:s['st_value'] for s in elf.get_section_by_name('.symtab').iter_symbols()
                if s.name and not s.name.startswith('$') and START<=s['st_value']<END}
    jump=labels['volume_tick']-ENTRY
    assert jump%4==0 and 0<jump<0x8000000
    struct.pack_into('<I',b,off(ENTRY),0x14000000|(jump//4))
    b[off(START):off(START)+len(code)]=code
    # A stable build identifier outside the two mutable 32-byte records.
    stamp=hashlib.sha256(VERSION.encode()+b+peer).digest()[:16]
    b[off(STAMP):off(STAMP)+16]=stamp
    meter=b[0x140000:0x148000]
    assert sha(meter)==meta['meter']['payload_sha256']
    (out/'meter').mkdir()
    (out/'meter/payload.bin').write_bytes(meter)
    (out/'AUTOEXEC.BIN').write_bytes(b);(out/'S1_AUTOEXEC.BIN').write_bytes(peer)
    for n in ('R52SW0.CFG','R52SW1.CFG'):
        data=(base/n).read_bytes()
        assert sha(data)==meta['files'][n]
        (out/n).write_bytes(data)
    meta['files']['AUTOEXEC.BIN']=sha(b)
    meta.update(version=VERSION,parent_main_sha256=PIN,base_version=PARENT)
    meta['symbols'].update({k:hex(v) for k,v in labels.items()})
    meta['symbols']['volume_entry']=hex(ENTRY)
    meta['sections']+= [dict(name=name,address=hex(addr),bytes=n) for name,addr,n in
                      [('.volume',START,len(code)),('.volume_id',STAMP,16),('.volume_state',STATE,32)]]
    meta['volume']=dict(paths=rows,stamp=stamp.hex(),stamp_offset=hex(off(STAMP)),service_entry=hex(ENTRY),
        owner='OGSettings',max_probes=32,interval_ticks=3,additional_heap=0,additional_locks=0,additional_tasks=0,
        io='Read only for selection. Original storage operations on selected volume only.')
    save(out/'build.json',meta)
    print(VERSION,meta['files']['AUTOEXEC.BIN'],labels,len(code))
if __name__=='__main__':main()
