<!--
SPDX-License-Identifier: Apache-2.0
Provenance: original reconstruction document; see CREDITS.md.
-->

# Public hosting

“Public” in this repository means the **git-tracked source and documentation
only**. The working directory is not a public release.

## Safe to publish

These are tracked and are part of the public source export:

- `device/samsung/gta4l/` makefiles, text configuration and the tracked
  `mount-apfs`/`umount-apfs` helper scripts
- `scripts/`, `tools/`, `docs/`, `manifests/`, `patches/`
- `README.md`, `CREDITS.md`, `NOTICE`, `LICENSE`
- the GitHub Actions workflow

Build a tracked-files-only archive with:

```sh
git ls-files -z | tar --null --no-recursion -T - \
  --owner=0 --group=0 --numeric-owner \
  -czf /tmp/twrp-gta4l-source.tar.gz
```

Inspect it with `tar -tzf` before uploading. The workspace also has local
policy and export helpers outside this public tree; they are optional.

## Never publish

- `out/reference/` — reference image, unpacked ramdisk, import manifest
- `device/samsung/gta4l/prebuilt/Image.gz`, `dtb.img`, `dtbo.img`
- `device/samsung/gta4l/recovery/root/vendor/**`
- imported binaries under `device/samsung/gta4l/recovery/root/system/bin/**`
  (the tracked `mount-apfs` and `umount-apfs` helper scripts are source and are
  allowed)
- `device/samsung/gta4l/recovery/root/system/lib64/**`
- `device/samsung/gta4l/recovery/root/system/etc/init/**`
- `device/samsung/gta4l/recovery/root/system/etc/vintf/**`
- built `*.img`, `*.tar`, `*.tar.md5`, `*.zip`
- local TWRP checkouts, logs and device dumps

These are gitignored, but copying the directory or uploading a ZIP would
include them. Use a tracked-files-only export, not a folder upload.

## Built images

The built recovery image is **not** a public source release:

- it contains Samsung/QCOM proprietary vendor blobs and touch firmware;
- it contains the stock Samsung GPLv2 kernel;
- it may contain vendor build strings;
- TWRP itself includes GPLv3/Apache-2.0 components.

The Actions workflow leaves `upload_artifact` off by default. If an image is
uploaded as a temporary artifact, download, verify and delete it with
`scripts/fetch-ci-image.sh`; artifacts use one-day retention as a backstop.
Do not leave a built image on a public repository.

If you ever distribute an image, provide the corresponding source: the pinned
TWRP manifest, apfs-fuse at its pinned commit plus
`patches/apfs-fuse/`, and Samsung's SM-T505 kernel source page. Review the
vendor blob terms first.

## Attribution handles

`CREDITS.md` contains public GitHub project URLs/handles and the public
`YFMARCO` build label. These are public upstream identities, not usernames, account names, SSH
targets or machine names from this machine, and they are required for
attribution. No sanitization is needed.

## Pre-publish checklist

```sh
git ls-files -z | tar --null --no-recursion -T - \
  --owner=0 --group=0 --numeric-owner \
  -czf /tmp/twrp-gta4l-source.tar.gz
tar -tzf /tmp/twrp-gta4l-source.tar.gz | less
```

Confirm the archive has no `out/`, no `prebuilt/` binaries, no `vendor/`
blobs, no `*.img` or `*.tar`, and no private identifiers. Run the workspace
policy checks from [AGENTS.md](../AGENTS.md) before publishing.
