<!--
SPDX-License-Identifier: Apache-2.0
Provenance: original reconstruction document; see CREDITS.md.
-->

# Building

## Requirements

- Linux x86_64 host
- at least 8 CPU cores recommended
- 16 GB RAM plus swap recommended
- enough disk for the TWRP 12.1 source tree and build output (plan for 40 GB
  free; a minimal recovery-only build can be smaller)
- `git`, `repo`, `curl`, `tar`, `gzip`, `cpio`, `rsync`, Python 3
- OpenJDK 8 or 11, as required by the TWRP 12.1 branch
- the usual AOSP build packages (`bc`, `bison`, `build-essential`, `ccache`,
  `flex`, `g++-multilib`, `gcc-multilib`, `gnupg`, `gperf`, `imagemagick`,
  `lib32ncurses5-dev`, `lib32readline-dev`, `lib32z1-dev`, `libelf-dev`,
  `liblz4-tool`, `libncurses5`, `libncurses5-dev`, `libsdl1.2-dev`,
  `libssl-dev`, `libxml2`, `libxml2-utils`, `lzop`, `pngcrush`, `schedtool`,
  `squashfs-tools`, `xsltproc`, `zip`, `zlib1g-dev`)

## Local build

Use a path under `$HOME` or another neutral location; do not hardcode absolute
home paths into tracked files.

```sh
# From the repository root:
scripts/fetch-reference.sh
scripts/import-reference.sh

export TWRP_DIR="$HOME/twrp-12.1"
scripts/fetch-twrp.sh

VARIANT=gta4l scripts/build.sh
```

For the Wi-Fi variant:

```sh
VARIANT=gta4lwifi scripts/build.sh
```

The build stages `device/samsung/gta4l` into the TWRP tree, overrides the
generic QCOM decrypt rc with the gta4l reference-trimmed copies, runs
`lunch twrp_<variant>-eng` and `mka recoveryimage`, signs the image, packages
the Odin tar and runs the reference comparison.

## Preferred: GitHub Actions

Run **Build TWRP gta4l** from the Actions tab. The workflow:

1. frees disk space and adds swap;
2. downloads and verifies the public reference image;
3. imports the reference prebuilts and blobs;
4. syncs TWRP 12.1 and the pinned QCOM dependencies;
5. builds the variant selected by `variant` (`gta4l`, `gta4lwifi` or `both`;
   default `both`);
6. records the resolved source manifest with `repo manifest -r`;
7. runs the privacy and credit checks;
8. uploads artifacts only when `upload_artifact` is enabled.

`upload_artifact` is off by default because the image contains proprietary
vendor blobs. On a public repository, enable it only together with
`scripts/fetch-ci-image.sh`, which downloads the available images (both
variants by default), verifies them and deletes the artifacts immediately.
Uploads use one-day retention as a backstop:

```sh
scripts/fetch-ci-image.sh --run <run-id>
```

CI caches compiler output with `ccache` under `twrp-12.1/out/ccache`; the
first run primes the cache and later runs reuse unchanged objects. The public
reference tar is cached separately by its SHA-256.

## Build metadata

`scripts/build.sh` sets:

```sh
BUILD_USERNAME=android-build
BUILD_HOSTNAME=build-host
```

This keeps the local/CI runner's username and hostname out of the generated
props. Do not override these with private values.

## Troubleshooting

- **`repo: command not found`** — `scripts/fetch-twrp.sh` downloads the Google
  `repo` launcher into `$HOME/bin`.
- **`avbtool` not found** — the build needs AOSP `external/avb`. It is part of
  the TWRP 12.1 manifest.
- **Disk full** — remove old TWRP checkouts/build outputs or use the Actions
  workflow. Do not delete the owner's device dump.
- **QCOM decrypt packages missing** — check that
  `device/qcom/twrp-common` is the pinned TeamWin revision, not an unrelated
  tree.
- **Reference verification failures** — see [validation.md](validation.md);
  the TWRP base/timestamps may differ even when the payload matches.

## Privacy

Do not add device serials, account names, hostnames or absolute home paths to
build scripts or logs. Run the workspace policy checks described in
[AGENTS.md](../AGENTS.md) before committing.
