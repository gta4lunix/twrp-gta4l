#
# Copyright (C) 2022 The Android Open Source Project
# Copyright (C) 2022 The TWRP Open Source Project
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: based on juic3b0x/twrp12_device_samsung_gta4lwifi
# (196d1b57f3ad) mkbootimg.mk, extended with AVB signing recovered from the
# public TWRP 3.7.1_12 image. See CREDITS.md and docs/provenance.md.
#

GTA4L_AVBTOOL_PY := $(DEVICE_PATH)/tools/avbtool.py
GTA4L_AVBTOOL := python3 $(GTA4L_AVBTOOL_PY)

$(INSTALLED_BOOTIMAGE_TARGET): $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_FILES) $(BOOTIMAGE_EXTRA_DEPS) $(GTA4L_AVBTOOL_PY)
	$(call pretty,"Target boot image: $@")
	$(hide) $(MKBOOTIMG) $(INTERNAL_BOOTIMAGE_ARGS) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@
	$(hide) printf 'SEANDROIDENFORCE' >> $@
	$(hide) $(GTA4L_AVBTOOL) add_hash_footer \
		--image $@ \
		--partition_size $(BOARD_BOOTIMAGE_PARTITION_SIZE) \
		--partition_name boot \
		--key $(BOARD_AVB_BOOT_KEY_PATH) \
		--algorithm $(BOARD_AVB_BOOT_ALGORITHM) \
		--rollback_index $(BOARD_AVB_BOOT_ROLLBACK_INDEX) \
		--rollback_index_location $(BOARD_AVB_BOOT_ROLLBACK_INDEX_LOCATION) \
		--salt $(TW_AVB_SALT)
	$(hide) $(call assert-max-image-size,$@,$(BOARD_BOOTIMAGE_PARTITION_SIZE),raw)
	@echo "Made boot image: $@"

$(INSTALLED_RECOVERYIMAGE_TARGET): $(MKBOOTIMG) $(recovery_ramdisk) $(recovery_kernel) $(RECOVERYIMAGE_EXTRA_DEPS) $(GTA4L_AVBTOOL_PY)
	@echo "----- Making recovery image ------"
	$(hide) $(MKBOOTIMG) $(INTERNAL_RECOVERYIMAGE_ARGS) $(INTERNAL_MKBOOTIMG_VERSION_ARGS) $(BOARD_MKBOOTIMG_ARGS) --output $@
	$(hide) printf 'SEANDROIDENFORCE' >> $@
	$(hide) $(GTA4L_AVBTOOL) add_hash_footer \
		--image $@ \
		--partition_size $(BOARD_RECOVERYIMAGE_PARTITION_SIZE) \
		--partition_name recovery \
		--key $(BOARD_AVB_RECOVERY_KEY_PATH) \
		--algorithm $(BOARD_AVB_RECOVERY_ALGORITHM) \
		--rollback_index $(BOARD_AVB_RECOVERY_ROLLBACK_INDEX) \
		--rollback_index_location $(BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION) \
		--salt $(TW_AVB_SALT)
	$(hide) $(call assert-max-image-size,$@,$(BOARD_RECOVERYIMAGE_PARTITION_SIZE),raw)
	@echo "Made recovery image: $@"
