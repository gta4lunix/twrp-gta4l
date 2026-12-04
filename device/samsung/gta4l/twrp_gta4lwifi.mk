#
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: original reconstruction file; the gta4lwifi variant shares
# the gta4l device tree with a different product model. See CREDITS.md.
#

PRODUCT_RELEASE_NAME := gta4lwifi

# Inherit the TWRP product configuration.
$(call inherit-product, vendor/twrp/config/common.mk)

# Inherit the device configuration.
$(call inherit-product, device/samsung/gta4l/device.mk)

# Keep PRODUCT_DEVICE as gta4l so both products use the same device tree.
# TARGET_OTA_ASSERT_DEVICE in BoardConfig.mk allows both codenames.
PRODUCT_DEVICE := gta4l
PRODUCT_NAME := twrp_gta4lwifi
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-T500
PRODUCT_MANUFACTURER := samsung
PRODUCT_GMS_CLIENTID_BASE := android-samsung
