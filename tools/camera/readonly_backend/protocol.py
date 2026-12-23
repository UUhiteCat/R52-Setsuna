"""Exact legacy event serialization; packet permission is separate and strict."""
import struct
def encode(name,args=()):
    records=[];strings=[]
    for value in args:
        if isinstance(value,int):
            if not 0<=value<=0xFFFFFFFF:raise ValueError('Expected u32')
            records.append(struct.pack('<IQII',2,value,0,0))
        elif isinstance(value,str):
            if '\0' in value:raise ValueError('Embedded NUL')
            raw=value.encode('ascii')+b'\0';index=len(strings)+1
            records.append(struct.pack('<IQII',4,0,index,len(raw)));strings.append(struct.pack('<I',index)+raw)
        else:raise TypeError(type(value))
    raw=name.encode('ascii')+b'\0'+struct.pack('<I',len(records))
    if records:raw+=b''.join(records)+struct.pack('<I',len(strings))+b''.join(strings)
    return raw
HANDSHAKE=tuple(encode('saitamatch',[v]) for v in ('gunmafukaya',479572,2564816))
def allowed_packet(policy,opcode,data,params):
    if opcode==0x905C and not params:return data in HANDSHAKE
    if opcode!=0x9052 or params!=(0,0):return False
    if data==encode('InitializeFactoryIPC',[]):return policy.allow_ipc()
    # Check only exact pre-approved serialized addresses, with no event parser
    # accepting arbitrary function names or arguments.
    if data in {encode('Peek32',[a]) for a in policy.main_canaries|policy.main_allowed if policy.allow_native(a)}:return True
    return data in {encode('ExecuteEventProcFactoryIPC',['Peek32',1,a]) for a in policy.diva_canaries|policy.s1_fixed|policy.s1_dynamic if policy.allow_secondary(a)}
