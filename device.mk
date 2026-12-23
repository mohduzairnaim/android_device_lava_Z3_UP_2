#
# Copyright (C) 2024-2026 The Android Open Source Project
# Copyright (C) 2024-2026 TeamWin Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := device/lava/Z3_UP_2

# API / VNDK
PRODUCT_SHIPPING_API_LEVEL := 30
TARGET_VNDK_VERSION := 30

# Dynamic partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# A/B OTA
AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=ext4 \
    POSTINSTALL_OPTIONAL_system=true

# HIDL interface libraries required by prebuilt stock HALs
# (vendor/bin/hw/android.hardware.boot@1.1-service, keymaster@4.0, gatekeeper@1.0)
PRODUCT_PACKAGES += \
    android.hardware.boot@1.0 \
    android.hardware.boot@1.1 \
    android.hardware.gatekeeper@1.0 \
    android.hardware.keymaster@3.0 \
    android.hardware.keymaster@4.0

# Fastbootd HAL (for flashing dynamic partitions)
PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.0-impl-mock \
    fastbootd

# Update engine & sideload
PRODUCT_PACKAGES += \
    otapreopt_script \
    cppreopts.sh \
    update_engine \
    update_verifier \
    update_engine_sideload

# Device-specific recovery properties
TARGET_SYSTEM_PROP += $(LOCAL_PATH)/system.prop
