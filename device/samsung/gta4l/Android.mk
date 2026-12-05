#
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: original reconstruction file; see CREDITS.md.
#

LOCAL_PATH := $(call my-dir)

include $(call all-makefiles-under,$(LOCAL_PATH))

# Read-only APFS driver. The GPL-2.0 sources are fetched into apfs-src/ by
# scripts/fetch-apfs.sh; only this build glue is tracked. The recovery image
# already provides libfuse-lite (FUSE 2 low-level API) and libz, and bzip2 is
# linked statically.
LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)
LOCAL_MODULE := apfs-fuse
LOCAL_MODULE_TAGS := optional
LOCAL_SRC_FILES := \
    apfs-src/apfsfuse/ApfsFuse.cpp \
    apfs-src/ApfsLib/ApfsContainer.cpp \
    apfs-src/ApfsLib/ApfsDir.cpp \
    apfs-src/ApfsLib/ApfsNodeMapper.cpp \
    apfs-src/ApfsLib/ApfsNodeMapperBTree.cpp \
    apfs-src/ApfsLib/ApfsVolume.cpp \
    apfs-src/ApfsLib/BTree.cpp \
    apfs-src/ApfsLib/BlockDumper.cpp \
    apfs-src/ApfsLib/CheckPointMap.cpp \
    apfs-src/ApfsLib/Crc32.cpp \
    apfs-src/ApfsLib/Decmpfs.cpp \
    apfs-src/ApfsLib/Device.cpp \
    apfs-src/ApfsLib/DeviceDMG.cpp \
    apfs-src/ApfsLib/DeviceLinux.cpp \
    apfs-src/ApfsLib/DeviceMac.cpp \
    apfs-src/ApfsLib/DeviceSparseImage.cpp \
    apfs-src/ApfsLib/DeviceWinFile.cpp \
    apfs-src/ApfsLib/DeviceWinPhys.cpp \
    apfs-src/ApfsLib/DiskImageFile.cpp \
    apfs-src/ApfsLib/GptPartitionMap.cpp \
    apfs-src/ApfsLib/KeyMgmt.cpp \
    apfs-src/ApfsLib/PList.cpp \
    apfs-src/ApfsLib/Unicode.cpp \
    apfs-src/ApfsLib/Util.cpp \
    apfs-src/Crypto/Aes.cpp \
    apfs-src/Crypto/AesXts.cpp \
    apfs-src/Crypto/Asn1Der.cpp \
    apfs-src/Crypto/Crypto.cpp \
    apfs-src/Crypto/Des.cpp \
    apfs-src/Crypto/Sha1.cpp \
    apfs-src/Crypto/Sha256.cpp \
    apfs-src/Crypto/TripleDes.cpp \
    apfs-src/3rdparty/lzfse/src/lzfse_decode.c \
    apfs-src/3rdparty/lzfse/src/lzfse_decode_base.c \
    apfs-src/3rdparty/lzfse/src/lzfse_encode.c \
    apfs-src/3rdparty/lzfse/src/lzfse_encode_base.c \
    apfs-src/3rdparty/lzfse/src/lzfse_fse.c \
    apfs-src/3rdparty/lzfse/src/lzvn_decode_base.c \
    apfs-src/3rdparty/lzfse/src/lzvn_encode_base.c \
    ../../../external/bzip2/blocksort.c \
    ../../../external/bzip2/bzlib.c \
    ../../../external/bzip2/compress.c \
    ../../../external/bzip2/crctable.c \
    ../../../external/bzip2/decompress.c \
    ../../../external/bzip2/huffman.c \
    ../../../external/bzip2/randtable.c
LOCAL_C_INCLUDES := \
    $(LOCAL_PATH)/apfs-src \
    $(LOCAL_PATH)/apfs-src/3rdparty/lzfse/src \
    external/ntfs-3g/include/fuse-lite \
    external/bzip2
LOCAL_CFLAGS := \
    -DUSE_FUSE2 \
    -DFUSE_USE_VERSION=26 \
    -D_FILE_OFFSET_BITS=64 \
    -D_DARWIN_USE_64_BIT_INODE \
    -DUSE_MMAP \
    -Wno-error \
    -Wno-unused-parameter \
    -Wno-sign-compare \
    -fexceptions \
    -frtti
LOCAL_SHARED_LIBRARIES := libfuse-lite libz
LOCAL_MODULE_PATH := $(TARGET_RECOVERY_ROOT_OUT)/system/bin
include $(BUILD_EXECUTABLE)

# Read-only EROFS userspace driver for Android super logical partitions.
# The stock Samsung kernel has CONFIG_EROFS_FS disabled and enforces module
# signatures, so EROFS is mounted through the same FUSE 2 high-level library
# that TWRP already builds. The AOSP erofs-utils source is part of the pinned
# TWRP manifest (external/erofs-utils).
EROFSPATH := ../../../external/erofs-utils

include $(CLEAR_VARS)
LOCAL_MODULE := erofsfuse
LOCAL_MODULE_TAGS := optional
LOCAL_SRC_FILES := \
    $(EROFSPATH)/fuse/main.c \
    $(EROFSPATH)/fuse/dir.c \
    $(EROFSPATH)/lib/config.c \
    $(EROFSPATH)/lib/io.c \
    $(EROFSPATH)/lib/cache.c \
    $(EROFSPATH)/lib/super.c \
    $(EROFSPATH)/lib/inode.c \
    $(EROFSPATH)/lib/xattr.c \
    $(EROFSPATH)/lib/exclude.c \
    $(EROFSPATH)/lib/namei.c \
    $(EROFSPATH)/lib/data.c \
    $(EROFSPATH)/lib/compress.c \
    $(EROFSPATH)/lib/compressor.c \
    $(EROFSPATH)/lib/zmap.c \
    $(EROFSPATH)/lib/decompress.c \
    $(EROFSPATH)/lib/compressor_lz4.c
LOCAL_C_INCLUDES := \
    $(LOCAL_PATH)/$(EROFSPATH)/include \
    $(LOCAL_PATH)/$(EROFSPATH)/lib \
    $(LOCAL_PATH)/$(EROFSPATH)/fuse \
    bootable/recovery/fuse/include \
    bootable/recovery/fuse/android \
    external/lz4/lib
LOCAL_CFLAGS := \
    -D_FILE_OFFSET_BITS=64 \
    -DFUSE_USE_VERSION=26 \
    -DPACKAGE_VERSION=\"1.5\" \
    -DHAVE_FALLOCATE \
    -DHAVE_LINUX_TYPES_H \
    -DHAVE_LIBSELINUX \
    -DLZ4_ENABLED \
    -Wno-error \
    -Wno-unused-parameter \
    -Wno-sign-compare \
    -Wno-pointer-arith
LOCAL_SHARED_LIBRARIES := libcutils libselinux libutils
LOCAL_STATIC_LIBRARIES := libfusetwrp liblz4
LOCAL_MODULE_PATH := $(TARGET_RECOVERY_ROOT_OUT)/system/bin
include $(BUILD_EXECUTABLE)
