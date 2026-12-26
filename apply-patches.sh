#!/usr/bin/env bash
# Apply the device-carried patches (see patches/README.md) after repo sync.
# Only target working files are changed; indexes and histories are preserved.
set -euo pipefail

check_only=false
case "${1:-}" in
    --check) check_only=true; shift ;;
    --help|-h)
        echo "Usage: bash device/lge/msm7x27a-common/apply-patches.sh [--check]"
        echo "Preflight all device-carried patches before changing sources."
        exit 0 ;;
esac
if (( $# != 0 )); then
    echo "ERROR: unexpected argument: $1" >&2
    exit 2
fi
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
top="$(cd "$script_dir/../../.." && pwd)"
projects=("system/bt" "hardware/qcom/fm" "hardware/qcom/fm" "packages/apps/FMRadio" "frameworks/native" "frameworks/av" "frameworks/base" "frameworks/base" "frameworks/av" "frameworks/av" "external/libavc" "frameworks/base" "frameworks/av" "frameworks/base" "bionic" "system/core" "system/netd" "frameworks/base" "frameworks/av" "frameworks/opt/telephony" "frameworks/base" "frameworks/base" "frameworks/base" "frameworks/native" "system/bt" "packages/apps/Bluetooth" "art" "packages/inputmethods/LatinIME")
targets=("device/src/controller.c" "libfm_jni/FmRadioController.cpp" "libfm_jni/FmRadioController.h" "src/com/android/fmradio/FmService.java" "libs/gui/Android.mk" "media/libstagefright/codecs/vorbis/dec/SoftVorbis.cpp" "services/core/java/com/android/server/am/ActivityManagerService.java" "core/java/android/view/WindowManagerGlobal.java" "media/libstagefright/codecs/avcdec/SoftAVCDec.cpp" "media/libstagefright/codecs/on2/dec/SoftVPX.cpp" "decoder/ih264d_process_pslice.c" "services/core/java/com/android/server/pm/PackageManagerServiceCompilerMapping.java" "media/libstagefright/ACodec.cpp" "services/core/java/com/android/server/BluetoothManagerService.java" "libc/arch-arm/cortex-a9/bionic/memset.S" "init/service.cpp" "server/BandwidthController.cpp" "packages/SystemUI/src/com/android/systemui/statusbar/policy/FlashlightController.java" "services/camera/libcameraservice/CameraFlashlight.cpp" "src/java/com/android/internal/telephony/SmsApplication.java" "cmds/bootanimation/BootAnimation.cpp" "services/core/java/com/android/server/am/BroadcastQueue.java" "services/core/java/com/android/server/wm/WindowManagerService.java" "services/surfaceflinger/RenderEngine/ProgramCache.cpp" "btif/src/btif_hh.c" "jni/com_android_bluetooth_hid.cpp" "runtime/mem_map.cc" "java/src/com/android/inputmethod/latin/utils/JniUtils.java")
patches=(
    "patches/system_bt/0001-bt-warn-if-controller-misses-read-encryption-key-size.patch"
    "patches/hardware_qcom_fm/0001-fm-select-analog-audio-path.patch"
    "patches/hardware_qcom_fm/0002-fm-do-not-lose-events-or-the-device.patch"
    "patches/apps_FMRadio/0001-fm-play-through-hardware-patch-only.patch"
    "patches/frameworks_native/0001-libgui-skip-buffer-queue-self-checks-on-svelte.patch"
    "patches/frameworks_av/0001-softvorbis-gather-packets-in-output-buffers.patch"
    "patches/frameworks_base/0001-am-skip-costly-pss-sampling-on-low-ram.patch"
    "patches/frameworks_base/0002-view-free-gpu-resources-earlier-on-low-ram.patch"
    "patches/frameworks_av/0002-softavcdec-relief-on-slow-single-core.patch"
    "patches/frameworks_av/0003-softvpx-decode-vp9-with-ffvp9.patch"
    "patches/external_libavc/0001-decoder-honour-disabled-deblocking-with-one-core.patch"
    "patches/frameworks_base/0003-pm-compile-small-apps-when-installed.patch"
    "patches/frameworks_av/0004-stagefright-software-video-encoder-by-type.patch"
    "patches/frameworks_base/0004-bluetooth-turn-on-without-le.patch"
    "patches/bionic/0001-libc-arm-cortex-a9-keep-r3-in-small-memset.patch"
    "patches/system_core/0001-init-service-priority.patch"
    "patches/system_netd/0001-netd-start-with-fewer-iptables-runs.patch"
    "patches/frameworks_base/0006-systemui-do-not-look-for-a-missing-flash.patch"
    "patches/frameworks_av/0005-camera-skip-flash-search-without-flash.patch"
    "patches/opt_telephony/0001-sms-handle-missing-default-app.patch"
    "patches/frameworks_base/0007-bootanimation-keep-the-pace-on-a-busy-core.patch"
    "patches/frameworks_base/0008-am-broadcasts-while-a-slow-device-starts.patch"
    "patches/frameworks_base/0009-wm-keep-the-boot-animation-until-the-keyguard.patch"
    "patches/frameworks_native/0002-surfaceflinger-prime-fewer-shaders-on-low-ram.patch"
    "patches/system_bt/0002-hid-disallow-unexpected-incoming-connections.patch"
    "patches/apps_Bluetooth/0001-hid-disallow-unexpected-incoming-connections.patch"
    "patches/art/0001-map-at-the-requested-address-on-new-host-kernels.patch"
    "patches/inputmethods_LatinIME/0001-use-only-the-own-native-library.patch"
)
states=()

# Keep the existing BT patch contents and preparation rules.
for i in "${!projects[@]}"; do
    repo="$top/${projects[$i]}"
    patch_file="$script_dir/${patches[$i]}"
    target="$repo/${targets[$i]}"
    if [[ ! -e "$repo/.git" || ! -f "$target" || ! -f "$patch_file" ]]; then
        echo "ERROR: missing checkout, source file, or device patch for ${projects[$i]}." >&2
        exit 1
    fi
    if [[ -n "$(git -C "$repo" ls-files --unmerged)" ]]; then
        echo "ERROR: resolve the unmerged index entries in ${projects[$i]} first." >&2
        exit 1
    fi
    if git -C "$repo" apply --check "$patch_file" >/dev/null 2>&1; then
        states[$i]=pending
        echo "msm7x27a-common: ${projects[$i]}: patch pending."
    elif git -C "$repo" apply --reverse --check "$patch_file" >/dev/null 2>&1; then
        states[$i]=applied
        echo "msm7x27a-common: ${projects[$i]}: patch already applied."
    else
        echo "ERROR: device patch conflicts with ${projects[$i]}/${targets[$i]}." >&2
        git -C "$repo" apply --check "$patch_file" >&2 || true
        echo "Preflight failed; working files, indexes and histories were not changed." >&2
        exit 1
    fi
done

camera2=false
if [[ -e "$top/packages/apps/Camera2/.git" ]]; then
    camera2=true
    bash "$script_dir/patches/apply-camera2-patches.sh" --root "$top" --check
elif [[ -d "$top/packages/apps/Camera2" ]]; then
    echo "ERROR: packages/apps/Camera2 exists without its Git checkout; check repo sync." >&2
    exit 1
else
    echo "msm7x27a-common: Camera2 project absent; app patches skipped."
fi
if "$check_only"; then
    echo "Preflight passed; working files, indexes and histories were not changed."
    exit 0
fi

# Do not enter brunch until all selected source preparations succeed.
if "$camera2"; then bash "$script_dir/patches/apply-camera2-patches.sh" --root "$top"; fi
for i in "${!projects[@]}"; do
    [[ "${states[$i]}" == pending ]] || continue
    git -C "$top/${projects[$i]}" apply "$script_dir/${patches[$i]}"
    echo "msm7x27a-common: ${projects[$i]}: device patch applied."
done
echo "Device patches are ready. Target indexes and commit histories were preserved."
