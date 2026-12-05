#!/usr/bin/env python3
#
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: original reconstruction helper; uses AOSP unpack_bootimg.
# See CREDITS.md.
#
"""Compare a built recovery image with the public TWRP 3.7.1_12 reference."""

import argparse
import gzip
import hashlib
import os
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import types
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO_ROOT / "tools"))
from unpack_bootimg import unpack_boot_image  # noqa: E402


def sha256(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def unpack(image: Path, outdir: Path):
    outdir.mkdir(parents=True, exist_ok=True)
    with image.open("rb") as handle:
        args = types.SimpleNamespace(boot_img=handle, out=str(outdir))
        return unpack_boot_image(args)


def extract_ramdisk(unpacked: Path, dest: Path) -> None:
    if dest.exists():
        shutil.rmtree(dest)
    dest.mkdir(parents=True)
    command = (
        f"gzip -dc {shlex.quote(str(unpacked / 'ramdisk'))} | "
        f"(cd {shlex.quote(str(dest))} && cpio -idm --quiet)"
    )
    subprocess.run(command, shell=True, check=True)


def read_list(path: Path) -> list[str]:
    result = []
    for line in path.read_text().splitlines():
        line = line.strip()
        if line and not line.startswith("#"):
            result.append(line)
    return result


def find_objdump() -> str | None:
    env = os.environ.get("LLVM_OBJDUMP")
    if env and os.access(env, os.X_OK):
        return env
    for name in ("llvm-objdump", "aarch64-linux-gnu-objdump"):
        found = shutil.which(name)
        if found:
            return found
    candidates = []
    twrp_dir = os.environ.get("TWRP_DIR")
    if twrp_dir:
        candidates.append(Path(twrp_dir) / "prebuilts/clang/host/linux-x86/bin/llvm-objdump")
    candidates.append(REPO_ROOT.parent / "twrp-12.1/prebuilts/clang/host/linux-x86/bin/llvm-objdump")
    for candidate in candidates:
        if candidate.is_file() and os.access(candidate, os.X_OK):
            return str(candidate)
    return None


def disassemble_functions(objdump: str, library: Path) -> dict[str, list[str]]:
    proc = subprocess.run(
        [objdump, "-d", "--no-show-raw-insn", str(library)],
        check=True,
        capture_output=True,
        text=True,
    )
    functions: dict[str, list[str]] = {}
    current = None
    for line in proc.stdout.splitlines():
        match = re.match(r"^[0-9a-f]+ <([^>]+)>:$", line)
        if match:
            current = match.group(1)
            functions[current] = []
        elif current is not None:
            functions[current].append(line)
    return functions


def rotation_immediate(functions: dict[str, list[str]]) -> int | None:
    for line in functions.get("_Z7gr_initv", []):
        match = re.search(r"\bmov(?:z)?\s+w4, #(0x[0-9a-fA-F]+|\d+)", line)
        if match:
            return int(match.group(1), 0)
    return None


def touch_call_sequence(functions: dict[str, list[str]]) -> list[str]:
    sequence = []
    for line in functions.get("_Z6ev_getP11input_eventi", []):
        if "gr_fb_width" in line:
            sequence.append("width")
        elif "gr_fb_height" in line:
            sequence.append("height")
    return sequence


def parse_cpio(path: Path) -> dict[str, tuple[int, int, int, bytes | None]]:
    """Return name -> (mode, uid, gid, symlink target) from a gzip newc ramdisk."""
    entries: dict[str, tuple[int, int, int, bytes | None]] = {}
    with gzip.open(path, "rb") as handle:
        while True:
            header = handle.read(110)
            if len(header) < 110:
                break
            if header[:6] not in (b"070701", b"070702"):
                raise ValueError(f"unsupported cpio magic {header[:6]!r}")
            fields = [int(header[6 + i * 8:14 + i * 8], 16) for i in range(13)]
            _, mode, uid, gid, _, _, size, _, _, _, _, namesize, _ = fields
            name = handle.read(namesize)[:-1].decode("utf-8", errors="replace")
            handle.read((-(110 + namesize)) % 4)
            data = handle.read(size)
            handle.read((-size) % 4)
            if name == "TRAILER!!!":
                break
            link = data if (mode & 0o170000) == 0o120000 else None
            entries[name] = (mode, uid, gid, link)
    return entries


def find_avbtool(explicit: str | None, twrp_dir: Path) -> str | None:
    if explicit:
        return explicit
    found = shutil.which("avbtool")
    if found:
        return found
    candidate = twrp_dir / "out/host/linux-x86/bin/avbtool"
    if candidate.exists():
        return str(candidate)
    return None


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--image", required=True, type=Path)
    parser.add_argument("--variant", default="gta4l", choices=["gta4l", "gta4lwifi"])
    parser.add_argument("--reference-dir", default=str(REPO_ROOT / "out/reference"), type=Path)
    parser.add_argument("--twrp-dir", default=os.environ.get("TWRP_DIR", str(Path.home() / "twrp-12.1")), type=Path)
    parser.add_argument("--avbtool", default=None)
    parser.add_argument("--report", default=None, type=Path)
    args = parser.parse_args()

    results: list[tuple[bool, str, str]] = []

    def add(ok: bool, name: str, detail: str = "") -> None:
        results.append((ok, name, detail))

    ref_image = args.reference_dir / "recovery.img"
    ref_unpacked = args.reference_dir / "unpacked"
    ref_ramdisk = args.reference_dir / "ramdisk"
    if not ref_image.exists() or not ref_unpacked.exists():
        print("reference image is missing; run scripts/fetch-reference.sh first", file=sys.stderr)
        return 2
    if not ref_ramdisk.exists():
        extract_ramdisk(ref_unpacked, ref_ramdisk)

    work = Path(tempfile.mkdtemp(prefix="verify-reference-", dir=str(REPO_ROOT / "out")))
    built_unpacked = work / "built-unpacked"
    built_ramdisk = work / "built-ramdisk"
    try:
        ref_info = unpack(ref_image, work / "ref-unpacked")
        built_info = unpack(args.image, built_unpacked)
        extract_ramdisk(built_unpacked, built_ramdisk)

        try:
            ref_meta = parse_cpio(ref_unpacked / "ramdisk")
            built_meta = parse_cpio(built_unpacked / "ramdisk")
        except Exception as exc:  # noqa: BLE001
            add(False, "ramdisk metadata", f"parse failed: {exc}")
            ref_meta = {}
            built_meta = {}

        if built_meta:
            bad_owner = sorted(
                name for name, (_, uid, gid, _) in built_meta.items() if uid != 0 or gid != 0
            )
            add(
                not bad_owner,
                "ramdisk ownership",
                f"non-root entries={len(bad_owner)} first={bad_owner[:5]}",
            )
            for name in ("system/bin/init", "sepolicy"):
                if name not in ref_meta or name not in built_meta:
                    add(False, f"metadata {name}", "missing from reference or built ramdisk")
                    continue
                ref_mode = ref_meta[name][0] & 0o170777
                built_mode = built_meta[name][0] & 0o170777
                add(ref_mode == built_mode, f"metadata {name}", f"ref={ref_mode:o} built={built_mode:o}")
                ref_file = ref_ramdisk / name
                built_file = built_ramdisk / name
                if ref_file.is_file() and built_file.is_file():
                    add(
                        sha256(ref_file) == sha256(built_file),
                        f"critical {name}",
                        f"ref={sha256(ref_file)[:16]} built={sha256(built_file)[:16]}",
                    )

        apfs_meta = built_meta.get("system/bin/apfs-fuse")
        add(
            apfs_meta is not None and bool(apfs_meta[0] & 0o111),
            "apfs-fuse binary",
            "missing" if apfs_meta is None else f"mode={apfs_meta[0] & 0o777:o}",
        )

        erofs_meta = built_meta.get("system/bin/erofsfuse")
        add(
            erofs_meta is not None and bool(erofs_meta[0] & 0o111),
            "erofsfuse binary",
            "missing" if erofs_meta is None else f"mode={erofs_meta[0] & 0o777:o}",
        )

        flags_file = built_ramdisk / "system/etc/twrp.flags"
        flags_text = flags_file.read_text(errors="replace") if flags_file.is_file() else ""
        add(
            "/apfs_os" in flags_text
            and "apfs_offset=0x104400" in flags_text
            and "/apfs_systemos" in flags_text
            and "apfs_offset=0x16a600000" in flags_text
            and "/data" in flags_text,
            "APFS dual-mode fstab entries",
            "missing APFS or /data entry",
        )

        recovery_binary = built_ramdisk / "system/bin/recovery"
        recovery_bytes = recovery_binary.read_bytes() if recovery_binary.is_file() else b""
        add(
            b"APFS dual-mode" in recovery_bytes
            and b"read-only APFS" in recovery_bytes
            and b"read-only EROFS" in recovery_bytes,
            "APFS/EROFS dual-mode recovery code",
            "missing dual-mode log strings",
        )

        ref_lib = ref_ramdisk / "system/lib64/libminuitwrp.so"
        built_lib = built_ramdisk / "system/lib64/libminuitwrp.so"
        if ref_lib.is_file() and built_lib.is_file():
            objdump = find_objdump()
            if not objdump:
                add(False, "libminuitwrp orientation", "llvm-objdump not found")
            else:
                try:
                    ref_functions = disassemble_functions(objdump, ref_lib)
                    built_functions = disassemble_functions(objdump, built_lib)
                    ref_rotation = rotation_immediate(ref_functions)
                    built_rotation = rotation_immediate(built_functions)
                    add(
                        ref_rotation is not None and ref_rotation == built_rotation,
                        "libminuitwrp rotation",
                        f"ref={ref_rotation} built={built_rotation}",
                    )
                    ref_touch = touch_call_sequence(ref_functions)
                    built_touch = touch_call_sequence(built_functions)
                    add(
                        ref_touch == built_touch,
                        "libminuitwrp touch",
                        f"ref={','.join(ref_touch)} built={','.join(built_touch)}",
                    )
                except Exception as exc:  # noqa: BLE001
                    add(False, "libminuitwrp orientation", f"disassembly failed: {exc}")

        for name in ("kernel", "dtb", "recovery_dtbo"):
            ref_file = ref_unpacked / name
            built_file = built_unpacked / name
            if not built_file.exists():
                add(False, f"component {name}", "missing in built image")
                continue
            add(
                sha256(ref_file) == sha256(built_file),
                f"component {name}",
                f"ref={sha256(ref_file)[:16]} built={sha256(built_file)[:16]}",
            )

        critical_fields = [
            "kernel_size",
            "page_size",
            "header_version",
            "os_version",
            "os_patch_level",
            "product_name",
            "dtb_size",
            "recovery_dtbo_size",
        ]
        for field in critical_fields:
            expected = getattr(ref_info, field, None)
            actual = getattr(built_info, field, None)
            add(expected == actual, f"header {field}", f"ref={expected} built={actual}")

        if ref_info.cmdline != built_info.cmdline:
            add(False, "header cmdline", f"ref={ref_info.cmdline!r} built={built_info.cmdline!r}")
        else:
            add(True, "header cmdline")

        listing = REPO_ROOT / "device/samsung/gta4l/proprietary-files.txt"
        for rel in read_list(listing):
            ref_file = ref_ramdisk / rel
            built_file = built_ramdisk / rel
            if not built_file.exists():
                add(False, f"ramdisk {rel}", "missing in built ramdisk")
            else:
                add(
                    sha256(ref_file) == sha256(built_file),
                    f"ramdisk {rel}",
                    f"ref={sha256(ref_file)[:16]} built={sha256(built_file)[:16]}",
                )

        root = REPO_ROOT / "device/samsung/gta4l/recovery/root"
        for tracked in sorted(root.rglob("*")):
            if not tracked.is_file():
                continue
            rel = tracked.relative_to(root)
            built_file = built_ramdisk / rel
            if not built_file.exists():
                add(False, f"config {rel}", "missing in built ramdisk")
            else:
                add(
                    sha256(tracked) == sha256(built_file),
                    f"config {rel}",
                    f"tracked={sha256(tracked)[:16]} built={sha256(built_file)[:16]}",
                )

        prop_lines = []
        system_prop = (REPO_ROOT / "device/samsung/gta4l/system.prop").read_text().splitlines()
        for line in system_prop:
            line = line.strip()
            if line and not line.startswith("#"):
                prop_lines.append(line)
        built_prop = (built_ramdisk / "prop.default").read_text(errors="replace")
        missing_props = [line for line in prop_lines if line not in built_prop]
        add(not missing_props, "system.prop block", f"missing={missing_props[:3]}")

        avbtool = find_avbtool(args.avbtool, args.twrp_dir)
        if avbtool:
            avb_cmd = [sys.executable, avbtool] if avbtool.endswith(".py") else [avbtool]
            info = subprocess.check_output(
                avb_cmd + ["info_image", "--image", str(args.image)], text=True
            )
            fields = {}
            for line in info.splitlines():
                if ":" in line:
                    key, value = line.split(":", 1)
                    fields[key.strip()] = value.strip()
            add(fields.get("Partition Name") == "recovery", "AVB partition name", fields.get("Partition Name", "missing"))
            add(fields.get("Algorithm") == "SHA256_RSA4096", "AVB algorithm", fields.get("Algorithm", "missing"))
            add(fields.get("Rollback Index") == "0", "AVB rollback index", fields.get("Rollback Index", "missing"))
            original = None
            if "Original image size" in fields:
                try:
                    original = int(fields["Original image size"].split()[0])
                except (ValueError, IndexError):
                    original = None
            if original:
                image_bytes = args.image.read_bytes()
                add(
                    image_bytes[original - 16:original] == b"SEANDROIDENFORCE",
                    "SEANDROIDENFORCE",
                    f"offset={original - 16}",
                )
            else:
                add(False, "SEANDROIDENFORCE", "could not read original image size")
        else:
            add(True, "AVB checks", "avbtool not found; skipped")

        for ok, name, detail in results:
            status = "PASS" if ok else "FAIL"
            print(f"{status}  {name}" + (f"  [{detail}]" if detail and not ok else ""))
        report = args.report or (REPO_ROOT / "out/verify-reference.txt")
        report.parent.mkdir(parents=True, exist_ok=True)
        report.write_text("\n".join(f"{'PASS' if ok else 'FAIL'}  {name}  {detail}" for ok, name, detail in results) + "\n")
        failures = [name for ok, name, _ in results if not ok]
        print(f"\n{len(results) - len(failures)} passed, {len(failures)} failed")
        return 0 if not failures else 1
    finally:
        shutil.rmtree(work, ignore_errors=True)


if __name__ == "__main__":
    raise SystemExit(main())
