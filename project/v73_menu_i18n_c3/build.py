"""Rebuild the bilingual menu overlay from a pinned V7.3 upgrade. PC only."""
from pathlib import Path
import argparse,struct,json,subprocess,hashlib
from elftools.elf.elffile import ELFFile
from catalog import TEXT,RESULT,LOAD,TABLE,MOVIE,SPECIAL
import sys
HERE=Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent/'v70_source'))
from fw132 import verified
VERSION='V7.3-Lang-C3'
PARENT='V7.3'
RUNTIME='V7.2-DGO-RC2.20'
PIN='ea83544da9aa34630a32109b1cf15ed87fe68957542a032d25185cd97c56ad5f'
PEER='b30884921cf538874ff7a2ba2d3308d4f43f1547ad56537c7fcc0af04540ecae'
BANK=0x7b0000
START=0x7b6000
STATE=0x7b7e00
STAMP=0x3df7c0
BANKS=((0x3af790,0x50000,0x148000),(BANK,0x8000,0x140000),(0x780000,0x5000,0x88000),
       (0x770000,0x8000,0xa8000),(0x7a0000,0x8000,0xb4000))
def off(a):
    for va,n,file in BANKS:
        if va<=a<va+n:return file+a-va
    raise ValueError(hex(a))
def sha(b):return hashlib.sha256(b).hexdigest()
def load(p):return json.loads(p.read_bytes())
def save(p,o):p.write_text(json.dumps(o,indent=2,ensure_ascii=False)+'\n',encoding='utf8',newline='\n')
def strings(b,out):
    get=lambda addr,n:b[off(addr):off(addr)+n]
    word=lambda addr:struct.unpack_from('<Q',b,off(addr))[0]
    def original(addr,s):
        assert get(addr,len(s.encode())+1)==s.encode()+b'\0',(hex(addr),s)
    lines=[];gates=[]
    def data(key,s,pad=0):
        raw=(s.encode()+b'\0').ljust(pad,bytes(1))
        lines.append(key+': .byte '+','.join(map(str,raw)))
    def table(name,values):
        lines.extend(['.balign 8',name+': .quad '+','.join(map(str,values))])
    for key,(en,zh) in TEXT.items():
        data('zh_'+key,zh,{'working':11,'confirm':8,'cancel':7,'none':14}.get(key,0))
    data('en_full',TEXT['full'][0])
    original(0x3fde1c,TEXT['full'][1])
    for k,n in {'cancel':6,'confirm':7,'none':13,'working':10}.items():
        assert len(TEXT[k][1].encode())<=n==len(TEXT[k][0])
    for site,(reg,addr,key) in LOAD.items():
        if addr:original(addr,TEXT[key][0])
        gates.append(f"pick {site:x},{reg},{hex(addr) if addr else 'en_full'},zh_{key}")
    for site,(reg,addr,label) in TABLE.items():
        gates.append(f'pick {site:x},{reg},{addr:#x},{label}')
    for i,label in enumerate(MOVIE):original(0x777de9+i*13,label)
    original(0x777dd7,'Applying...')
    original(word(0x3de700),'Photo LUT');original(word(0x3de718),'DGO RAW')
    table('captions_zh',['zh_photo',word(0x3de708),word(0x3de710),'zh_dgo'])
    monitor=list(struct.unpack('<21Q',get(0x784910,168)))
    original(monitor[1],'Off');monitor[1]='zh_off';table('monitor_zh',monitor)
    status={en:'zh_'+k for k,(en,_) in TEXT.items()}
    entries=[]
    for i in range(16):
        tag,addr,tail=struct.unpack('<QQQ',get(0x3bf438+24*i,24))
        assert tag==i%2 and not tail
        en=get(addr,40).split(b'\0')[0].decode()
        entries.extend([tag,status[en],tail])
    table('dgo_zh',entries)
    items=[]
    for addr,(en,zh) in RESULT.items():
        original(addr,en)
        data(f'msg_{addr:x}',zh)
        items.extend([addr,f'msg_{addr:x}'])
    table('results_zh',items+[0,0])
    (out/'selectors.inc').write_text('\n'.join(gates)+'\n',encoding='ascii')
    (out/'strings.inc').write_text('\n'.join(lines)+'\n',encoding='ascii')

def build(llvm,out,main,base):
    assert __debug__ and not out.exists(), 'Use a fresh output directory'
    meta=load(base/'build.json')
    b=bytearray((base/'AUTOEXEC.BIN').read_bytes());peer=(base/'S1_AUTOEXEC.BIN').read_bytes()
    assert sha(b)==meta['files']['AUTOEXEC.BIN']==PIN and sha(peer)==PEER
    verified(main.read_bytes())
    meter=meta['meter']
    assert sha(b[0x140000:0x148000])==meter['payload_sha256']
    assert int(meter['base'],16)+meter['used_bytes']<=START and not any(b[off(START):0x148000])
    assert b[off(STAMP):off(STAMP)+16].hex()==meta['volume']['stamp']
    out.mkdir(parents=True)
    # Displace CINC w9,w9,NE (span=1+disabled) and the start of the
    # zero-slot copy only. Preserve the original final row store.
    for site,word in ((0x3fc1a8,0x1a890529),(0x3fc1b0,0x290c27f3),(0x3fbd0c,0xaa1f03e8)):
        assert struct.unpack_from('<I',b,off(site))[0]==word
    strings(b,out)
    sites=sorted({**LOAD,**TABLE,**SPECIAL})
    script='\n'.join(f'next_{at:x} = {at+4:#x};' for at in sites)+f"""
    finish_empty_summary = 0x3fbd28;
    q_new = 0x3d5184;
    q_title = 0x3d5294;
    SECTIONS {{
       . = {START:#x};
       .locale : {{ *(.text*) *(.rodata*) }}
       ASSERT(. <= {STATE:#x}, "code or strings overlap Q state")
       . = {STATE:#x};
       .l10n_state (NOLOAD) : {{ *(.l10n_state) }}
       ASSERT(. <= 0x7b8000, "B024 overflow")
       /DISCARD/ : {{ *(.comment*) *(.note*) *(.eh_frame*) }}
    }}
    """
    (out/'lang.ld').write_text(script,encoding='ascii')
    def run(*args):subprocess.run([llvm/(args[0]+'.exe'),*args[1:]],cwd=out,check=True)
    run('clang','--target=aarch64-none-elf','-I.','-c',HERE/'language.S','-o','language.o')
    run('ld.lld','--no-undefined','--entry=at_3dd540','-T','lang.ld','language.o','-o','lang.elf')
    with (out/'lang.elf').open('rb') as f:
        elf=ELFFile(f)
        assert [s.name for s in elf.iter_sections() if s['sh_flags']&2 and s['sh_size']]==['.locale','.l10n_state']
        code=elf.get_section_by_name('.locale').data()
        symbols={s.name:s['st_value'] for s in elf.get_section_by_name('.symtab').iter_symbols() if s.name and not s.name.startswith('$') and START<=s['st_value']<0x7b8000}
        state=elf.get_section_by_name('.l10n_state')
        assert state['sh_addr']==STATE and state['sh_size']==409
    assert len(code)<=STATE-START and symbols['q_language']==STATE+408 and symbols['lut_view']==STATE
    b[off(START):off(START)+len(code)]=code
    edits=[]
    for site in sites:
        target=symbols[f'at_{site:x}']
        change=target-site
        assert not change%4 and abs(change)<0x8000000
        prev=struct.unpack_from('<I',b,off(site))[0]
        op=0x14000000|((change//4)&0x3ffffff)
        struct.pack_into('<I',b,off(site),op)
        why=SPECIAL.get(site) or (LOAD[site][2] if site in LOAD else TABLE[site][2])
        edits.append(dict(site=hex(site),offset=hex(off(site)),before=hex(prev),after=hex(op),target=hex(target),key=why))
    b[off(STAMP):off(STAMP)+16]=bytes(16)
    stamp=hashlib.sha256(VERSION.encode()+b+peer).digest()[:16]
    b[off(STAMP):off(STAMP)+16]=stamp
    meta['volume']['stamp']=stamp.hex()
    # No locale-dependent edits to the movie picker, progress or confirmation.
    assert not any(0x7a0000<=pc<0x7a8000 for pc in sites)
    original=(base/'AUTOEXEC.BIN').read_bytes()
    for start in (0xa8000,0xb4000):
        assert b[start:start+0x8000]==original[start:start+0x8000]
    bank=b[0x140000:0x148000]
    meter.update(payload_sha256=sha(bank),used_bytes=STATE+409-BANK,growth_budget_bytes=0x7b8000-STATE-409)
    meter['sections']+=[dict(name='.locale',address=hex(START),bytes=len(code),type='SHT_PROGBITS'),
                       dict(name='.l10n_state',address=hex(STATE),bytes=409,type='SHT_NOBITS')]
    meta['locale']=dict(root='0x255650',model_field='0xa58',simplified=12,fallback='en',sites=edits,
                        symbols={k:hex(v) for k,v in sorted(symbols.items())},bytes=len(code),state_bytes=409)
    meta.update(version=VERSION,base_version=PARENT,parent_main_sha256=PIN)
    meta['files']['AUTOEXEC.BIN']=sha(b)
    (out/'AUTOEXEC.BIN').write_bytes(b);(out/'S1_AUTOEXEC.BIN').write_bytes(peer)
    (out/'meter').mkdir();(out/'meter/payload.bin').write_bytes(bank)
    for n in ('R52SW0.CFG','R52SW1.CFG'):
        data=(base/n).read_bytes()
        assert sha(data)==meta['files'][n];(out/n).write_bytes(data)
    save(out/'build.json',meta)
    print(VERSION,len(edits),'UI sites',len(code),'bytes',sha(b))
if __name__=='__main__':
    p=argparse.ArgumentParser()
    for k in ('out','main-image','llvm','base'):p.add_argument('--'+k,type=Path,required=True)
    a=p.parse_args()
    build(a.llvm.resolve(),a.out.resolve(),a.main_image,a.base.resolve())
