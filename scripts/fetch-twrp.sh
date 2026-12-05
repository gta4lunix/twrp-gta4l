#!/usr/bin/env bash
#
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: original reconstruction helper; the workflow pattern is based on
# YFMARCO-Dev/YFMARCO_Recoverys_Builder (447d16bf989f). See CREDITS.md.
#
# Fetches the TWRP 12.1 minimal manifest and the QCOM common dependencies.
# The manifest commit and QCOM commits are pinned for reproducibility.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

TWRP_DIR="${TWRP_DIR:-$HOME/twrp-12.1}"
MANIFEST_URL="https://github.com/minimal-manifest-twrp/platform_manifest_twrp_aosp.git"
MANIFEST_BRANCH="twrp-12.1"
MANIFEST_COMMIT="6dc117d9cbd08430daa16db2013560e1c4017fa8"

QCOM_COMMON_URL="https://github.com/TeamWin/android_device_qcom_common.git"
QCOM_COMMON_COMMIT="2cf934339972feb6f711e5ad182b82157269c7f3"
QCOM_TWRP_URL="https://github.com/TeamWin/android_device_qcom_twrp-common.git"
QCOM_TWRP_COMMIT="98506f7919102378c8d52ee7d6a94a867f1b4c55"
RECOVERY_URL="https://github.com/TeamWin/android_bootable_recovery.git"
RECOVERY_COMMIT="5c3d206a5eeb3d446bcda8248a405a4b278bab5c"

require_cmd git
require_cmd curl
require_cmd python3

if ! command -v repo >/dev/null 2>&1; then
  mkdir -p "$HOME/bin"
  curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o "$HOME/bin/repo"
  chmod +x "$HOME/bin/repo"
  export PATH="$HOME/bin:$PATH"
fi
require_cmd repo

mkdir -p "$TWRP_DIR"
cd "$TWRP_DIR"

if [ ! -d .repo ]; then
  echo "Initializing TWRP 12.1 tree in $TWRP_DIR..."
  repo init --depth=1 -u "$MANIFEST_URL" -b "$MANIFEST_BRANCH"
fi

# Pin the manifest to the revision whose projects produced the reference-era
# build. The project revisions inside the manifest are still branch names, but
# repo manifest -r records the exact resolved set after the sync.
git -C .repo/manifests fetch --depth=1 origin "$MANIFEST_COMMIT" >/dev/null 2>&1 || true
git -C .repo/manifests checkout --detach "$MANIFEST_COMMIT"

echo "Syncing TWRP sources..."
repo sync -j"$(nproc)" --force-sync --no-tags --no-clone-bundle --no-manifest-update

clone_at() {
  local url="$1"
  local dir="$2"
  local commit="$3"
  if [ -d "$dir/.git" ]; then
    git -C "$dir" fetch --depth=1 origin "$commit" >/dev/null 2>&1 || true
    git -C "$dir" checkout --detach "$commit"
  elif [ -e "$dir" ]; then
    die "$dir exists but is not a git checkout"
  else
    mkdir -p "$(dirname "$dir")"
    git clone "$url" "$dir"
    git -C "$dir" checkout --detach "$commit"
  fi
}

mkdir -p device/qcom
clone_at "$QCOM_COMMON_URL" device/qcom/common "$QCOM_COMMON_COMMIT"
clone_at "$QCOM_TWRP_URL" device/qcom/twrp-common "$QCOM_TWRP_COMMIT"

# Pin the recovery project so the tracked APFS dual-mode patch applies to the
# same partition.cpp/partitionmanager.cpp revision the patch was written for.
# The manifest's remote is named TeamWin, so fetch by URL instead of a remote.
if [ -d bootable/recovery/.git ]; then
  if [ "$(git -C bootable/recovery rev-parse HEAD)" != "$RECOVERY_COMMIT" ]; then
    git -C bootable/recovery fetch --depth=1 "$RECOVERY_URL" "$RECOVERY_COMMIT" >/dev/null 2>&1 || true
    git -C bootable/recovery checkout --detach "$RECOVERY_COMMIT"
  fi
else
  die "bootable/recovery is not a git checkout"
fi

mkdir -p "$REPO_ROOT/out"
repo manifest -r -o "$REPO_ROOT/out/manifest-pinned.xml" >/dev/null

echo "TWRP sources ready in $TWRP_DIR"
echo "Pinned manifest: $REPO_ROOT/out/manifest-pinned.xml"
