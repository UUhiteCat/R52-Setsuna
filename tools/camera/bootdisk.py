"""Portable FW132 first-use helper. No USB IO without --run.

Uses original K494 SetBootDisk, never raw flash Poke or ROM export.
New portable bootstrap is offline-reviewed, not hardware-qualified on a fresh FW132 body.
"""
import argparse, datetime, hashlib, json, os, sys, threading
from pathlib import Path
HERE = Path(__file__).resolve().parent
CANARIES = [(0xe0b2f744,0xb94bdc00),(0xe0613c44,0xd08fe0d4),
            (0xe150f330,0x91088273),(0xe0e3a24c,0x94176a1d)]
S1_CANARIES = [(0xe0100104,0xe0c635cc),(0xe0100124,0xe0c90624),(0xe0100130,0xe0d12aa8)]
IDLE_ZERO = [0x27abdc,0x27abe4,0x27ac08,0x230b7c]
MAIN_FLAG = 0xe7ff8004
S1_FLAG = 0xe3ff8004

def parse():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('action', choices=['status','enable','disable'])
    p.add_argument('--run',action='store_true')
    p.add_argument('--camera-id',help='Physical body serial from operator; paired with WPD PnP ID in receipt')
    p.add_argument('--expected-wpd-id',help='Require the device from the preceding status check')
    p.add_argument('--out',type=Path,help='New HOST directory for this session')
    p.add_argument('--camera-cardless-idle',action='store_true')
    p.add_argument('--accept-unvalidated-fw132-bootstrap',action='store_true')
    return p,p.parse_args()

def main():
    p,a=parse()
    if not a.run:
        print(json.dumps({'offline':True,'action':a.action,'firmware':'1.3.2',
          'persistent_write':a.action!='status','fresh_FW132_bootflag_hardware_validated':False,
          'required':'Read the installation or uninstall guide linked in README.md; --run requires a cardless idle camera and new host output.'}))
        return
    if not a.camera_id or not a.out or not a.camera_cardless_idle:
        p.error('--camera-id, --out and --camera-cardless-idle are required')
    if a.action!='status' and not a.accept_unvalidated_fw132_bootstrap:
        p.error('FW132 first-use mutation is not hardware-qualified; explicit acknowledgement required')
    if a.out.exists(): p.error('--out must be a new host directory (never reuse another body backup)')
    if a.out.resolve().drive.upper() not in ('C:','D:','E:','F:','G:'):
        p.error('Use a known internal host disk C: through G:, not the camera/card')
    # Imports load Windows DLLs only after the explicit live action.
    sys.path.insert(0,str(HERE/'usb'))
    from r5m2_module_check import ModuleCheck,encode,open_camera,ole
    from r5m2_service_check import Journal
    from wpd_factory import device_ids
    payload=(HERE/'usb/K494.original.bin').read_bytes()
    if hashlib.sha256(payload).hexdigest()!='3c1d90bbfeddbfc83aa46957d2f0a36fa4373df2b740121d79c0dd86dd70c565':
        raise RuntimeError('Original K494 identity mismatch')
    allowed_main={x for x,_ in CANARIES}|set(range(MAIN_FLAG-4,MAIN_FLAG+28,4))|set(IDLE_ZERO)
    allowed_s1=set(range(S1_FLAG-4,S1_FLAG+28,4))|{x for x,_ in S1_CANARIES}
    class FirstUse(ModuleCheck):
        def allowed_packet(self,op,data,params):
            if op==0x905c and not params:
                return data in [encode('saitamatch',[v]) for v in ('gunmafukaya',479572,2564816)]
            if op==0x905a:
                return a.action!='status' and params==(0,len(self.payload)) and data==self.upload_body
            if op!=0x9052 or params!=(0,0): return False
            packets=[encode('Peek32',[v]) for v in allowed_main]
            packets += [encode(n,[]) for n in ('FA_AllActivate','IsFactoryMode','InitializeFactoryIPC')]
            packets += [encode('ExecuteEventProcFactoryIPC',['IsFactoryMode',0])]
            packets += [encode('ExecuteEventProcFactoryIPC',['Peek32',1,v]) for v in allowed_s1]
            if a.action!='status':
                packets += [encode(n,[]) for n in ('TerminateAdjustmentSystem','InitializeAdjustmentSystem')]
                packets += [encode('SetBootDisk',[int(a.action=='enable')])]
            return data in packets
        def snapshot(self):
            return {'main':[self.event('Peek32',[v]) for v in range(MAIN_FLAG-4,MAIN_FLAG+28,4)],
                    's1':[self.event('ExecuteEventProcFactoryIPC',['Peek32',1,v]) for v in range(S1_FLAG-4,S1_FLAG+28,4)]}
    a.out.mkdir(parents=True)
    log=Journal(a.out/'usb.jsonl')
    result={'camera_id_operator':a.camera_id,'firmware':'1.3.2','action':a.action,
            'completed':False,'service_ended':False,'fresh_FW132_bootstrap_validated':False,
            'snapshot_scope':'32 bytes per CPU around BootDisk; NOT a full NVM backup'}
    def save():
        (a.out/'receipt.json').write_text(json.dumps(result,indent=2)+'\n',encoding='utf8')
    def timeout():
        result['error']='120 second deadline: stopped; do not retry automatically';save();os._exit(124)
    timer=threading.Timer(120,timeout);timer.daemon=True
    ole.CoInitializeEx(None,0);timer.start()
    try:
        ids=device_ids()
        if len(ids)!=1: raise RuntimeError('Connect exactly one R52')
        if a.expected_wpd_id is not None and ids[0]!=a.expected_wpd_id:
            raise RuntimeError('Camera changed since selection')
        result['wpd_device_id']=ids[0];save()
        with open_camera(expected_id=ids[0]) as dev:
            f=FirstUse(dev,log,payload)
            for v in ('gunmafukaya',479572,2564816):f.data_out(0x905c,encode('saitamatch',[v]))
            for addr,wanted in CANARIES:
                if f.event('Peek32',[addr])!=wanted: raise RuntimeError('FW132 canary mismatch; STOP')
            for addr in IDLE_ZERO:
                if f.event('Peek32',[addr])!=0: raise RuntimeError('Camera not idle; STOP before IPC')
            f.event('FA_AllActivate',expected={0});f.event('IsFactoryMode',expected={0})
            f.event('InitializeFactoryIPC',expected={0})
            f.event('ExecuteEventProcFactoryIPC',['IsFactoryMode',0],expected={0})
            for addr,wanted in S1_CANARIES:
                if f.event('ExecuteEventProcFactoryIPC',['Peek32',1,addr])!=wanted:
                    raise RuntimeError('S1 FW132 canary mismatch; STOP before mutation')
            before=f.snapshot();result['before']=before;save()
            flags=[before[k][1] for k in ('main','s1')]
            if flags[0]!=flags[1] or flags[0] not in (0,0xffffffff):
                raise RuntimeError('Unexpected/mismatched BootDisk flags; no mutation')
            desired=0xffffffff if a.action=='enable' else 0
            if a.action!='status' and flags[0]!=desired:
                f.data_out(0x905a,f.upload_body,(0,len(payload)))
                f.event('TerminateAdjustmentSystem',expected={0,23})
                f.event('InitializeAdjustmentSystem',expected={0})
                result['mutation_requested']=True;save()
                f.event('SetBootDisk',[int(a.action=='enable')],expected={0})
                f.event('TerminateAdjustmentSystem',expected={0})
                after=f.snapshot();result['after']=after;save()
                for cpu in ('main','s1'):
                    expected=before[cpu].copy();expected[1]=desired
                    if after[cpu]!=expected: raise RuntimeError('BootDisk or adjacent word mismatch; STOP')
            else:
                result['mutation_requested']=False
                result['note']='status only or requested flag already set; no persistent write'
            f.no_data(0x905d);dev.call(8,[]);result['service_ended']=True;result['completed']=True
    except Exception as exc:
        result['error']=repr(exc)
        result['cleanup_requests_after_error']=False
    finally:
        timer.cancel();ole.CoUninitialize();save()
    print(json.dumps(result,indent=2))
    if not result['completed']:raise SystemExit(1)
if __name__=='__main__':main()
