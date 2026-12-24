"""Link the release-only components into our paired CFG2 payload. Host files only."""
import argparse, hashlib, importlib.util, json, struct, subprocess, tempfile, zipfile
from pathlib import Path
from elftools.elf.elffile import ELFFile

HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
PHOTO=ROOT/'project/v72_dgo_rc2_15'
PB=ROOT/'project/playback_v4_0_10'
PARENT='V7.3.1-CFG2'
BASE_SLIM=PARENT+'-Slim4'
VERSION='V7.3.1-FINE-Icons-C3-Slim'
FILES=('AUTOEXEC.BIN','S1_AUTOEXEC.BIN')
INPUT=('8dab53af75f97865f965fe8313ee4690cf3f417a658210494ed1c2e6b637402f',
       'b30884921cf538874ff7a2ba2d3308d4f43f1547ad56537c7fcc0af04540ecae')
STAMP=0x178030
def sha(data):return hashlib.sha256(data).hexdigest()
def require(ok,detail):
    if not ok:raise ValueError(detail)
def read(p):return p.read_text(encoding='utf8')
def save(p,v):p.write_text(json.dumps(v,indent=2,ensure_ascii=False)+'\n',encoding='utf8',newline='\n')
def sub(s,a,b,n=1):
    require(s.count(a)==n,'source binding changed '+a[:70]);return s.replace(a,b)
def region(s,a,b):
    i=s.index(a);return s[i:s.index(b,i)]
def module(p):
    spec=importlib.util.spec_from_file_location('release_support',p)
    obj=importlib.util.module_from_spec(spec);spec.loader.exec_module(obj);return obj

# These are addresses in the project's own linked modules, not camera files.
def where(a):
    for index,addr,n,off in [(0,0x3af790,0x50000,0x148000),(0,0x404000,0x3000,0x44000),
            (0,0x770000,0x7800,0xa8000),(0,0x780000,0x5000,0x88000),
            (0,0x7a0000,0x8000,0xb4000),(0,0x7b0000,0x8000,0x140000),
            (0,0x7c0000,0x40000,0xc0000),(0,0x800000,0x40000,0x100000),
            (1,0x213b000,0x1000,0x1200),(1,0x213e000,0x2000,0x4200),
            (1,0x2120000,0x2000,0x9800),(1,0x2125e00,0x400,0xb800)]:
        if addr<=a<addr+n:return index,off+a-addr
    raise ValueError(hex(a))

class Link:
    def __init__(self,work,tools,main,peer):
        self.work=work
        self.tools=tools
        self.buf=[bytearray(main),bytearray(peer)]
        self.changes=[]
        self.symbols={}
        require(tuple(map(sha,self.buf))==INPUT,'Re-audit the development build before updating release bindings')
    def get(self,a,size):
        k,i=where(a)
        require(where(a+size-1)==(k,i+size-1),hex(a))
        return self.buf[k][i:i+size]
    def put(self,name,a,size,data=b''):
        k,i=where(a);old=self.get(a,size)
        require(len(data)<=size,f'{name}: {len(data)} > {size}')
        for item in self.changes:
            if item['cpu']==('Main','S1')[k]:
                at=int(item['file_offset'],16)
                require(max(at,i)>=min(at+item['size'],i+size),'overlap '+name)
        new=data.ljust(size,b'\0')
        self.buf[k][i:i+size]=new
        self.changes.append(dict(name=name,cpu=('Main','S1')[k],address=hex(a-0x40000 if 0x800000<=a<0x840000 else a),file_offset=hex(i),
             size=size,linked=len(data),before=sha(old),after=sha(new)))
    def word(self,name,a,before,after):
        require(self.get(a,4)==struct.pack('<I',before),name+hex(a))
        self.put(name,a,4,struct.pack('<I',after))
    def call(self,name,a,target,tail=False):
        self.word(name,a,(0x14000000 if tail else 0x94000000)|(((target-a)//4)&0x3ffffff),
                  0xd65f03c0 if tail else 0xd503201f)
    def nop(self,name,a,n):
        self.put(name,a,n*4,struct.pack('<I',0xd503201f)*n)
    def compile(self,name,src,slots,bindings,*,thumb=False,assembly=False,fast=False,extras=''):
        folder=self.work/name;folder.mkdir()
        source=folder/('unit.S' if assembly else 'unit.c')
        source.write_text(src,encoding='utf8',newline='\n')
        def run(cmd,*args):
            subprocess.run([self.tools/(cmd+'.exe'),*args],cwd=folder,check=True)
        flags=(['--target=arm-none-eabi','-mcpu=cortex-a9','-mthumb','-mfloat-abi=soft'] if thumb
            else ['--target=aarch64-none-elf','-ffixed-x18','-mgeneral-regs-only','-mno-outline-atomics'])
        if not assembly:
            flags+=['-O3' if fast else '-Oz','-ffreestanding','-fno-builtin','-fno-pie','-fno-strict-aliasing',
                '-fno-stack-protector','-fno-unwind-tables','-fno-asynchronous-unwind-tables',
                '-ffunction-sections','-fdata-sections','-fno-vectorize','-fno-slp-vectorize',
                '-Wall','-Wextra','-Werror','-I'+str(PHOTO),'-I'+str(self.work)]
        run('clang',*flags,'-c',source,'-o','unit.o')
        script=''.join(f'{k} = {hex(v)};\n' for k,v in bindings.items())+'SECTIONS {\n'
        for j,(entry,a,size) in enumerate(slots):
            script+=f' .unit{j} {hex(a)} : {{ KEEP(*(.text.{entry})) }}\n'
        script+=extras+'\n /DISCARD/ : { *(.eh_frame*) *(.comment*) *(.note*) *(.ARM.exidx*) } }\n'
        (folder/'unit.ld').write_text(script,encoding='utf8')
        run('ld.lld','-T','unit.ld','--gc-sections','--no-undefined','--entry='+slots[0][0],'unit.o','-o','unit.elf')
        with (folder/'unit.elf').open('rb') as f:
            elf=ELFFile(f)
            sym={s.name:s['st_value'] for s in elf.get_section_by_name('.symtab').iter_symbols() if s.name}
            require(all(sym[e]==a+int(thumb) for e,a,n in slots),f'entry shift {name}')
            segs=[s for s in elf.iter_sections() if s['sh_flags']&2 and s['sh_size']]
            for s in segs:
                require(s['sh_type']!='SHT_NOBITS' and not s['sh_flags']&1,'unexpected data '+s.name)
            for j,(entry,a,n) in enumerate(slots):
                part=[s for s in segs if a<=s['sh_addr']<a+n]
                require(any(s.name==f'.unit{j}' for s in part),entry)
                buf=bytearray()
                for s in sorted(part,key=lambda s:s['sh_addr']):
                    require(s['sh_addr']>=a+len(buf),'section overlap')
                    buf.extend(bytes(s['sh_addr']-a-len(buf)));buf.extend(s.data())
                    segs.remove(s)
                self.put(name+'.'+entry,a,n,buf)
                self.symbols[entry]=hex(sym[entry])
            if name=='playback':
                helper=next(s for s in segs if s.name=='.pb_helpers')
                require(helper['sh_addr']==0x7a0898,'playback helper')
                self.put('replace playback RAM traces with error helper',0x7a0898,0x7a0fb8-0x7a0898,helper.data())
                segs.remove(helper)
                require(len(segs)==1 and segs[0].name=='.pb_data' and segs[0]['sh_addr']==0x7a1978,[(x.name,hex(x['sh_addr']),x['sh_size'])for x in segs])
                self.put('main playback descriptors',0x7a1978,0x100,segs.pop().data())
            require(not segs,name+str([(s.name,hex(s['sh_addr']),s['sh_size'])for s in segs]))
            return sym

def fusion(L):
    # Reuse the actual profile ABI, low ISO black constants and unmodified pixel kernels.
    spatial=read(PHOTO/'spatial.h')
    pixels=read(PHOTO/'pixels.h')
    (L.work/'mix_types.h').write_text(region(spatial,'typedef struct','static DarkProfile dark')+
              region(pixels,'static inline int level','void rebase_mask'),encoding='utf8')
    defs=dict(profiles=0x3bff50,hi_plane=0x3bff58,lo_plane=0x3bff60,dark_mask=0x3bff68,
              dark=0x3cd000,optical_ready=0x3c2980+5512,dark_read=0x3ce928,dark_band=0x3bd344,
              opt_observe=0x3c19f8,opt_crop=0x3c1c28,crop_band=0x3ce838,rebase_mask=0x3bc3a8,
              fusion_index=0x3bcab0,fusion_band=0x3bc514)
    L.compile('fusion',read(HERE/'fusion_release.c'),[('fusion_receive',0x3bcb14,0x3bd344-0x3bcb14)],
              defs,fast=True,extras=' .driver : { *(.text*) *(.rodata*) }')
    L.put('remove timed_pixels',0x3bdc5c,868)
    # Drop the observation-only release page and gateway. Keep the later EFCS extension.
    a=0x3cc840
    pages=[bytes(L.get(a+24*j,24)) for j in range(15)]
    sites=[bytes(L.get(a+360+24*j,24)) for j in range(18)]
    require(struct.unpack('<QQII',pages[9])==(0xe0ea2000,0x3c6000,4,0),'unexpected release page')
    require(struct.unpack('<QQII',sites[10])==(0xe0ea2e64,0x3c0e00,0xa9bb7bfd,0),'unexpected release site')
    del pages[9], sites[10]
    require(all(struct.unpack_from('<Q',s)[0]&~4095 in {struct.unpack_from('<Q',p)[0] for p in pages}
                for s in sites),'detached gateway')
    L.put('release descriptors',a,792,b''.join(pages+sites))
    L.put('remove release_sample gateway',0x3c0e00,336)
    # Restore the project's original 14-page / 17-entry publisher bounds.
    for pc,x,y in [(0x3bab78,0x9126a021,0x91264021),(0x3bac54,0xf106c2bf,0xf10662bf),
         (0x3baca4,0xf10034bf,0xf10030bf),(0x3bacb0,0xf1003cff,0xf10038ff),
         (0x3bacb8,0xf10038bf,0xf10034bf),(0x3bacc0,0x528001ea,0x528001ca)]:
        L.word('publisher bounds',pc,x,y)

def lut(L):
    c=read(PHOTO/'image.c')
    # Compile the existing handlers without their optional logging/statistics.
    c=sub(c,'ConsumerTable tables[4];','')
    c=sub(c,'static uint64_t observed_token,hardware_token','extern uint64_t observed_token,hardware_token')
    c=sub(c,'static uint32_t baseline_requested;','extern uint32_t baseline_requested;')
    c=sub(c,'static Call *inflight[4];','extern Call *inflight[4];')
    c=sub(c,'static uintptr_t uploaded17[2];','extern uintptr_t uploaded17[2];')
    c=sub(c,region(c,'static const uint16_t fields','static uint32_t u32('),
          'extern const uint16_t fields[4][10];\nextern const uint8_t widths[10];\n')
    c=sub(c,region(c,'int photo_available(void){','static int compose_current'), 'int photo_available(void);\n')
    c=sub(c,region(c,'struct {uint32_t uploads','/* A native 17-grid'),'')
    for line in ('photo.calls[route]++;','photo.applied[route]++;','photo.calls[route+2]++;','photo.applied[route+2]++;',
                 'if(wait)photo_transfer_diag.wait_skips[route]++;else photo_transfer_diag.upload_skips[route]++;',
                 'if(wait)photo_transfer_diag.waits[route]++;else photo_transfer_diag.uploads[route]++;',
                 'if(!wait)photo_lut_log(3,route,(uint32_t)(c->token>>32));',
                 'if(c&&c->bound)photo_lut_log(4,route,(uint32_t)f->x[0]);'):
        c=sub(c,line,'')
    c=sub(c,'photo_transfer_diag.not_ready++;','',2)
    api=dict(photo=0x3d6560,photo_transform=0x3d0000,photo_unpack=0x3d0624,photo_atomic_load32=0x3fd9d8,
       photo_atomic_store32=0x3fd9e0,photo_atomic_load64=0x3fd9e8,photo_atomic_store64=0x3fd9f0)
    L.compile('photo',c,[('photo_image',0x3d2984,0x3d34d0-0x3d2984)],dict(api,
        photo_available=0x3d28d8,photo_prepared_token=0x3fda50,photo_prepared_copy=0x3fdd44,
        tables=0x3d7ca0,hardware_token=0x3d7d40,uploaded17=0x3d7d50,inflight=0x3d7d60,
        baseline_requested=0x3d7db4,observed_token=0x3d7db8,fields=0x3d5f0c,widths=0x3d5f5c),
        extras=' .helpers : { *(.text*) *(.rodata*) }')
    c=read(PHOTO/'image_worker.c')
    c='#include "image_worker.h"\nextern uint8_t *banks;\nextern uint64_t published,requested;\nextern uint32_t reader_bank,clock_ms;\n'+region(c,'typedef uint32_t Word','int photo_worker_prepare')+c[c.index('void photo_image_worker_tick'):]
    for line in ('photo_worker_diag.bank_busy++;','photo_worker_diag.compositions++;','photo_worker_diag.discarded++;',
                'photo_worker_diag.copy_changed++;','photo_worker_diag.copies++;',
                'photo_lut_log(1,revision,selection.look);','photo_lut_log(2,revision,selection.look);'):
        c=sub(c,line,'')
    L.compile('worker',c,[('photo_image_worker_tick',0x3fdb30,532),('photo_prepared_copy',0x3fdd44,216)],
        dict(api,banks=0x3fee10,published=0x3fee18,requested=0x3fee20,clock_ms=0x3fee28,
        reader_bank=0x3fee38,photo_selection_settled=0x3fdaa0,photo_prepared_token=0x3fda50),
        extras=' .worker_helpers : { *(.text*) *(.rodata*) }')
    L.put('remove PL10',0x3fd9f8,40)
    msg=b'PL10 %u %u %u\0'
    require(L.get(0x3af790+0x19669c-0x148000,len(msg))==msg,'log binding')
    L.put('remove PL10 text',0x3af790+0x19669c-0x148000,len(msg))

def burst(L):
    L.compile('burst',read(HERE/'burst_release.c'),[('paced_check',0x7b180c,540),('paced_arm',0x7b1a28,504)],
              dict(pacing=0x7b4ab0,pacing_update=0x7b13ec,paced_native_check=0x7b0884))
    L.put('remove timing_trace',0x7b3a80,3920)


def review(L):
    import re
    # Keep the mapping hint and the restore logic. Remove only writes to receipt fields.
    src=read(PHOTO/'simple_review.h')
    src=sub(src,'#include "quick_source.h"',read(PHOTO/'quick_source.h'))
    src=sub(src,'static uintptr_t qr_shadow_hint;','extern uintptr_t qr_shadow_hint;')
    src=sub(src,'static const struct {int av;uint16_t v[4];} qr_points[]={\n    {384,{914,875,875,925}}, {1280,{894,859,859,912}},\n    {2304,{870,843,843,895}}, {3072,{866,839,839,890}}\n};','extern const struct {int av;uint16_t v[4];} qr_points[4];')
    src=sub(src,'static const uint16_t qr_fall[9]={52016,41285,32768,26008,20643,16384,13004,10321,8192};','extern const uint16_t qr_fall[9];')
    src=sub(src,'static const uint8_t qr_lift[17]={0,0,0,0,0,0,0,8,16,32,108,148,124,96,64,32,0};','extern const uint8_t qr_lift[17];')
    src=sub(src,'#define QR_AUX __attribute__((noinline,section(".qrsource")))','#define QR_AUX __attribute__((noinline))')
    src='#include "image_worker.h"\n'+'\n'.join(line for line in src.splitlines()
        if not re.match(r'^\s*(volatile \w+Receipt )?quick_(\w+_)?status[.;]',line))
    require('_status.' not in src,'review stats must be independent statements')
    src=src.replace('static __attribute__((noinline)) void quick_','__attribute__((noinline)) void quick_')
    src=src.replace('static QR_AUX ','QR_AUX ').replace('static void quick_end','void quick_end')
    L.compile('review',src,[('quick_begin',0x3d38b8,820),('quick_end',0x3d3bec,88),
        ('quick_tone',0x3d3c44,612),('quick_gain',0x3d3ea8,512),('quick_white',0x3d40a8,236),
        ('quick_note_shadow',0x3de450,140),('quick_grid_cpu',0x3de4dc,544)],
        dict(qr_shadow_hint=0x3d7e50,qr_fall=0x3d5f98,qr_lift=0x3d5faa,qr_points=0x3d5f68,
             fusion_index=0x3bcab0,photo=0x3d6560,tables=0x3d7ca0,dgo=0x3bf770))

def counters(L):
    # Remove private statistics while keeping e.g. the actual UI list function call.
    for a,n in [(0x3fb05c,1),(0x3fb064,2),(0x3fc244,3),(0x3fc414,1),(0x3fc41c,1),
                (0x3fc424,1),(0x3fc758,3),(0x3fc7ec,1),(0x3fc7f8,1),(0x3fc800,1)]:
        L.nop('menu counter',a,n)
    # No first-shot snapshot or pending-job high water mark. The two counters used
    # for bypass/fused and the buffer meter retain their original arithmetic.
    for a,end in [(0x3b8ee8,0x3b8f14),(0x3b8f30,0x3b8f4c),(0x3b9784,0x3b9828)]:
        dest=0x3ba02c if a==0x3b9784 else end
        if a==0x3b9784:
            # The two dispatch arms enter at adjacent instructions.
            L.word('retired release dispatch',a,0x35004554,0x14000000|((dest-a)//4))
            a+=4
        L.put('remove drive sampling',a,end-a,struct.pack('<I',0x14000000|((dest-a)//4)))
    L.put('remove first drive snapshot',0x3bbf60,188)

def hq(L):
    # Only remove argument setup and calls to our recording observer. All functional
    # key checks, native power-end call, movie timing and FINE decisions are unchanged.
    L.call('HQ trace begin',0x405640,0x405f1c)
    for i in (0x4057f8,0x405860,0x405b54):L.call('HQ trace end',i,0x406264)
    for a,n in [(0x40562c,5),(0x405648,1),(0x4057ec,3),(0x405858,2),(0x405b48,2)]:
        L.nop('HQ trace arguments',a,n)
    L.put('remove HQ record trace',0x405f1c,0x4062f8-0x405f1c)
    # Tail-call the same native receiver. No logging before or after it.
    L.put('HQ power-end forward',0x4062f8,0x84,struct.pack('<IIQ',0x58000050,0xd61f0200,0xe0c43060))

def playback(L):
    # Preserve the profile, geometry and buffer pool. Remove the three dedicated
    # tracing entries and restore the native error path on the original page.
    c=read(PB/'main_patch/install.c')
    c='\n'.join(x for x in c.splitlines() if not ('{0x' in x and '_trace_entry}' in x))
    c=sub(c,',{0xe13be000,0x799000}','')
    c=sub(c,'i<4;i++','i<3;i++',5)
    c=sub(c,'S->pages=4','S->pages=3')
    L.put('remove decode/check/assert and start probes',0x7a0078,0x100)
    L.call('remove playback_trace_header',0x7a029c,0x7a0898)
    L.call('remove playback_trace2_header',0x7a02a4,0x7a0acc,True)
    L.call('remove playback_trace_profile',0x7a05b0,0x7a0948,True)
    # The new error helper reuses the retired trace region.
    L.compile('playback',c,[('playback_port_install',0x7a0fb8,0x7a1314-0x7a0fb8)],
      dict(playback_profile_entry=0x7a0000,playback_header_copy_entry=0x7a0178,playback_pool_entry=0x7a0040),
      extras=' .pb_helpers 0x7a0898 : { *(.text*) }\n .pb_data 0x7a1978 : { *(.rodata*) }')
    L.put('remove P2 encoding alphabet',0x7a18bb,65)

def sub_playback(L):
    source=read(PB/'sub_patch/sub_playback_scope.c')
    s=read(PB/'sub_patch/display_trace_scope.inc')
    s=s[:s.index('void pb_display_stop_snapshot(')]
    s=sub(s,'display_patches[3]','display_patches[1]')
    s=s[:s.index('    {0x4c4,')]+s[s.index('};',s.index('    {0x4c4,')):]
    s=sub(s,'i<3;++i','i<1;++i',3)
    # Retain two functional shadow pages and alignment slack. No sample pages.
    s=sub(s,'(32768)','(12288)')
    s=sub(s,'page+28672','page+8192',2)
    s=sub(s,region(s,'        for (u32 i=0;i<10;++i) ((u32 *)(page+8192)','        for (u32 at=page;'),'')
    s=sub(s,'static void prefill_scope','void prefill_scope')
    s='typedef unsigned int u32; typedef unsigned short u16;\nextern __attribute__((noreturn)) void reject(u32);\n'+region(source,'static void clean_line','static void validate')+s
    L.compile('prefill',s,[('prefill_scope',0x2120a48,0x2120da4-0x2120a48)],
        dict(reject=0x212077d,pb_display_empty_hook=0x212048d),thumb=True,
        extras=' .helpers : { *(.text*) *(.rodata*) }')
    for a,n in [(0x2120460,0x2c),(0x21204e0,0x28),(0x21205dc,0x1a0),(0x212156c,48),(0x2125eec,20)]:
        L.put('remove S1 playback sampling',a,n)
    asm=read(PB/'sub_patch/playback_drop_link.S')
    asm=sub(asm,region(asm,' subs r1,r1,#6',' pop {r0-r3}'),'')
    asm=sub(asm,'.drop.entry','.text.pb_drop_hook')
    L.compile('drop',asm,[('pb_drop_hook',0x2126000,512)],{},thumb=True,assembly=True)


def video_observers(L):
    # Same private Binned components in both selection banks. The two native
    # register-save veneers still consume the incoming stack pair. Keep the
    # original geometry helper, completion path, bind state and genuine error checks.
    for bank in (0,1):
        bias=bank*0x40000
        def at(a):return a+bias
        def jump(a,end,dest):
            L.put('binned observer exit',at(a),end-a,struct.pack('<I',0x14000000|((dest-a)//4)))
        L.call('Y4G log',at(0x7d166c),at(0x7d1680),True)
        L.put('remove yuv_log_state',at(0x7d1680),128)
        L.put('remove Y4G format',at(0x7d1f4c),len(b'Y4G %x %x %x %x %x %x\0'))
        jump(0x7d1ac8,0x7d1b50,0x7d1b50)
        jump(0x7e80d8,0x7e80f0,0x7e80f0)
        jump(0x7e8120,0x7e813c,0x7e813c)
        jump(0x7e8544,0x7e8680,0x7e8680)
        L.put('remove tone-map observer',at(0x7e868c),0x140)
        for pc,end in [(0x7e87cc,0x7e8924),(0x7eae90,0x7eafdc)]:
            L.put('native replay without sample',at(pc),end-pc,
                  struct.pack('<II',0xa8c147f0,0x14000000|((end-pc-4)//4)))
        L.put('remove packet archive and C7 logging activation',at(0x7e89c0),0x630)
        L.put('remove pipeline probes',at(0x7ea800),0x4f0,struct.pack('<I',0xd65f03c0))
        L.put('remove group dump',at(0x7ead58),0x138,struct.pack('<I',0xd65f03c0))
    # This unused stage observer was never armed in the parent S1.
    L.put('remove dormant S1 observer',0x213fd00,0xdc)
    L.put('remove dormant S1 observation list',0x213fec0,48)

def movie_editor(L):
    # Link the existing Card 1 extensions inside the reserved playback bank.
    for name,section,entry,base,end in (
            ('editor','edit','rate_policy',0x7a4e70,0x7a4f98),
            ('rates','rates','after_choice',0x7a4f98,0x7a4fe4)):
        obj,elf,flat=(L.work/(name+ext) for ext in ('.o','.elf','.bin'))
        subprocess.run([L.tools/'clang','--target=aarch64-none-elf','-c',HERE/(name+'.S'),'-o',obj],check=True)
        subprocess.run([L.tools/'ld.lld','-T',HERE/(name+'.ld'),'-e',entry,obj,'-o',elf],check=True)
        subprocess.run([L.tools/'llvm-objcopy','-O','binary','--only-section=.'+section,elf,flat],check=True)
        with elf.open('rb') as f:
            symbols=ELFFile(f).get_section_by_name('.symtab')
            for item in symbols.iter_symbols():
                if item['st_info']['bind']=='STB_GLOBAL' and isinstance(item['st_shndx'],int):
                    require(base<=item['st_value']<end and item.name not in L.symbols,item.name)
                    L.symbols[item.name]=hex(item['st_value'])
        code=flat.read_bytes()
        require(int(L.symbols[entry],16)==base and len(code)==end-base and
                not any(L.get(base,len(code))),name+' layout')
        L.put(name,base,len(code),code)
    # Retain every native-approved row; the selected Full tuple is checked
    # separately from catalogue membership by rate_policy.
    L.word('catalogue mode',0x783c24,0x2a1503e1,0x52800041)
    L.word('catalogue count',0x783ca8,0x1a880388,0x2a1c03e8)
    L.word('commit count',0x783fac,0x1a880348,0x2a1a03e8)
    L.word('monitor ratio revision',0x7a4c80,0x52800029,0x2a1403e9)
    for pc,original,target,link in (
            (0x784098,0x2a1303e1,'rate_policy',False),
            (0x7a4e0c,0x34000088,'proxy_footer',False),
            (0x7a4bc0,0xf9400a68,'ratio_wait',False),
            (0x7a3a74,0x97ff4fcc,'after_choice',True),
            (0x7a2ed8,0xd61f0060,'tint_and_paint',False)):
        delta=int(L.symbols[target],16)-pc
        require(delta%4==0 and -(1<<27)<=delta<(1<<27),target+' range')
        L.word(target,pc,original,(0x94000000 if link else 0x14000000)|((delta//4)&0x3ffffff))

def link(main,peer,llvm,work):
    l=Link(work,llvm,main,peer)
    checks=module(HERE/'s1_checks.py')
    checks.verify(peer)
    for fn in (fusion,lut,review,counters,burst,hq,playback,sub_playback,video_observers,movie_editor):fn(l)
    img,s1=l.buf
    # The S1 installer validates both final modules. Rebind the fields only
    # after the last component edit, before composing the Main pair stamp.
    for name,offset,encoded in checks.bindings(s1):
        if s1[offset:offset+8]!=encoded:
            l.put('S1 '+name+' checksum',0x213b000+offset-0x1200,8,encoded)
    checks.verify(s1)
    fine=module(ROOT/'project/v69_live_fine/build.py')
    # Existing Main publisher validates the whole Binned bank in both HQ modes.
    require(img[0xc0000:0x100000]==img[0x100000:0x140000],'Binned banks diverged')
    prior=int.from_bytes(fine.page_hash(main[0xc0000:0x100000]),'little')
    current=int.from_bytes(fine.page_hash(img[0xc0000:0x100000]),'little')
    for addr,op,shift in [(0x770c1c,0x5280000b,0),(0x770c20,0x72a0000b,16)]:
        l.word('Binned payload checksum',addr,op|(((prior>>shift)&0xffff)<<5),
               op|(((current>>shift)&0xffff)<<5))
    for pos,old,new in zip((0xb20d0,0xb20e0),fine.sampler_checksums(main),fine.sampler_checksums(img)):
        require(main[pos:pos+8]==fine.checksum_words(old),'invalid parent HQ checks')
        img[pos:pos+8]=fine.checksum_words(new)
    img[STAMP:STAMP+16]=bytes(16)
    img[STAMP:STAMP+16]=hashlib.sha256(BASE_SLIM.encode()+img+s1).digest()[:16]
    require(sha(img)=='f821f697802bf6e9175b81394ef84505d47487d47145cc8804e021fd6206f97a','Slim4 parent')
    update=module(ROOT/'project/v731_fine_alo_c21/fine_link.py')
    icons=module(ROOT/'project/v731_fine_icons_c3/icon_link.py')
    img,edits,_=update.link(bytes(img),bytes(s1),llvm,fine,BASE_SLIM,icons.PRIOR)
    l.changes.extend(edits)
    img,s1,edits=icons.link(img,bytes(s1),llvm,update.identity)
    checks.verify(s1)
    l.changes.extend(edits)
    require(b'PL10 ' not in img,'log survived')
    info=dict(runtime=VERSION,parent=PARENT,fw='1.3.2',inputs=dict(zip(FILES,INPUT)),
        files=dict(zip(FILES,map(sha,(img,s1)))),changes=l.changes,entries=l.symbols,
        stamp=img[STAMP:STAMP+16].hex(),binned_hash=hex(current),hq_checks=[hex(n) for n in fine.sampler_checksums(img)])
    return bytes(img),bytes(s1),info

def build(source,out,llvm):
    out=out.resolve()
    require(not out.exists(),'choose a fresh build directory')
    with tempfile.TemporaryDirectory() as temp:
        main,peer,report=link((source/FILES[0]).read_bytes(),(source/FILES[1]).read_bytes(),llvm.resolve(),Path(temp))
    out.mkdir(parents=True)
    for name,blob in zip(FILES,(main,peer)):(out/name).write_bytes(blob)
    for n in ['R52SW0.CFG','R52SW1.CFG']:
        if (source/n).is_file():(out/n).write_bytes((source/n).read_bytes())
    save(out/'slim.json',report)
    print(VERSION,report['files'],flush=True)
    return report

if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--base',type=Path,default=ROOT/'firmware'/PARENT)
    p.add_argument('--out',type=Path,required=True)
    p.add_argument('--llvm',type=Path,required=True)
    a=p.parse_args()
    require((ROOT/'local').resolve() in a.out.resolve().parents,'use a PC output under local/')
    build(a.base,a.out,a.llvm)
