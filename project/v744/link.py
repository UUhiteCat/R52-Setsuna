"""Link the V7.4.4 RAW menu, movie metadata and split shutter audio from source."""
from pathlib import Path
import json,struct,subprocess,tempfile,shutil,zipfile
from unittest.mock import patch
from elftools.elf.elffile import ELFFile
from project.v742 import link as snd
from .option import patch as opt
from .meter import patch as meter
from .quality import patch as quality
from .maker_link import make
HERE=Path(__file__).resolve().parent
sha,MAIN,PEER,STAMP,identity=snd.sha,snd.MAIN,snd.PEER,snd.STAMP,snd.identity
OLD_BANK='9117da801c574b1776cdf485f025f5af586a7f5207c6755dd14ec36c3770ec65'
# FW132 native recording profiles and closest supported integer targets.
PROFILES=[[330, 221, 172, 138], [350, 221, 172, 138], [420, 287, 210, 138], [700, 448, 350, 221], [840, 566, 420, 287], [875, 600, 437, 287], [1050, 700, 525, 350], [1340, 896, 679, 448], [1400, 930, 700, 448], [1670, 1140, 836, 566], [2600, 1750, 1290, 871]]
PINS={
    'Slim':('3de4eb55391962da03438ba56878172fedf53d22d278f2d14e064b674757c28c','188a526a62a3242a90666422476ac7971764464a701034824dc47936bb135717',15,18),
}
BASE=0x3a7000
CAP=8192
TEMP=0x148870
DESC=0x3a5d80
VECTOR=0x3a5000
DRAW=0xe0b96620
DRAW_PAGE=0x3a4000
AUX=TEMP+CAP
SITE=0xe0e63f78
PLAY=0xe0695c20
PLAY_PAGE=0x3a6000
PACK=struct.pack

def save(f,v):
    f.write_text(json.dumps(v,indent=2,ensure_ascii=False)+'\n',encoding='utf8')
def offset(x):
    return 0x148000+x-0x3af790

def link(llvm,out,table):
    text='static const unsigned short profiles[][4] = {\n'+''.join(
        '    {'+', '.join(map(str,x))+'},\n' for x in table)+'};\n'
    (out/'profile_rows.h').write_text(text,encoding='ascii')
    args='--target=aarch64-none-elf -Oz -fomit-frame-pointer -mgeneral-regs-only -ffreestanding -fno-stack-protector -ffunction-sections -fdata-sections -fno-builtin -ffixed-x18 -mno-outline-atomics -fno-unwind-tables -Wall -Wextra -Werror -fstack-usage'.split()
    objs=[]
    for fname in ('entry.S','rate.c','option/option.c','meter/meter.c','quality/quality.c','playback.c','badge.c','narrow.c'):
        src=HERE/fname
        o=out/(src.stem+'.o')
        subprocess.run([llvm/'clang',*args,'-I',out,'-c',src,'-o',o],check=True)
        objs.append(o)
    ef=out/'rate.elf'
    subprocess.run([llvm/'ld.lld','--no-undefined','--build-id=none','-T',HERE/'rate.ld',*objs,'-o',ef],check=True)
    with ef.open('rb') as f:
        elf=ELFFile(f)
        syms={s.name:s["st_value"] for s in elf.get_section_by_name(".symtab").iter_symbols()
              if s.name and not s.name.startswith('$') and s["st_value"]}
        bank=bytearray(CAP+4096)
        segs={}
        for sec in elf.iter_sections():
            if sec['sh_flags']&2 and sec['sh_size']:
                assert sec.name in ('.light_cache','.narrow','.code','.badge_state','.load_rate','.rate_state','.quality_state'),sec.name
                start=sec['sh_addr']
                at=CAP+start-VECTOR if start<BASE else start-BASE if start<0x9000000 else start-0x9000000-TEMP
                assert at>=0 and at+sec['sh_size']<=len(bank)
                if sec['sh_type']!='SHT_NOBITS':
                    bank[at:at+sec['sh_size']]=sec.data()
                segs[sec.name]=[hex(start),sec['sh_size']]
    assert syms['source_rate']==0x9000000+TEMP and syms['rate_entry']==BASE
    assert segs['.rate_state'][0]=='0x3a8f80' and 'rate_option_menu' not in syms
    save(out/'symbols.json',syms)
    return bank,syms,segs

def bank_of(data):
    return b''.join(data[o:o+snd.PART] for o in snd.SRC)+bytes(4096)
def compile_pair(out,llvm,meta):
    # Reproduce the bank first, then compile the same source set with only
    # audio.c replaced. No source staging under the frozen parent directory.
    src=snd.HERE
    with tempfile.TemporaryDirectory(dir=out) as tmp:
        stage=Path(tmp)
        baseline=snd.compile_code(llvm,stage,meta)
    with tempfile.TemporaryDirectory(dir=out) as tmp:
        stage=Path(tmp)
        for name in [*snd.SOURCES,'audio.h','picker.h','bank.ld']:
            if name=='page.c':
                (stage/name).write_text('#include "'+(src/name).as_posix()+'"\n',encoding='utf8')
            else:
                shutil.copyfile((HERE if name=='audio.c' else src)/name,stage/name)
        with patch.object(snd,'HERE',stage):
            after=snd.compile_code(llvm,stage,meta)
        shutil.copyfile(stage/'bank.elf',out/'bank.elf')
    return baseline,after

def upgrade(old,peer,llvm,out,edition,s1_checks,verify_link):
    if not __debug__:
        raise RuntimeError('Assertions are required')
    if edition not in PINS:
        raise ValueError('Unknown edition')
    pin,ppin,n_pages,n_hooks=PINS[edition]
    assert sha(old)==pin and sha(peer)==ppin
    verify_link(old,peer,'V7.4.3-'+edition)
    s1_checks.verify(peer)
    table=PROFILES
    peer,crm=make(out,llvm,peer,s1_checks,table)
    bank,syms,segs=link(llvm,out,table)
    # Both tables are embedded in the pinned parent. Keep its own number
    # of mappings and callbacks and use its original first-entry address.
    start=0x3cc840+24*n_pages
    prior=old[offset(start):offset(start)+n_hooks*24]
    pages=[PACK('<Q',v) for v in (0xe0e63000,0xe0e64000)]
    assert all(sig in old[offset(0x3cc840):offset(start)] for sig in pages)
    extra=PACK('<QQQ',SITE,syms['rate_entry'],0xa9430e62)
    records=prior+extra+PACK('<QQQ',PLAY,syms['playback_rate'],0x908fdd80)
    records+=PACK('<QQQ',DRAW,syms['narrow_entry'],0x2a1703e0)
    assert len(records)==24*(n_hooks+3) and DESC+len(records)<=VECTOR+4096
    idx=CAP+DESC-VECTOR
    assert not any(bank[idx:idx+len(records)]) and not any(bank[CAP:CAP+0x900])
    bank[idx:idx+len(records)]=records
    data=bytearray(old)
    changes=[]
    def change(at,before,after,name):
        assert len(before)==len(after) and data[at:at+len(before)]==before,(hex(at),name)
        data[at:at+len(after)]=after
        changes.append(dict(offset=hex(at),length=len(after),purpose=name,prior=sha(before),after=sha(after)))
    def edit(at,prev,word,name):
        change(at,PACK('<I',prev),PACK('<I',word),name)
    # Extend the existing bank in volatile Main RAM, no new boot task.
    change(TEMP,bytes(len(bank)),bytes(bank),'early source for RAW bank and private Light page')
    edit(0x10b0,0xd2920000,0xd2880000,'reserve 20 KiB below AWB including narrow artwork and shadow')
    edit(0xb0000,0x14000174,0x14000000|((syms['load_rate']-0x90b0000)//4),'early copy')
    edit(0xb0024,0xd2962008,0xd28a0008,'include both copied banks in existing cache loop')
    delta=((DESC>>12)-(0x3bab74>>12))&0x1fffff
    edit(offset(0x3bab74),0xd0000081,0x90000001|((delta&3)<<29)|((delta>>2)<<5),'descriptor page')
    edit(offset(0x3bab78),0x91000021|((start&4095)<<10),0x91000021|((DESC&4095)<<10),'descriptor address')
    edit(offset(0x3bac54),0xf10002bf|((n_hooks*24)<<10),0xf10002bf|(len(records)<<10),'descriptor end')
    pp,vp=PLAY&~4095,DRAW&~4095
    assert pp&~0x1fffff==0xe0600000 and vp&~0x1fffff==0xe0a00000
    assert DRAW_PAGE+4096==VECTOR and VECTOR+4096==PLAY_PAGE and PLAY_PAGE+4096==BASE
    change(offset(start),prior[:24],PACK('<QQQ',pp,PLAY_PAGE,0),'playback RAM page descriptor')
    change(offset(start+24),prior[24:48],PACK('<QQQ',vp,DRAW_PAGE,2),'icon RAM page descriptor')
    for addr,opcode,n in [(0x3baca4,0xf10000bf,n_pages-2),(0x3bacb0,0xf10000ff,n_pages),
                           (0x3bacb8,0xf10000bf,n_pages-1)]:
        edit(offset(addr),opcode|(n<<10),opcode|((n+2)<<10),'page bound')
    edit(offset(0x3bacc0),0x5280000a|(n_pages<<5),0x5280000a|((n_pages+2)<<5),'published page count')
    changes+=opt.patch(data,syms)
    changes+=meter.patch(data,syms)
    changes+=quality.patch(data,syms)

    # Rebuild the previous audio bank before applying the new audio.c logic.
    first,second=compile_pair(out,llvm,{'symbols':{k:hex(v) for k,v in snd.IMPORTS.items()}})
    original,early,oldsy,_,_=first
    updated,newearly,audio,sections,stack=second
    assert original==bank_of(old) and sha(original)==OLD_BANK
    assert early==newearly==old[0xb0580:0xb05d0]
    assert sha(updated)=='12dfca163a92b429719593f706910838815e8f239324f1b91e49a11d5c4eeb0c'
    sound_edits=[]
    def set_sound(at,before,after,why):
        assert data[at:at+len(before)]==before and len(before)==len(after)
        if before!=after:
            data[at:at+len(after)]=after
            sound_edits.append(dict(offset=at,size=len(after),purpose=why,prior=sha(before),current=sha(after)))
    for i,o in enumerate(snd.SRC):
        part=slice(i*snd.PART,(i+1)*snd.PART)
        set_sound(o,original[part],updated[part],'sound bank '+str(i))
    for va,_,kind,label in snd.BRANCHES[:-1]:
        set_sound(snd.offset(va),snd.branch(kind,va,oldsy[label]),snd.branch(kind,va,audio[label]),label)
    version='V7.4.4-'+edition
    change(STAMP,old[STAMP:STAMP+16],identity(version,data,peer),'pair identity')
    main=bytes(data)
    verify_link(main,peer,version)
    s1_checks.verify(peer)
    assert bank_of(main)==updated
    raw=dict(rows=table,edits=changes,sections=segs,table=hex(DESC),table_bytes=len(records),
             playback_page=dict(va=hex(pp),pa=hex(PLAY_PAGE),root=0),
             draw_page=dict(va=hex(vp),pa=hex(DRAW_PAGE),root=2),draw_site=hex(DRAW),aux=hex(AUX),
             playback_site=hex(PLAY),playback_record='0x245b40',source=hex(TEMP),symbols=syms,
             hardware_tested=False,extra_tasks=0,extra_barriers=0)
    exports={k:hex(v) for k,v in audio.items()}
    menu=dict(symbols=exports,stack=stack,sections=sections,patches=sound_edits,bank_sha256=sha(updated),
              preview_ready=exports['snd_preview_installed'],hardware_tested=False)
    return main,peer,dict(raw_rate=raw,sound_menu=menu,crm_maker=crm)

def pack(previous,out,main,peer,filename):
    with zipfile.ZipFile(previous) as z:
        assert len(z.namelist())==39 and z.testzip() is None
        files={n:z.read(n) for n in z.namelist()}
    files[MAIN]=main
    files[PEER]=peer
    files['CFG/RAWRATE.CFG']=bytes(4)
    with zipfile.ZipFile(out/filename,'x') as z:
        for name,data in files.items():
            item=zipfile.ZipInfo(name,(2026,1,1,0,0,0))
            item.external_attr=0o100644<<16
            z.writestr(item,data,compress_type=zipfile.ZIP_DEFLATED,compresslevel=9)
    with zipfile.ZipFile(out/filename) as z:
        assert z.testzip() is None and len(z.namelist())==40 and {n:z.read(n) for n in z.namelist()}==files
    return files
