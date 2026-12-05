<!--
SPDX-License-Identifier: Apache-2.0
Provenance: original reconstruction document; see CREDITS.md.
-->

# Agent and contributor instructions

## Read first

- [README.md](README.md)
- [docs/build.md](docs/build.md)
- `../twrp-gta4l-extras/.opencode/rules/privacy.md` (workspace policy, outside this tree)
- [docs/hosting.md](docs/hosting.md)
- [CREDITS.md](CREDITS.md)
- [docs/provenance.md](docs/provenance.md)

## Privacy (strict)

- Never commit usernames, account names, SSH targets, machine names, hostnames,
  e-mail addresses, IP addresses, absolute home paths, device serial numbers,
  IMEI/MEID, Android IDs, MAC/Bluetooth addresses or other unique identifiers
  from this machine or the owner's environment.
- Raw evidence stays in `out/reference/` or another private store. Never
  commit the reference image, device dump, GPT, logs, imported blobs,
  prebuilts or built images.
- Public upstream project handles and URLs are allowed for attribution; they
  are not local machine identities.
- Before every commit run the workspace checks, which are intentionally kept
  outside this public tree:
  `../twrp-gta4l-extras/scripts/privacy-check.sh` and
  `../twrp-gta4l-extras/scripts/credit-check.sh`. Require no unexplained
  output.
- If private data was already committed, stop and report the refs/commits.
  Rewriting published history requires explicit owner approval and a backup.

The policy rules and checkers are deliberately outside this repository. Do not
copy them back into the public tree.

## Credits

- Every source used or consulted belongs in [CREDITS.md](CREDITS.md), with its
  revision/URL and license.
- Every tracked file belongs in [docs/provenance.md](docs/provenance.md).
- New or derived files must keep upstream copyright/license headers and add an
  SPDX identifier plus a provenance note.
- Do not remove or weaken credits.

## Build and validation

- Use the scripts. Do not hand-edit imported blobs, prebuilts or generated
  files.
- Local flow: `fetch-reference.sh` → `import-reference.sh` →
  `fetch-twrp.sh` → `build.sh`.
- CI: run the `Build TWRP gta4l` workflow and select `gta4l`, `gta4lwifi` or
  `both`.
- On a public repository, image artifacts are public. Download and delete them
  with `scripts/fetch-ci-image.sh`; never leave one uploaded.
- Never commit prebuilts, vendor blobs, firmware, `out/`, images or archives.
- Record build and hardware results in [docs/validation.md](docs/validation.md).

## Device safety

- Never flash, wipe or reboot the tablet.
- TWRP stays on `RECOVERY`; an EFS/CPEFS backup is required.
- Only the owner may approve a write or a boot.
- Do not add device-specific identifiers to make a test easier.

## Changes

- Keep `README.md` minimal; put detail in `docs/`.
- Use `../twrp-gta4l-extras/scripts/public-export.sh` for anything that will be public.
- Do not rewrite published history on your own initiative.
