<!--
SPDX-License-Identifier: Apache-2.0
Provenance: original reconstruction document; see CREDITS.md.
-->

# Flashing safety

This repository only builds an image. It does not flash, wipe or reboot the
tablet.

## Rules

1. **TWRP stays on RECOVERY.** Never write RECOVERY, EFS or sec_efs without the
   owner's explicit approval for the exact image hash and target partition.
2. **Preflight first.** Verify the built image hash and the reference
   comparison report.
3. **Backup EFS/CPEFS first.** A verified backup is a prerequisite for any
   recovery-partition write.
4. **One write, one boot.** Do not reuse a consumed test image.
5. **The owner starts every boot.** No `adb reboot`, `fastboot reboot`, Odin
   auto-reboot or equivalent from the agent.
6. **Battery at least 20%** and userdata unmounted before a write.
7. **Unlocked bootloader.** This tree targets a device with
   `verifiedbootstate=orange`; do not use it on a locked device.

## Odin package

`scripts/package-odin.sh` creates:

```text
out/images/twrp-3.7.1_12-0-gta4l.img.tar
out/images/twrp-3.7.1_12-0-gta4l.img.tar.md5
```

The tar contains one entry, `recovery.img`, with numeric uid/gid 0 so the
build user's name is not embedded. Verify the SHA-256 and MD5 before flashing.

## Owner procedure

1. Confirm the image hash and the target device model/codename.
2. Back up EFS/sec_efs and record the hashes.
3. Put the tablet in download mode and connect it.
4. Flash the tar to the recovery slot only.
5. Let the owner boot recovery; confirm touch, ADB and mounts.
6. Keep the old image and its hashes until the new one is verified.

If the tablet does not boot recovery, stop and use the owner's documented
recovery path; do not attempt random partition writes.
