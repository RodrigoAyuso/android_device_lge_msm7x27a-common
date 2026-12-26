#!/bin/sh
# Shrinks the TWRP ramdisk so recovery.img fits the 12 MiB partition.
# Called through BOARD_RECOVERY_IMAGE_PREPARE with the recovery root as $1.
set -e
[ -d "$1/sbin" ] || { echo "trim-ramdisk: invalid recovery root '$1'" >&2; exit 1; }
cd "$1"

# Optional tools (stale copies also survive incremental builds).
rm -rf etc/python system/usr/share/zoneinfo
rm -f sbin/bash sbin/nano sbin/libncurses.so sbin/libssh.so sbin/libssl.so

# Libraries that no recovery binary links against or dlopens.
rm -f sbin/libclang_rt.ubsan_standalone-arm-android.so \
    sbin/android.hardware.keymaster@3.0.so sbin/android.hidl.token@1.0.so \
    sbin/libhidl-gen-utils.so sbin/libhidlbase.so sbin/libhidltransport.so \
    sbin/libhwbinder.so sbin/libvintf.so sbin/libtinyxml2.so

# The recovery has no UI to authorize ADB keys.
sed -i 's/^ro\.adb\.secure=1$/ro.adb.secure=0/' prop.default

# TWRP checks these lists when it repacks itself: keep them in sync.
rm -f ramdisk-files.txt ramdisk-files.sha256sum
touch ramdisk-files.txt ramdisk-files.sha256sum
find . | sed 's/.\///' | sed '/lib\/modules\//d' > ramdisk-files.txt
find . -type f | sed '/ramdisk-files.sha256sum/d;/lib\/modules/d;/prop.default/d;/-timestamp/d' \
    | xargs sha256sum > ramdisk-files.sha256sum
