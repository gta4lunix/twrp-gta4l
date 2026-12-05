<!--
SPDX-License-Identifier: Apache-2.0
Provenance: original reconstruction document; see CREDITS.md.
-->

# EROFS support (read-only, Android)

The stock Samsung kernel has `CONFIG_EROFS_FS` disabled and enforces module
signatures (`CONFIG_MODULE_SIG_FORCE=y`, `CONFIG_MODVERSIONS=y`). An unsigned
`erofs.ko` therefore cannot be loaded. TWRP mounts Android EROFS partitions
read-only through `erofsfuse`, a userspace FUSE driver built from the AOSP
`external/erofs-utils` source and TWRP's FUSE 2 library.

## What it covers

- EROFS system/vendor/product/odm and other EROFS block devices, including the
  dm-linear logical partitions that TWRP creates from the Android `super`
  partition.
- The existing `erofs` entries in `recovery.fstab` are used; they are read-only
  and kept out of Wipe/Format.
- Mount, unmount, file manager, `adb pull` and file-based backup work through
  the FUSE mount.
- The kernel is unchanged, so AVB, the stock kernel signature and the existing
  boot path are untouched.

## Limits

- Read-only. There is no EROFS format or `mkfs.erofs`, and EROFS partitions are
  not offered in Wipe/Format.
- The AOSP `erofs-utils` build here enables LZ4 compression. LZMA, DEFLATE and
  ZSTD compressed images need those libraries added to the `erofsfuse` build.
- The mount is a FUSE mount, not a kernel mount. Kernel-level consumers (AVB
  verification, `set_partition_data`, direct kernel `mount()` users) do not see
  it; file access and TWRP's file paths do.
- Android only. UniXNU userdata continues to use APFS; see [apfs.md](apfs.md).

## Build

`external/erofs-utils` is part of the pinned TWRP manifest.
`device/samsung/gta4l/Android.mk` builds `erofsfuse` from
`external/erofs-utils/fuse` and `external/erofs-utils/lib`, linking
`libfusetwrp` (TWRP's FUSE 2 library) and `liblz4`. No new prebuilt blob is
tracked.

`patches/twrp/0001-apfs-dual-mode.patch` adds the EROFS mount branch: when the
detected filesystem (or the fstab type) is `erofs` and
`/system/bin/erofsfuse` exists, TWRP runs

```sh
/system/bin/erofsfuse -o ro <device> <mountpoint>
```

and verifies the mount before returning. `erofsfuse` daemonizes after the
mount is live, so TWRP's synchronous mount call returns. The same patch marks
`erofs` partitions non-wipable.

`scripts/verify-reference.py` checks that the built ramdisk contains an
executable `system/bin/erofsfuse`.

## Verification

The `gta4l` image was tested with a small EROFS fixture on the tablet:

```sh
mkdir -p /mnt/erofs-test
erofsfuse -o ro /tmp/erofs-test.img /mnt/erofs-test
mount | grep erofs-test
# erofsfuse on /mnt/erofs-test type fuse.erofsfuse (ro,...)
cat /mnt/erofs-test/hello.txt
umount /mnt/erofs-test
```

The root listed files and a symlink, the contents were readable, a write
failed with `Read-only file system`, and unmounting left no daemon. `blkid`
reports `TYPE="erofs"` for the fixture, which is how TWRP selects the erofs
mount branch when the fstab lists both ext4 and erofs lines.

