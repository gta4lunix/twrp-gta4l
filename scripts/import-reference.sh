#!/usr/bin/env bash
#
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: original reconstruction helper; see CREDITS.md.
#
# Populates the gitignored prebuilt and vendor paths from the reference image.
# It copies only the files listed in proprietary-files.txt plus the stock
# kernel, DTB and DTBO. No device identifiers or build-host metadata is copied.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

UNPACKED_DIR="$REFERENCE_DIR/unpacked"
RAMDISK_DIR="$REFERENCE_DIR/ramdisk"
PREBUILT_DIR="$DEVICE_DIR/prebuilt"
ROOT_DIR="$DEVICE_DIR/recovery/root"
LIST="$DEVICE_DIR/proprietary-files.txt"

[ -f "$LIST" ] || die "missing proprietary-files.txt"
[ -d "$RAMDISK_DIR" ] || "$SCRIPT_DIR/fetch-reference.sh"
[ -f "$UNPACKED_DIR/kernel" ] || die "missing unpacked kernel; run fetch-reference.sh"

check_sha "$UNPACKED_DIR/kernel" "$REFERENCE_KERNEL_SHA256"
check_sha "$UNPACKED_DIR/dtb" "$REFERENCE_DTB_SHA256"
check_sha "$UNPACKED_DIR/recovery_dtbo" "$REFERENCE_DTBO_SHA256"

mkdir -p "$PREBUILT_DIR"
install -m 0644 "$UNPACKED_DIR/kernel" "$PREBUILT_DIR/Image.gz"
install -m 0644 "$UNPACKED_DIR/dtb" "$PREBUILT_DIR/dtb.img"
install -m 0644 "$UNPACKED_DIR/recovery_dtbo" "$PREBUILT_DIR/dtbo.img"

count=0
while IFS= read -r rel; do
  case "$rel" in
    ''|'#'*) continue ;;
  esac
  src="$RAMDISK_DIR/$rel"
  [ -f "$src" ] || die "reference ramdisk is missing $rel"
  dest="$ROOT_DIR/$rel"
  case "$rel" in
    system/bin/*|vendor/bin/*) mode=0755 ;;
    *) mode=0644 ;;
  esac
  install -D -m "$mode" "$src" "$dest"
  count=$((count + 1))
done < "$LIST"

python3 - "$UNPACKED_DIR" "$RAMDISK_DIR" "$LIST" "$REFERENCE_DIR/import-manifest.json" <<'PY'
import hashlib
import json
import pathlib
import sys

unpacked, ramdisk, listing, output = map(pathlib.Path, sys.argv[1:])
files = {}
for raw in listing.read_text().splitlines():
    raw = raw.strip()
    if not raw or raw.startswith('#'):
        continue
    path = ramdisk / raw
    files[raw] = {
        'sha256': hashlib.sha256(path.read_bytes()).hexdigest(),
        'mode': '0755' if raw.startswith(('system/bin/', 'vendor/bin/')) else '0644',
    }
prebuilt = {}
for name in ('kernel', 'dtb', 'recovery_dtbo'):
    path = unpacked / name
    prebuilt[name] = hashlib.sha256(path.read_bytes()).hexdigest()
output.write_text(json.dumps({
    'reference_image_sha256': 'f380c3f3e884403c6ec475274a149c9b885a01d8eb4e261ed818c1333c7ace6f',
    'prebuilt': prebuilt,
    'files': files,
}, indent=2, sort_keys=True) + '\n')
PY

echo "Imported $count proprietary files and 3 prebuilt images into gitignored paths."
echo "Import manifest: $REFERENCE_DIR/import-manifest.json"
