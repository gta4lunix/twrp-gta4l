<!--
SPDX-License-Identifier: Apache-2.0
Provenance: original reconstruction document; see CREDITS.md.
-->

# Reconstruction notes

## Reference match

The public SourceForge image `twrp-3.7.1_12-0-gta4l.img.tar` and the owner's
captured `RECOVERY` partition were compared:

- the first **100,663,296 bytes are byte-for-byte identical**;
- the captured partition is **103,546,880 bytes**, so the remaining 2,883,584
  bytes are outside the signed image; they hold stale data from an older
  recovery image, including an old AVB footer at the very end of the partition;
- the public tar's `recovery.img` is the exact signed image that was running on
  the tablet; the GPT partition simply has extra space after it.

This gives an authoritative reference for the payload, not just a similar
build.

## Recovered components

| Component | SHA-256 | Notes |
|---|---|---|
| Reference tar | `32c464ad9ca3a7955591195eb2a25cbcede2adf10d26289adbc3f22e33dedb91` | SourceForge download |
| `recovery.img` | `f380c3f3e884403c6ec475274a149c9b885a01d8eb4e261ed818c1333c7ace6f` | 100,663,296 bytes |
| Kernel | `3d3219f170c8280a01aad1c0952c4a7e0b1410c4bb730a5a552aa1062615106f` | stock Samsung 4.19.157 |
| DTB | `df893522eb2a5a127ab328278646bf93eb61dbcc95d46fbf5e884175118255ec` | 3,124,694 bytes |
| Recovery DTBO | `111c566dae190cdda993d9ac5b0a03fdbf49043d8a215f5bab8f9600d76db1b7` | 25,165,824 bytes |

The kernel version string contains a vendor build hostname; it is deliberately
not reproduced in this document. Only the non-host portion
`4.19.157-perf-26272441-abT505NDXS7CXG1` is recorded.

## What was recovered exactly

- `system/etc/recovery.fstab`
- `system/etc/twrp.flags`
- `init.recovery.qcom.rc`
- `init.recovery.display.rc`
- `init.recovery.qcom_decrypt.rc`
- `init.recovery.qcom_decrypt.fbe.rc`
- `init.recovery.usb.rc`
- `device/samsung/gta4l/system.prop` block
- vendor HALs, VINTF manifests, SELinux contexts and `ueventd.rc`
- all touch/panel firmware
- kernel, DTB and DTBO
- boot image layout: header v2, 4096-byte pages, board `bengal`, stock
  cmdline, `SEANDROIDENFORCE`, AVB `SHA256_RSA4096`, rollback index 0,
  partition `recovery`, AOSP test key

The owner-supplied touch-firmware archive matches 14 of the reference
ramdisk's firmware files exactly. The remaining firmware files are present in
the reference ramdisk and are imported from there.

## What was inferred

The exact private 12.1 device-tree text is not published. The following are
reconstructed from the reference image and public trees and should be verified
on hardware:

- TWRP theme and brightness values; the orientation is taken from the
  reference's compiled `TW_ROTATION=270` plus the matching
  `RECOVERY_TOUCHSCREEN_SWAP_XY` and `RECOVERY_TOUCHSCREEN_FLIP_Y` transforms;
- haptics and charger behaviour;
- exact TWRP base revision (the `twrp-12.1` branch is rolling);
- ramdisk size and any TWRP base differences.

The kernel, DTB, DTBO, fstab, flags, init scripts, props, blobs and firmware are
not inferred; they are taken from the reference or the public configuration
named in `CREDITS.md`.

## Partition sizes

The BoardConfig partition sizes come from the owner's SM-T505N GPT, not from a
generic tree:

- boot: 100,663,296 bytes
- recovery: 103,546,880 bytes on the GPT; the reference image is signed to
  100,663,296 bytes, and the trailing 2,883,584 bytes are outside the signed
  image
- DTBO: 25,165,824 bytes
- metadata: 16,777,216 bytes
- cache: 209,715,200 bytes
- super: 5,754,585,088 bytes
- userdata: 23,484,415,488 bytes

## AVB and Samsung signing

The reference image has:

- `SEANDROIDENFORCE` immediately before the AVB footer;
- an AVB hash footer for partition `recovery`;
- `SHA256_RSA4096`, rollback index 0;
- the AOSP test key (`2597c218aae470a130f61162feaae70afd97f011`);
- a fixed salt, recorded in `BoardConfig.mk`.

`device/samsung/gta4l/mkbootimg.mk` appends the Samsung string and then runs
the vendored AOSP `avbtool.py add_hash_footer`, so the signature covers the
string as in the reference. The generic QCOM decrypt rc is trimmed to the
gta4l reference service set during the build.

## Credits

The reconstruction uses public device trees, TWRP/QCOM code, LineageOS
configuration, AOSP tools, Samsung firmware and the owner's private dump. The
complete ledger with pinned revisions is in [CREDITS.md](../CREDITS.md).
