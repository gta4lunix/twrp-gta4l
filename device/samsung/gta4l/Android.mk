#
# Copyright (C) 2026 gta4l reconstruction contributors
#
# SPDX-License-Identifier: Apache-2.0
# Provenance: original reconstruction file; see CREDITS.md.
#

LOCAL_PATH := $(call my-dir)

include $(call all-makefiles-under,$(LOCAL_PATH))

# Read-only APFS driver. The GPL-2.0 sources are fetched into apfs-fuse/ by
# scripts/fetch-apfs.sh; only this build glue is tracked. The recovery image
# already provides libfuse-lite (FUSE 2 low-level API) and libz, and bzip2 is
# linked statically.
LOCAL_PATH := $(call my-dir)

include $(CLEAR_VARS)
LOCAL_MODULE := apfs-fuse
LOCAL_MODULE_TAGS := optional
LOCAL_SRC_FILES := \
    apfs-fuse/apfsfuse/ApfsFuse.cpp \
    apfs-fuse/ApfsLib/ApfsContainer.cpp \
    apfs-fuse/ApfsLib/ApfsDir.cpp \
    apfs-fuse/ApfsLib/ApfsNodeMapper.cpp \
    apfs-fuse/ApfsLib/ApfsNodeMapperBTree.cpp \
    apfs-fuse/ApfsLib/ApfsVolume.cpp \
    apfs-fuse/ApfsLib/BTree.cpp \
    apfs-fuse/ApfsLib/BlockDumper.cpp \
    apfs-fuse/ApfsLib/CheckPointMap.cpp \
    apfs-fuse/ApfsLib/Crc32.cpp \
    apfs-fuse/ApfsLib/Decmpfs.cpp \
    apfs-fuse/ApfsLib/Device.cpp \
    apfs-fuse/ApfsLib/DeviceDMG.cpp \
    apfs-fuse/ApfsLib/DeviceLinux.cpp \
    apfs-fuse/ApfsLib/DeviceMac.cpp \
    apfs-fuse/ApfsLib/DeviceSparseImage.cpp \
    apfs-fuse/ApfsLib/DeviceWinFile.cpp \
    apfs-fuse/ApfsLib/DeviceWinPhys.cpp \
    apfs-fuse/ApfsLib/DiskImageFile.cpp \
    apfs-fuse/ApfsLib/GptPartitionMap.cpp \
    apfs-fuse/ApfsLib/KeyMgmt.cpp \
    apfs-fuse/ApfsLib/PList.cpp \
    apfs-fuse/ApfsLib/Unicode.cpp \
    apfs-fuse/ApfsLib/Util.cpp \
    apfs-fuse/Crypto/Aes.cpp \
    apfs-fuse/Crypto/AesXts.cpp \
    apfs-fuse/Crypto/Asn1Der.cpp \
    apfs-fuse/Crypto/Crypto.cpp \
    apfs-fuse/Crypto/Des.cpp \
    apfs-fuse/Crypto/Sha1.cpp \
    apfs-fuse/Crypto/Sha256.cpp \
    apfs-fuse/Crypto/TripleDes.cpp \
    apfs-fuse/3rdparty/lzfse/src/lzfse_decode.c \
    apfs-fuse/3rdparty/lzfse/src/lzfse_decode_base.c \
    apfs-fuse/3rdparty/lzfse/src/lzfse_encode.c \
    apfs-fuse/3rdparty/lzfse/src/lzfse_encode_base.c \
    apfs-fuse/3rdparty/lzfse/src/lzfse_fse.c \
    apfs-fuse/3rdparty/lzfse/src/lzvn_decode_base.c \
    apfs-fuse/3rdparty/lzfse/src/lzvn_encode_base.c \
    ../../../external/bzip2/blocksort.c \
    ../../../external/bzip2/bzlib.c \
    ../../../external/bzip2/compress.c \
    ../../../external/bzip2/crctable.c \
    ../../../external/bzip2/decompress.c \
    ../../../external/bzip2/huffman.c \
    ../../../external/bzip2/randtable.c
LOCAL_C_INCLUDES := \
    $(LOCAL_PATH)/apfs-fuse \
    $(LOCAL_PATH)/apfs-fuse/3rdparty/lzfse/src \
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
