#!/usr/bin/env bash
#
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: original reconstruction helper; see CREDITS.md.
#
# Waits for a CI run, downloads the available image artifacts, verifies their
# reports and deletes the artifacts only after every available image is safely
# stored locally. Images stay under out/ci/<run>/<variant>.
#
# usage: scripts/fetch-ci-image.sh --run <run-id> [--variant both|gta4l|gta4lwifi] [--dest DIR]
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

REPO_SLUG="${REPO_SLUG:-gta4lunix/twrp-gta4l}"
RUN=""
VARIANTS="gta4l gta4lwifi"
DEST=""

usage() {
  echo "usage: $0 --run <run-id> [--variant both|gta4l|gta4lwifi] [--dest DIR]" >&2
}

while [ "$#" -gt 0 ]; do
  case "$1" in
    --run) RUN="${2:?}"; shift 2 ;;
    --variant)
      case "${2:?}" in
        both|all) VARIANTS="gta4l gta4lwifi" ;;
        gta4l|gta4lwifi) VARIANTS="$2" ;;
        *) usage; exit 2 ;;
      esac
      shift 2
      ;;
    --dest) DEST="${2:?}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) usage; exit 2 ;;
  esac
done

[ -n "$RUN" ] || { usage; exit 2; }
require_cmd gh
require_cmd python3

DEST="${DEST:-$REPO_ROOT/out/ci/$RUN}"
mkdir -p "$DEST"

artifact_names() {
  gh api "repos/$REPO_SLUG/actions/runs/$RUN/artifacts" --jq '.artifacts[].name'
}

delete_artifact() {
  local name="$1" id
  id="$(gh api "repos/$REPO_SLUG/actions/runs/$RUN/artifacts" \
    --jq ".artifacts[] | select(.name==\"$name\") | .id" | head -n1)"
  if [ -n "$id" ]; then
    gh api -X DELETE "repos/$REPO_SLUG/actions/artifacts/$id" >/dev/null
    echo "deleted artifact $name (id $id)"
  else
    echo "artifact $name is already absent"
  fi
}

echo "Waiting for run $RUN..."
run_ok=1
if ! gh run watch "$RUN" -R "$REPO_SLUG" --exit-status --interval 30; then
  run_ok=0
  echo "run $RUN reported failure; processing any available artifacts" >&2
fi

available="$(artifact_names || true)"
downloaded=0
failed=0
delete_list=""

for variant in $VARIANTS; do
  artifact="twrp-$variant"
  if ! printf '%s\n' "$available" | grep -qx "$artifact"; then
    echo "artifact $artifact is not present; skipping"
    continue
  fi

  variant_dir="$DEST/$variant"
  mkdir -p "$variant_dir"
  if ! gh run download "$RUN" -R "$REPO_SLUG" -n "$artifact" -D "$variant_dir"; then
    echo "could not download $artifact" >&2
    failed=1
    continue
  fi

  IMG="$variant_dir/out/images/twrp-$variant.img"
  if [ ! -f "$IMG" ]; then
    echo "image missing from $artifact" >&2
    failed=1
    continue
  fi

  echo "image $variant: $IMG"
  echo "  sha256: $(sha256 "$IMG")"
  echo "  size:   $(stat -c%s "$IMG")"

  REPORT="$variant_dir/out/verify-reference.txt"
  if [ -f "$REPORT" ]; then
    if grep -q '^FAIL' "$REPORT"; then
      echo "verify report for $variant contains failures" >&2
      failed=1
      continue
    fi
    echo "  verify: $(grep -c '^PASS' "$REPORT") passed, 0 failed"
  fi

  if [ -f "$REFERENCE_DIR/recovery.img" ]; then
    if ! python3 "$SCRIPT_DIR/verify-reference.py" \
        --image "$IMG" \
        --variant "$variant" \
        --reference-dir "$REFERENCE_DIR" \
        --avbtool "$DEVICE_DIR/tools/avbtool.py" \
        --report "$variant_dir/verify-downloaded.txt"; then
      echo "local verification failed for $variant" >&2
      failed=1
      continue
    fi
  fi

  downloaded=$((downloaded + 1))
  delete_list="$delete_list $artifact"
done

if [ "$failed" -ne 0 ]; then
  echo "not deleting public artifacts: not every available image was downloaded and verified" >&2
  exit 1
fi

if [ "$downloaded" -eq 0 ]; then
  die "no image artifacts were available for run $RUN"
fi

# Every available image is now local and verified. Only now remove the public
# artifacts, so a failed or interrupted download can never leave us without a
# copy.
for artifact in $delete_list; do
  delete_artifact "$artifact"
  if gh api "repos/$REPO_SLUG/actions/runs/$RUN/artifacts" \
      --jq ".artifacts[] | select(.name==\"$artifact\") | .id" | grep -q .; then
    die "artifact $artifact is still present after deletion"
  fi
done

echo "downloaded $downloaded image artifact(s); public artifacts deleted"
if [ "$run_ok" -eq 0 ]; then
  echo "warning: CI run reported failure; available images are local" >&2
  exit 1
fi
