# Copyright (C) 2013-2016 The CyanogenMod Project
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

# This file sets variables that control the way modules are built
# thorughout the system. It should not be used to conditionally
# disable makefiles (the proper mechanism to control what gets
# included in a build is to use PRODUCT_PACKAGES in a product
# definition file).

# WARNING: This line must come *before* including the proprietary
# variant, so that it gets overwritten by the parent (which goes
# against the traditional rules of inheritance).

# inherit from the proprietary version
-include vendor/lge/msm7x27a-common/BoardConfigVendor.mk

# Vendor
BOARD_VENDOR := lge

# Compiler Optimization
ARCH_ARM_HIGH_OPTIMIZATION := true
ARCH_ARM_HIGH_OPTIMIZATION_COMPAT := true

# Platform
TARGET_NO_BOOTLOADER := true
TARGET_BOOTLOADER_BOARD_NAME := 7x27
TARGET_BOARD_PLATFORM := msm7x27a
TARGET_BOARD_PLATFORM_GPU := qcom-adreno200

# Arch
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := cortex-a9
TARGET_USE_QCOM_BIONIC_OPTIMIZATION := true
TARGET_AVOID_DRAW_TEXTURE_EXTENSION := true
TARGET_USES_16BPPSURFACE_FOR_OPAQUE := true

# Kernel
TARGET_KERNEL_SOURCE := kernel/lge/msm7x27a-common
BOARD_MKBOOTIMG_ARGS := --ramdisk_offset 0x1200000
BOARD_KERNEL_BASE := 0x00200000
BOARD_KERNEL_PAGESIZE := 4096
KERNEL_TOOLCHAIN_PREFIX := arm-linux-androideabi-
KERNEL_TOOLCHAIN := "$(ANDROID_BUILD_TOP)/prebuilts/gcc/$(HOST_OS)-x86/arm/arm-linux-androideabi-4.9/bin/"
KERNEL_HAS_FINIT_MODULE := false

# CM 14.1 applies this override after both kernel and header defconfigs.
# All devices using the common boot ramdisk must be able to decode LZ4.
KERNEL_CONFIG_OVERRIDE := CONFIG_RD_LZ4=y
TARGET_NOT_USE_GZIP_RECOVERY_RAMDISK := true
BOARD_CUSTOM_BOOTIMG_MK := device/lge/msm7x27a-common/lz4-boot.mk

# Partitions
BOARD_FLASH_BLOCK_SIZE := 131072
TARGET_USERIMAGES_USE_EXT4 := true

# QCOM Display Stuff
BOARD_USES_QCOM_HARDWARE := true
BOARD_ADRENO_DECIDE_TEXTURE_TARGET := true
USE_OPENGL_RENDERER := true
TARGET_USES_ION := true
TARGET_DISPLAY_USE_RETIRE_FENCE := true
TARGET_NO_INITLOGO := true
TARGET_NO_ADAPTIVE_PLAYBACK := true
BOARD_CANT_REALLOCATE_OMX_BUFFERS := true

# Bluetooth
BOARD_HAVE_BLUETOOTH := true

# Audio
BOARD_USES_LEGACY_ALSA_AUDIO := true

# FM Radio (Qualcomm Tavarua)
BOARD_HAVE_QCOM_FM := true
ifneq ($(filter v1 vee3,$(TARGET_DEVICE)),)
TARGET_QCOM_NO_FM_FIRMWARE := false
TARGET_FM_LEGACY_PATCHLOADER := true
BOARD_SEPOLICY_DIRS += device/lge/msm7x27a-common/sepolicy-fm69
else
TARGET_QCOM_NO_FM_FIRMWARE := true
endif

# GPS
BOARD_VENDOR_QCOM_GPS_LOC_API_AMSS_VERSION := 50000
USE_DEVICE_SPECIFIC_GPS := true

# Bootanimation
TARGET_BOOTANIMATION_PRELOAD := true
TARGET_BOOTANIMATION_TEXTURE_CACHE := true
ifneq ($(filter v1 vee3,$(TARGET_DEVICE)),)
# The generated animation runs at 60 fps, which takes a third of the CPU while the
# system starts, and plays 4 more seconds once it is ready. The same drawing at 30 fps,
# with a shorter end. Made by prebuilt/make-bootanimation.py.
TARGET_BOOTANIMATION := device/lge/msm7x27a-common/prebuilt/bootanimation-240x320.zip
endif

# Camera
USE_DEVICE_SPECIFIC_CAMERA := true
TARGET_HAS_LEGACY_CAMERA_HAL1 := true

# Light
TARGET_PROVIDES_LIBLIGHT := true

# Hardware
BOARD_HARDWARE_CLASS := device/lge/msm7x27a-common/cmhw

# SEPolicy
include device/qcom/sepolicy/sepolicy.mk
# Keep the old policy directory disabled; use the Android 7.1 policy for these boards.
ifneq ($(filter v1 vee3,$(TARGET_DEVICE)),)
BOARD_SEPOLICY_DIRS += device/lge/msm7x27a-common/sepolicy-v1-vee3
endif

# WLAN
BOARD_HAS_QCOM_WLAN              := true
BOARD_HAS_QCOM_WLAN_SDK          := true
BOARD_WLAN_DEVICE                := qcwcn
WPA_SUPPLICANT_VERSION           := VER_0_8_X
BOARD_WPA_SUPPLICANT_DRIVER      := NL80211
BOARD_WPA_SUPPLICANT_PRIVATE_LIB := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
BOARD_HOSTAPD_DRIVER             := NL80211
BOARD_HOSTAPD_PRIVATE_LIB        := lib_driver_cmd_$(BOARD_WLAN_DEVICE)
WIFI_EXT_MODULE_PATH             := "/system/lib/modules/librasdioif.ko"
WIFI_DRIVER_MODULE_PATH          := "/system/lib/modules/wlan.ko"
WIFI_EXT_MODULE_NAME             := "librasdioif"
WIFI_DRIVER_MODULE_NAME          := "wlan"
WIFI_DRIVER_FW_PATH_STA          := "sta"
WIFI_DRIVER_FW_PATH_AP           := "ap"
WIFI_DRIVER_FW_PATH_P2P          := "p2p"
WIFI_DRIVER_FW_PATH_PARAM        := "/data/misc/wifi/fwpath"

# Enable Minikin text layout engine (will be the default soon)
USE_MINIKIN := true

# jemalloc for low-ram targets
MALLOC_SVELTE := true

# Include an expanded selection of fonts
EXTENDED_FONT_FOOTPRINT := true

# Bionic
BOARD_USES_LEGACY_MMAP := true
TARGET_NEEDS_PLATFORM_TEXT_RELOCATIONS := true

# Charger
BOARD_CHARGER_SHOW_PERCENTAGE := true
# The backlight is driven by a chip of its own. Blanking the framebuffer at the end
# of the animation turns the panel off, but not this light.
BACKLIGHT_PATH := /sys/class/leds/lcd-backlight/brightness

# RIL
BOARD_RIL_CLASS += ../../../device/lge/msm7x27a-common/ril
TARGET_RIL_VARIANT := legacy
TARGET_RIL_SUPPORT_SEEK := true

# Recovery
BOARD_NO_SECURE_DISCARD := true

# Leave out what takes room in /system without being useful on the smallest devices.
ifneq ($(filter v1 vee3,$(TARGET_DEVICE)),)
include device/lge/msm7x27a-common/small-system.mk
endif
