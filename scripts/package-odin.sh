#!/usr/bin/env bash
#
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: original reconstruction helper; see CREDITS.md.
#
# Packages recovery.img as an Odin tar. The tar entry is owned by numeric
# uid/gid 0 so the local build user's name is not embedded in the archive.
#
set -euo pipefail

IMAGE="${1:-}"
VARIANT="${2:-gta4l}"
DEST_DIR="${3:-$(dirname "${1:-.}")}"

[ -f "$IMAGE" ] || {
  echo "error: image not found: $IMAGE" >&2
  exit 1
}
case "$VARIANT" in
  gta4l|gta4lwifi) ;;
  *) echo "error: VARIANT must be gta4l or gta4lwifi" >&2; exit 1 ;;
esac

mkdir -p "$DEST_DIR"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp "$IMAGE" "$STAGE/recovery.img"

TAR_NAME="twrp-3.7.1_12-0-${VARIANT}.img.tar"
TAR_PATH="$DEST_DIR/$TAR_NAME"
tar --owner=0 --group=0 --numeric-owner -C "$STAGE" -cf "$TAR_PATH" recovery.img
(cd "$DEST_DIR" && md5sum "$TAR_NAME" > "$TAR_NAME.md5")

echo "Odin package: $TAR_PATH"
echo "SHA-256: $(sha256sum "$TAR_PATH" | awk '{print $1}')"
