"""Build the recovered V7.0 source components without a frozen application BIN."""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

import build_cfg
from fw132_cache import prepare

ROOT = Path(__file__).resolve().parents[1]
SOURCES = ROOT / "project/v70_source"
MAIN = "AUTOEXEC.BIN"
S1 = "S1_AUTOEXEC.BIN"
sys.path.insert(0, str(SOURCES))
import fw132

INPUTS = {"main": fw132.MAIN, "diva": fw132.DIVA}
LAYOUT = {
    MAIN: {
        "main-bootstrap.bin": (0, 0x2000, "55089461b21fbad568ac46f2094ab4d1ce3b9dfde8f1da19d9581e469a1b22f0"),
        "early.bin": (0xb0000, 0x2000, "124359e7561d03a9989637bd4be465343d6854c14f12f8b15e4d63a9adab8cb1"),
        "main-runtime.bin": (0x88000, 0x5000, "0bcedd7333621e40dd57e72c44e6b64e5fdb8fa7152ff89d22363b332419cde0"),
        "main-shared.bin": (0xaf800, 0x800, "50328093490ff21f00d0d2fe2ab4e9a67c01c7c06c87692ad6c00fb1d794351e"),
        "main-playback.bin": (0xb4000, 0x8000, "656952b0e621c2c222a0a31b0f35ad60be7e942dc91aa4333f761d1e188afbf9"),
        "main-burst.bin": (0x140000, 0x8000, "0ac304a946c763b5dd116c5ea806354c0442d3555a5d150074bd53a044c49532"),
        "main-full-og.bin": (0x48000, 0x40000, "642e722114f53b2fc8a1bbc134690a0bf7cae97e714e608d4fac679638062b7c"),
        "main-late.bin": (0xa8000, 0x7800, "e8bc1e92d95931d9c65330cb1ee29810cba365164ab5dd9fefb7f8dee094005c"),
        "hq_stage_gateway.bin": (0x39c00, 0x200, "83bd0c0ad38f3d620c86cf7937cf9f7258bc1f427d2b1d5001d6483fa215779e"),
        "hq_generic_view.bin": (0x24000, 0x10c, "be6fcd7ebce885fb1c2a0067c189dd080c3b74e33351a90d1ba4398f56f1f69c"),
        "hq_inline_view.bin": (0x24300, 0x10c, "fb0e7f3a9ed86eaddee5a3d36294adf95cc535051fa2d5fd6083bdaccdff409a"),
        "hq_scheduler.bin": (0xf100, 0x4c, "0d97e2019388aebb20c5f3abadbd68ec15a43dc6dcfeed33d1f8ad933f5d7b31"),
        "hq-menu-runtime.bin": (0x11000, 0x5000, "57ea2ef12fbeef98692394a34b64f5c73071c215763b7a877166c02337958681"),
        "hq-publisher.bin": (0xb2000, 0x2000, "91e3b5eb4428fe1d16fff373ee16c5dec500da4e3a2937566d87cc801995bfe5"),
        "hq-recognition.bin": (0xbe600, 0x19c, "7bb40e2c6cb32e735539568097788670799fcb1521bb212c81b52829b13d03b2"),
        "recognition-draw.bin": (0xbe000, 0x600, "7b29384fc4c7c741791e0efb8e18d1d9c0119041ded99e9420b8395f83dc5ddb"),
        "recognition-projection.bin": (0xbe800, 0x800, "155fe35e054036bf1f1934a26a7a851c4bf17416608736db7f74cb6596b7f36c"),
        "binned-breathing-0.bin": (0xc1000, 0x4c0, "5b45fca33df4320ac03c61019754907281f2f467b86176b6772969bdae8ff7f8"),
        "binned-breathing-1.bin": (0x101000, 0x4c0, "5b45fca33df4320ac03c61019754907281f2f467b86176b6772969bdae8ff7f8"),
    },
    S1: {
        "s1-full-startup.bin": (0, 0xa00, "a44afe4a6aac53e0ee5e8240e3e3abb738d35a29a3e307b34d2bb2f03c424a25"),
        "s1-gate.bin": (0xa00, 0x370, "beda220b0f37cd79a01646c776b79507e0870da485b25c2b53c1a131deb9de3b"),
        "s1-proxy.bin": (0xc438, 0x3c8, "b1e79182f2db50c4450ca1cd36aa5604faf26c622075d0ff4234d4fe2f3422bb"),
        "s1-proxy-installer-lo.bin": (0xd70, 0x270, "cbb028be841113b505fe7105370a478bbfa57ec891d1264d72eee115d5a37342"),
        "s1-proxy-installer-hi.bin": (0x10e0, 0x120, "d747c3ed5e84a49a384bae7cdfd62749e8bdf9b87a43f1e3dca19b1edf25a47f"),
        "s1-proxy-bootstrap.bin": (0x1098, 0x48, "a9498eb118a9dc3a05a4a23a859d8f1a08b2941f15e94d12545bf81a6ebc0f01"),
        "s1-policy.bin": (0xfe0, 0x20, "93fbb9dc1a6e14c9d175c05b06fc41fe55784a0bd59b99714cced301ab49bbab"),
        "s1-hq-loader.bin": (0x1000, 0x98, "1a910cfc1cfdaa7f7254fa6c5f13f1b29c9c743a123b1cc16ec4f97f4ecb6ba4"),
        "s1-hq-resident-boot.bin": (0x1200, 0x1000, "e2f02ff4c9b459d2402e58391a131833ebc677fdd01ef0019815ea8787170c86"),
        "s1-getters.bin": (0x2200, 0x2000, "4b5a87fb25ff9e0b3486ea68a0c01d15a7f7258a72b842ae50717226e59fc1ed"),
        "s1-repair.bin": (0x4200, 0x2000, "d34dc690e85d8fad447802bbe680d1bd8487255644eb1b1c7656d52e79963efb"),
        "s1-common.bin": (0x6200, 0x2000, "7c8434546eda478a563e9b7e1a05c19f11799ef32f683af3648c1a8c318f4fba"),
        "s1-binned-startup.bin": (0x8200, 0xa00, "2e5aab058bf9e27876fef2577f0afc3cfb2e8a2d7e32df064de6d465013f4752"),
        "s1-binned-append.bin": (0x8c00, 0xc00, "71435ff17f4617f47023c22d71b1f26073493e6d9dd42ce67132cbcb29ce6f0c"),
        "s1-movie-monitor.bin": (0x9800, 0x2000, "8026e17ba8456841eaef4639b074cb4387a27b5114130b584743d8989fd0beec"),
        "s1-playback-trace.bin": (0xb800, 0x200, "1f126913092ea1da17924d2ed9d534bde956cd6c075267b7d3d6c9a835e1ea5b"),
        "s1-playback-drop.bin": (0xba00, 0x200, "4dfb8e58da248d21c952b776ce9fbb4da80413583a182b9899e2639369f3ee1f"),
        "s1-playback-install.bin": (0xbc00, 0x480, "9391032fd85ca77532fc853ad7d154fb1225a8cc035c29592084d56fced55657"),
        "s1-waveform.bin": (0xc080, 0x380, "660cfdff4fbf58171480c50abc35b5d46666cdf07de836ea8832f86820311dd2"),
        "s1-playback-rate.bin": (0xc400, 0x38, "92da6cb61d9207b7703dda462ffc5f134495e9013a944096c45e2083837b53b1"),
    },
}


def compile_py(path, *args):
    subprocess.run([sys.executable, "-X", "utf8", ROOT / path, *args], check=True)


def load_script(name, file):
    spec = importlib.util.spec_from_file_location(name, file)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def build_pages(rom, out):
    sys.path.insert(0, str(SOURCES))
    import binned_pages
    import hq_pages
    import main_shadow_pages

    regions = {}
    for builder in (hq_pages, main_shadow_pages, binned_pages):
        expected = json.loads((SOURCES / (builder.__name__ + "_v70.json")).read_text(encoding="utf-8"))
        output = builder.build(rom)
        if output.keys() != expected.keys():
            raise ValueError(f"V7.0 page set differs in {builder.__name__}")
        for name, (offset, data) in output.items():
            wanted = expected[name]
            if offset != int(wanted["offset"], 16):
                raise ValueError(f"V7.0 page placement differs for {name}")
            (out / name).write_bytes(data)
            regions[name] = (offset, wanted["bytes"], wanted["sha256"])
    return regions


def build_binned(zig, rom, work, out):
    sys.path.insert(0, str(SOURCES))
    import binned_runtime

    files, layout = binned_runtime.build(zig, rom, work)
    for name, data in files.items():
        (out / name).write_bytes(data)
    return layout


def compile_assembly(llvm, work, out):
    elf = work / "assembly.elf"
    objects = []
    for name in ("hq_helpers", "main_early"):
        obj = work / (name + ".o")
        subprocess.run([llvm / "clang", "--target=aarch64-none-elf", "-c",
                        SOURCES / (name + ".S"), "-o", obj], check=True)
        objects.append(obj)
    subprocess.run([llvm / "ld.lld", "-T", SOURCES / "hq_helpers.ld", *objects, "-o", elf], check=True)
    for name in ("hq_stage_gateway", "hq_generic_view", "hq_inline_view", "hq_scheduler", "early"):
        subprocess.run([llvm / "llvm-objcopy", "-O", "binary", "--only-section=." + name, elf,
                        out / (name + ".bin")], check=True)


def compile_main_extras(zig, llvm, work, out):
    publisher = load_script("v70_publisher", ROOT / "project/main_v64_pal_c1/hq_input/build_publisher.py")
    fine = load_script("v70_fine_helpers", ROOT / "project/v69_live_fine/build.py")
    code = bytearray(publisher.build())
    # The V7.0 publisher verifies the accepted HQ resident bank on startup.
    # Bind the two constants for that exact release bank.
    for offset, checksum in ((0xd0, 0x5b786dc6), (0xe0, 0x2a0648d0)):
        code[offset:offset + 8] = fine.checksum_words(checksum)
    (out / "hq-publisher.bin").write_bytes(code)

    route = ROOT / "project/og_recognition_v65_c6"
    geometry = ROOT / "project/hq_recognition_fw132"
    elf = work / "recognition.elf"
    subprocess.run([
        zig, "cc", "-target", "aarch64-freestanding-none", "-Oz", "-ffreestanding",
        "-fno-builtin", "-fno-stack-protector", "-mgeneral-regs-only", "-fno-pie", "-nostdlib",
        "-Wl,--entry=recognition_route_entry", "-Wl,--script=" + str(SOURCES / "recognition_route.ld"),
        "-I", geometry, route / "route.S", route / "recognition_route.c",
        geometry / "hq_recognition.c", "-o", elf,
    ], check=True)
    subprocess.run([llvm / "llvm-objcopy", "-O", "binary", "--only-section=.text", elf,
                    out / "hq-recognition.bin"], check=True)
    obj, elf = work / "recognition-display.o", work / "recognition-display.elf"
    subprocess.run([llvm / "clang", "--target=aarch64-none-elf", "-c", SOURCES / "main_recognition_display.S",
                    "-o", obj], check=True)
    subprocess.run([llvm / "ld.lld", "-T", SOURCES / "main_recognition_display.ld", obj, "-o", elf], check=True)
    for name, section in (("recognition-draw", "rec_draw"), ("recognition-projection", "rec_projection")):
        subprocess.run([llvm / "llvm-objcopy", "-O", "binary", "--only-section=." + section, elf,
                        out / (name + ".bin")], check=True)

    frame = ROOT / "project/v69_og_breathing"
    obj, elf = work / "frame.o", work / "frame.elf"
    subprocess.run([llvm / "clang", "--target=aarch64-none-elf", "-Oz", "-ffreestanding",
                    "-fno-builtin", "-mgeneral-regs-only", "-mno-outline-atomics", "-c",
                    frame / "fix.c", "-o", obj], check=True)
    subprocess.run([llvm / "ld.lld", "-T", frame / "fix.ld", obj, "-o", elf], check=True)
    subprocess.run([llvm / "llvm-objcopy", "-O", "binary", "--only-section=.text", elf,
                    out / "binned-breathing-0.bin"], check=True)
    shutil.copyfile(out / "binned-breathing-0.bin", out / "binned-breathing-1.bin")


def compile_s1(zig, llvm, diva, work, out):
    proxy = load_script("v70_proxy", ROOT / "project/og_proxy_reboot_c5/build.py")
    resident, symbols = proxy.build_object(work, llvm)
    installer = (work / "install.bin").read_bytes()
    bootstrap = (work / "bootstrap.bin").read_bytes()
    if len(installer) > 0x390 or len(bootstrap) > 0x48:
        raise ValueError("S1 proxy exceeds its existing slots")
    records = load_script("v70_records", SOURCES / "main_prefix.py")
    outputs = {
        "s1-proxy.bin": resident,
        "s1-proxy-installer-lo.bin": installer[:0x270].ljust(0x270, b"\0"),
        "s1-proxy-installer-hi.bin": installer[0x270:].ljust(0x120, b"\0"),
        "s1-proxy-bootstrap.bin": bootstrap.ljust(0x48, b"\0"),
        "s1-policy.bin": records.control_record(0x42434752, 0x52474801, 0xc800),
    }
    active = load_script("v70_s1_active", SOURCES / "s1_active.py")
    outputs.update(active.build(zig, llvm, work / "active", symbols))
    getters = load_script("v70_s1_getters", SOURCES / "s1_getters/build_getters.py")
    repair = load_script("v70_s1_repair", SOURCES / "s1_repair/build_repair.py")
    outputs["s1-getters.bin"] = getters.build(llvm)
    outputs["s1-repair.bin"] = repair.build(llvm, diva)
    boot = load_script("v70_s1_hq_boot", SOURCES / "s1_hq_boot.py")
    outputs.update(boot.build(diva, outputs["s1-getters.bin"], outputs["s1-repair.bin"]))
    common = load_script("v70_s1_common", SOURCES / "s1_common.py")
    outputs["s1-common.bin"] = common.build(zig, llvm, work / "common")
    binned = load_script("v70_s1_binned", SOURCES / "s1_binned.py")
    outputs["s1-binned-append.bin"] = binned.append(llvm, work / "binned", proxy.thumb_call)
    legacy = load_script("v70_s1_legacy", SOURCES / "s1_legacy.py")
    full_boot, binned_boot = legacy.build(llvm, diva, work / "legacy", outputs["s1-binned-append.bin"])
    outputs["s1-full-startup.bin"] = full_boot
    outputs["s1-binned-startup.bin"] = binned_boot
    for name, data in outputs.items():
        (out / name).write_bytes(data)


def verify(out, additional_main):
    result = {}
    layout = {**LAYOUT, MAIN: {**LAYOUT[MAIN], **additional_main}}
    for image, regions in layout.items():
        records = []
        last = 0
        for name, (offset, size, digest) in sorted(regions.items(), key=lambda item: item[1][0]):
            data = (out / name).read_bytes()
            actual = hashlib.sha256(data).hexdigest()
            if offset < last or len(data) != size or actual != digest:
                raise ValueError(f"V7.0 component verification failed for {name}: {actual}")
            records.append({"file": name, "offset": hex(offset), "bytes": size, "sha256": digest})
            last = offset + size
        result[image] = records
    return result


def compose(out, regions, start, size):
    image = bytearray(size)
    for region in regions:
        offset = int(region["offset"], 16) - start
        if 0 <= offset < size:
            code = (out / region["file"]).read_bytes()
            image[offset:offset + len(code)] = code
    return image


def verify_binned_banks(out, regions):
    expected = "058efa87f31ed1774b8ba1582dda04d9f4dd1c3c384d6ef9e3d25df5b2b5bc5b"
    banks = []
    for start in (0xc0000, 0x100000):
        bank = compose(out, regions, start, 0x40000)
        actual = hashlib.sha256(bank).hexdigest()
        if actual != expected:
            raise ValueError(f"Full V7.0 Binned bank verification failed at {start:#x}: {actual}")
        banks.append({"offset": hex(start), "bytes": len(bank), "sha256": actual})
    return banks


def main(complete=False):
    description = "Build the complete V7.0 BIN/CFG pair from source." if complete else __doc__
    parser = argparse.ArgumentParser(description=description)
    parser.add_argument("--firmware", type=Path, help="Directory containing R5213200.FIR")
    parser.add_argument("--main-image", type=Path, help="Legacy FW132 Main input")
    parser.add_argument("--diva-image", type=Path, help="Legacy FW132 Diva input")
    parser.add_argument("--zig", type=Path, required=True, help="Zig 0.13.0 executable")
    parser.add_argument("--llvm", type=Path, required=True, help="LLVM 23 bin directory")
    parser.add_argument("--out", type=Path, required=True, help="New output directory on this PC")
    args = parser.parse_args()
    if args.main_image or args.diva_image:
        if args.firmware or not (args.main_image and args.diva_image):
            parser.error("Use --firmware or both legacy image inputs")
    else:
        try:
            args.main_image = args.diva_image = prepare(args.firmware.resolve() if args.firmware else None)
        except (OSError, ValueError, EOFError) as exc:
            parser.error(str(exc))
    main_path, diva_path, zig, llvm, out = (
        item.resolve() for item in (args.main_image, args.diva_image, args.zig, args.llvm, args.out)
    )
    main_rom = fw132.verified(main_path.read_bytes(), fw132.MAIN)
    diva_rom = fw132.verified(diva_path.read_bytes(), fw132.DIVA)
    if out.exists():
        raise FileExistsError(out)
    os.environ["PATH"] = str(llvm) + os.pathsep + os.environ["PATH"]
    with tempfile.TemporaryDirectory() as directory:
        tmp = Path(directory)
        product = tmp / "components"
        product.mkdir()
        compile_py("project/v70_source/main_prefix.py", "--main-image", main_path, "--out",
                   product / "main-bootstrap.bin")
        compile_py("project/v70_source/main_editor.py", "--main-image", main_path,
                   "--zig", zig, "--llvm", llvm, "--out", tmp / "editor")
        for built in (tmp / "editor").glob("*.bin"):
            shutil.copyfile(built, product / built.name)
        compile_py("project/main_v64_pal_c1/burst/build.py", "--main-image", main_path,
                   "--zig", zig, "--out", tmp / "burst")
        shutil.copyfile(tmp / "burst/payload.bin", product / "main-burst.bin")
        compile_assembly(llvm, tmp, product)
        compile_main_extras(zig, llvm, tmp, product)
        full = load_script("v70_main_full", SOURCES / "main_full/build_full.py")
        (product / "main-full-og.bin").write_bytes(full.build(zig, tmp / "full-og"))
        late = load_script("v70_main_late", SOURCES / "main_late/build_late.py")
        (product / "main-late.bin").write_bytes(late.build(zig, llvm, main_rom, tmp / "late"))
        compile_s1(zig, llvm, diva_rom, tmp / "proxy", product)
        hq_ui = load_script("v70_hq_ui", SOURCES / "hq_menu_runtime.py")
        (product / "hq-menu-runtime.bin").write_bytes(hq_ui.build(zig, main_rom, tmp / "hq-ui"))
        pages = build_pages(main_rom, product)
        binned = build_binned(zig, main_rom, tmp / "binned", product)
        hq = load_script("v70_main_hq", SOURCES / "main_hq/build_hq.py")
        hq_files, hq_layout = hq.build(zig, llvm, tmp / "hq")
        for name, contents in hq_files.items():
            (product / name).write_bytes(contents)
        records = verify(product, {**pages, **binned, **hq_layout})
        banks = verify_binned_banks(product, records[MAIN])
        peer = compose(product, records[S1], 0, 0xc800)
        main_image = compose(product, records[MAIN], 0, 0x148000)
        cfg = build_cfg.defaults()
        files = {MAIN: main_image, S1: peer, **cfg}
        digests = {name: hashlib.sha256(data).hexdigest() for name, data in files.items()}
        approved = json.loads((ROOT / "release/manifest.json").read_text(encoding="utf-8"))["files"]
        for name in files:
            if digests[name] != approved[name]:
                raise ValueError(f"Complete V7.0 {name} differs from the release: {digests[name]}")
        output = tmp / "firmware" if complete else product
        output.mkdir(exist_ok=True)
        for name, data in (files if complete else cfg).items():
            (output / name).write_bytes(data)
        receipt = {
            "version": "V7.0",
            "status": "SOURCE_BUILD_VERIFIED" if complete else "SOURCE_COMPONENTS_VERIFIED",
            "complete_pair": complete,
            "ready_for_card": complete,
            "inputs": INPUTS,
            "areas": records,
            "binned_banks": banks,
            "files": digests,
        }
        (output / "manifest.json").write_text(json.dumps(receipt, indent=2) + "\n", encoding="utf-8")
        shutil.copytree(output, out)
    print(f"Verified {sum(map(len, records.values()))} V7.0 component regions and all four release hashes.")
    print(f"Output: {out}")


if __name__ == "__main__":
    main()
