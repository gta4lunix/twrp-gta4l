<!--
SPDX-License-Identifier: Apache-2.0
Provenance: original reconstruction ledger; see CREDITS.md.
-->

# File-by-file provenance

Every tracked file is listed here. Imported binaries, proprietary blobs, firmware, the reference image and build outputs are gitignored and are not part of this ledger. Upstream copyright and license headers are retained in the files that carry them.

| Path | Origin | License | Notes |
|---|---|---|---|
| `AGENTS.md` | Original reconstruction document | Apache-2.0 | Agent/contributor rules |
| `docs/hosting.md` | Original reconstruction document | Apache-2.0 | Public hosting checklist |
| `device/samsung/gta4l/tools/avbtool.py` | AOSP platform/external/avb @ 85c6446c1def (android-12.1.0_r4) | MIT | Vendored AVB signing tool; provenance header retained |
| `docs/provenance.md` | Original reconstruction ledger | Apache-2.0 | This file |
| `.github/workflows/build-twrp.yml` | Original workflow; pattern based on YFMARCO-Dev/YFMARCO_Recoverys_Builder (447d16bf989f) | Apache-2.0 | Uses GitHub actions and slimhub/set-swap-space |
| `.gitignore` | Original reconstruction file | Apache-2.0 | Import/build exclusions |
| `CREDITS.md` | Original credit ledger | Apache-2.0 | Pinned upstream revisions |
| `LICENSE` | Apache License 2.0 text | Apache-2.0 | Standard license text |
| `NOTICE` | Original notice file | Apache-2.0 | Third-party notices |
| `README.md` | Original reconstruction document | Apache-2.0 | Project overview |
| `device/samsung/gta4l/Android.mk` | Original reconstruction file; conventional AOSP device-tree entry point | Apache-2.0 | Build entry point; defines the apfs-fuse and erofsfuse modules |
| `device/samsung/gta4l/AndroidProducts.mk` | Original reconstruction file | Apache-2.0 | Lunch targets |
| `device/samsung/gta4l/BoardConfig.mk` | Derived from YFMARCO47 gta4l (8c608c2d), SeifHossam17 gta4l 12.1 (bfb77ebc), juic3b0x twrp12 gta4lwifi (196d1b57), LineageOS gta4l-common (e09239b4), and the public TWRP 3.7.1_12 image | Apache-2.0 | Kernel/partition/AVB/TWRP config |
| `device/samsung/gta4l/README.md` | Original reconstruction document | Apache-2.0 | Device tree overview |
| `device/samsung/gta4l/device.mk` | Derived from YFMARCO47 gta4l (8c608c2d), SeifHossam17 gta4l 12.1 (bfb77ebc), juic3b0x twrp12 gta4lwifi (196d1b57) | Apache-2.0 | Product packages and QCOM decrypt |
| `device/samsung/gta4l/mkbootimg.mk` | Derived from juic3b0x twrp12 gta4lwifi (196d1b57) and AOSP build rules; AVB layout recovered from the reference | Apache-2.0 | SEANDROIDENFORCE + AVB |
| `device/samsung/gta4l/prebuilt/README.md` | Original reconstruction document | Apache-2.0 | Prebuilt hashes and source |
| `device/samsung/gta4l/proprietary-files.txt` | Generated from the public TWRP 3.7.1_12 ramdisk and Samsung vendor files | Apache-2.0 | Imported files are not tracked |
| `device/samsung/gta4l/recovery/root/init.recovery.display.rc` | Recovered from the public TWRP 3.7.1_12 image; init/fstab headers are Linux Foundation/Qualcomm | BSD-3-Clause-style / Apache-2.0 | Text config only; blobs are gitignored |
| `device/samsung/gta4l/recovery/root/init.recovery.qcom.rc` | Recovered from the public TWRP 3.7.1_12 image; init/fstab headers are Linux Foundation/Qualcomm | BSD-3-Clause-style / Apache-2.0 | Text config only; blobs are gitignored |
| `device/samsung/gta4l/recovery/root/init.recovery.qcom_decrypt.fbe.rc` | Recovered from the public TWRP 3.7.1_12 image; init/fstab headers are Linux Foundation/Qualcomm | BSD-3-Clause-style / Apache-2.0 | Text config only; blobs are gitignored |
| `device/samsung/gta4l/recovery/root/init.recovery.qcom_decrypt.rc` | Recovered from the public TWRP 3.7.1_12 image; init/fstab headers are Linux Foundation/Qualcomm | BSD-3-Clause-style / Apache-2.0 | Text config only; blobs are gitignored |
| `device/samsung/gta4l/recovery/root/init.recovery.usb.rc` | Recovered from the public TWRP 3.7.1_12 image; init/fstab headers are Linux Foundation/Qualcomm | BSD-3-Clause-style / Apache-2.0 | Text config only; blobs are gitignored |
| `device/samsung/gta4l/recovery/root/system/etc/recovery.fstab` | Recovered from the public TWRP 3.7.1_12 image; init/fstab headers are Linux Foundation/Qualcomm | BSD-3-Clause-style / Apache-2.0 | Text config only; blobs are gitignored |
| `device/samsung/gta4l/recovery/root/system/etc/twrp.flags` | Recovered from the public TWRP 3.7.1_12 image; init/fstab headers are Linux Foundation/Qualcomm; APFS entries are original | BSD-3-Clause-style / Apache-2.0 | Text config only; dual-mode APFS entries are read-only; blobs are gitignored |
| `device/samsung/gta4l/recovery/root/system/bin/mount-apfs` | Original reconstruction helper; calls the GPL-2.0 apfs-fuse driver | Apache-2.0 | Read-only APFS mount helper |
| `device/samsung/gta4l/recovery/root/system/bin/umount-apfs` | Original reconstruction helper; calls the GPL-2.0 apfs-fuse driver | Apache-2.0 | Read-only APFS unmount helper |
| `device/samsung/gta4l/system.prop` | Recovered from the public TWRP 3.7.1_12 image (device/samsung/gta4l/system.prop block) | Apache-2.0 | No build host/user fields copied |
| `device/samsung/gta4l/twrp.dependencies` | Derived from YFMARCO47 gta4l dependency pattern | Apache-2.0 | Pins QCOM common/twrp-common |
| `device/samsung/gta4l/twrp_gta4l.mk` | Derived from YFMARCO47 gta4l (8c608c2d) and SeifHossam17 gta4l 12.1 (bfb77ebc) | Apache-2.0 | LTE product |
| `device/samsung/gta4l/twrp_gta4lwifi.mk` | Original reconstruction file | Apache-2.0 | Wi-Fi product sharing the gta4l tree |
| `docs/apfs.md` | Original reconstruction documentation | Apache-2.0 | Read-only APFS usage, limits and credits |
| `docs/erofs.md` | Original reconstruction documentation | Apache-2.0 | Read-only Android EROFS FUSE support, limits and credits |
| `docs/build.md` | Original reconstruction documentation | Apache-2.0 | See CREDITS.md |
| `docs/flashing.md` | Original reconstruction documentation | Apache-2.0 | See CREDITS.md |
| `docs/reconstruction.md` | Original reconstruction documentation | Apache-2.0 | See CREDITS.md |
| `docs/validation.md` | Original reconstruction documentation | Apache-2.0 | See CREDITS.md |
| `manifests/README.md` | Original reconstruction document | Apache-2.0 | Pinned manifest explanation |
| `scripts/build.sh` | Original reconstruction helper | Apache-2.0 | Source-specific notes in each file |
| `patches/apfs-fuse/0001-twrp-libfuse-lite.patch` | Original modification for the TWRP recovery environment | GPL-2.0-or-later | Applies to apfs-fuse 66b86bd; includes the GPL modification notice |
| `patches/twrp/0001-apfs-dual-mode.patch` | Original modification for the TWRP recovery environment | GPL-3.0-or-later | Applies to bootable/recovery 5c3d206a; adds read-only APFS/EROFS mounts and the SHNGROOT filter; includes the GPL modification notice |
| `scripts/fetch-apfs.sh` | Original reconstruction helper | Apache-2.0 | Fetches pinned apfs-fuse sources and applies the tracked patch |
| `scripts/fetch-ci-image.sh` | Original reconstruction helper | Apache-2.0 | Downloads a CI image and deletes the public artifact |
| `scripts/fetch-reference.sh` | Original reconstruction helper | Apache-2.0 | Source-specific notes in each file |
| `scripts/fetch-twrp.sh` | Original reconstruction helper | Apache-2.0 | Source-specific notes in each file |
| `scripts/import-reference.sh` | Original reconstruction helper | Apache-2.0 | Source-specific notes in each file |
| `scripts/lib.sh` | Original reconstruction helper | Apache-2.0 | Source-specific notes in each file |
| `scripts/package-odin.sh` | Original reconstruction helper | Apache-2.0 | Source-specific notes in each file |
| `scripts/verify-reference.py` | Original reconstruction helper | Apache-2.0 | Source-specific notes in each file |
| `tools/unpack_bootimg.py` | AOSP platform/system/tools/mkbootimg @ 470d113859b1 (android-12.1.0_r4) | Apache-2.0 | Provenance header retains AOSP notice |

## Imported, gitignored files

The following paths are populated by `scripts/import-reference.sh` and are not tracked:

- `device/samsung/gta4l/prebuilt/Image.gz`
- `device/samsung/gta4l/prebuilt/dtb.img`
- `device/samsung/gta4l/prebuilt/dtbo.img`
- `device/samsung/gta4l/recovery/root/vendor/**`
- `device/samsung/gta4l/recovery/root/system/bin/**`
- `device/samsung/gta4l/recovery/root/system/lib64/**`
- `device/samsung/gta4l/recovery/root/system/etc/init/**`
- `device/samsung/gta4l/recovery/root/system/etc/vintf/**`

Their sources and hashes are recorded in `out/reference/import-manifest.json` and in the repository [CREDITS.md](../CREDITS.md).
