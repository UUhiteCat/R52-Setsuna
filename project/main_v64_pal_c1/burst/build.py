"""Compose B024 pacing/UI with V5 in explicitly reserved Main RAM; PC only."""
from pathlib import Path
import argparse,ast,hashlib,json,re,struct,subprocess
from elftools.elf.elffile import ELFFile
import capstone
import sys

SOURCE=Path(__file__).resolve().parent
ROOT=SOURCE.parents[2]
sys.path.insert(0, str(ROOT/'project/v70_source'))
from fw132 import verified
REF=ROOT/'references/B024'
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('--main-image', type=Path, required=True)
parser.add_argument('--zig', type=Path, required=True, help='Zig 0.13.0 executable')
parser.add_argument('--out', type=Path, required=True, help='New host output directory')
args=parser.parse_args()
O=args.out.resolve()
ROM=verified(args.main_image.read_bytes())

sha=lambda b:hashlib.sha256(b).hexdigest()
expected=json.loads((SOURCE/'BUILD.json').read_text(encoding='utf-8'))['payload_sha256']
O.mkdir(parents=True,exist_ok=False)
BASE=0x7b0000;LIMIT=0x7b8000
md=capstone.Cs(capstone.CS_ARCH_ARM64,0)
windows=[];rewrites=[]
def read(a,n):
    off=a-0xe0500000;assert 0<=off<off+n<=len(ROM)
    b=ROM[off:off+n];windows.append(dict(address=hex(a),bytes=n,sha256=sha(b)));return b

# Reuse only the audited instruction relocation functions, not B024's standalone
# boot builder, heap allocator or S1 format/file preservation installer.
relocator_source=(REF/'source/main/relocator.py').read_text(encoding='utf-8')
# Capstone 5 emits '#' on immediate operands; the packaged Capstone 6 did not.
# Normalize syntax only; targets and original instruction words remain bound.
assert relocator_source.count('op=i.op_str;')==1
tree=ast.parse(relocator_source.replace('op=i.op_str;','op=i.op_str.replace("#", "");'))
nodes=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name in ('absolute','reloc')]
assert len(nodes)==2
exec(compile(ast.Module(body=nodes,type_ignores=[]),'B024 relocation functions','exec'))
asm='.arch armv8-a\n.section .text.burst,"ax",@progbits\n'
asm+='\n.global temperature_phase\n'
asm+=reloc(0xe051beb0,0x580,'temperature_phase',{
    0xe051beb0:['.inst 0xa9bb7bfd','adr x16, display_state','ldr w17,[x16,#8]','add w17,w17,#1','str w17,[x16,#8]'],
    0xe051c228:['bl sqr_gui_start']})
asm+='\n.global paced_native_check\n.hidden paced_native_check\n'
asm+=reloc(0xe0ea7fd4,0x1a8,'paced_native_check',{0xe0ea8120:['bl paced_arm'],0xe0ea8134:['bl paced_arm']})
adapter=(REF/'support/adapter.S').read_text().replace('sqr_gui_complete','temp_gui_complete')
assert adapter.count('stp wzr, w22, [x0, #0x10]')==1
adapter=adapter.replace('stp wzr, w22, [x0, #0x10]','mov w8,#1\n stp w8,w22,[x0,#0x10]')
asm+='\n'+adapter+'\n.section .text.burst,"ax",@progbits\n'
macros=(REF/'support/native_save_macros.S').read_text()
asm+=macros+'\n.global v6_initial_task\nv6_initial_task:\n'
asm+=reloc(0xe145a8b0,0x374,'initial_task',{
    0xe145aa1c:['ABS x30,0xe145aa20','b app_prefix'],
    0xe145ab78:['ABS x30,0xe145ab7c','b app_prefix']})
asm+=reloc(0xe051caa4,0x10,'app_version_equal',{
    0xe051caa4:['mov w1,#1'],0xe051cab0:['b app_prefix_e051c4f8']})
asm+=reloc(0xe051c4b0,0x6c,'app_prefix',{0xe051c4f0:['cbz w0,app_version_equal']})
asm+='''
.global v6_burst_install_bridge
v6_burst_install_bridge:
 SAVE_NATIVE
 bl v6_burst_install
 RESTORE_NATIVE
 ABS x30,0xe051c51c
 ABS x16,0xe051c51c
 br x16
'''
(O/'native_bridges.S').write_text(asm,encoding='utf-8',newline='\n')
# display_state is static in the source package because it was concatenated into
# one assembly file there. Export only its linkage for this normal ELF build.
src=(SOURCE/'panel.c').read_text()
assert src.count('static volatile struct {')>=1
src=src.replace('static volatile struct {','volatile struct {',1)
(O/'panel_link.c').write_text(src,encoding='utf-8',newline='\n')
ld=f'''ENTRY(v6_initial_task)
EXTERN(pacing_update queue_pressure queue_resume valid_drain_fps)
SECTIONS {{
 . = 0x{BASE:x};
 .text : {{ *(.text.burst) *(.text*) }}
 .rodata : {{ *(.rodata*) }}
 .data : {{ *(.data*) }}
 .bss (NOLOAD) : {{ *(.bss*) *(COMMON) }}
 ASSERT(.<=0x{LIMIT:x}, "V6 burst reserved bank overflow")
 /DISCARD/ : {{ *(.comment*) *(.note*) *(.eh_frame*) }}
}}
'''
(O/'module.ld').write_text(ld,encoding='utf-8',newline='\n')
zig=args.zig.resolve()
flags=['-target','aarch64-freestanding-none','-mcpu=generic+reserve_x18','-Oz','-g','-ffreestanding','-fno-builtin',
       '-fno-stack-protector','-mgeneral-regs-only','-mno-outline-atomics','-fno-pie','-nostdlib']
subprocess.run([zig,'cc',*flags,'-Wl,--entry=v6_initial_task','-Wl,--no-gc-sections','-Wl,--script='+str(O/'module.ld'),
                '-I',str(SOURCE),str(O/'native_bridges.S'),str(O/'panel_link.c'),str(SOURCE/'install.c'),'-o',str(O/'module.elf')],check=True)
payload=bytearray(LIMIT-BASE);symbols={};sections=[]
with (O/'module.elf').open('rb') as f:
    elf=ELFFile(f)
    for sec in elf.iter_sections():
        if sec['sh_flags']&2 and sec['sh_size']:
            a=sec['sh_addr'];n=sec['sh_size'];assert BASE<=a<a+n<=LIMIT
            sections.append(dict(name=sec.name,address=hex(a),bytes=n,type=sec['sh_type']))
            if sec['sh_type']!='SHT_NOBITS':payload[a-BASE:a-BASE+n]=sec.data()
        if sec['sh_type']=='SHT_SYMTAB':
            for s in sec.iter_symbols():
                if s.name and isinstance(s['st_shndx'],int):symbols[s.name]=dict(address=s['st_value'],bytes=s['st_size'])
    assert not any(s['sh_type'] in ('SHT_REL','SHT_RELA') and s['sh_size'] for s in elf.iter_sections())
if sha(payload)!=expected:
    raise ValueError(f'Burst payload mismatch: {sha(payload)}')
(O/'payload.bin').write_bytes(payload)
source_hashes={name:sha(((O if name in ('native_bridges.S','panel_link.c') else SOURCE)/name).read_bytes()) for name in ('panel.c','buffer_bar.inc','queue_controller.inc','menu_settings.inc','install.c','native_bridges.S','panel_link.c','build.py')}
unchanged={name:source_hashes[name]==sha((REF/'source/main'/name).read_bytes()) for name in ('panel.c','buffer_bar.inc','queue_controller.inc','menu_settings.inc')}
assert all(unchanged[n] for n in ('panel.c','queue_controller.inc','menu_settings.inc'))
assert not unchanged['buffer_bar.inc']  # candidate2 corrects native GetProperty pointer-out ABI
used=max(int(s['address'],0)+s['bytes'] for s in sections)-BASE
out=dict(status='BUILT_V6_B024_MAIN_COMPONENT_PENDING_REPLAY',base=hex(BASE),limit=hex(LIMIT),reserved_bytes=len(payload),
         used_bytes=used,growth_budget_bytes=len(payload)-used,payload_sha256=sha(payload),elf_sha256=sha((O/'module.elf').read_bytes()),
         sections=sections,symbols=symbols,source_windows=windows,rewrites=rewrites,source_hashes=source_hashes,
         B024_runtime_source_unchanged=unchanged,original_dynamic_resident_allocation_removed=True,
         startup_RAM_slot='0x001000d8',startup_expected='0xe051beb0',native_initializer='0xe145a8b0',
         S1_format_preservation_integrated=False,device_IO=False,card_IO=False)
(O/'BUILD.json').write_text(json.dumps(out,indent=2)+'\n',encoding='utf-8',newline='\n')
print(json.dumps({k:out[k] for k in ('status','base','used_bytes','growth_budget_bytes','payload_sha256')}))
