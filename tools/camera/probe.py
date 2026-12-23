"""Read-only FW1.3.2 camera probe. Default: print plan; --run opens USB."""
from pathlib import Path
from datetime import datetime,timezone
import argparse,json,sys
HERE=Path(__file__).resolve().parent
ROOT=HERE.parents[1]
MAIN={0xe0b2f744:0xb94bdc00,0xe0613c44:0xd08fe0d4}
S1={0xe0100104:0xe0c635cc,0xe0100130:0xe0d12aa8}
IDLE={0x27abdc,0x27abe4,0x27ac08,0x230b7c}
class Policy:
 def __init__(self):
  self.phase='main';self.main_canaries=set(MAIN);self.main_allowed=IDLE|{0xe7ff8004}
  self.diva_canaries=set(S1);self.s1_fixed={0xe3ff8004};self.s1_dynamic=set()
 def allow_native(self,a):return self.phase=='main' and a in self.main_canaries|self.main_allowed
 def allow_ipc(self):return self.phase=='ipc'
 def allow_secondary(self,a):return self.phase=='s1' and a in self.diva_canaries|self.s1_fixed
def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('--run',action='store_true');p.add_argument('--s1',action='store_true');p.add_argument('--camera-idle',action='store_true');a=p.parse_args()
 if a.s1 and a.run and not a.camera_idle:p.error('--s1 requires --camera-idle after recording has finished')
 if not a.run:
  print(json.dumps({'offline':True,'firmware':'1.3.2','Main_reads':7,'S1_reads':3 if a.s1 else 0,'device_writes':False}));return
 sys.path.insert(0,str(HERE/'readonly_backend'))
 from wpd_readonly import open_transport
 out=ROOT/'local/camera'/datetime.now(timezone.utc).strftime('%Y%m%dT%H%M%S.%fZ');out.mkdir(parents=True)
 result={'completed':False,'firmware':'1.3.2'};transport=None
 try:
  with open_transport(out/'transport.jsonl') as transport:
   transport.policy=Policy();transport.begin()
   for addr,value in MAIN.items():assert transport.native_peek32(addr)==value,'FW132 Main canary mismatch'
   idle={hex(addr):transport.native_peek32(addr) for addr in sorted(IDLE)};result['idle']=idle
   result['Main_BootDisk']=hex(transport.native_peek32(0xe7ff8004))
   if a.s1:
    assert not any(idle.values()),'Recording active or transitioning'
    transport.policy.phase='ipc';assert transport.initialize_factory_ipc()==0
    transport.policy.phase='s1'
    for addr,value in S1.items():assert transport.secondary_peek32(addr)==value,'FW132 S1 canary mismatch'
    result['S1_BootDisk']=hex(transport.secondary_peek32(0xe3ff8004))
   transport.policy.phase='closed'
  result['completed']=transport.service_ended
 except Exception as exc:result['error']=repr(exc)
 result['service_ended']=bool(transport and transport.service_ended)
 (out/'result.json').write_text(json.dumps(result,indent=2)+'\n')
 print(json.dumps({'result':str(out/'result.json'),**result}))
 if not result['completed']:raise SystemExit(1)
if __name__=='__main__':main()
