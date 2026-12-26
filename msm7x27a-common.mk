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

$(call inherit-product, device/lge/msm7x27a-common/runtime/compat.mk)
$(call inherit-product, device/lge/msm7x27a-common/graphics/product.mk)
$(call inherit-product, device/lge/msm7x27a-common/boot/product.mk)
$(call inherit-product, device/lge/msm7x27a-common/audio/product.mk)

$(call inherit-product-if-exists, device/common/gps/gps_us_supl.mk)
$(call inherit-product, frameworks/native/build/phone-hdpi-512-dalvik-heap.mk)
$(call inherit-product, vendor/lge/msm7x27a-common/msm7x27a-common-vendor.mk)

DEVICE_PACKAGE_OVERLAYS += device/lge/msm7x27a-common/overlay

# V1 retains its existing wallpaper; Vee3 gets the Oreo artwork at native scale.
ifneq ($(filter cm_v1 lineage_v1,$(TARGET_PRODUCT)),)
PRODUCT_PACKAGE_OVERLAYS := device/lge/msm7x27a-common/overlay-lowram-wallpaper $(PRODUCT_PACKAGE_OVERLAYS)
endif
ifneq ($(filter cm_vee3 lineage_vee3,$(TARGET_PRODUCT)),)
PRODUCT_PACKAGE_OVERLAYS := device/lge/vee3/performance/overlay $(PRODUCT_PACKAGE_OVERLAYS)
endif

# Common ramdisk
PRODUCT_COPY_FILES += \
    device/lge/msm7x27a-common/rootdir/root/init.lge.shared.rc:root/init.lge.shared.rc \
    device/lge/msm7x27a-common/boot/init.lge.oreo.rc:root/init.lge.oreo.rc \
    device/lge/msm7x27a-common/rootdir/root/fstab.lge.shared:root/fstab.lge.shared \
    device/lge/msm7x27a-common/rootdir/root/init.lge.usb.rc:root/init.lge.usb.rc

# Common audio policy and media codecs
PRODUCT_COPY_FILES += \
    device/lge/msm7x27a-common/rootdir/system/etc/audio_policy.conf:system/etc/audio_policy.conf \
    device/lge/msm7x27a-common/rootdir/system/etc/media_codecs.xml:system/etc/media_codecs.xml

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
    frameworks/native/data/etc/android.hardware.sensor.compass.xml:system/etc/permissions/android.hardware.sensor.compass.xml \
    frameworks/native/data/etc/android.hardware.sensor.gyroscope.xml:system/etc/permissions/android.hardware.sensor.gyroscope.xml \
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

# Google Media Codecs
PRODUCT_PACKAGES += libstagefright_soft_avcenc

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

# Shared camera application and HAL/provider selection.
$(call inherit-product, device/lge/msm7x27a-common/camera/product.mk)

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
     \
    debug.hwc.fakevsync="1"

# Audio
PRODUCT_PROPERTY_OVERRIDES += \
    audio.offload.disable="1"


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

# Shared Volans Wi-Fi for V1 and Vee3.
$(call inherit-product, device/lge/msm7x27a-common/connectivity/wifi/product.mk)

# Shared legacy RIL v7 and SEEK ABI for V1 and Vee3.
$(call inherit-product, device/lge/msm7x27a-common/radio-compat/product.mk)
