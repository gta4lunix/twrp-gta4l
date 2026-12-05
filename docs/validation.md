<!--
SPDX-License-Identifier: Apache-2.0
Provenance: original reconstruction document; see CREDITS.md.
-->

# Validation

## Static comparison

`scripts/verify-reference.py` compares a built image with the public reference:

- kernel, DTB and recovery DTBO hashes;
- boot header fields (`kernel_size`, page size, header version, OS version and
  patch level, product name, DTB/DTBO sizes, cmdline);
- every file listed in `proprietary-files.txt`;
- every tracked file under `device/samsung/gta4l/recovery/root`;
- the `system.prop` block;
- AVB partition name, algorithm, rollback index, original image size and the
  `SEANDROIDENFORCE` placement.

Expected reference values:

```text
image      f380c3f3e884403c6ec475274a149c9b885a01d8eb4e261ed818c1333c7ace6f
kernel     3d3219f170c8280a01aad1c0952c4a7e0b1410c4bb730a5a552aa1062615106f
dtb        df893522eb2a5a127ab328278646bf93eb61dbcc95d46fbf5e884175118255ec
dtbo       111c566dae190cdda993d9ac5b0a03fdbf49043d8a215f5bab8f9600d76db1b7
```

Run:

```sh
python3 scripts/verify-reference.py --image out/images/twrp-gta4l.img
```

A report is written to `out/verify-reference.txt`. The script returns nonzero
on critical differences.

## Reconstruction self-test

Before any full TWRP build, a simulated image was assembled from the reference
kernel, DTB, DTBO and ramdisk plus the tracked configuration overlay, signed
with the vendored AOSP `avbtool.py` and the reference salt. It passed all 224
checks, including the AVB public-key SHA-1
`2597c218aae470a130f61162feaae70afd97f011` and the `SEANDROIDENFORCE` placement.
This validates the extraction, overlay, boot-image layout and signing path. It
is not a substitute for the full TWRP build or a hardware test.

## Expected differences

The payload can be functionally identical while some build metadata differs:

- TWRP base revision and build timestamp;
- ramdisk compression/size;
- generated `ro.build.*` values;
- the gta4lwifi product's model property (`SM-T500` instead of `SM-T505N`);
- AVB digest if the ramdisk differs (the salt is fixed, the digest is not).

The kernel, DTB, DTBO, fstab, flags, init scripts, imported blobs and touch
firmware should match the reference exactly.

## Device checklist

Only the device owner should perform these steps, after an EFS/CPEFS backup and
with explicit approval. The agent must not reboot or flash the tablet.

- TWRP boots and the touchscreen responds on every panel/controller variant.
- Display orientation, brightness and theme are correct.
- ADB and MTP enumerate.
- `/data`, `/metadata`, `/cache` and the dynamic partitions mount as expected.
- Backup and restore of boot/recovery/system/vendor work.
- Install a zip and an image from internal storage and microSD.
- fastbootd starts and lists devices.
- FBE/metadata decryption behaves as in the reference (test without wiping
  userdata).
- Battery, charger and reboot menu behave normally.
- The recovery version string is `3.7.1_12-<TW_DEVICE_VERSION>`.

## Privacy scan

No built image is public by default. Review generated text config and any
release artifact manually; vendor binaries may contain upstream build strings.

## CI build result (2026-12-05)

Run [47450138866](https://github.com/gta4lunix/twrp-gta4l/actions/runs/47450138866)
on commit `dfd9732` built both variants:

| Variant | Reference checks | Image SHA-256 | Odin tar SHA-256 |
|---|---|---|---|
| `gta4l` | 224 passed, 0 failed | `86f8d7d72ba383b5b738cb7f3ca5510a7dee5c0a5386d8f19df7fe1e9a995712` | `8f43abbbbe6b217c3b1810e2cf886b00573dd80ecdaff000231d53376208da3f` |
| `gta4lwifi` | 224 passed, 0 failed | `56ee6b0b18ecdfb9ca20678d94ead418fbc330ef037962bf47f6f2d4440fa1a7` | `31a94547b3b04aea4458a5a7be0057e99e6b941830f3530ec6a236f5f26978c3` |

Both images are 100,663,296 bytes, carry `SEANDROIDENFORCE`, and use the
reference AVB test key (`2597c218aae470a130f61162feaae70afd97f011`). Build
user/host are the neutral `android-build` / `build-host`. The `gta4l` image
has been written to RECOVERY; neither image has been booted, and hardware
validation is still pending.

## Device write (2026-12-05)

- Target: `gta4l`, running TWRP recovery, battery 100%.
- Preflight: the current RECOVERY full-partition hash matched the private
  device dump; EFS and `sec_efs` hashes matched their saved backups.
- Wrote `twrp-gta4l.img` (`86f8d7d72ba383b5b738cb7f3ca5510a7dee5c0a5386d8f19df7fe1e9a995712`,
  100,663,296 bytes) to `/dev/block/by-name/recovery` with
  `dd bs=4096 conv=fsync`.
- Readback: the image range matched `86f8d7d7…`; the full 103,546,880-byte
  partition matched `28d74dfb…`; EFS and `sec_efs` were unchanged.
- The previous full partition was backed up and hash-verified before the write.
- No reboot was issued. The new recovery becomes active only when the owner
  boots recovery.

## Cold-boot diagnosis (2026-12-05)

A cold-boot failure after hand-repacking was traced through the tablet's
`pstore` console log. The kernel and AVB checks passed, but init died during
SELinux setup:

```text
selinux: SELinux: Could not set context for /system/bin/init: Operation not permitted
reboot: Restarting system with command 'bootloader'
```

The hand-repacked cpio archives had every entry owned by `1000:1000`; the
CI-built and reference ramdisks are `0:0`. Init could not relabel a non-root
`/system/bin/init` and rebooted to download mode. The verifier now rejects any
non-root cpio entry and checks the mode and hash of `system/bin/init` and
`sepolicy` against the reference. Do not hand-repack with plain `cpio` unless
ownership is forced to `0:0` and the metadata gate passes.
