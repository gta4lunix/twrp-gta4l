#!/usr/bin/env bash
#
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: original reconstruction helper; see CREDITS.md.
#
# Waits for a CI run, downloads its image artifact, verifies the report and
# deletes the artifact. The image stays in out/ci/<run>.
#
# usage: scripts/fetch-ci-image.sh --run <run-id> [--variant gta4l] [--dest DIR]
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

REPO_SLUG="${REPO_SLUG:-gta4lunix/twrp-gta4l}"
RUN=""
VARIANT="gta4l"
DEST=""

usage() {
  echo "usage: $0 --run <run-id> [--variant gta4l|gta4lwifi] [--dest DIR]" >&2
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --run) RUN="${2:?}"; shift 2 ;;
    --variant) VARIANT="${2:?}"; shift 2 ;;
    --dest) DEST="${2:?}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) usage; exit 2 ;;
  esac
done

[ -n "$RUN" ] || { usage; exit 2; }
require_cmd gh
require_cmd python3

ARTIFACT="twrp-$VARIANT"
DEST="${DEST:-$REPO_ROOT/out/ci/$RUN}"
mkdir -p "$DEST"

delete_artifact() {
  local id
  id="$(gh api "repos/$REPO_SLUG/actions/runs/$RUN/artifacts" \
    --jq ".artifacts[] | select(.name==\"$ARTIFACT\") | .id" | head -n1)"
  if [ -n "$id" ]; then
    gh api -X DELETE "repos/$REPO_SLUG/actions/artifacts/$id" >/dev/null
    echo "deleted artifact $ARTIFACT (id $id)"
  else
    echo "artifact $ARTIFACT is already absent"
  fi
}

echo "Waiting for run $RUN..."
if ! gh run watch "$RUN" -R "$REPO_SLUG" --exit-status --interval 30; then
  echo "run $RUN did not succeed; removing any uploaded image artifact" >&2
  delete_artifact
  exit 1
fi

downloaded=0
for attempt in 1 2 3 4 5; do
  if gh run download "$RUN" -R "$REPO_SLUG" -n "$ARTIFACT" -D "$DEST"; then
    downloaded=1
    break
  fi
  echo "download attempt $attempt failed; retrying..." >&2
  sleep 10
done
[ "$downloaded" -eq 1 ] || { delete_artifact; die "could not download $ARTIFACT"; }

IMG="$DEST/out/images/twrp-$VARIANT.img"
[ -f "$IMG" ] || { delete_artifact; die "image missing from artifact: $IMG"; }

echo "image:  $IMG"
echo "sha256: $(sha256 "$IMG")"
echo "size:   $(stat -c%s "$IMG")"

REPORT="$DEST/out/verify-reference.txt"
if [ -f "$REPORT" ]; then
  if grep -q '^FAIL' "$REPORT"; then
    delete_artifact
    die "verify report contains failures"
  fi
  echo "verify: $(grep -c '^PASS' "$REPORT") passed, 0 failed"
fi

delete_artifact
if gh api "repos/$REPO_SLUG/actions/runs/$RUN/artifacts" \
    --jq ".artifacts[] | select(.name==\"$ARTIFACT\") | .id" | grep -q .; then
  die "artifact $ARTIFACT is still present after deletion"
fi

if [ -f "$REFERENCE_DIR/recovery.img" ]; then
  python3 "$SCRIPT_DIR/verify-reference.py" \
    --image "$IMG" \
    --variant "$VARIANT" \
    --reference-dir "$REFERENCE_DIR" \
    --avbtool "$DEVICE_DIR/tools/avbtool.py" \
    --report "$DEST/verify-downloaded.txt"
fi

echo "artifact deleted; image kept at $IMG"
