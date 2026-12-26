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

$(call inherit-product, device/common/gps/gps_us_supl.mk)
$(call inherit-product, device/lge/msm7x27a-common/prebuilt/prebuilt.mk)
$(call inherit-product, vendor/lge/msm7x27a-common/msm7x27a-common-vendor.mk)

# Dalvik heap
ifneq ($(filter cm_v1 cm_vee3 lineage_v1 lineage_vee3,$(TARGET_PRODUCT)),)
# As in phone-hdpi-512-dalvik-heap.mk, but with up to 4 MB of free heap instead of 2:
# system_server spent a sixth of the first minutes collecting garbage, about 1 MB at a
# time. Of repeated properties only the first one counts, so do not inherit that file.
PRODUCT_PROPERTY_OVERRIDES += \
    dalvik.vm.heapstartsize=5m \
    dalvik.vm.heapgrowthlimit=48m \
    dalvik.vm.heapsize=128m \
    dalvik.vm.heaptargetutilization=0.65 \
    dalvik.vm.heapminfree=1m \
    dalvik.vm.heapmaxfree=4m
else
$(call inherit-product, frameworks/native/build/phone-hdpi-512-dalvik-heap.mk)
endif

DEVICE_PACKAGE_OVERLAYS += device/lge/msm7x27a-common/overlay

# Keep the stock wallpaper within the legacy display heap on V1 and Vee3.
ifneq ($(filter cm_v1 cm_vee3 lineage_v1 lineage_vee3,$(TARGET_PRODUCT)),)
PRODUCT_PACKAGE_OVERLAYS := device/lge/msm7x27a-common/overlay-lowram-wallpaper $(PRODUCT_PACKAGE_OVERLAYS)
endif

# Common ramdisk
PRODUCT_PACKAGES += init.lge.shared.rc
PRODUCT_COPY_FILES += \
    device/lge/msm7x27a-common/rootdir/root/fstab.lge.shared:root/fstab.lge.shared \
    device/lge/msm7x27a-common/rootdir/root/init.lge.usb.rc:root/init.lge.usb.rc

# Common audio policy and media codecs
ifneq ($(filter cm_v1 cm_vee3 lineage_v1 lineage_vee3,$(TARGET_PRODUCT)),)
DEVICE_PACKAGE_OVERLAYS += device/lge/msm7x27a-common/overlay-vee3-fm
PRODUCT_PACKAGES += vee3_fm_loader
ifneq ($(filter cm_vee3 lineage_vee3,$(TARGET_PRODUCT)),)
# As in the stock LG-E425f build.prop. fm_qsoc_patches needs it for the DAC.
# V1 uses the digital path: LG builds its kernel with CONFIG_LGE_ADUIO_FM_DIGITAL.
PRODUCT_PROPERTY_OVERRIDES += ro.fm.analogpath.supported=true
PRODUCT_COPY_FILES += \
    vendor/lge/vee3/proprietary/bin/fm_qsoc_patches_vee3:system/bin/fm_qsoc_patches_vee3
else
# The same program, with the patches of the WCN2243 2.1 from the stock LG-E410.
PRODUCT_COPY_FILES += \
    vendor/lge/v1/proprietary/bin/fm_qsoc_patches_v1:system/bin/fm_qsoc_patches_vee3
endif

PRODUCT_COPY_FILES += device/lge/msm7x27a-common/rootdir/system/etc/audio_policy_vee3_fm.conf:system/etc/audio_policy.conf
else
PRODUCT_COPY_FILES += device/lge/msm7x27a-common/rootdir/system/etc/audio_policy.conf:system/etc/audio_policy.conf
endif
PRODUCT_COPY_FILES += device/lge/msm7x27a-common/rootdir/system/etc/media_codecs.xml:system/etc/media_codecs.xml

# Common Keylayouts
PRODUCT_COPY_FILES += \
    device/lge/msm7x27a-common/rootdir/system/usr/keylayout/7k_handset.kl:system/usr/keylayout/7k_handset.kl \
    device/lge/msm7x27a-common/rootdir/system/usr/keylayout/7x27a_kp.kl:system/usr/keylayout/7x27a_kp.kl

# Overlays
PRODUCT_COPY_FILES += \
    device/lge/msm7x27a-common/rootdir/system/etc/wifi/p2p_supplicant_overlay.conf:system/etc/wifi/p2p_supplicant_overlay.conf \
    device/lge/msm7x27a-common/rootdir/system/etc/wifi/wpa_supplicant_overlay.conf:system/etc/wifi/wpa_supplicant_overlay.conf

# SoftAP
PRODUCT_COPY_FILES += \
    device/lge/msm7x27a-common/rootdir/system/etc/hostapd/hostapd.accept:system/etc/hostapd/hostapd.accept \
    device/lge/msm7x27a-common/rootdir/system/etc/hostapd/hostapd.deny:system/etc/hostapd/hostapd.deny \
    device/lge/msm7x27a-common/rootdir/system/etc/hostapd/hostapd_default.conf:system/etc/hostapd/hostapd_default.conf

# Wlan
ifneq (exists, $(shell test -d $(TOP)/vendor/qcom/proprietary/wlan/volans && echo exists))
PRODUCT_COPY_FILES += \
    device/lge/msm7x27a-common/rootdir/system/etc/firmware/wlan/volans/WCN1314_qcom_wlan_nv.bin:system/etc/firmware/wlan/volans/WCN1314_qcom_wlan_nv.bin \
    device/lge/msm7x27a-common/rootdir/system/etc/firmware/wlan/volans/WCN1314_qcom_fw.bin:system/etc/firmware/wlan/volans/WCN1314_qcom_fw.bin \
    device/lge/msm7x27a-common/rootdir/system/etc/firmware/wlan/volans/WCN1314_cfg.dat:system/etc/firmware/wlan/volans/WCN1314_cfg.dat \
    device/lge/msm7x27a-common/rootdir/system/etc/firmware/wlan/volans/WCN1314_qcom_cfg.ini:system/etc/firmware/wlan/volans/WCN1314_qcom_cfg.ini
endif

# Permission files
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.bluetooth.xml:system/etc/permissions/android.hardware.bluetooth.xml \
    frameworks/native/data/etc/android.hardware.camera.xml:system/etc/permissions/android.hardware.camera.xml \
    frameworks/native/data/etc/android.hardware.location.gps.xml:system/etc/permissions/android.hardware.location.gps.xml \
    frameworks/native/data/etc/android.hardware.location.xml:system/etc/permissions/android.hardware.location.xml \
    frameworks/native/data/etc/android.hardware.sensor.accelerometer.xml:system/etc/permissions/android.hardware.sensor.accelerometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.proximity.xml:system/etc/permissions/android.hardware.sensor.proximity.xml \
    frameworks/native/data/etc/android.hardware.telephony.gsm.xml:system/etc/permissions/android.hardware.telephony.gsm.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.distinct.xml:system/etc/permissions/android.hardware.touchscreen.multitouch.distinct.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.jazzhand.xml:system/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.xml:system/etc/permissions/android.hardware.touchscreen.xml \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:system/etc/permissions/android.hardware.usb.accessory.xml \
    frameworks/native/data/etc/android.hardware.usb.host.xml:system/etc/permissions/android.hardware.usb.host.xml \
    frameworks/native/data/etc/android.hardware.wifi.direct.xml:system/etc/permissions/android.hardware.wifi.direct.xml \
    frameworks/native/data/etc/android.hardware.wifi.xml:system/etc/permissions/android.hardware.wifi.xml \
    frameworks/native/data/etc/android.software.sip.voip.xml:system/etc/permissions/android.software.sip.voip.xml \
    frameworks/native/data/etc/handheld_core_hardware.xml:system/etc/permissions/handheld_core_hardware.xml

# V1 has no compass, and neither V1 nor Vee3 has a gyroscope
ifeq ($(filter cm_v1 lineage_v1,$(TARGET_PRODUCT)),)
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.sensor.compass.xml:system/etc/permissions/android.hardware.sensor.compass.xml
endif
ifeq ($(filter cm_v1 cm_vee3 lineage_v1 lineage_vee3,$(TARGET_PRODUCT)),)
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.sensor.gyroscope.xml:system/etc/permissions/android.hardware.sensor.gyroscope.xml
endif

# Google Media Codecs
PRODUCT_COPY_FILES += \
    frameworks/av/media/libstagefright/data/media_codecs_google_audio.xml:system/etc/media_codecs_google_audio.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_telephony.xml:system/etc/media_codecs_google_telephony.xml \
    frameworks/av/media/libstagefright/data/media_codecs_google_video_le.xml:system/etc/media_codecs_google_video_le.xml

# GAPPS
PRODUCT_COPY_FILES += \
    device/lge/msm7x27a-common/rootdir/system/etc/init.d/99googlelatinimefix:system/etc/init.d/99googlelatinimefix

# Display HAL
PRODUCT_PACKAGES += \
    gralloc.msm7x27a \
    copybit.msm7x27a \
    libqdMetaData \
    memtrack.msm7x27a

# Off-mode Charging
PRODUCT_PACKAGES += \
    charger \
    charger_res_images

# Media HAL
PRODUCT_PACKAGES += \
    libmm-omxcore \
    libOmxCore \
    libstagefrighthw

# GPS HAL
PRODUCT_PACKAGES += \
    gps.msm7x27a

# Power Hal
PRODUCT_PACKAGES += \
    power.msm7x27a

# Camera Hal
PRODUCT_PACKAGES += \
    camera.msm7x27a

# Legacy camera metadata contains pointers shared with the video encoder.
PRODUCT_PROPERTY_OVERRIDES += \
    media.stagefright.legacyencoder=true \
    media.stagefright.less-secure=true

# HWComposer
PRODUCT_PACKAGES += \
    hwcomposer.msm7x27a

# Light HAL
PRODUCT_PACKAGES += \
    lights.msm7x27a

# EXT4
PRODUCT_PACKAGES += \
    make_ext4fs \
    e2fsck

# Usb
PRODUCT_PACKAGES += \
    com.android.future.usb.accessory

# Audio HAL
PRODUCT_PACKAGES += \
    libaudioutils \
    audio.a2dp.default \
    audio.usb.default \
    audio.r_submix.default \
    audio.primary.msm7x27a \
    audio_policy.msm7x27a \
    libaudioparameter \
    libaudio-resampler

# FM Radio (LineageOS)
PRODUCT_PACKAGES += \
    FMRadio \
    libfmjni

# BT HAL
PRODUCT_PACKAGES += \
    libbt-vendor

# WiFi
PRODUCT_PACKAGES += \
    libnetcmdiface \
    libQWiFiSoftApCfg \
    libwpa_client \
    hostapd \
    wpa_supplicant \
    wpa_supplicant.conf

# Adreno
PRODUCT_PACKAGES += \
    libstlport

# For userdebug builds
ifeq ($(TARGET_BUILD_VARIANT),userdebug)
ADDITIONAL_DEFAULT_PROPERTIES += \
    ro.secure="false" \
    ro.adb.secure="false"
endif

# SDCard
PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    persist.fuse_sdcard="true"

# QCOM
PRODUCT_PROPERTY_OVERRIDES += \
    com.qc.hardware="true" \
    ro.vendor.extension_library="/system/lib/libqc-opt.so"

# OpenGL
PRODUCT_PROPERTY_OVERRIDES += \
    ro.opengles.version="131072"

# WiFi
PRODUCT_PROPERTY_OVERRIDES += \
    wifi.interface="wlan0"

# Display Composition
PRODUCT_PROPERTY_OVERRIDES += \
    debug.composition.type="dyn" \
    persist.hwc.mdpcomp.enable="false"

# Use Hardware Rendering
PRODUCT_PROPERTY_OVERRIDES += \
    debug.sf.hw="1"

# Media StageFright
PRODUCT_PROPERTY_OVERRIDES += \
    media.stagefright.enable-player="true" \
    media.stagefright.enable-meta="false" \
    media.stagefright.enable-scan="true" \
    media.stagefright.enable-http="true" \
    media.stagefright.enable-fma2dp="true" \
    media.stagefright.enable-aac="true" \
    media.stagefright.enable-qcp="true"

# RIL
PRODUCT_PROPERTY_OVERRIDES += \
    ril.subscription.types="NV,RUIM" \
    ro.telephony.call_ring.multiple="false" \
    ro.telephony.call_ring="false" \
    ro.telephony.default_network="0" \
    ro.telephony.ril_class="JSRQualcommRIL" \
    ro.telephony.ril.config="qcomdsds,skippinpukcount,simactivation" \
    rild.libpath="/system/lib/libril-qc-qmi-1.so"

# Data
PRODUCT_PROPERTY_OVERRIDES += \
    ro.use_data_netmgrd="true" \
    persist.data.ds_fmc_app.mode="0"

# SIM
PRODUCT_PROPERTY_OVERRIDES += \
    persist.service.factory.enable="0" \
    persist.radio.apm_sim_not_pwdn="1"

# Debug
PRODUCT_PROPERTY_OVERRIDES += \
    debug.gralloc.map_fb_memory="1" \
    debug.hwc.fakevsync="1"

# Audio
PRODUCT_PROPERTY_OVERRIDES += \
    audio.offload.disable="1"

# Force Camera Portability API, since newer camera API isn't supported.
PRODUCT_PROPERTY_OVERRIDES += \
    camera2.portability.force_api="1"

# ART
PRODUCT_PROPERTY_OVERRIDES += \
    dalvik.vm.dex2oat-filter="speed-profile" \
    dalvik.vm.dex2oat-swap="false" \
    dalvik.vm.image-dex2oat-filter="speed"

# Bound device-side compilation on the single-core V1 and Vee3. This does not
# change compiler filters, JIT, DEXPREOPT, package selection or CPU clock limits.
ifneq ($(filter cm_v1 cm_vee3 lineage_v1 lineage_vee3,$(TARGET_PRODUCT)),)
PRODUCT_PROPERTY_OVERRIDES += \
    dalvik.vm.dex2oat-threads=1 \
    dalvik.vm.boot-dex2oat-threads=1

# Compile apps up to this size when they are installed. Interpreting them takes CPU
# time that video and games need. Larger ones still wait for the background job.
PRODUCT_PROPERTY_OVERRIDES += pm.dexopt.install-small-mb=30

# Messages of the prebuilt libraries that repeat at every boot and tell nothing
PRODUCT_PROPERTY_OVERRIDES += \
    log.tag.VENC_OMX=S \
    log.tag.VENC_ENC=S \
    log.tag.OMXClient=W \
    log.tag.MediaPlayerService=W \
    log.tag.android_hardware_fm=W \
    log.tag.linker=E

# Keep fewer idle processes: with about 414 MB of RAM the default of 32 (16 of
# them empty) fills zRAM and leaves the foreground app thrashing its file pages.
PRODUCT_PROPERTY_OVERRIDES += \
    ro.sys.fw.bg_apps_limit=12

# Neither device has a camera flash. Looking for one opens every camera, twice.
PRODUCT_PROPERTY_OVERRIDES += \
    ro.camera.no_flash_units=true

# The animation of crDroid is 1800 pixels wide: only its middle would be seen, and each
# frame takes 2.7 MB. The same one for 240x320, by prebuilt/make-bootanimation-crdroid.py.
PRODUCT_BOOTANIMATION := device/lge/msm7x27a-common/prebuilt/bootanimation-crdroid-240x320.zip

# See small/Android.mk
PRODUCT_PACKAGES += \
    LgeSmallSystem
PRODUCT_COPY_FILES += \
    device/lge/msm7x27a-common/small/NotoSansCJK-Regular.ttc:system/fonts/NotoSansCJK-Regular.ttc

# Tracks at other rates (SoundPool pitch) still need resampling; use the cheap one.
PRODUCT_PROPERTY_OVERRIDES += \
    af.resampler.quality=5
endif

# Let the display processor copy (and turn) simple frames instead of the GPU.
# Anything it cannot do, and any error, falls back to GLES. Flip pages with
# FBIOPAN_DISPLAY, which does not set the whole mode again on every frame.
# V1 and Vee3 have the same 240x320 display setup.
ifneq ($(filter cm_v1 cm_vee3 lineage_v1 lineage_vee3,$(TARGET_PRODUCT)),)
PRODUCT_PROPERTY_OVERRIDES += \
    debug.hwc.mdp303=4 \
    debug.vee3.pan=1

# Larger side of the screen, for the VP9 decoder (see ffvp9/README.md)
PRODUCT_PROPERTY_OVERRIDES += media.vp9dec.screen=320

# The HWUI defaults (24 MB of textures, 16 MB of layers and 1.5 MB of glyphs per
# app) are for screens with at least five times the pixels. GPU memory cannot be
# swapped out. A 14 MB texture cache still holds a whole 3 MP picture.
PRODUCT_PROPERTY_OVERRIDES += \
    ro.hwui.texture_cache_size=14 \
    ro.hwui.layer_cache_size=4 \
    ro.hwui.path_cache_size=2 \
    ro.hwui.r_buffer_cache_size=1 \
    ro.hwui.drop_shadow_cache_size=1 \
    ro.hwui.text_small_cache_width=512 \
    ro.hwui.text_small_cache_height=256 \
    ro.hwui.text_large_cache_width=1024 \
    ro.hwui.text_large_cache_height=256
endif

# For applications to determine if they should turn off specific memory-intensive
# features that work poorly on low-memory devices.
PRODUCT_PROPERTY_OVERRIDES += \
    ro.config.low_ram="true" \
    persist.sys.force_highendgfx="true"

# Disable atlas services on low-ram targets
PRODUCT_PROPERTY_OVERRIDES += \
    config.disable_atlas="true"

# Install the launch response profile only on the single-core V1 and Vee3.
ifneq ($(filter cm_v1 cm_vee3 lineage_v1 lineage_vee3,$(TARGET_PRODUCT)),)
PRODUCT_COPY_FILES += \
    device/lge/msm7x27a-common/rootdir/system/etc/init/lge-launch-response.rc:system/etc/init/lge-launch-response.rc
endif
