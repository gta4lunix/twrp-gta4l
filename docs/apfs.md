<!--
SPDX-License-Identifier: Apache-2.0
Provenance: original reconstruction document; see CREDITS.md.
-->

# APFS support (read-only)

The recovery image includes a read-only APFS driver for pulling logs and files
off APFS volumes. It is a userspace FUSE driver (`apfs-fuse`), not a kernel
module, because the stock Samsung kernel enforces signed modules and has no APFS
driver.

## Use

From the TWRP terminal or `adb shell`:

```sh
# Scan block devices for a container and mount its first volume.
mount-apfs

# Or name the device and mountpoint explicitly.
mount-apfs /dev/block/by-name/userdata /mnt/apfs

# Second volume in the container.
mount-apfs /dev/block/by-name/userdata /mnt/apfs -v 1

# FileVault volume; apfs-fuse prompts for the password/recovery key.
mount-apfs /dev/block/by-name/userdata /mnt/apfs -r

# Unmount.
umount-apfs /mnt/apfs
```

The default mountpoint is `/mnt/apfs/<device-name>`. `mount-apfs` creates it.
It scans `/dev/block/by-name/*`, `/dev/block/sd*` and `/dev/block/mmcblk*` for
the APFS `NXSB` signature at offset 32. The APFS driver is read-only; use
`apfs-fuse` directly for its full option list.

## Limits

- **Read-only.** It cannot write, repair or fsck an APFS volume. To change
  files, rebuild the image on the host and write the whole partition.
- TWRP's Mount screen does not list APFS volumes; use the commands above.
- UniXNU's current userdata image starts with a `SHNGROOT` wrapper, not a raw
  APFS container. Extract or unwrap the APFS container (or use a loop offset)
  before mounting it with `apfs-fuse`.
- FileVault volumes need the password or Personal Recovery Key. Fusion drives
  and firmlinks are not supported.
- The driver parses untrusted media in userspace. A malformed image can crash
  `apfs-fuse`, but not the kernel.

## Build

`scripts/build.sh` calls `scripts/fetch-apfs.sh`, which clones the pinned
source from <https://github.com/sgan81/apfs-fuse> (commit
`66b86bd525e8cb90f9012543be89b1f092b75cf3`) and its `lzfse` submodule into the
staged TWRP device tree. The GPL-2.0 source is not tracked in this repository.
`device/samsung/gta4l/Android.mk` builds it against the `libfuse-lite` FUSE 2
library already provided by the recovery's ntfs-3g package and links bzip2
statically. `scripts/verify-reference.py` checks that the final ramdisk
contains an executable `/system/bin/apfs-fuse`.

The build applies the tracked patch
`patches/apfs-fuse/0001-twrp-libfuse-lite.patch` (GPL-2.0-or-later), which
switches the file to the FUSE 2 low-level API, flattens the include paths and
adds the modification notice required by the GPL.

Host-side check performed during reconstruction: `apfsutil` from the same
source read a 32 MB UniXNU `OwnerData` fixture and reported its `OwnerData`
volume. On the tablet, `apfs-fuse` mounted the same fixture read-only at
`/mnt/apfs-test`, listed `private-dir/` and `root/`, and unmounted cleanly.
`mount-apfs` / `umount-apfs` repeated the test successfully. The larger
tablet userdata image is a `SHNGROOT` wrapper, not a raw APFS container, so it
must be unwrapped or extracted before `apfs-fuse` can read it. See
[validation.md](validation.md).

## Credits

- `sgan81/apfs-fuse`, GPL-2.0-or-later, commit
  `66b86bd525e8cb90f9012543be89b1f092b75cf3`.
- `lzfse`, BSD-3-Clause, submodule commit
  `e634ca58b4821d9f3d560cdc6df5dec02ffc93fd`.
- `libfuse-lite` from LineageOS `android_external_ntfs-3g`, LGPLv2, revision
  `7471d6403640f1cd0878cc2c87279571a497bcb7`.
