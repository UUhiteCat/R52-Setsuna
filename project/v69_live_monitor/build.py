"""Assemble the live display modules and encode branch offsets."""
import importlib.util
from pathlib import Path
import subprocess

HERE = Path(__file__).resolve().parent


def builder(path):
    spec = importlib.util.spec_from_file_location(path.parent.name, path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


fine = builder(HERE.parent/'v69_live_fine/build.py')
thumb_call = builder(HERE.parent/'og_proxy_reboot_c5/build.py').thumb_call


def assemble(llvm, tmp, name, target, entry, sections, source_dir=HERE):
    obj, elf = tmp/(name+'.o'), tmp/(name+'.elf')
    subprocess.run([llvm/'clang', '--target='+target, '-c', source_dir/(name+'.S'), '-o', obj], check=True)
    subprocess.run([llvm/'ld.lld', '-T', source_dir/(name+'.ld'), '-e', entry, obj, '-o', elf], check=True)
    raw = subprocess.check_output([llvm/'llvm-nm', '-n', elf], text=True)
    syms = {row[2]: int(row[0], 16) for line in raw.splitlines() if len(row := line.split())==3}
    data = {}
    for section in sections:
        dest = tmp/(name+section+'.bin')
        subprocess.run([llvm/'llvm-objcopy', '-O', 'binary', '--only-section=.'+section, elf, dest], check=True)
        data[section] = dest.read_bytes()
    return syms, data


def branch(pc, dest, conditional=False):
    delta = (dest-pc)//4
    assert pc+4*delta==dest
    if conditional:
        assert -(1<<18)<=delta<1<<18
        return fine.word(0x54000001 | (delta & 0x7ffff)<<5)
    assert -(1<<25)<=delta<1<<25
    return fine.word(0x14000000 | (delta & 0x3ffffff))
