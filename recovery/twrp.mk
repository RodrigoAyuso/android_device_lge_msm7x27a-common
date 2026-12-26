# TWRP settings shared by the 240x320 second generation devices (V1 and Vee3).
# Include from the device BoardConfig.mk, after BoardConfigCommon.mk.

# Recovery
DEVICE_RESOLUTION := 240x320
RECOVERY_GRAPHICS_USE_LINELENGTH := true
RECOVERY_FSTAB_VERSION := 2
TARGET_RECOVERY_PIXEL_FORMAT := "RGB_565"
TARGET_RECOVERY_QCOM_RTC_FIX := true
BOARD_USES_MMCUTILS := true
BOARD_HAS_NO_MISC_PARTITION := true
BOARD_HAS_NO_SELECT_BUTTON := true

# TWRP only ships 480x800 and larger portrait themes; scaled down to these
# screens their text is unreadable. This one is laid out for 240x320.
TW_CUSTOM_THEME := device/lge/msm7x27a-common/recovery/theme/portrait_ldpi

# TWRP
RECOVERY_VARIANT := omni
TW_EXTERNAL_STORAGE_PATH := "/external_sd"
TW_EXTERNAL_STORAGE_MOUNT_POINT := "external_sd"
TW_DEFAULT_EXTERNAL_STORAGE := true
TW_FLASH_FROM_STORAGE := true
TW_NO_CPU_TEMP := true
TW_BRIGHTNESS_PATH := /sys/class/leds/lcd-backlight/brightness
RECOVERY_SDCARD_ON_DATA := true

# The minimal kernels already include what the Oreo fragment would add.
TARGET_KERNEL_ADDITIONAL_CONFIG :=

# Keep recovery.img below the 12 MiB partition
LZMA_RAMDISK_TARGETS := recovery
TW_EXCLUDE_PYTHON := true
TW_EXCLUDE_BASH := true
TW_EXCLUDE_NANO := true
TW_EXCLUDE_TZDATA := true
BOARD_RECOVERY_IMAGE_PREPARE = $(hide) sh device/lge/msm7x27a-common/recovery/trim-ramdisk.sh $(TARGET_RECOVERY_ROOT_OUT)
