#!/usr/bin/env bash
#
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: original reconstruction helper; see CREDITS.md.
#
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DEVICE_DIR="$REPO_ROOT/device/samsung/gta4l"
REFERENCE_DIR="${REFERENCE_DIR:-$REPO_ROOT/out/reference}"

die() {
  echo "error: $*" >&2
  exit 1
}

require_cmd() {
  command -v "$1" >/dev/null 2>&1 || die "required command not found: $1"
}

sha256() {
  sha256sum "$1" | awk '{print $1}'
}

check_sha() {
  local file="$1"
  local expected="$2"
  local actual
  actual="$(sha256 "$file")"
  [ "$actual" = "$expected" ] || die "sha256 mismatch for $file: expected $expected, got $actual"
}

REFERENCE_TAR_SHA256="32c464ad9ca3a7955591195eb2a25cbcede2adf10d26289adbc3f22e33dedb91"
REFERENCE_IMG_SHA256="f380c3f3e884403c6ec475274a149c9b885a01d8eb4e261ed818c1333c7ace6f"
REFERENCE_KERNEL_SHA256="3d3219f170c8280a01aad1c0952c4a7e0b1410c4bb730a5a552aa1062615106f"
REFERENCE_DTB_SHA256="df893522eb2a5a127ab328278646bf93eb61dbcc95d46fbf5e884175118255ec"
REFERENCE_DTBO_SHA256="111c566dae190cdda993d9ac5b0a03fdbf49043d8a215f5bab8f9600d76db1b7"
