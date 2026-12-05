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
- cpio ownership plus the mode and hash of `system/bin/init` and `sepolicy`;
- the compiled `TW_ROTATION` value and the touch call order in
  `libminuitwrp.so`;
- the presence and executable mode of `system/bin/apfs-fuse`;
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

The `libminuitwrp` comparison uses `llvm-objdump` (or
`aarch64-linux-gnu-objdump`); set `LLVM_OBJDUMP` if it is not on `PATH`.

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
from this run was written to RECOVERY but never booted; it was later replaced.

## CI build result, landscape (2026-12-05)

Run [47495048763](https://github.com/gta4lunix/twrp-gta4l/actions/runs/47495048763)
on commit `d62cbd7` built the landscape variant of both targets:

| Variant | Reference checks | Image SHA-256 | Odin tar SHA-256 |
|---|---|---|---|
| `gta4l` | 229 passed, 0 failed | `af8d46c890674198e20ac1e0cd22dfd4a524d81d8c531e479074a6abbd150027` | `886b0d8202ca43116005e70e433d5a486273c4853c7283560e01fee11af4edfd` |
| `gta4lwifi` | 229 passed, 0 failed | `e6fbad7f570dcff1b95d29b2d22c6a2321c7adbd4319e33615e2c61d84a7b3f9` | `2144ce45a15eba3978db4820b36f3a0bc49e862b5417e35351d873a3827b5a50` |

The run's own report used the 224-check verifier present at `d62cbd7`. This
was the first landscape build, not the final one; its ramdisk is root-owned
(`0:0`) and points `twres/ui.xml` at `landscape.xml` with a 1920x1200
resolution, but the compiled rotation was still the portrait default.

## Final landscape build (2026-12-05)

Run [47512918607](https://github.com/gta4lunix/twrp-gta4l/actions/runs/47512918607)
on commit `a235ad6` built `gta4l` only:

| Image SHA-256 | Odin tar SHA-256 | Checks |
|---|---|---|
| `bd340e6b089d17a0c4af5268581a4c3121f85cc94e0f92dce00d29a4e7d5be2a` | `90e6a34b62884f57eca197106ee0de1cea282b44bd6a0c8a3eefc504fe514495` | 231 passed, 0 failed |

The image is 100,663,296 bytes. The verifier confirms root-owned cpio entries,
the compiled `TW_ROTATION=270`, the reference touch call order
(`height,width,height,width,height` for `SWAP_XY` plus `FLIP_Y`), and the
landscape `twres/ui.xml`. The ramdisk has no rotation property; both display
and touch come from the compiled flags. Cold booted on the tablet; the owner
confirmed the landscape display and aligned touch.

## Final APFS build (2026-12-05)

Run [47535344575](https://github.com/gta4lunix/twrp-gta4l/actions/runs/47535344575)
on commit `9ca8cb9` built both variants with the APFS driver:

| Variant | Image SHA-256 | Odin tar SHA-256 | Checks |
|---|---|---|---|
| `gta4l` | `36243b165e01c6fde11225cfe80e313a0b1a8612d948f7ccfe2752af45715331` | `91c393dd9470362657d9bdd61183b778a233ec8d3cbf204ebc889c592e367203` | 234 passed, 0 failed |
| `gta4lwifi` | `eea50662e1deab9c99ccb9fd94efeea0a4943169b4cc70dde8e31c0a7addc92b` | `9c727f627be213925c2cb688110cab83640c94f5e211e751cd71ecc1ca7564b7` | 234 passed, 0 failed |

Both images are 100,663,296 bytes and include an executable
`/system/bin/apfs-fuse` plus the `mount-apfs`/`umount-apfs` helpers. The
`gta4l` image was written to RECOVERY (`36243b16…`; full partition
`bfbe04f1…`), readback matched, and EFS/`sec_efs` were unchanged. Rebooting to
recovery succeeded. Both public artifacts were downloaded and deleted.

## APFS support (2026-12-05)

- Host check: `apfsutil` from `apfs-fuse` commit `66b86bd5` read a 32 MB
  UniXNU `OwnerData` fixture and reported the unencrypted `OwnerData` volume.
- Build: run `47535344575`; the verifier passed 234 checks, including an
  executable `system/bin/apfs-fuse`. `mount-apfs` and `umount-apfs` are in the
  ramdisk.
- Tablet test: after flashing and rebooting, `apfs-fuse` mounted the 32 MB
  UniXNU `OwnerData` fixture read-only at `/mnt/apfs-test`. `mount` reported
  `fuse (ro,relatime,...)`; the root listed `private-dir/` and `root/`, with
  files including `root/OOPJit/anchor`, `root/msgs/bounds` and
  `root/mobile/.forward`. Unmounting succeeded.
- `mount-apfs` / `umount-apfs` repeated the same fixture mount and unmount,
  confirming the helper path.
- UniXNU userdata: the partition starts with a `SHNGROOT` wrapper (magic
  `SHNGROOT`, version 2, size field `0x339e5000`, offset field `0x100000`),
  not a raw APFS container. `apfs-fuse` rejects it with
  `invalid superblock`. No writes were made. The UniXNU porting agent must
  unwrap or extract the APFS container (or provide a loop offset) before
  mounting; this is a wrapper-format issue, not an APFS driver failure.

## APFS driver patch validation (host, 2026-12-05)

The modified `apfs-fuse` was built on the host against the FUSE 2 API with the
`libfuse-lite` headers and mounted the 32 MB UniXNU `OwnerData` fixture:

- `apfs-fuse -o ro -s 0 -v 0 owner-data-32.cdr /tmp/apfs-host-test` returned 0
  while the FUSE mount stayed live; `root/` and `private-dir/` were readable.
  This confirms the recovery daemonization helper returns control to the
  caller without ending the FUSE session.
- A copy of the fixture with a 4 KiB prefix mounted with `-s 0x1000`, confirming
  the base-0 hexadecimal offset parsing.
- `df`/`statfs` reported a 32 MiB filesystem with 4096-byte blocks, so TWRP's
  startup size scan can mount and unmount the volumes.
- After `umount`, no `apfs-fuse` process remained.

## Dual-mode APFS Mount UI build (2026-12-05)

Run [47546134160](https://github.com/gta4lunix/twrp-gta4l/actions/runs/47546134160)
on commit `017c6f2` built both variants with the dual-mode Mount entries:

| Variant | Image SHA-256 | Odin tar SHA-256 | Checks |
|---|---|---|---|
| `gta4l` | `9e5b65ee9f2b2e9a5c675d3555bfc0ed0cdede038b1748782793e2f14075ad0c` | `dedc3fbc8bbd4ef5c4679cd63b0fe93fc30da3439ce23e1714f3322393c87f20` | 236 passed, 0 failed |
| `gta4lwifi` | `90fa776848ab3b8a96d6b091d39323fe198691a5b62c5d1f99491ac856ec8be8` | `9e15e11bef7385ebd57e602442dca7458c15142d5a0dbe3e44fee3dbe91560f8` | 236 passed, 0 failed |

Both images are 100,663,296 bytes. The verifier confirms the two top-level
APFS fstab entries, the executable `system/bin/apfs-fuse`, and the dual-mode
log strings in the recovery binary. Both public artifacts were downloaded and
deleted.

The `gta4l` image was written to RECOVERY:

- Image range SHA-256: `9e5b65ee…` (matches the built image).
- Full RECOVERY partition: `a01c1c6f65aef9354b0ce8738781e1b97bcec5870bc053efd4fbe8fe8db3ac85`.
- EFS, `sec_efs` and userdata hashes were unchanged from the pre-flash
  baseline; userdata was never written.

## Dual-mode APFS Mount UI test (2026-12-05)

After rebooting into the new recovery with the current UniXNU userdata:

- Detection selected UniXNU mode from the `SHNGROOT` magic and logged
  `APFS dual-mode: UniXNU userdata at ...`, then hid `/storage` and `/data`.
- The two entries parsed as `/apfs_os` and `/apfs_systemos` with
  `apfs_offset=0x104400`/`apfs_volume=0` and
  `apfs_offset=0x16a600000`/`apfs_volume=0`.
- The startup size scan mounted both read-only through the new mount branch:
  `/system/bin/apfs-fuse -o ro -s 0x104400 -v 0 ... /apfs_os` and the
  SystemOS equivalent. The partition log reports both as
  `Can_Be_Mounted IsPresent Ignore_Blkid Mount_Read_Only`, with sizes
  5796 MB and 3150 MB.
- The Mount page opened (`Set page: 'mount'`). The live Mount_By_Path path,
  which the Mount checkboxes use, mounted each volume read-only:
  `fuse (ro,relatime,...)`. The OS root listed `private-dir/` and `root/`;
  SystemOS listed `private-dir/` and `root/`. A write attempt failed with
  `Read-only file system`. Unmounting succeeded and no `apfs-fuse` daemon
  remained.
- `/data` and `/storage` are absent from the mountable set; no decrypt page
  was shown and no `/data` mount error was logged. TWRP session settings use
  `/tmp`.
- The Data store has no entry and was not touched.

Android `/data` mode was not hardware-tested because no Android f2fs/ext4
userdata image was available; overwriting the only UniXNU userdata would
destroy it. The filter and fstab path are shared with the tested UniXNU mode.

The tablet was left in TWRP on `a01c1c6f…`, with no APFS mounts active and
the original RECOVERY backup still held on the control host.

## SystemOS dyld cache verification (2026-12-06)

SystemOS was mounted read-only at `/apfs_systemos` with
`-s 0x16a600000 -v 0`. The two caches used by the payload's text fixups were
hashed on the device:

| File | Size | SHA-256 |
|---|---|---|
| `dyld_shared_cache_arm64.17` | 115,261,440 | `327888d1dffcb0041c836b533f295ceb8c87b70f4698d009636d11b88ef7c7d3` |
| `dyld_shared_cache_arm64.11` | 111,951,872 | `52a53135221ec94a15404877d57de51031e08451fc7daf0bc94bc19fe22a7ce6` |

Both hashes match the host 21H461 extraction. At offset `0x2b5fc7c`,
`.17` contains `28 00 79 1e e8 27 00 29 48 93 1a 90 08 a9 47 f9` — the
setter `fcvtzu w8,d1` followed by the `stp w8,w9,[sp]` return target. `.11`
contains `20 00 20 d4 01 73 27 90 21 24 45 f9 30 69 27 d0` at the same offset,
not the setter. Whole-file equality also confirms that the cave padding at
`0x2b5b840` (20 zero bytes) and the `.11` E-table originals at `0x587944` are
the same stock bytes. This confirms the device runs the same stock caches the
payload was patched against.

The OS/SystemOS mounts do not contain the unified logs, crash reports or
`com.apple.iokit.IOMobileGraphicsFamily` preference; those live on Data. They
therefore cannot show whether the E6 setter fired. That still needs the
E5-style seed + page-overlay reconstruction after a boot.

## UniXNU layout read (2026-12-06)

The SHNGROOT header was read directly from userdata:

- Magic `SHNGROOT`, version 2, root-image size `0x2339e5000` (9,455,947,776).
- Records start at `0x18`, 0x80 bytes each. The OS record is at `0x100000`;
  the SystemOS record is at `0x16a600000`. The `OS.vroot` and
  `SystemOS.vroot` records are present after them.

The OS container (GPT offset `+0x4400`, so `0x104400`) and the raw SystemOS
container were read with the host `apfsutil`:

| Volume | UUID | Role | Label | FileVault | Sealed |
|---|---|---|---|---|---|
| OS | `04769D26-2CA0-4825-B443-E2E5F88300F2` | System | `DawnUpdate21H461.J120J121J207J208OS` | No | No |
| SystemOS | `8846FE78-2910-4297-AF97-D59BB6F8FC16` | No specific role | `DawnUpdate21H461.J120J121J207J208SystemCryptex` | No | Yes |

Both mounted read-only at `/apfs_os` (`-s 0x104400`) and `/apfs_systemos`
(`-s 0x16a600000`), listed `private-dir/` and `root/`, and unmounted cleanly.
This matches the porting agent's layout table; no offsets, UUIDs, labels or
encryption states changed. No write, wipe or format was performed.

## gta4lunix ID build (2026-12-06)

Run [47554157103](https://github.com/gta4lunix/twrp-gta4l/actions/runs/47554157103)
on commit `97d028e` set `TW_DEVICE_VERSION=gta4lunix` and built both variants:

| Variant | Image SHA-256 | Odin tar SHA-256 | Checks |
|---|---|---|---|
| `gta4l` | `0eb2ebe6526dc82522894d50455a3363918310c5df304b3d0fc9b55569812e7e` | `d6ec0f0b9adbcb75284e107aeecb1ac61bb794d158af396e340709a85ea0ff38` | 236 passed, 0 failed |
| `gta4lwifi` | `24e4c6a9132e95c9b64cae3904f37fafba762967372ed4a2b09938e379a85e75` | `ed99e8881c37acce99978ba1d8d1735787fc21916d139b2c4eb9ada73d0ed5e6` | 236 passed, 0 failed |

Both images are 100,663,296 bytes. The `gta4l` image was written to RECOVERY:
image range `0eb2ebe6…`, full partition
`723deaca880b20a16f0dc0ee711f514e2f34ac8c7fe93ded8535bcc76a6f0bab`.
EFS and `sec_efs` were unchanged; userdata was not written. After rebooting,
`ro.twrp.version` reports `3.7.1_12-gta4lunix`, and the APFS dual-mode
detection still hides `/data` and `/storage` on the UniXNU userdata.

## EROFS build (2026-12-06)

Run [47579896578](https://github.com/gta4lunix/twrp-gta4l/actions/runs/47579896578)
on commit `4c33bd2` built both variants with the read-only EROFS FUSE driver:

| Variant | Image SHA-256 | Odin tar SHA-256 | Checks |
|---|---|---|---|
| `gta4l` | `8ccdfc374363a7f25dd74f409dea8c3351c3271ccf474dd402f8a29e2cc4ca6c` | `c97fcaacfe17683158ce8af9ade385f1937198f1d9100e30d6b23ec3731ffb46` | 237 passed, 0 failed |
| `gta4lwifi` | `03f6be64cc42395a19bcacef27cac237975194872e7757f36f25f400868b4685` | `f5a0779380481ed2c3d9cae558d46159276b402d4a70c4ebccc57509852d169e` | 237 passed, 0 failed |

Both images are 100,663,296 bytes. The verifier adds a check for an executable
`system/bin/erofsfuse`; the kernel, DTB and DTBO are unchanged. The `gta4l`
image was written to RECOVERY: image range `8ccdfc37…`, full partition
`4a43a8d418f1c7906b447e5100a41166213f2e81b0f15195976dad6e71d12b89`.
EFS and `sec_efs` were unchanged.

The EROFS driver was tested on the tablet with a small EROFS fixture:

- `/system/bin/erofsfuse -o ro /tmp/erofs-test.img /mnt/erofs-test` returned
  and left `fuse.erofsfuse on /mnt/erofs-test type fuse.erofsfuse (ro,...)`.
- The root listed `hello.txt`, `link.txt -> hello.txt` and `sub/nested.txt`;
  all contents were readable.
- A write attempt failed with `Read-only file system`; unmounting succeeded
  and no `erofsfuse` daemon remained.
- `blkid` identifies the fixture as `TYPE="erofs"`, so the mount branch keys
  off `Current_File_System == "erofs"` and also handles fstab files that list
  both ext4 and erofs for the same logical partition.

The current Android super is ext4, so the full Mount-UI path against a real
EROFS `system`/`vendor`/`product`/`odm` super remains to be exercised with an
Android EROFS image. The driver and direct mount path are verified.

## Device write (2026-12-05)

- Target: `gta4l`, running TWRP recovery, battery 100%.
- Preflight: the current RECOVERY full-partition hash matched the private
  device dump; EFS and `sec_efs` hashes matched their saved backups.
- Wrote `twrp-gta4l.img` (`86f8d7d72ba383b5b738cb7f3ca5510a7dee5c0a5386d8f19df7fe1e9a995712`,
  100,663,296 bytes) to `/dev/block/by-name/recovery` with
  `dd bs=4096 conv=fsync`.
- Readback: the 100,663,296-byte image range matched `86f8d7d7…`; the full
  103,546,880-byte partition matched `28d74dfb…`; EFS and `sec_efs` were
  unchanged. The partition is larger than the signed image; its trailing
  2,883,584 bytes are outside the AVB image and were preserved by the write.
- The previous full partition was backed up and hash-verified before the write.
- No reboot was issued. The new recovery becomes active only when the owner
  boots recovery.

## Root-ownership and orientation tests (2026-12-05)

The first hand-repacked images did not cold-boot; the cause is described in the
next section. The root-owned test images then isolated the orientation:

| Test | Image SHA-256 | Full partition SHA-256 | Result |
|---|---|---|---|
| Landscape theme, inherited `ro.minui` rotation | `e706146b6ddb024f19e4118d4159b53700c3cde0ada3168c9f3a71308ad7260b` | `24eab622a2f2b1065b54270da5848b75afb9c73a9d9b1ccf0939e61b8348260b` | Cold booted; vertical |
| `ro.minui` rotation removed | `c6e2362854d1d07258c27a9d618e1037bea233d1d0cecb8975928c73f06739a6` | `8d426f47f09d411c3a2a3570795a598f9a93ac457d8d03d2563882e471e2d820` | Cold booted; vertical |
| `persist.twrp.rotation=90` | `1423c136baec0f0586e9d55e85fd65fea2aa21a7e6582e278ee627ad8e731963` | `2911f56a6e0a9abbba1eb586e4250038baaa74eebbd3a8d5b7ae5657cd97eb69` | Landscape, wrong direction |
| `persist.twrp.rotation=270` | `184eb55d37231d836203d03675495d85f530b80864c81a4f35834d4a5a441526` | `d5268b74bc3f92ee6bdddcb104cee744a89c609bc1b0979678e9682b057d124a` | Landscape, correct direction; touch still portrait |

All four images were root-owned and passed 229/229 before writing. The image
range read back matched in each case, and EFS and `sec_efs` remained unchanged.

`ro.minui.default_rotation` has no effect in this TWRP build: `minuitwrp` reads
`persist.twrp.rotation` and falls back to the compile-time `TW_ROTATION`.
Disassembly of the reference `libminuitwrp.so` shows `TW_ROTATION=270`,
`RECOVERY_TOUCHSCREEN_SWAP_XY` and `RECOVERY_TOUCHSCREEN_FLIP_Y`. The source now
sets all three flags, so display and touch rotate together. A runtime
`persist.twrp.rotation` value rotates only drawing, which is why the 270 test
left touch in the panel's native portrait axes.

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

After the fix, a root-owned landscape ramdisk cold-booted on the tablet. The
earlier uid-1000 repacks all rebooted to download mode instead.
