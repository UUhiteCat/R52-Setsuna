"""Lazy nativePeek32 WPD adapter. No upload payload, Poke or arbitrary event API."""
from pathlib import Path
from contextlib import contextmanager
import sys,json,datetime
from protocol import encode,HANDSHAKE,allowed_packet
from transport_provenance import _register_real_wpd_transport,_finish_real_wpd_transport,_record_wpd_read
O=Path(__file__).resolve().parent;WORK=O.parent/'usb'
@contextmanager
def open_transport(journal_path):
    # Imported only by an explicit future --run; default plans and simulation
    # tests never import WPD, open a camera or enumerate devices.
    sys.path.insert(0,str(WORK))
    from wpd_factory import Factory,open_camera,ole,EXT
    from r5m2_service_check import Journal
    class NativePeekOnly(Factory):
        policy=None
        service_ended=False
        def packet_allowed(self,op,data,params=()):return self.policy is not None and allowed_packet(self.policy,op,data,params)
        def data_out(self,op,data,params=()):return self._packet(op,data,params)
        def no_data(self,op):
            if op!=0x905D:raise ValueError('Only service termination is allowed')
            return super().no_data(op)
        def _packet(self,op,data,params=()):
            if not self.packet_allowed(op,data,params):raise ValueError('Outside exact read-only version/phase allowlist')
            self.log.append(dict(operation=hex(op),parameters=list(params),data_hex=data.hex(),read_only_native_event=True))
            r=self.command(14,[(1001,'u32',op),(1002,'params',params),(1007,'u64',len(data))]);context=r.get(EXT+':1006')
            if not context:raise RuntimeError('No WPD event transfer context')
            r=self.command(16,[(1006,'str',context),(1010,'u32',len(data)),(1012,'bytes',data)])
            if r.get(EXT+':1011')!=len(data):raise RuntimeError('Short native event packet')
            r=self.command(17,[(1006,'str',context)])
            if r.get(EXT+':1003')!=0x2001:raise RuntimeError('Unexpected native event result')
            return r
        def _scalar(self,body):
            v=self._packet(0x9052,body,(0,0)).get(EXT+':1004',[])
            if len(v)!=1:raise RuntimeError('Expected one native u32 response')
            return v[0]
        def begin(self):
            for body in HANDSHAKE:self._packet(0x905C,body)
        def native_peek32(self,a):
            value=self._scalar(encode('Peek32',[a]));_record_wpd_read(self,'main',a,value);return value
        def initialize_factory_ipc(self):return self._scalar(encode('InitializeFactoryIPC',[]))
        def secondary_peek32(self,a):
            value=self._scalar(encode('ExecuteEventProcFactoryIPC',['Peek32',1,a]));_record_wpd_read(self,'diva',a,value);return value
        def end(self):
            r=self.no_data(0x905D)
            if r.get(EXT+':1003')!=0x2001:raise RuntimeError('Service termination failed')
            self.service_ended=True
    journal=Journal(Path(journal_path));ole.CoInitializeEx(None,0)
    try:
        with open_camera() as dev:
            adapter=NativePeekOnly(dev,journal)
            _register_real_wpd_transport(adapter,journal_path,open_camera,Factory)
            try:yield adapter
            finally:
                # Termination only, including on identity mismatch or refusal.
                try:adapter.end();dev.call(8,[])
                finally:_finish_real_wpd_transport(adapter)
    finally:ole.CoUninitialize()
