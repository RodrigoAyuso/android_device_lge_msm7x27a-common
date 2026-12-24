# Copyright (C) 2026 The LineageOS Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
# http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

LOCAL_PATH := $(call my-dir)

ifneq ($(filter v1 vee3,$(TARGET_DEVICE)),)

# Installs nothing; it only takes these packages out of the product.
#  MtpDocumentsProvider: browses cameras plugged to the USB port. There is no USB host
#  here, and it crashes each time that Files is opened, as AppFuse cannot be mounted.
#  Updater: it only finds official builds, and there are none for these devices.
#  NotoSansCJK-Regular.ttc: 18.7 MB. Replaced by the font below, of 4 MB, and for
#  Korean by a file of the same name with 1.2 MB, which msm7x27a-common.mk copies.
include $(CLEAR_VARS)
LOCAL_MODULE := LgeSmallSystem
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_UNINSTALLABLE_MODULE := true
LOCAL_OVERRIDES_PACKAGES := \
    MtpDocumentsProvider \
    Updater \
    NotoSansCJK-Regular.ttc
LOCAL_SRC_FILES := Android.mk
include $(BUILD_PREBUILT)

# fonts.mk already asks for this module and fonts.xml already falls back to it, but
# frameworks/base only defines it when SMALLER_FONT_FOOTPRINT also drops the emoji.
ifneq ($(SMALLER_FONT_FOOTPRINT),true)
include $(CLEAR_VARS)
LOCAL_MODULE := DroidSansFallback.ttf
LOCAL_MODULE_CLASS := ETC
LOCAL_MODULE_TAGS := optional
LOCAL_MODULE_PATH := $(TARGET_OUT)/fonts
LOCAL_SRC_FILES := ../../../../frameworks/base/data/fonts/DroidSansFallbackFull.ttf
include $(BUILD_PREBUILT)
endif

endif
