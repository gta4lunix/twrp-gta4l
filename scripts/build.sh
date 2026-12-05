#!/usr/bin/env bash
#
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: original reconstruction helper; see CREDITS.md.
#
# Stages the device tree into a TWRP 12.1 checkout, builds recovery.img, and
# packages the Odin tar. Set VARIANT to gta4l (default) or gta4lwifi.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

VARIANT="${VARIANT:-gta4l}"
TWRP_DIR="${TWRP_DIR:-$HOME/twrp-12.1}"
OUT_DIR="${OUT_DIR:-$REPO_ROOT/out}"
JOBS="${JOBS:-$(nproc)}"

case "$VARIANT" in
  gta4l|gta4lwifi) ;;
  *) die "VARIANT must be gta4l or gta4lwifi" ;;
esac

require_cmd rsync
require_cmd python3
require_cmd git

if [ ! -f "$DEVICE_DIR/prebuilt/Image.gz" ]; then
  "$SCRIPT_DIR/import-reference.sh"
fi

if [ ! -f "$TWRP_DIR/build/envsetup.sh" ]; then
  TWRP_DIR="$TWRP_DIR" "$SCRIPT_DIR/fetch-twrp.sh"
fi

echo "Staging device tree into $TWRP_DIR/device/samsung/gta4l..."
mkdir -p "$TWRP_DIR/device/samsung/gta4l"
rsync -a --delete --exclude .git "$DEVICE_DIR/" "$TWRP_DIR/device/samsung/gta4l/"

# The generic QCOM tree ships a larger decrypt rc than the gta4l reference.
# Override its crypto rc files with the gta4l reference-trimmed copies so the
# qcom_decrypt package installs the same service set as the public image.
if [ -d "$TWRP_DIR/device/qcom/twrp-common" ]; then
  cp "$DEVICE_DIR/recovery/root/init.recovery.qcom_decrypt.rc" \
     "$TWRP_DIR/device/qcom/twrp-common/crypto/init.recovery.qcom_decrypt.rc"
  cp "$DEVICE_DIR/recovery/root/init.recovery.qcom_decrypt.fbe.rc" \
     "$TWRP_DIR/device/qcom/twrp-common/crypto_fbe/init.recovery.qcom_decrypt.fbe.rc"
fi

# Fetch the pinned GPL-2.0 APFS userspace sources into the staged device tree.
TWRP_DIR="$TWRP_DIR" "$SCRIPT_DIR/fetch-apfs.sh"

# Apply the tracked TWRP modifications for the dual-mode APFS Mount entries.
TWRP_PATCH="$REPO_ROOT/patches/twrp/0001-apfs-dual-mode.patch"
[ -f "$TWRP_PATCH" ] || die "TWRP patch is missing: $TWRP_PATCH"
if git -C "$TWRP_DIR/bootable/recovery" apply --check "$TWRP_PATCH" 2>/dev/null; then
  git -C "$TWRP_DIR/bootable/recovery" apply "$TWRP_PATCH"
  echo "Applied TWRP APFS dual-mode patch"
elif git -C "$TWRP_DIR/bootable/recovery" apply --reverse --check "$TWRP_PATCH" 2>/dev/null; then
  echo "TWRP APFS dual-mode patch is already applied"
else
  die "TWRP APFS dual-mode patch does not apply to $TWRP_DIR/bootable/recovery"
fi

export BUILD_USERNAME=android-build
export BUILD_HOSTNAME=build-host
export LC_ALL=C
export ALLOW_MISSING_DEPENDENCIES=true

cd "$TWRP_DIR"
# AOSP envsetup/lunch reference variables that may be unset. Keep nounset off
# for the build environment; errexit still stops on a failed command.
set +u
# shellcheck disable=SC1091
. build/envsetup.sh
lunch "twrp_${VARIANT}-eng"
mka recoveryimage -j"$JOBS"
set -u

PRODUCT_OUT="$TWRP_DIR/out/target/product/gta4l"
[ -f "$PRODUCT_OUT/recovery.img" ] || die "build did not produce $PRODUCT_OUT/recovery.img"

mkdir -p "$OUT_DIR/images"
BUILT_IMAGE="$OUT_DIR/images/twrp-${VARIANT}.img"
cp "$PRODUCT_OUT/recovery.img" "$BUILT_IMAGE"

if [ -d "$TWRP_DIR/.repo" ]; then
  repo manifest -r -o "$OUT_DIR/manifest-pinned.xml" >/dev/null 2>&1 || true
fi

"$SCRIPT_DIR/package-odin.sh" "$BUILT_IMAGE" "$VARIANT" "$OUT_DIR/images"

if [ -d "$REFERENCE_DIR/unpacked" ]; then
  python3 "$SCRIPT_DIR/verify-reference.py" \
    --image "$BUILT_IMAGE" \
    --variant "$VARIANT" \
    --reference-dir "$REFERENCE_DIR" \
    --avbtool "$DEVICE_DIR/tools/avbtool.py"
fi

echo "Built image: $BUILT_IMAGE"
echo "SHA-256: $(sha256 "$BUILT_IMAGE")"
