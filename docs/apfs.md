<!--
SPDX-License-Identifier: Apache-2.0
Provenance: original reconstruction document; see CREDITS.md.
-->

# APFS support (read-only)

The recovery image includes a read-only APFS driver for pulling logs and files
off APFS volumes. It is a userspace FUSE driver (`apfs-fuse`), not a kernel
module, because the stock Samsung kernel enforces signed modules and has no APFS
driver.

## Mount screen (dual-mode userdata)

One recovery image handles Android and UniXNU userdata. At startup TWRP reads
the first 8 bytes of `by-name/userdata`:

| Userdata starts with | Mount screen |
|---|---|
| `SHNGROOT` | **APFS OS** and **APFS SystemOS**; Android `/data` and `/storage` are hidden |
| anything else | Android `/data`; both APFS entries are hidden |
| missing or unreadable | Android `/data` |

The selected entries are normal Mount-screen checkboxes. Mount or unmount them
there, or browse them with the file manager. The APFS entries are read-only,
cannot be wiped or formatted, and are never offered in Wipe/Format. Because
UniXNU mode has no Android `/data`, TWRP keeps its session settings under
`/tmp` instead of showing a settings-storage mount error; those settings are
not persistent across reboots.

The current UniXNU userdata layout is:

| Entry | Container offset (`-s`) | Volume (`-v`) | Volume label |
|---|---|---|---|
| APFS OS | `0x104400` | 0 | `DawnUpdate21H461.J120J121J207J208OS` |
| APFS SystemOS | `0x16a600000` | 0 | `DawnUpdate21H461.J120J121J207J208SystemCryptex` |

Both containers are unencrypted. SystemOS is integrity-sealed; the driver reads
it read-only. Mount points are `/apfs_os` and `/apfs_systemos`; they stay at
one path component because TWRP's `Get_Root_Path()` truncates nested mount
points.

The **Data** volume is not an APFS container in userdata. It is a custom
`SHNGDATA` page store whose logical 6 GiB APFS image must be reconstructed from
the seed, record area and selected page slots. It has no Mount entry and is
never written by recovery.

The entries live in
`device/samsung/gta4l/recovery/root/system/etc/twrp.flags`:

```text
/apfs_os            apfs  /dev/block/bootdevice/by-name/userdata  flags=display="APFS OS";ignoreblkid;fsflags="ro,noatime,apfs_offset=0x104400,apfs_volume=0"
/apfs_systemos      apfs  /dev/block/bootdevice/by-name/userdata  flags=display="APFS SystemOS";ignoreblkid;fsflags="ro,noatime,apfs_offset=0x16a600000,apfs_volume=0"
```

`ignoreblkid` keeps the declared `apfs` type (userdata is not a standalone
APFS container). `fsflags` supplies `ro` and the container options.
`patches/twrp/0001-apfs-dual-mode.patch` adds the `apfs` mount branch, the
`SHNGROOT` detection and the non-wipable rule.

## Command line

From the TWRP terminal or `adb shell`:

```sh
# Mount the UniXNU OS volume read-only at a chosen mount point.
apfs-fuse -o ro -s 0x104400 -v 0 \
  /dev/block/bootdevice/by-name/userdata /mnt/apfs

# Mount the sealed SystemOS volume.
apfs-fuse -o ro -s 0x16a600000 -v 0 \
  /dev/block/bootdevice/by-name/userdata /mnt/apfs-system

# Or let the helper scan block devices for a container and mount it.
mount-apfs

# Unmount when done.
umount /mnt/apfs
```

The `mount-apfs` helper creates its mount point and scans
`/dev/block/by-name/*`, `/dev/block/sd*` and `/dev/block/mmcblk*` for the APFS
`NXSB` signature at offset 32. It does not know the UniXNU container offsets;
pass the device and use `apfs-fuse` directly for the OS and SystemOS containers.
The APFS driver is read-only; use `apfs-fuse` directly for its full option
list.

## Limits

- **Read-only.** It cannot write, repair or fsck an APFS volume. To change
  files, rebuild the image on the host and write the whole partition.
- Android `/data` (f2fs/ext4) is unchanged and remains mountable and wipable
  when userdata does not start with `SHNGROOT`.
- The `SHNGDATA` Data store has no Mount entry until the seed + page-overlay
  reconstruction exists. Do not write to it.
- FileVault volumes need the password or Personal Recovery Key. None of the
  current UniXNU volumes is FileVault-encrypted.
- Fusion drives and firmlinks are not supported.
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
contains an executable `/system/bin/apfs-fuse`, the two APFS fstab entries and
the dual-mode strings in the recovery binary.

The build applies two tracked patches:

- `patches/apfs-fuse/0001-twrp-libfuse-lite.patch` (GPL-2.0-or-later) switches
  the file to the FUSE 2 low-level API, flattens the include paths, parses the
  `-s` offset with base 0 so hexadecimal values work, and adds a recovery
  daemonization helper. TWRP's mount call returns after the FUSE mount is live;
  the background child keeps serving the read-only session.
- `patches/twrp/0001-apfs-dual-mode.patch` (GPL-3.0-or-later) is applied to
  `bootable/recovery` at
  `5c3d206a5eeb3d446bcda8248a405a4b278bab5c`. It adds `apfs` to the filesystem
  list, mounts APFS through `apfs-fuse`, keeps APFS out of Wipe/Format, and
  filters the Mount entries by reading the `SHNGROOT` magic.

Host-side check performed during reconstruction: `apfsutil` from the same
source read a 32 MB UniXNU `OwnerData` fixture and reported its `OwnerData`
volume. On the tablet, `apfs-fuse` mounted the same fixture read-only at
`/mnt/apfs-test`, listed `private-dir/` and `root/`, and unmounted cleanly.
The OS container at `0x104400` and the sealed SystemOS container at
`0x16a600000` also mounted read-only. See [validation.md](validation.md).

## Credits

- `sgan81/apfs-fuse`, GPL-2.0-or-later, commit
  `66b86bd525e8cb90f9012543be89b1f092b75cf3`.
- `lzfse`, BSD-3-Clause, submodule commit
  `e634ca58b4821d9f3d560cdc6df5dec02ffc93fd`.
- `libfuse-lite` from LineageOS `android_external_ntfs-3g`, LGPLv2, revision
  `7471d6403640f1cd0878cc2c87279571a497bcb7`.
- TWRP `bootable/recovery`, GPLv3, commit
  `5c3d206a5eeb3d446bcda8248a405a4b278bab5c`, modified by the tracked APFS
  dual-mode patch.
