"""Read-only Canon WPD/PTP probe using Windows' installed MTP driver.

COM ABI and property keys checked against Microsoft's win32metadata headers.
No vendor execute, upload, format, delete or property-set operation is sent.
"""
import ctypes as C
import json
from pathlib import Path
import uuid
import argparse

U32=C.c_uint32
P=C.c_void_p
ole=C.OleDLL('ole32')

class GUID(C.Structure):
    _fields_=[('data',C.c_ubyte*16)]
    def __init__(self,s):
        super().__init__()
        self.data[:]=uuid.UUID(s).bytes_le

class KEY(C.Structure):
    _fields_=[('guid',GUID),('pid',U32)]
    def __init__(self,s,p):
        super().__init__()
        self.guid=GUID(s)
        self.pid=p

class PV(C.Structure):
    _fields_=[('vt',C.c_uint16),('reserved',C.c_uint16*3),('v',C.c_uint64*2)]

assert C.sizeof(P)==8 and C.sizeof(KEY)==20 and C.sizeof(PV)==24
ole.CoInitializeEx.argtypes=[P,U32]
ole.CoCreateInstance.argtypes=[C.POINTER(GUID),P,U32,C.POINTER(GUID),C.POINTER(P)]
ole.CoTaskMemFree.argtypes=[P]
ole.PropVariantClear.argtypes=[C.POINTER(PV)]

def check(hr):
    if hr<0: raise OSError('HRESULT 0x%08X'%(hr&0xffffffff))

class COM:
    def __init__(self,p): self.p=P(p.value if isinstance(p,P) else p)
    def call(self,index,types,*args):
        table=C.cast(self.p,C.POINTER(C.POINTER(P))).contents
        f=C.WINFUNCTYPE(C.c_int32,P,*types)(table[index])
        hr=f(self.p,*args)
        check(hr)
        return hr
    def release(self):
        if self.p:
            self.call(2,[])
            self.p=P()
    def __enter__(self): return self
    def __exit__(self,*args): self.release()

def create(clsid,iid,typ=COM):
    p=P()
    ole.CoCreateInstance(C.byref(GUID(clsid)),None,1,C.byref(GUID(iid)),C.byref(p))
    return typ(p)

class Values(COM):
    def set32(self,k,v): self.call(9,[C.POINTER(KEY),U32],C.byref(k),v)
    def setstr(self,k,v): self.call(7,[C.POINTER(KEY),C.c_wchar_p],C.byref(k),v)
    def setguid(self,k,v): self.call(27,[C.POINTER(KEY),C.POINTER(GUID)],C.byref(k),C.byref(GUID(v)))
    def setcollection(self,k,p): self.call(33,[C.POINTER(KEY),P],C.byref(k),p.p)
    def get(self,k):
        v=PV()
        self.call(6,[C.POINTER(KEY),C.POINTER(PV)],C.byref(k),C.byref(v))
        try: return decode(v)
        finally: ole.PropVariantClear(C.byref(v))
    def all(self):
        n=U32()
        self.call(3,[C.POINTER(U32)],C.byref(n))
        out={}
        for i in range(n.value):
            k=KEY('00000000-0000-0000-0000-000000000000',0);v=PV()
            self.call(4,[U32,C.POINTER(KEY),C.POINTER(PV)],i,C.byref(k),C.byref(v))
            try: out[str(uuid.UUID(bytes_le=bytes(k.guid.data)))+':'+str(k.pid)]=decode(v)
            finally: ole.PropVariantClear(C.byref(v))
        return out

def decode(v):
    if v.vt in (19,3,10): return v.v[0]&0xffffffff
    if v.vt in (20,21): return v.v[0]
    if v.vt==31: return C.wstring_at(v.v[0]) if v.v[0] else ''
    if v.vt==11: return bool(v.v[0]&0xffff)
    if v.vt==72: return str(uuid.UUID(bytes_le=C.string_at(v.v[0],16)))
    if v.vt==0x1011: return C.string_at(v.v[1],v.v[0]&0xffffffff).hex()
    if v.vt==13:
        p=P()
        unknown=COM(v.v[0])
        try:
            unknown.call(0,[C.POINTER(GUID),C.POINTER(P)],C.byref(GUID('89b2e422-4f1b-4316-bcef-a44afea83eb3')),C.byref(p))
        except OSError: return {'vartype':v.vt,'interface':'unknown'}
        with COM(p) as col:
            n=U32();col.call(3,[C.POINTER(U32)],C.byref(n));out=[]
            for i in range(n.value):
                item=PV();col.call(4,[U32,C.POINTER(PV)],i,C.byref(item))
                try: out.append(decode(item))
                finally: ole.PropVariantClear(C.byref(item))
            return out
    return {'vartype':v.vt,'raw':bytes(v).hex()}

def values(): return create('0c15d503-d017-47ce-9016-7b3f978721cc','6848f6f2-3155-4f86-b6f5-263eeeab3143',Values)
COMMON='f0422a9c-5dc8-4440-b5bd-5df28835658a'
EXT='4d545058-1a2e-4106-a357-771e0819fc56'
CLIENT='204d9f0c-2292-4080-9f42-40664e70f859'

def send(device,cmd):
    p=P();device.call(4,[U32,P,C.POINTER(P)],0,cmd.p,C.byref(p));return Values(p)
