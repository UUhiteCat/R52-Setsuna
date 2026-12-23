"""Rebuild the project's B024 panel with the RC1.19 meter. PC build only."""
import hashlib, json, shutil, subprocess, sys
from pathlib import Path
from elftools.elf.elffile import ELFFile

HERE=Path(__file__).resolve().parent
STOCK=HERE.parents[1]/'project/main_v64_pal_c1/burst'
BASE=0x7b0000
SIZE=0x8000
OFFSET=0x140000
ORIGINAL='0ac304a946c763b5dd116c5ea806354c0442d3555a5d150074bd53a044c49532'

def sha(b):
    return hashlib.sha256(b).hexdigest()

def build_meter(out,zig,dgo,image,main_image):
    stock=json.loads((STOCK/'BUILD.json').read_bytes())
    orig=bytes(image[OFFSET:OFFSET+SIZE])
    assert sha(orig)==ORIGINAL==stock['payload_sha256']
    # The V7.0 packager discards its temporary intermediates. Reproduce
    # its native bridge and byte-check the result against the V7.0 bank
    # already in this image, without requiring a checked-in payload.
    generated=out/'burst-base'
    subprocess.run([sys.executable,'-B','-X','utf8',STOCK/'build.py',
                    '--main-image',main_image,'--zig',zig,'--out',generated],check=True)
    assert orig==(generated/'payload.bin').read_bytes()
    work=out/'meter'
    work.mkdir(exist_ok=True)
    pins={}
    for name in ('panel_link.c','native_bridges.S','install.c','queue_controller.inc','menu_settings.inc'):
        src=(generated if name in ('native_bridges.S','panel_link.c') else STOCK)/name
        pins[name]=sha(src.read_bytes())
        assert pins[name]==stock['source_hashes'][name]
        shutil.copyfile(src,work/name)
    shutil.copyfile(HERE/'buffer_bar.inc',work/'buffer_bar.inc')
    # Fix the original data boundaries. The larger drawing routines are local
    # to this bank, in the old unused space following B024's zero-filled data.
    layout=(STOCK/'module.ld').read_text()
    layout='dgo = '+hex(dgo)+';\n'+layout.replace(' .rodata :', ' . = 0x7b39dc;\n .rodata :')
    layout=layout.replace(' ASSERT(.<=0x7b8000', ' . = 0x7b5aa0;\n .meter : { *(.meter) }\n ASSERT(.<=0x7b8000')
    (work/'module.ld').write_text(layout,encoding='utf8',newline='\n')
    subprocess.run([zig,'cc','-target','aarch64-freestanding-none','-mcpu=generic+reserve_x18',
        '-Oz','-g','-ffreestanding','-fno-builtin','-fno-stack-protector','-mgeneral-regs-only',
        '-mno-outline-atomics','-fno-pie','-nostdlib','-I'+str(HERE),
        '-Wl,--entry=v6_initial_task','-Wl,--no-gc-sections','-Wl,--script='+str(work/'module.ld'),
        work/'native_bridges.S',work/'panel_link.c',work/'install.c','-o',work/'module.elf'],check=True)
    bank=bytearray(SIZE)
    sections=[]
    with (work/'module.elf').open('rb') as f:
        elf=ELFFile(f)
        for sec in elf.iter_sections():
            assert not (sec['sh_type'] in ('SHT_REL','SHT_RELA') and sec['sh_size'])
            if not sec['sh_flags']&2 or not sec['sh_size']:continue
            a=sec['sh_addr'];n=sec['sh_size']
            assert BASE<=a<a+n<=BASE+SIZE
            sections.append(dict(name=sec.name,address=hex(a),bytes=n,type=sec['sh_type']))
            if sec['sh_type']!='SHT_NOBITS':bank[a-BASE:a-BASE+n]=sec.data()
        table=elf.get_section_by_name('.symtab')
        assert table.get_symbol_by_name('dgo')[0]['st_value']==dgo
        syms={x.name:dict(address=x['st_value'],bytes=x['st_size']) for x in table.iter_symbols()
              if x.name and isinstance(x['st_shndx'],int)}
    table=stock['symbols']
    for name in ('v6_initial_task','temperature_phase','paced_check','paced_arm','pacing_update',
                 'queue_pressure','queue_resume','valid_drain_fps','pacing','queue_control',
                 'timing_trace','recovery_percent','drain_fps','paced_table','display_state',
                 'buffer_bar','bar_ui','settings_ui','v6_burst_boot'):
        assert syms[name]==table[name],(name,syms[name],table[name])
    ends=[]
    for name in ('paced_check','paced_arm','pacing_update','queue_pressure','queue_resume','valid_drain_fps'):
        off=syms[name]['address']-BASE;end=off+syms[name]['bytes']
        assert orig[off:end]==bank[off:end],name
        ends.append(end)
    assert bank[0x39dc:0x5aa0]==orig[0x39dc:0x5aa0]
    used=max(int(row['address'],16)+row['bytes'] for row in sections)-BASE
    assert 0x5aa0<used<=SIZE
    image[OFFSET:OFFSET+SIZE]=bank
    meta=dict(base=hex(BASE),limit=hex(BASE+SIZE),reserved_bytes=SIZE,used_bytes=used,
              growth_budget_bytes=SIZE-used,sections=sections,symbols=syms,
              payload_sha256=sha(bank),original_sha256=ORIGINAL,
              dgo_state=hex(dgo),sources=pins,controller_identical=True,
              buffer_bar_sha256=sha((HERE/'buffer_bar.inc').read_bytes()))
    (work/'BUILD.json').write_text(json.dumps(meta,indent=2)+'\n',encoding='utf8')
    (work/'payload.bin').write_bytes(bank)
    return meta
