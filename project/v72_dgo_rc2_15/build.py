"""Build V7.2 = V7.1.1 (photo LUT, magnify-safe upload guards) + photo DGO single and continuous RAW calibrated fusion, from the verified V7.0 source build."""
from pathlib import Path
import argparse,hashlib,importlib.util,json,os,struct,subprocess,sys,zlib
import capstone
from elftools.elf.elffile import ELFFile
import gateways as gw
HERE=Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent/'v70_source'))
from fw132 import verified
ROOT=HERE.parents[1]
ROM_SHA='0502431b2839edf98daf5094bc7c484c53beb7178c85fc7bf2d38702194f0019'
BASE_SHA='d36e95cabaed9ef953731480a37f2d44ce38593ded74009923b8cf3625fd68dc'
RAM=0x3af790;RESERVE=0x50000;CODE=0x3d0000;GATES=0x3d8000;PAGES=0x3e0000;AUX=0x3dd000;AUX_END=0x3df800
# V7.2 DGO block below the unchanged V7.1 reservation (0x3cf790..0x3ff790).
DGO_TABLE=0x3b0000;DGO_PAGES=0x3b1000;DGO_PAGES_END=0x3b8000;DGO_CODE=0x3b8000;DGO_CODE_END=0x3c0000
DGO_GATES=0x3c0000;DGO_GATES_END=0x3c1800;DGO_EXTRA_PAGE=0x3c4000;DGO_COLOR_PAGE=0x3c5000;DGO_RELEASE_PAGE=0x3c6000;DGO_CONT_PAGE=0x3c7000;DGO_FIRST_PAGE=0x3c8000;DGO_H_SCENE_PAGE=0x3c9000;DGO_EFCS_PAGE=0x3ca000;DGO_PQ=(0x3cb000,0x3cd000);DGO_BLACK=(0x3cd000,0x3ce540);DGO_FIELD=(DGO_BLACK[1],0x3ced40);DGO_SPARE=(DGO_FIELD[1],0x3cf000)
DGO_SITES={0xe0e79030:'entry',0xe0e7ac60:'entry',0xe0f7c840:'around',0xe05a9120:'entry',0xe0e63550:'entry',0xe0e580e0:'entry',0xe0e63600:'entry',0xe05ac488:'account',0xe05afc24:'entry',0xe12f8740:'entry',0xe0ea2e64:'entry',0xe0ea81f4:'entry',0xe0ea5ad0:'entry',0xe05ac9b4:'hdr_workspace',0xe0eaa30c:'entry',0xe0e7b694:'entry',0xe0e7a0ac:'entry'}
ACCOUNT_ORIGINAL=bytes.fromhex('a312831a2000150b4200030bc2b200b9')
OLD_SIZE=0x148000;NEW_SIZE=OLD_SIZE+RESERVE
TRAMPS={'original_menu':0x3df800,'original_storage_boot':0x3df900,'original_service_tick':0x3dfa00}
APP={'original_menu':(0x78081c,'photo_gui_dispatch'),'original_storage_boot':(0x7813cc,'photo_boot_files'),
     'original_service_tick':(0x782afc,'photo_service_tick')}
SITES={0xe085d670:'entry',0xe08602e0:'entry',0xe0621660:'around',0xe06223b0:'around',0xe06259d0:'around',0xe0628060:'around',
       0xe0621510:'entry',0xe0625900:'entry',0xe0622290:'entry',0xe062180c:'entry',0xe0625b0c:'entry',
       0xe0621748:'guard_block',0xe0622480:'guard_block',0xe0625a8c:'guard_block',
       0xe0621768:'guard_block',0xe06224a0:'guard_block',0xe0625aac:'guard_block',
       0xe1239990:'entry',0xe12a1348:'entry',0xe12cee78:'entry'}
Q_BINDINGS=json.loads((HERE/'q_bindings.json').read_text())
SITES.update({int(r['address'],16):r['mode'] for r in Q_BINDINGS['hooks']})
def digest(b):return hashlib.sha256(b).hexdigest()
def module(path,name):
    s=importlib.util.spec_from_file_location(name,path);m=importlib.util.module_from_spec(s);s.loader.exec_module(m);return m
def assemble_file(llvm,source,out,ld=None):
    obj=out.with_suffix('.o');elf=out.with_suffix('.elf')
    subprocess.run([llvm/'clang','--target=aarch64-none-elf','-c',source,'-o',obj],check=True)
    if ld is None:
        ld=out.with_suffix('.ld');ld.write_text('SECTIONS { .text 0 : { *(.early) *(.text*) } /DISCARD/ : { *(.comment*) *(.note*) } }\n')
    subprocess.run([llvm/'ld.lld','-T',ld,obj,'-o',elf],check=True)
    subprocess.run([llvm/'llvm-objcopy','-O','binary',elf,out],check=True)
    return out.read_bytes()
def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--base',type=Path,required=True);p.add_argument('--main-image',type=Path,required=True)
    p.add_argument('--zig',type=Path,required=True);p.add_argument('--llvm',type=Path,required=True);p.add_argument('--out',type=Path,required=True)
    if not __debug__:raise RuntimeError('Assertions are required for the source integrity checks')
    a=p.parse_args();out=a.out.resolve();out.mkdir(parents=True,exist_ok=False)
    zig=a.zig.resolve();llvm=a.llvm.resolve();rom=verified(a.main_image.read_bytes(), ROM_SHA)
    base=a.base.resolve();image=bytearray((base/'AUTOEXEC.BIN').read_bytes());assert digest(image)==BASE_SHA
    image.extend(bytes(RESERVE));payload=bytearray(RESERVE)
    maps=json.loads((ROOT/'project/main_v64_pal_c1/INPUT_MAP.json').read_text())
    page_rows=[dict(va=va,pa=PAGES+4096*i,root=next(j for j,r in enumerate(maps['roots']) if r['block']==va&~0x1fffff))
               for i,va in enumerate(sorted({s&~4095 for s in SITES}))]
    assert PAGES+len(page_rows)*4096<=0x3fb000, 'Shadow pages overlap UI tail'
    old_late=bytes(image[0xa8000:0xb0000])
    candidates=[i for i in range(0,0x3800,8) if struct.unpack_from('<Q',old_late,i)[0]==0xe0625000]
    vert=next(i for i in candidates if struct.unpack_from('<Q',old_late,i+8)[0]==0x7ed000)
    hq=next(i for i in candidates if struct.unpack_from('<Q',old_late,i+8)[0]==0x43c000)
    header=out/'publish_inputs.h'
    def inputs(targets):
        header.write_text('#include <stdint.h>\ntypedef struct {uint64_t va,pa;uint32_t root,pad;} PhotoPage;\n'
          'typedef struct {uint64_t va,target;} PhotoPatch;\n'
          f'#define PHOTO_PAGE_COUNT {len(page_rows)}\n#define PHOTO_PATCH_COUNT {len(SITES)}\n'
          f'#define PHOTO_HQ_META {hex(0x770000+hq)}u\n#define PHOTO_VERTICAL_META {hex(0x770000+vert)}u\n'
          'static const PhotoPage photo_pages[]={'+','.join('{'+f"{hex(r['va'])},{hex(r['pa'])},{r['root']},0"+'}' for r in page_rows)+'};\n'
          'static const PhotoPatch photo_patches[]={'+','.join('{'+hex(s)+','+hex(targets.get(s,0))+'}' for s in SITES)+'};\n')
    inputs({})
    dgo_page_vas=sorted({s&~4095 for s in DGO_SITES})
    base_dgo_vas=[v for v in dgo_page_vas if v not in (0xe05af000,0xe12f8000,0xe0ea2000,0xe0ea8000,0xe0ea5000,0xe0eaa000,0xe0e7b000)]
    assert DGO_PAGES+4096*len(base_dgo_vas)<=DGO_PAGES_END,'DGO shadow pages overflow'
    def dgo_root(va):
        block=va&~0x1fffff
        if block==0xe0400000:return 0xff
        return next(j for j,r in enumerate(maps['roots']) if (int(r['block'],16) if isinstance(r['block'],str) else r['block'])==block)
    dgo_page_rows=[dict(va=va,pa=DGO_PAGES+4096*i,root=dgo_root(va)) for i,va in enumerate(base_dgo_vas)]
    dgo_page_rows.append(dict(va=0xe05af000,pa=DGO_EXTRA_PAGE,root=0xff))
    dgo_page_rows.append(dict(va=0xe12f8000,pa=DGO_COLOR_PAGE,root=dgo_root(0xe12f8000)))
    dgo_page_rows.append(dict(va=0xe0ea2000,pa=DGO_RELEASE_PAGE,root=dgo_root(0xe0ea2000)))
    dgo_page_rows.append(dict(va=0xe0ea8000,pa=DGO_CONT_PAGE,root=dgo_root(0xe0ea8000)))
    dgo_page_rows.append(dict(va=0xe0ea5000,pa=DGO_FIRST_PAGE,root=dgo_root(0xe0ea5000)))
    dgo_page_rows.append(dict(va=0xe0eaa000,pa=DGO_H_SCENE_PAGE,root=dgo_root(0xe0eaa000)))
    dgo_page_rows.append(dict(va=0xe0e7b000,pa=DGO_EFCS_PAGE,root=dgo_root(0xe0e7b000)))
    def dgo_inputs(targets):
        (out/'dgo_inputs.h').write_text('#include <stdint.h>\n'
          'typedef struct {uint64_t va,pa;uint32_t root,pad;} DgoPage;\n'
          'typedef struct {uint64_t va,target;uint32_t expect,pad;} DgoPatch;\n'
          f'#define DGO_E04_TABLE {hex(DGO_TABLE)}ull\n#define DGO_PAGE_COUNT {len(dgo_page_rows)}\n#define DGO_PATCH_COUNT {len(DGO_SITES)}\n'
          'static const DgoPage dgo_pages[] __attribute__((section(".pgdesc")))={'+','.join('{'+f"{hex(r['va'])},{hex(r['pa'])},{r['root']},0"+'}' for r in dgo_page_rows)+'};\n'
          'static const DgoPatch dgo_patches[] __attribute__((section(".pgdesc")))={'+','.join('{'+f"{hex(s)},{hex(targets.get(s,0))},{hex(rom.unpack_from('<I',s-0xe0500000)[0])},0"+'}' for s in DGO_SITES)+'};\n')
    dgo_inputs({})
    ld=out/'module.ld'
    ld.write_text('\n'.join(f'{name} = {hex(value)};' for name,value in TRAMPS.items())+f'''
ENTRY(photo_dispatch)
SECTIONS {{
 . = {hex(CODE)};
 .text : {{ *(EXCLUDE_FILE (*native_ui.o *qstrip.o *image_worker.o *qstorage.o *lut_menu.o *dgo.o *fusion.o *neon_rows.o) .text*) }}
 .rodata : {{ *(EXCLUDE_FILE (*native_ui.o *qstrip.o *image_worker.o *qstorage.o *lut_menu.o *dgo.o *fusion.o *neon_rows.o) .rodata*) }}
 .data : {{ *(EXCLUDE_FILE (*native_ui.o *qstrip.o *image_worker.o *qstorage.o *lut_menu.o *dgo.o *fusion.o *neon_rows.o) .data*) *(.got*) }}
 .bss : {{ *(EXCLUDE_FILE (*native_ui.o *qstrip.o *image_worker.o *qstorage.o *lut_menu.o *dgo.o *fusion.o *neon_rows.o) .bss*) *(EXCLUDE_FILE (*dgo.o *fusion.o *neon_rows.o) COMMON) }}
 ASSERT(. <= {hex(GATES)}, "photo code exceeds its reservation")
 . = {hex(AUX)};
 .aux_text : {{ *lut_menu.o(.text*) *qstrip.o(.text*) *qstorage.o(.text*) *(.qrsource) }}
 .aux_rodata : {{ *lut_menu.o(.rodata*) *qstrip.o(.rodata*) *qstorage.o(.rodata*) }}
 .aux_data : {{ *lut_menu.o(.data*) *qstrip.o(.data*) *qstorage.o(.data*) }}
 .aux_bss : {{ *lut_menu.o(.bss*) *qstrip.o(.bss*) *qstorage.o(.bss*) }}
 ASSERT(. <= {hex(AUX_END)}, "menu helpers exceed reserved auxiliary range")
 . = 0x3fb000;
 .ui_text : {{ *native_ui.o(.text*) *image_worker.o(.text*) }}
 .ui_rodata : {{ *native_ui.o(.rodata*) *image_worker.o(.rodata*) }}
 .ui_data : {{ *native_ui.o(.data*) *image_worker.o(.data*) }}
 .ui_bss : {{ *native_ui.o(.bss*) *image_worker.o(.bss*) }}
 ASSERT(. <= 0x3ff790, "native UI exceeds existing reservation tail")
 . = {hex(DGO_CODE)};
 .dgo_text : {{ *dgo.o(.text*) *fusion.o(.text*) }}
 .dgo_neon : {{ *neon_rows.o(.text*) }}
 .dgo_rodata : {{ *dgo.o(.rodata*) *fusion.o(.rodata*) *neon_rows.o(.rodata*) }}
 .dgo_data : {{ *dgo.o(.data*) *fusion.o(.data*) }}
 .dgo_bss : {{ *dgo.o(.bss*) *fusion.o(.bss*) *dgo.o(COMMON) *fusion.o(COMMON) }}
 ASSERT(. <= {hex(DGO_CODE_END)}, "DGO code exceeds its reservation")
 . = {hex(DGO_GATES_END)};
 .dgo_ob : {{ *fusion.o(.obcode) }}
 .dgo_ob_neon : {{ *neon_rows.o(.obneon) }}
 ASSERT(. <= 0x3c2980, "Optical correction code overflow")
 . = 0x3c2980;
 .dgo_ob_ram (NOLOAD) : {{ *fusion.o(.obram) }}
 ASSERT(. <= 0x3c4000, "Optical correction storage overflow")
 . = {hex(DGO_PQ[0])};
 .dgo_pq : {{ *dgo.o(.pqcurve) }}
 ASSERT(SIZEOF(.dgo_pq) == 4626 && . <= {hex(DGO_PQ[1])}, "PQ curves outside assigned read-only span")
 . = ALIGN(16);
 .dgo_sdr : {{ *dgo.o(.sdrcurve) }}
 ASSERT(SIZEOF(.dgo_sdr) == 1548 && . <= {hex(DGO_PQ[1])}, "SDR curves outside assigned read-only span")
 . = ALIGN(64);
 .dgo_desc : {{ *dgo.o(.pgdesc) }}
 ASSERT(SIZEOF(.dgo_desc) == {24*(len(dgo_page_rows)+len(DGO_SITES))} && . <= {hex(DGO_PQ[1])}, "Page descriptors overflow")
 . = {hex(DGO_BLACK[0])};
 .dgo_black (NOLOAD) : {{ *fusion.o(.blackmap) }}
 ASSERT(SIZEOF(.dgo_black) == 5400 && . <= {hex(DGO_BLACK[1])}, "Black map exceeds reservation")
 . = {hex(DGO_FIELD[0])};
 .dgo_field : {{ *fusion.o(.fieldcode) *dgo.o(.fieldcode) }}
 ASSERT(SIZEOF(.dgo_field)>0 && . <= {hex(DGO_FIELD[1])}, "Black functions exceed reservation")
 /DISCARD/ : {{ *(.comment*) *(.eh_frame*) *(.note*) }}
}}
''')
    sources=['colour.c','storage.c','image.c','dispatch.c','publish.c','memory.c','qmenu.c','cube.c']
    ui_objects=[out/'native_ui.o',out/'qstrip.o',out/'image_worker.o',out/'qstorage.o',out/'lut_menu.o']
    dgo_object=out/'dgo.o';capture_object=out/'fusion.o'
    for ui_source,ui_object in zip(('native_ui.c','qstrip.c','image_worker.c','qstorage.c','menu.c'),ui_objects):
        subprocess.run([zig,'cc','-target','aarch64-freestanding-none','-mcpu=generic+reserve_x18',
        '-Oz','-mgeneral-regs-only','-mno-outline-atomics','-fno-vectorize','-fno-slp-vectorize',
        '-fno-lto','-ffreestanding','-fno-builtin','-fno-stack-protector','-fno-unwind-tables',
        '-fno-asynchronous-unwind-tables','-fno-pie','-Wall','-Wextra','-Werror',
        '-c',HERE/ui_source,'-o',ui_object],check=True)
    neon_object=out/'neon_rows.o'
    # One isolated leaf uses integer AdvSIMD. No vector instructions in dispatch, DMA,
    # publication, storage or worker control flow.
    subprocess.run([llvm/'clang.exe','--target=aarch64-none-elf','-march=armv8-a+simd',
        '-O3','-ffixed-x18','-ffreestanding','-fno-vectorize','-fno-slp-vectorize',
        '-fno-builtin','-fno-stack-protector','-fno-unwind-tables','-fno-asynchronous-unwind-tables',
        '-fno-pie','-Wall','-Wextra','-Werror','-c',HERE/'neon_rows.c','-o',neon_object],check=True)
    def compile_dgo():
      for source,object_file in [('dgo.c',dgo_object),('fusion.c',capture_object)]:
        subprocess.run([zig,'cc','-target','aarch64-freestanding-none','-mcpu=generic+reserve_x18',
        '-O3' if source=='fusion.c' else '-Oz','-fno-strict-aliasing','-mgeneral-regs-only','-mno-outline-atomics','-fno-vectorize','-fno-slp-vectorize',
        '-fno-lto','-ffreestanding','-fno-builtin','-fno-stack-protector','-fno-unwind-tables',
        '-fno-asynchronous-unwind-tables','-fno-pie','-Wall','-Wextra','-Werror','-I'+str(out),
        '-c',HERE/source,'-o',object_file],check=True)
    def compile_module():
        elf=out/'module.elf'
        subprocess.run([zig,'cc','-target','aarch64-freestanding-none','-mcpu=generic+reserve_x18',
          '-Oz','-g','-mgeneral-regs-only','-mno-outline-atomics','-fno-vectorize','-fno-slp-vectorize',
          '-fno-lto','-ffreestanding','-fno-builtin','-fno-stack-protector','-fno-unwind-tables',
          '-fno-asynchronous-unwind-tables','-fno-pie','-nostdlib','-Wall','-Wextra','-Werror',
          '-I'+str(out),'-Wl,--entry=photo_dispatch','-Wl,--script='+str(ld),'-Wl,--no-undefined',
          *[HERE/n for n in sources],*ui_objects,dgo_object,capture_object,neon_object,'-o',elf],check=True)
        with elf.open('rb') as f:
            e=ELFFile(f);symbols={s.name:s['st_value'] for s in e.get_section_by_name('.symtab').iter_symbols() if s.name}
            parts=[(s['sh_addr'],bytes(s['sh_size']) if s['sh_type']=='SHT_NOBITS' else s.data(),s.name)
                   for s in e.iter_sections() if s['sh_flags']&2 and s['sh_size']]
        return symbols,parts
    compile_dgo()
    symbols,parts=compile_module()
    def apply(address,data):
        assert RAM<=address and address+len(data)<=RAM+RESERVE,(hex(address),len(data))
        payload[address-RAM:address-RAM+len(data)]=data
    cursor=GATES;targets={};gate_records=[]
    for site,mode in SITES.items():
        original=rom[site-0xe0500000:site-0xe0500000+16]
        g=gw.build_gateway(site,cursor,symbols['photo_dispatch'],original,mode,integer_only=True)
        targets[site]=cursor;apply(cursor,g['code'])
        (out/f'gateway-{site:08x}.S').write_text(g['source'])
        gate_records.append(dict(site=hex(site),address=hex(cursor),bytes=len(g['code']),mode=mode,original16=original.hex()))
        cursor=(cursor+len(g['code'])+15)&~15
    publish_address=cursor
    original=bytes(image[0xa8000+0x76b4:0xa8000+0x76c4])
    g=gw.build_gateway(0x7776b4,cursor,symbols['photo_dispatch'],original,'entry',integer_only=True)
    apply(cursor,g['code']);cursor=(cursor+len(g['code'])+15)&~15
    assert cursor<AUX
    # DGO gateways and the job-accounting stub in their own region.
    dcur=DGO_GATES;dgo_targets={};dgo_gates=[]
    for site,mode in DGO_SITES.items():
        original=rom[site-0xe0500000:site-0xe0500000+16]
        if mode=='account':
            assert original==ACCOUNT_ORIGINAL,original.hex()
            regs=[f'stp x{i},x{i+1},[sp,#{i*8}]' for i in range(0,18,2)]+['stp x18,x30,[sp,#144]']
            back=[f'ldp x{i},x{i+1},[sp,#{i*8}]' for i in range(0,18,2)]+['ldp x18,x30,[sp,#144]']
            src='\n'.join(['csel w3, w21, w3, ne','sub sp, sp, #176',*regs,'mrs x0, nzcv','str x0,[sp,#160]',
                'mov x0, x20','mov w1, w21','mov x2, x22',gw.constant('x16',symbols['dgo_choose_units']),'blr x16',
                'str x0,[sp,#24]','ldr x0,[sp,#160]','msr nzcv, x0',*back,'add sp, sp, #176',
                'add w0, w1, w21','add w2, w2, w3','str w2, [x22, #176]',gw.constant('x16',site+16),'br x16'])
            code=gw.assemble(src,dcur)
        elif mode=='hdr_workspace':
            # Site follows an unconditional jump from the verified HDR_FUNC==2
            # case in CreateJob. Keep its unlock and per-job handle copy.
            assert original.hex()=='c05a41f9c0dcffb5c2c20a9160198052'
            jump=lambda a:gw.constant('x16',a)+'\nbr x16'
            src='\n'.join([gw.save(True),'mov x0,x20','mov w1,w21','mov x2,x22',
                gw.constant('x16',symbols['dgo_raw_output']),'blr x16','cbz w0,stock_hdr',
                gw.restore(integer_only=True),jump(0xe05ac550),'stock_hdr:',gw.restore(integer_only=True),
                gw.relocate(original,site,'x16',jump(site+16))])
            code=gw.assemble(src,dcur)
        else:
            g=gw.build_gateway(site,dcur,symbols['photo_dispatch'],original,mode,integer_only=True)
            code=g['code'];src=g['source']
        (out/f'dgo-gateway-{site:08x}.S').write_text(src)
        dgo_targets[site]=dcur;apply(dcur,code)
        dgo_gates.append(dict(site=hex(site),address=hex(dcur),bytes=len(code),mode=mode,original16=original.hex()))
        dcur=(dcur+len(code)+15)&~15
    assert dcur<=DGO_GATES_END,'DGO gateways overflow'
    dgo_inputs(dgo_targets)
    compile_dgo()
    inputs(targets);symbols2,parts=compile_module()
    assert symbols2['dgo_choose_units']==symbols['dgo_choose_units'],'DGO symbol moved between passes'

    assert symbols2['dgo_raw_output']==symbols['dgo_raw_output']
    assert symbols2['photo_dispatch']==symbols['photo_dispatch']
    for addr,data,name in parts:apply(addr,data)
    for name,(address,entry) in APP.items():
        off=0x88000+address-0x780000;old=bytes(image[off:off+16])
        scratch=gw.choose_scratch(old,address)
        asm=gw.relocate(old,address,scratch,gw.constant(scratch,address+16)+'\nbr '+scratch)
        code=gw.assemble(asm,TRAMPS[name]);assert len(code)<=256;apply(TRAMPS[name],code)
        image[off:off+16]=struct.pack('<IIQ',0x58000050,0xd61f0200,symbols2[entry])
    image[0xa8000+0x76b4:0xa8000+0x76c4]=struct.pack('<IIQ',0x58000050,0xd61f0200,publish_address)
    # Add the copy to the existing early preparation and reuse its first DSB.
    early=(ROOT/'project/v70_source/main_early.S').read_text()
    copy=f'''combined_early_prepare:
    movz x8, #{(0x09000000+OLD_SIZE)&65535}
    movk x8, #{(0x09000000+OLD_SIZE)>>16}, lsl #16
    movz x9, #{RAM&65535}
    movk x9, #{RAM>>16}, lsl #16
    movz x10, #{RESERVE>>16}, lsl #16
.Lphoto_copy:
    ldr x11, [x8], #8
    str x11, [x9], #8
    subs x10, x10, #8
    b.ne .Lphoto_copy
    movz x8, #{(RAM&~63)&65535}
    movk x8, #{RAM>>16}, lsl #16
    movz x9, #{(RAM+RESERVE)&65535}
    movk x9, #{(RAM+RESERVE)>>16}, lsl #16
.Lphoto_clean:
    dc civac, x8
    add x8, x8, #64
    cmp x8, x9
    b.lo .Lphoto_clean
'''
    assert early.count('combined_early_prepare:')==1
    early=early.replace('combined_early_prepare:',copy)
    assert 'orr w17, w13, #0x100000' in early
    early=early.replace('orr w17, w13, #0x100000',f'add w17, w13, #{(0x100000+RESERVE)>>12:#x}, lsl #12')
    ep=out/'early.S';ep.write_text(early)
    early_data=assemble_file(llvm,ep,out/'early.bin');assert len(early_data)==0x2000
    image[0xb0000:0xb2000]=early_data
    # Existing USER_MEM end is operand+64KiB. Reserve 320KiB including DGO (as C6).
    heap_operand=RAM-0x10000
    image[0x10b0:0x10b8]=gw.assemble(f'movz x0, #{heap_operand&65535}; movk x0, #{heap_operand>>16}, lsl #16',0x090010b0)
    # The existing paired save logic must recognize the new Main file length.
    md=capstone.Cs(capstone.CS_ARCH_ARM64,capstone.CS_MODE_ARM)
    patched_constants=[]
    for file_off,start,size in [(0x88000+0x24f0,0x7824f0,492),(0xa8000+0xaf8,0x770af8,0x800)]:
        ins=list(md.disasm(bytes(image[file_off:file_off+size]),start))
        for k,x in enumerate(ins):
            if x.mnemonic=='cmp' and x.op_str=='w8, #0x148, lsl #12':
                at=file_off+x.address-start
                image[at:at+4]=gw.assemble(f'cmp w8, #{NEW_SIZE>>12:#x}, lsl #12',x.address)
                patched_constants.append(hex(x.address))
            if x.mnemonic=='movk' and '#0x14, lsl #16' in x.op_str:
                reg=x.op_str.split(',')[0]
                prior=[q for q in ins[max(0,k-16):k] if q.mnemonic=='mov' and q.op_str==reg+', #0x8000']
                assert prior,('unrecognized size materialization',hex(x.address))
                at=file_off+x.address-start
                assert NEW_SIZE&0xffff==0x8000
                image[at:at+4]=gw.assemble(f'movk {reg}, #{NEW_SIZE>>16:#x}, lsl #16',x.address);patched_constants.append(hex(x.address))
    assert len(patched_constants)==2,patched_constants
    region_off=0x88000+0x4aa0+12
    assert struct.unpack_from('<I',image,region_off)[0]==OLD_SIZE
    struct.pack_into('<I',image,region_off,NEW_SIZE)
    struct.pack_into('<I',image,0x1fc0+24,NEW_SIZE)
    struct.pack_into('<I',image,0x1fc0+28,zlib.crc32(image[0x1fc0:0x1fc0+28]))
    image[OLD_SIZE:]=payload
    # Outside .dgo_neon retain the GPR-only policy. Check the isolated kernel below.
    ordered_helpers={symbols2[n] for n in ('photo_atomic_load32','photo_atomic_store32','photo_atomic_load64','photo_atomic_store64')}
    decoded=[]
    for addr,data,name in parts:
        if name not in ('.text','.ui_text','.aux_text'):continue
        decoded=list(md.disasm(data,addr));assert sum(x.size for x in decoded)==len(data)
        import re
        assert not [(hex(x.address),x.mnemonic,x.op_str) for x in decoded
                    if re.search(r'\b(?:[bhsdqvz][0-9]+|[wx]18)\b',x.op_str) or x.mnemonic in ('dmb','dsb','isb','ldaxr','stlxr') or (x.mnemonic in ('ldar','stlr') and x.address not in ordered_helpers)]
    for addr,data,name in parts:
        if name not in ('.dgo_text','.dgo_field','.dgo_ob'):continue
        import re
        bad=[(hex(x.address),x.mnemonic,x.op_str) for x in md.disasm(data,addr)
             if re.search(r'\b(?:[bhsdqvz][0-9]+|[wx]18)\b',x.op_str) or x.mnemonic in ('ldaxr','stlxr')]
        assert not bad,bad
    neon=[(a,d) for a,d,n in parts if n=='.dgo_neon']
    assert len(neon)==1
    address,data=neon[0];kernel=list(md.disasm(data,address))
    assert address==symbols2['neon_row'] and sum(i.size for i in kernel)==len(data)
    assert any(i.mnemonic=='tbl' for i in kernel) and kernel[-1].mnemonic=='ret'
    assert not [(hex(i.address),i.mnemonic) for i in kernel if i.mnemonic in ('mrs','msr','bl','blr','br','svc','dmb','dsb','isb') or i.mnemonic.startswith('f') or re.search(r'\b[wx]18\b',i.op_str)]
    addr,leaf=next((a,d) for a,d,n in parts if n=='.dgo_ob_neon')
    code=list(md.disasm(leaf,addr))
    assert addr==symbols2['neon_adjusted'] and sum(i.size for i in code)==len(leaf)
    assert code[-1].mnemonic=='ret' and any(i.mnemonic=='tbl' for i in code)
    assert not [(hex(i.address),i.mnemonic) for i in code if i.mnemonic.startswith('f') or i.mnemonic in ('mrs','msr','bl','blr','br','svc','dmb','dsb','isb') or re.search(r'\b[wx]18\b',i.op_str)]
    from build_meter import build_meter
    meter=build_meter(out,zig,symbols2['dgo'],image,a.main_image.resolve())
    assert digest(image)=='92c5f9ee33e28aaadba90a675a71495496a880b777bc302db267f263ee924f10',digest(image)
    (out/'AUTOEXEC.BIN').write_bytes(image)
    for name in ('S1_AUTOEXEC.BIN','R52SW0.CFG','R52SW1.CFG'):(out/name).write_bytes((base/name).read_bytes())
    receipt=dict(version='V7.2-DGO-RC2.15',firmware='1.3.2',status='BUILD_ONLY_NOT_HARDWARE_TESTED',
       dgo=dict(table=hex(DGO_TABLE),pages=[{k:(hex(v) if k!='root' else v) for k,v in r.items()} for r in dgo_page_rows],gateways=dgo_gates,code=[hex(DGO_CODE),hex(DGO_CODE_END)],pq=[hex(x) for x in DGO_PQ],black=[hex(x) for x in DGO_BLACK],field=[hex(x) for x in DGO_FIELD],spare=[hex(x) for x in DGO_SPARE],new_tasks=1,new_waits='map change semaphore 2 s, 10 ms polls, 200 ms task cadence',new_barriers='E04 block break-before-make at boot publication'),
       meter=meter,parent_main_sha256=BASE_SHA,main_bytes=len(image),reserved_ram=[hex(RAM),hex(RAM+RESERVE)],
       previous_heap_end='0x3ff790',new_heap_end=hex(RAM),heap_operand=hex(heap_operand),
       symbols={k:hex(v) for k,v in symbols2.items() if k and not k.startswith('$')},
       sections=[dict(address=hex(ad),bytes=len(data),name=name) for ad,data,name in parts],
       gateways=gate_records,publish_gateway=hex(publish_address),pages=page_rows,
       size_constant_instructions=patched_constants,
       new_tasks=1,new_locks=0,
       gateway_region_end=hex(cursor),trampoline_region=[hex(min(TRAMPS.values())),hex(PAGES)],
       ordered_publication_helpers={n:hex(symbols2[n]) for n in ('photo_atomic_load32','photo_atomic_store32','photo_atomic_load64','photo_atomic_store64')},
       files={n:digest((out/n).read_bytes()) for n in ('AUTOEXEC.BIN','S1_AUTOEXEC.BIN','R52SW0.CFG','R52SW1.CFG')})
    (out/'build.json').write_text(json.dumps(receipt,indent=2)+'\n')
    print(json.dumps({k:receipt[k] for k in ('version','main_bytes','reserved_ram','files')},indent=2))
if __name__=='__main__':main()
