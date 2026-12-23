"""Bounded Canon factory-session test, with explicit allowed commands.

Defaults to initiating then terminating an event-procedure session only.
No FAEXE upload, NVM update, boot flag, card flag or format command exists here.
Wire format reconstructed from LST.dll 0x100031d0, 0x100087d0, 0x10003460.
"""
from wpd_probe import *
import argparse,datetime,struct

def parameters(nums):
    col=create('08a99e2f-6d6d-4b80-af5a-baf2bcbe4cb9','89b2e422-4f1b-4316-bcef-a44afea83eb3')
    for num in nums:
        pv=PV();pv.vt=19;pv.v[0]=num
        col.call(5,[C.POINTER(PV)],C.byref(pv))
    return col

class Factory:
    def __init__(self,device,log): self.device=device;self.log=log
    def command(self,command,fields):
        with values() as cmd:
            cmd.setguid(KEY(COMMON,1001),EXT);cmd.set32(KEY(COMMON,1002),command)
            for pid,kind,v in fields:
                k=KEY(EXT,pid)
                if kind=='u32':cmd.set32(k,v)
                elif kind=='u64':cmd.call(13,[C.POINTER(KEY),C.c_uint64],C.byref(k),v)
                elif kind=='str':cmd.setstr(k,v)
                elif kind=='params':
                    with parameters(v) as col:cmd.setcollection(k,col)
                elif kind=='bytes':
                    data=(C.c_ubyte*len(v)).from_buffer_copy(v)
                    cmd.call(29,[C.POINTER(KEY),P,U32],C.byref(k),data,len(v))
            with send(self.device,cmd) as result:r=result.all()
        hr=r.get(COMMON+':1003',0)
        self.log.append({'stage':command,'results':r})
        if hr&0x80000000:raise OSError('WPD command result 0x%08x'%hr)
        return r
    def data_out(self,opcode,data,params=()):
        if opcode not in (0x9050,0x905c,0x9052):raise ValueError('Operation not allowed')
        self.log.append({'operation':hex(opcode),'parameters':list(params),'data_hex':data.hex()})
        r=self.command(14,[(1001,'u32',opcode),(1002,'params',params),(1007,'u64',len(data))])
        context=r.get(EXT+':1006')
        if not context:return r
        try:
            r=self.command(16,[(1006,'str',context),(1010,'u32',len(data)),(1012,'bytes',data)])
            if r.get(EXT+':1011')!=len(data):raise IOError('Short transfer')
        finally:
            end=self.command(17,[(1006,'str',context)])
        return end
    def no_data(self,opcode):
        if opcode not in (0x9051,0x905d):raise ValueError('Operation not allowed')
        self.log.append({'operation':hex(opcode)})
        return self.command(12,[(1001,'u32',opcode),(1002,'params',[])])


def device_ids():
    with create('0af10cec-2ecd-4b92-9581-34f6ae0637f3','a1567595-4c2f-4574-a6fa-ecef917b9a40') as manager:
        n=U32();manager.call(3,[P,C.POINTER(U32)],None,C.byref(n))
        arr=(P*n.value)();manager.call(3,[P,C.POINTER(U32)],arr,C.byref(n));ids=[]
        for ptr in arr:ids.append(C.wstring_at(ptr));ole.CoTaskMemFree(ptr)
    ids=[s for s in ids if 'vid_04a9&pid_3314' in s.lower()]
    return ids

def open_camera(expected_id=None):
    ids=device_ids()
    if len(ids)!=1:raise RuntimeError('Expected exactly one connected R5m2')
    if expected_id is not None and ids[0]!=expected_id:
        raise RuntimeError('Camera changed since selection')
    device=create('728a21c5-3d9e-48d7-9810-864848f0f404','625e2df8-6392-4cf0-9ad1-3cfa5f17775c')
    with values() as client:
        client.setstr(KEY(CLIENT,2),'R5m2 firmware backup research')
        client.set32(KEY(CLIENT,9),0xc0000000)
        device.call(3,[C.c_wchar_p,P],ids[0],client.p)
    return device
