#
# Copyright (C) 2024-2026 The Android Open Source Project
# Copyright (C) 2024-2026 TeamWin Recovery Project
#
# SPDX-License-Identifier: Apache-2.0
#

LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_DEVICE),Z3_UP_2)
include $(call all-subdir-makefiles,$(LOCAL_PATH))
endif
