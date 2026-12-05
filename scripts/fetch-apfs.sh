#!/usr/bin/env bash
#
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: original reconstruction helper; fetches the GPL-2.0 apfs-fuse
# sources from their upstream repository. See CREDITS.md.
#
# Fetches the pinned apfs-fuse source into the staged TWRP device tree so the
# recovery build can compile a read-only APFS FUSE driver. The source is not
# tracked in this repository.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

TWRP_DIR="${TWRP_DIR:-$HOME/twrp-12.1}"
APFS_REPO="https://github.com/sgan81/apfs-fuse.git"
APFS_REV="66b86bd525e8cb90f9012543be89b1f092b75cf3"
DEST="$TWRP_DIR/device/samsung/gta4l/apfs-fuse"

require_cmd git

mkdir -p "$(dirname "$DEST")"
if [ -d "$DEST/.git" ] && [ "$(git -C "$DEST" rev-parse HEAD)" = "$APFS_REV" ]; then
  :
else
  echo "Fetching apfs-fuse $APFS_REV..."
  rm -rf "$DEST"
  git clone -q "$APFS_REPO" "$DEST"
  git -C "$DEST" checkout -q --detach "$APFS_REV"
  git -C "$DEST" submodule update --init --recursive -q
fi

actual="$(git -C "$DEST" rev-parse HEAD)"
[ "$actual" = "$APFS_REV" ] || die "apfs-fuse is at $actual, expected $APFS_REV"

# The recovery build links against the FUSE 2 low-level library already built
# from external/ntfs-3g (libfuse-lite). That library has no fusermount binary
# and no fuse_daemonize(), so use the FUSE2 path, flatten the include paths and
# stay in the foreground (recovery is already the foreground process).
sed -i \
  -e 's|#include <fuse/fuse.h>|#include <fuse.h>|' \
  -e 's|#include <fuse/fuse_lowlevel.h>|#include <fuse_lowlevel.h>|' \
  -e 's/fuse_daemonize(0);/\/\/ fuse_daemonize(0); not available in libfuse-lite/' \
  "$DEST/apfsfuse/ApfsFuse.cpp"

[ -f "$DEST/3rdparty/lzfse/src/lzfse_decode.c" ] || die "lzfse submodule is missing"

echo "apfs-fuse ready in $DEST"
