"""Build V7.0's 8 KiB S1 getter module from readable assembly and parameter data.

No application BIN, device access, Canon ROM, or legacy checkout is read here.
The fixed native addresses in the source are specific to EOS R5 Mark II FW1.3.2.
"""
import argparse,hashlib,json,struct,subprocess,tempfile
from pathlib import Path

HERE=Path(__file__).resolve().parent
EXPECTED='4b5a87fb25ff9e0b3486ea68a0c01d15a7f7258a72b842ae50717226e59fc1ed'

def build(llvm):
    params=json.loads((HERE/'getters_parameters.json').read_text(encoding='utf-8'))
    assert params['schema']==1 and params['geometry']==[6112,3224]
    assert len(params['head'])==12 and len(params['direct16_words'])==626
    assert len(params['accepted_format_tuples'])==7 and len(params['direct18_overrides'])==31
    with tempfile.TemporaryDirectory() as temporary:
        work=Path(temporary);obj=work/'getters.o';elf=work/'getters.elf';flat=work/'getters.bin'
        subprocess.run([llvm/'clang','--target=arm-none-eabi','-mcpu=cortex-a9','-mthumb','-c',HERE/'s1_getters_code.S','-o',obj],check=True)
        subprocess.run([llvm/'ld.lld','-T',HERE/'getters_code.ld','--entry=getters_start',obj,'-o',elf],check=True)
        subprocess.run([llvm/'llvm-objcopy','-O','binary','--only-section=.getters',elf,flat],check=True)
        code=flat.read_bytes()
    assert len(code)==0x1f66
    output=bytearray(0x2000);output[:len(code)]=code
    for offset in (0x400,0x1000):struct.pack_into('<12I',output,offset,*params['head'])
    direct16=params['direct16_words'];direct17=direct16.copy()
    for row in params['direct17_overrides']:
        offset=int(row['offset'],16)
        assert offset%4==0 and 0<=offset<2504
        direct17[offset//4]=int(row['value'],16)
    struct.pack_into('<626I',output,0x440,*direct16)
    struct.pack_into('<626I',output,0x1040,*direct17)
    for i,row in enumerate(params['accepted_format_tuples']):struct.pack_into('<3I',output,0xeb8+12*i,*row)
    for i,row in enumerate(params['direct18_overrides']):
        offset=int(row['offset'],16)
        assert offset%4==0 and 0<=offset<2504
        struct.pack_into('<2I',output,0x1d00+8*i,offset,int(row['value'],16))
    assert hashlib.sha256(output).hexdigest()==EXPECTED,'V7.0 getter reproduction differs'
    return bytes(output)

if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--llvm',type=Path,required=True)
    parser.add_argument('--out',type=Path,required=True)
    args=parser.parse_args()
    blob=build(args.llvm.resolve())
    args.out.parent.mkdir(parents=True,exist_ok=True);args.out.write_bytes(blob)
    print(json.dumps(dict(status='PASS',bytes=len(blob),sha256=hashlib.sha256(blob).hexdigest(),application_BIN_input=False)))
