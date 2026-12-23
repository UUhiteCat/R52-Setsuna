"""Offline ARM64 gateways with explicit displaced-instruction relocation.

Entry transfers use ABI IP0/IP1 scratch. These are build primitives, not a
live installer. Mid-function sites require an independent scratch-liveness
proof. After-return wrappers require no incoming stack arguments.
"""
# Gateway ABI and relocation derived from the pinned photo LUT research.
import capstone as cs
import keystone as ks
MD=cs.Cs(cs.CS_ARCH_ARM64,cs.CS_MODE_ARM);MD.detail=True
K=ks.Ks(ks.KS_ARCH_ARM64,ks.KS_MODE_LITTLE_ENDIAN)
FRAME=800
def assemble(source,address):return bytes(K.asm(source,addr=address)[0])
def constant(reg,value):
 return '\n'.join([f'movz {reg}, #{value&65535}']+[f'movk {reg}, #{(value>>shift)&65535}, lsl #{shift}' for shift in (16,32,48)])
def choose_scratch(original,site):
 used={i.reg_name(v) for i in MD.disasm(original,site) for v in sum(i.regs_access(),[])}
 for reg in ('x16','x17'):
  if reg not in used and 'w'+reg[1:] not in used:return reg
 raise ValueError('Both IP registers occur in the displaced block; require a site-specific gateway')
def relocate(original,site,scratch,fallthrough):
 ins=list(MD.disasm(original,site));assert len(original)==16 and sum(i.size for i in ins)==16
 lines=[]
 def jump(target):
  if site<=target<site+16:return f'b original_{target-site}'
  return constant(scratch,target)+f'\nbr {scratch}'
 for i in ins:
  delta=i.address-site;lines.append(f'original_{delta}:')
  mnemonic=i.mnemonic;operands=i.op_str
  if mnemonic in ('adr','adrp'):
   lines.append(constant(i.reg_name(i.operands[0].reg),i.operands[1].imm))
  elif mnemonic=='b':lines.append(jump(i.operands[0].imm))
  elif mnemonic=='bl':
   target=i.operands[0].imm
   if site<=target<site+16:raise ValueError('Internal BL requires a site-specific trampoline')
   lines.append(constant(scratch,target)+f'\nblr {scratch}\n'+constant('x30',i.address+4))
  elif mnemonic.startswith('b.') or mnemonic in ('cbz','cbnz','tbz','tbnz'):
   target=i.operands[-1].imm
   prefix=operands.rsplit(',',1)[0]+',' if ',' in operands else ''
   lines += [f'{mnemonic} {prefix} taken_{delta}',f'b next_{delta}',f'taken_{delta}:',jump(target),f'next_{delta}:']
  elif mnemonic in ('ldr','ldrsw') and len(i.operands)==2 and i.operands[1].type==cs.arm64.ARM64_OP_IMM:
   reg=i.reg_name(i.operands[0].reg);target=i.operands[1].imm
   if reg[0] not in ('x','w'):raise ValueError('Vector literal load needs a site-specific relocation')
   addrreg='x'+reg[1:]
   lines += [constant(addrreg,target),f'{mnemonic} {reg},[{addrreg}]']
  else:
   # Reject any other immediate branch/PC data form rather than copying it.
   assert not(cs.CS_GRP_BRANCH_RELATIVE in i.groups),(hex(i.address),mnemonic,operands)
   lines.append('.byte '+','.join(str(v) for v in i.bytes))
 lines.append(fallthrough)
 return '\n'.join(lines)
def save(integer_only=False):
 lines=[f'sub sp,sp,#{FRAME}']+[f'stp x{i},x{i+1},[sp,#{i*8}]' for i in range(0,30,2)]
 lines += ['str x30,[sp,#240]',f'add x9,sp,#{FRAME}','str x9,[sp,#248]']
 if not integer_only:lines += [f'stp q{i},q{i+1},[sp,#{256+i*16}]' for i in range(0,32,2)]
 for reg,off in ([('nzcv',768)] if integer_only else [('nzcv',768),('fpcr',776),('fpsr',784)]):lines += [f'mrs x9,{reg}',f'str x9,[sp,#{off}]']
 return '\n'.join(lines)
def restore(pop=True,lr=True,integer_only=False):
 lines=[]
 for reg,off in ([('nzcv',768)] if integer_only else [('nzcv',768),('fpcr',776),('fpsr',784)]):lines += [f'ldr x9,[sp,#{off}]',f'msr {reg},x9']
 if not integer_only:lines += [f'ldp q{i},q{i+1},[sp,#{256+i*16}]' for i in range(0,32,2)]
 lines += [f'ldp x{i},x{i+1},[sp,#{i*8}]' for i in range(0,30,2)]
 if lr:lines.append('ldr x30,[sp,#240]')
 if pop:lines.append(f'add sp,sp,#{FRAME}')
 return '\n'.join(lines)
def dispatch(site,phase,helper,entry=False,integer_only=False):
 return '\n'.join([constant('x0',site),f'mov w1,#{phase}','mov x2,sp',
  f'add x3,sp,#{FRAME}' if entry else 'mov x3,xzr',
  '' if integer_only else 'msr fpcr,xzr\nmsr fpsr,xzr',constant('x16',helper),'blr x16'])
def activation_gate(address,bypass):
 # Keep early boot outside C/SIMD callbacks. The gate itself leaves NZCV and
 # x17 unchanged, uses only the entry's declared ABI scratch and 16 stack bytes.
 return '\n'.join(['stp x16,x17,[sp,#-16]!',constant('x16',address),'ldar w17,[x16]',
  'cbnz w17,gate_active','ldp x16,x17,[sp],#16',f'b {bypass}',
  'gate_active:','ldp x16,x17,[sp],#16'])
def build_gateway(site,address,helper,original,mode='entry',gate_address=None,integer_only=False):
 # Integer-only mode requires a GPR-only dispatcher. Selective handled native
 # calls obey function ABI; unhandled/post-return callbacks must preserve SIMD.
 saved=lambda:save(integer_only)
 restored=lambda **kw:restore(integer_only=integer_only,**kw)
 invoke=lambda phase,entry=False:dispatch(site,phase,helper,entry,integer_only)
 scratch=choose_scratch(original,site)
 onward=constant(scratch,site+16)+f'\nbr {scratch}'
 if mode=='entry':
  source='\n'.join([saved(),invoke(0),'cbz w0,unhandled',
   'ldr x9,[sp,#792]','str x9,[sp]',restored(),'ret',
   'unhandled:',restored(),'replay_native:',relocate(original,site,scratch,onward)])
  if gate_address:source=activation_gate(gate_address,'replay_native')+'\n'+source
 elif mode=='after_block':
  source='\n'.join([relocate(original,site,scratch,'b after_block'),
   'after_block:',activation_gate(gate_address,'skip_callback') if gate_address else '',
   saved(),invoke(1),restored(),'skip_callback:',onward])
 elif mode=='guard_block':
  # Guard only these displaced instructions, not the enclosing function.
  # A handled block supplies x0 then continues at site+16. An executed block
  # retains the existing post-block observer (including native wait result).
  source='\n'.join([saved(),invoke(0),'cbz w0,run_block',
   'ldr x9,[sp,#792]','str x9,[sp]',restored(),onward,
   'run_block:',restored(),relocate(original,site,scratch,'b block_done'),
   'block_done:',saved(),invoke(1),restored(),onward])
 elif mode in ('after_return','around'):
  before=[saved()]
  if mode=='around':
   before += [f'sub sp,sp,#{FRAME}',f'add x9,sp,#{FRAME}','mov x10,sp',f'mov x11,#{FRAME//16}',
    'copy_entry:','ldp x12,x13,[x9],#16','stp x12,x13,[x10],#16','subs x11,x11,#1','b.ne copy_entry',
    invoke(0,entry=True),'cbz w0,call_native',
    'ldr x9,[sp,#792]','str x9,[sp]',restored(),f'add sp,sp,#{FRAME}','ret',
    'call_native:',restored(lr=False)]
  else:before += [restored(pop=False,lr=False)]
  source='\n'.join(before+['bl original_call',
   saved(),invoke(2,entry=True),'cbz w0,keep_return',
   'ldr x9,[sp,#792]','str x9,[sp]','keep_return:',restored(),
   'ldr x30,[sp,#240]',f'add sp,sp,#{FRAME}','ret',
   'original_call:',relocate(original,site,scratch,onward)])
  if gate_address:source=activation_gate(gate_address,'original_call')+'\n'+source
 else:raise ValueError(mode)
 code=assemble(source,address)
 patch=assemble(f'ldr {scratch},#0x{site+8:x}\nbr {scratch}\n.quad {address}',site)
 assert len(patch)==16
 return {'code':code,'patch':patch,'source':source,'scratch':scratch,'mode':mode}
