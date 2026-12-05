#
# Copyright (C) 2024-2026 The TWRP Open Source Project
# Copyright (C) 2026 gta4l reconstruction contributors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: based on YFMARCO47/android_device_samsung_gta4l
# (8c608c2dcb37), SeifHossam17/twrp_device_samsung_gta4l-android-12.1
# (bfb77ebcb4e3), juic3b0x/twrp12_device_samsung_gta4lwifi
# (196d1b57f3ad), and LineageOS gta4l-common (e09239b41da2).
# See CREDITS.md and docs/provenance.md.
#

LOCAL_PATH := device/samsung/gta4l

# Inherit from common AOSP configuration.
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)

PRODUCT_PLATFORM := bengal
PRODUCT_USE_DYNAMIC_PARTITIONS := true
PRODUCT_SHIPPING_API_LEVEL := 29

PRODUCT_PACKAGES += \
    otapreopt_script \
    update_engine \
    update_engine_sideload \
    update_verifier \
    android.hardware.boot@1.0-impl \
    android.hardware.boot@1.0-service \
    android.hardware.boot@1.0-impl-wrapper.recovery \
    android.hardware.boot@1.0-impl-wrapper \
    android.hardware.boot@1.0-impl.recovery \
    bootctrl.$(PRODUCT_PLATFORM) \
    bootctrl.$(PRODUCT_PLATFORM).recovery \
    fastbootd

# Read-only APFS support. The GPL-2.0 sources are fetched by
# scripts/fetch-apfs.sh and are not tracked.
PRODUCT_PACKAGES += apfs-fuse

# Read-only Android EROFS support through the AOSP erofs-utils FUSE driver.
PRODUCT_PACKAGES += erofsfuse

# QCOM decryption. These modules come from
# TeamWin/android_device_qcom_twrp-common (android-12.1).
PRODUCT_PACKAGES_ENG += \
    qcom_decrypt \
    qcom_decrypt_fbe

# Time zone data for the recovery UI.
PRODUCT_PACKAGES_ENG += \
    tzdata_twrp

# Soong namespaces.
PRODUCT_SOONG_NAMESPACES += \
    $(LOCAL_PATH)

# Screen geometry in portrait orientation.
TARGET_SCREEN_WIDTH := 2000
TARGET_SCREEN_HEIGHT := 1200
