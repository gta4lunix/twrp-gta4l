#!/usr/bin/env bash
#
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: original reconstruction helper; see CREDITS.md.
#
# Downloads the public TWRP 3.7.1_12 gta4l reference image from SourceForge,
# verifies its published hashes, and unpacks the kernel, DTB, DTBO and ramdisk.
# The downloaded material stays in out/reference and is never tracked.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

REFERENCE_URL="https://sourceforge.net/projects/spider-team/files/Custom%20Recoverys/gta4l%2Bgta4lwifi/TeamWin%20Recovery%20Project%20%28TWRP%29/Stable/twrp-3.7.1_12-0-gta4l.img.tar/download"
TAR_PATH="$REFERENCE_DIR/twrp-3.7.1_12-0-gta4l.img.tar"
IMG_PATH="$REFERENCE_DIR/recovery.img"
UNPACKED_DIR="$REFERENCE_DIR/unpacked"
RAMDISK_DIR="$REFERENCE_DIR/ramdisk"

require_cmd curl
require_cmd tar
require_cmd gzip
require_cmd cpio
require_cmd python3
require_cmd sha256sum

mkdir -p "$REFERENCE_DIR"

if [ ! -f "$TAR_PATH" ] || [ "$(sha256 "$TAR_PATH")" != "$REFERENCE_TAR_SHA256" ]; then
  echo "Downloading the public reference image..."
  tmp="$TAR_PATH.part"
  attempt=1
  while [ "$attempt" -le 5 ]; do
    if curl -L --fail --retry 5 --retry-all-errors --retry-delay 5 \
      --continue-at - -A 'twrp-gta4l-reconstruction/1.0' \
      -o "$tmp" "$REFERENCE_URL"; then
      break
    fi
    rc=$?
    echo "download attempt $attempt failed (curl exit $rc); resuming..." >&2
    attempt=$((attempt + 1))
    sleep 5
  done
  if [ "$attempt" -gt 5 ] || [ ! -s "$tmp" ]; then
    echo "resume failed; restarting the download from scratch" >&2
    rm -f "$tmp"
    curl -L --fail --retry 10 --retry-all-errors --retry-delay 5 \
      -A 'twrp-gta4l-reconstruction/1.0' \
      -o "$tmp" "$REFERENCE_URL"
  fi
  mv "$tmp" "$TAR_PATH"
fi
check_sha "$TAR_PATH" "$REFERENCE_TAR_SHA256"

if [ ! -f "$IMG_PATH" ] || [ "$(sha256 "$IMG_PATH")" != "$REFERENCE_IMG_SHA256" ]; then
  echo "Extracting recovery.img from the reference tar..."
  tar --no-same-owner -xOf "$TAR_PATH" recovery.img > "$IMG_PATH.part"
  mv "$IMG_PATH.part" "$IMG_PATH"
fi
check_sha "$IMG_PATH" "$REFERENCE_IMG_SHA256"

rm -rf "$UNPACKED_DIR"
mkdir -p "$UNPACKED_DIR"
python3 "$REPO_ROOT/tools/unpack_bootimg.py" \
  --boot_img "$IMG_PATH" \
  --out "$UNPACKED_DIR" >/dev/null

rm -rf "$RAMDISK_DIR"
mkdir -p "$RAMDISK_DIR"
gzip -dc "$UNPACKED_DIR/ramdisk" | (cd "$RAMDISK_DIR" && cpio -idm --quiet)

[ -f "$RAMDISK_DIR/system/etc/recovery.fstab" ] || die "reference ramdisk has no recovery.fstab"
[ -f "$RAMDISK_DIR/system/etc/twrp.flags" ] || die "reference ramdisk has no twrp.flags"
[ -f "$RAMDISK_DIR/prop.default" ] || die "reference ramdisk has no prop.default"

echo "Reference image ready in $REFERENCE_DIR"
echo "  image  $(sha256 "$IMG_PATH")"
echo "  kernel $(sha256 "$UNPACKED_DIR/kernel")"
echo "  dtb    $(sha256 "$UNPACKED_DIR/dtb")"
echo "  dtbo   $(sha256 "$UNPACKED_DIR/recovery_dtbo")"
