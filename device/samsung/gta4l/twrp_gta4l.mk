#
# Copyright (C) 2024-2026 The TWRP Open Source Project
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: based on YFMARCO47/android_device_samsung_gta4l
# (8c608c2dcb37) and SeifHossam17/twrp_device_samsung_gta4l-android-12.1
# (bfb77ebcb4e3); see CREDITS.md.
#

PRODUCT_RELEASE_NAME := gta4l

# Inherit the TWRP product configuration.
$(call inherit-product, vendor/twrp/config/common.mk)

# Inherit the device configuration.
$(call inherit-product, device/samsung/gta4l/device.mk)

PRODUCT_DEVICE := gta4l
PRODUCT_NAME := twrp_gta4l
PRODUCT_BRAND := samsung
PRODUCT_MODEL := SM-T505N
PRODUCT_MANUFACTURER := samsung
PRODUCT_GMS_CLIENTID_BASE := android-samsung
