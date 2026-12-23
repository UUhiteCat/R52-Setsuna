# B024 instruction relocation used by the V6 burst component.

def absolute(reg,value):
    return [f'movz {reg}, #{value&65535}',f'movk {reg}, #{(value>>16)&65535}, lsl #16']

def reloc(a,n,name,custom=None):
    custom=custom or {};raw=read(a,n);ins=list(md.disasm(raw,a));assert sum(i.size for i in ins)==n
    out=[name+':']
    for i in ins:
        pc=i.address;m=i.mnemonic;op=i.op_str;label=f'{name}_{pc:x}'
        out.append(label+':');emit=[]
        if pc in custom:emit=custom[pc]
        elif m=='adrp':
            reg,v=op.split(', ');emit=absolute(reg,int(v,16))
        elif m=='adr':
            reg,v=op.split(', ');v=int(v,16)
            emit=[f'adr {reg}, {name}_{v:x}'] if a<=v<a+n else absolute(reg,v)
        elif m=='ldr' and re.match(r'x\d+, 0x',op):
            reg,v=op.split(', ');v=int(v,16);value=struct.unpack('<Q',read(v,8))[0]
            emit=[f'movz {reg}, #{value&65535}']+[f'movk {reg}, #{(value>>shift)&65535}, lsl #{shift}' for shift in (16,32,48)]
        elif m in ('b','bl') or m.startswith('b.') or m in ('cbz','cbnz','tbz','tbnz'):
            target=int(op.split(', ')[-1],16)
            if a<=target<a+n:emit=[m+' '+re.sub(r'0x[0-9a-f]+$',f'{name}_{target:x}',op)]
            elif m in ('b','bl'):emit=absolute('x16',target)+['blr x16' if m=='bl' else 'br x16']
            else:
                emit=[m+' '+re.sub(r'0x[0-9a-f]+$',f'.Lext_{pc:x}',op),f'b .Lnext_{pc:x}',f'.Lext_{pc:x}:']+absolute('x16',target)+['br x16',f'.Lnext_{pc:x}:']
        else:
            assert not m.startswith(('adr','b.'))
            emit=[f'.inst 0x{int.from_bytes(i.bytes,"little"):08x}']
        if len(emit)!=1 or not emit[0].startswith('.inst'):rewrites.append(dict(pc=hex(pc),native=m+' '+op,emitted=emit))
        out.extend(emit)
    return '\n'.join(out)+'\n'
