<!--
SPDX-License-Identifier: Apache-2.0
Provenance: original reconstruction document; see CREDITS.md.
-->

# device/samsung/gta4l

This is the TWRP 12.1 device tree for the Samsung Galaxy Tab A7 10.4 2020
family.

## Layout

```text
Android.mk                 build entry point
AndroidProducts.mk        lunch targets
BoardConfig.mk            board, kernel, partition, AVB and TWRP config
device.mk                 product packages and QCOM decryption
twrp_gta4l.mk             LTE product
twrp_gta4lwifi.mk         Wi-Fi product
mkbootimg.mk              SEANDROIDENFORCE + AVB signing
system.prop               reference-derived system properties
recovery/root/            fstab, flags and init scripts (tracked)
prebuilt/                 imported kernel/DTB/DTBO (gitignored)
proprietary-files.txt     list of imported vendor files
tools/avbtool.py          vendored AOSP AVB signing tool (MIT)
```

## Build

From the repository root:

```sh
scripts/fetch-reference.sh
scripts/import-reference.sh
export TWRP_DIR="$HOME/twrp-12.1"
scripts/fetch-twrp.sh
VARIANT=gta4l scripts/build.sh
```

`VARIANT=gta4lwifi` builds the Wi-Fi product. Both products share this tree;
`TARGET_OTA_ASSERT_DEVICE` accepts `gta4l` and `gta4lwifi`.

## Imported files

`prebuilt/` and `recovery/root/vendor/`, `system/bin/`, `system/lib64/`,
`system/etc/init/` and `system/etc/vintf/` are gitignored. They are populated
from the public reference image by `scripts/import-reference.sh`. Pulling files
from the tablet is an optional local workflow outside the public tree.

## Credits

See the repository [CREDITS.md](../../CREDITS.md) and
[docs/provenance.md](../../docs/provenance.md).
