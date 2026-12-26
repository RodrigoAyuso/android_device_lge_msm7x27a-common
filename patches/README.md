# Device-carried crDroid 7.1 patches

These patches are maintained in the common device tree and applied explicitly
to the target working trees after repo sync. They are not runtime init scripts.
Sourcing build/envsetup.sh does not apply patches or create commits.

This is the branch for crDroid (crdroid-classic, 7.1). Two of the patches for LineageOS
14.1 (branch cm-14.1) are not here because crDroid already has the same change: the
address of reflected methods in the ART image writer, and the priority of the processes
that the zygote forks.

## Missing project

The manifest of crDroid 7.1 leaves packages/providers/MediaProvider out, although it has
a fork of it. Without it apps can not find any picture, song or video, and Gallery
crashes. A project can not be a patch, so add it to .repo/local_manifests:

    <project path="packages/providers/MediaProvider"
        name="crdroid-classic/android_packages_providers_MediaProvider"
        remote="crdroid" revision="7.1" />

## Patches

- system_bt/0001-bt-warn-if-controller-misses-read-encryption-key-size.patch:
  existing Bluetooth controller compatibility patch, unchanged.
- system_bt/0002-hid-disallow-unexpected-incoming-connections.patch and
  apps_Bluetooth/0001-hid-disallow-unexpected-incoming-connections.patch: only for
  crDroid. The two parts of a security fix of LineageOS that go with the third one,
  which hardware/libhardware already has; without them Bluetooth does not build.
- art/0001-map-at-the-requested-address-on-new-host-kernels.patch: dex2oat can load
  the boot image on computers with a recent Linux kernel, which may ignore the address
  that a large mapping asks for. Only the host tools change.
- inputmethods_LatinIME/0001-use-only-the-own-native-library.patch: the keyboard does
  not load libjni_latinimegoogle.so, which needs a CPU with a division instruction.

- hardware_qcom_fm/0001-fm-select-analog-audio-path.patch: with
  ro.fm.analogpath.supported=true (vee3), libfm_jni selects the analog path of
  the Tavarua chip and runs fm_dl in config_dac mode before tuning, in the same
  order as the stock LG-E425f 4.1.2 software. debug.vee3.fm.analog=0|1 overrides
  it in libfmjni and in the audio HAL. Without the property nothing changes.
- hardware_qcom_fm/0002-fm-do-not-lose-events-or-the-device.patch: check the
  state before waiting for the end of a tuning, seek or scan, and close the
  device and its event thread after a failed power up.
- apps_FMRadio/0001-fm-play-through-hardware-patch-only.patch: when the audio
  HAL cannot capture the tuner, FmService uses only the hardware patch, for the
  headset and for the speaker, instead of an AudioRecord that is never
  initialized. It sends fm_speakerphone=on|off and fm_volume=0..15 (from the
  music volume) to the HAL and loops a silent track while FM plays, so that the
  PCM session stays open. Recording FM reports an error on such devices. After
  power up it enters the route twice (persist.sys.fm.reenter=false disables it).
  It asks the audio policy for the ports each time: the list of AudioManager gets
  old after the headset is unplugged, and FM stayed silent until the app ended.
- frameworks_native/0001-libgui-skip-buffer-queue-self-checks-on-svelte.patch:
  with MALLOC_SVELTE, userdebug builds no longer check the whole BufferQueue on
  every buffer operation, as user builds do. No functional change.
- frameworks_av/0001-softvorbis-gather-packets-in-output-buffers.patch: the
  software Vorbis decoder returns up to about 90 ms of sound per buffer instead
  of one buffer per packet, for fewer messages and binder calls. Same samples.
- frameworks_base/0001-am-skip-costly-pss-sampling-on-low-ram.patch: with
  ro.config.low_ram=true, ActivityManager no longer reads the PSS of the top and
  the persistent processes, nor of the native ones. Only statistics used them.
- frameworks_base/0002-view-free-gpu-resources-earlier-on-low-ram.patch: with
  ro.config.low_ram=true, background apps give their GPU memory back at
  TRIM_MEMORY_MODERATE, although persist.sys.force_highendgfx is set.
- frameworks_base/0003-pm-compile-small-apps-when-installed.patch: with
  pm.dexopt.install-small-mb set, smaller apps are compiled at installation
  instead of being interpreted until the device charges idle.
- frameworks_base/0004-bluetooth-turn-on-without-le.patch: without LE nothing took
  the adapter from BLE_ON to ON, so Bluetooth had to be turned on twice.
- bionic/0001-libc-arm-cortex-a9-keep-r3-in-small-memset.patch: Gangstar 2 depends on
  r3 surviving memset(); without it the game overwrites its own stack while loading.
- system_core/0001-init-service-priority.patch: `priority` option for services in
  init, used for the zygote. Needs frameworks_base/0005 and, with SELinux
  enforcing, sys_nice for init (../sepolicy-v1-vee3/init.te).
- system_netd/0001-netd-start-with-fewer-iptables-runs.patch: the same firewall rules
  with about half of the iptables processes, and a higher priority for netd, because
  system_server waits for it when it starts.
- frameworks_base/0006-systemui-do-not-look-for-a-missing-flash.patch: without
  FEATURE_CAMERA_FLASH, SystemUI no longer opens the cameras when it starts, which
  could end in an ANR and a restart of SystemUI.
- frameworks_base/0007-bootanimation-keep-the-pace-on-a-busy-core.patch: bootanimation follows
  one timeline and leaves out late frames, instead of slowing down, and is not held
  up by the zygote.
- frameworks_base/0008-am-broadcasts-while-a-slow-device-starts.patch: with
  ro.config.low_ram=true, receivers get 45 seconds in the first three minutes, so
  that SystemUI is not killed while it starts. Ordered broadcasts no longer wait for
  the receivers of a process that died.
- frameworks_base/0009-wm-keep-the-boot-animation-until-the-keyguard.patch: with
  ro.config.low_ram=true, the boot animation stays until the lock screen can be seen
  (60 seconds at most), instead of ending on a black screen.
- frameworks_native/0002-surfaceflinger-prime-fewer-shaders-on-low-ram.patch: with
  ro.config.low_ram=true, SurfaceFlinger compiles 5 shaders instead of 26 before the
  boot animation. The others are compiled when something needs them.
- frameworks_av/0005-camera-skip-flash-search-without-flash.patch: the same in the
  camera service, with ro.camera.no_flash_units=true.
- opt_telephony/0001-sms-handle-missing-default-app.patch: CellBroadcastReceiver no
  longer crashes after a boot, so emergency alerts are enabled.
- frameworks_av/0002-softavcdec-relief-on-slow-single-core.patch: when the
  software H.264 decoder of a single-core device is too slow, drops deblocking,
  then disposable frames, instead of freezing until the next key frame.
- frameworks_av/0003-softvpx-decode-vp9-with-ffvp9.patch: VP9 with the decoder in
  ../ffvp9 instead of libvpx, with shortcuts for a single core, and pictures
  halved in the decoder when the screen can not show more.
- frameworks_av/0004-stagefright-software-video-encoder-by-type.patch: screen
  capture gets the software video encoder, as those of the chip only take camera
  buffers. The camera recorder still uses the chip.
- external_libavc/0001-decoder-honour-disabled-deblocking-with-one-core.patch:
  with one core libavc still filtered pictures, with stale values, when
  deblocking was off. frameworks_av/0002 depends on it.

ART provenance: upstream commit
[96e640c1909d21081a2c342d160ed65ba536dae0](https://github.com/LineageOS/android_art/commit/96e640c1909d21081a2c342d160ed65ba536dae0),
"Fix the target art method address within a method object", bug 31311504,
original change 1717159b07abefcf59d099bc81158644f0a0bffb.
Only the diff paths were adapted to be relative to the art checkout.

## Apply before compilation

From the Android source root:

```sh
bash device/lge/msm7x27a-common/apply-patches.sh --check
bash device/lge/msm7x27a-common/apply-patches.sh
```

The script checks all patches before applying any. A patch already present
in the working tree or HEAD is accepted. Conflicts and missing checkouts stop
preflight. It preserves staged work and creates no commits in system/bt or art.
Do not edit the target sources concurrently with patch application.

After sourcing build/envsetup.sh, the existing helpers are also available:

```sh
msm7x27a_apply_patches --check
msm7x27a_brunch v1
```

Replace v1 with vee3 for the other device. The brunch wrapper applies all
patches before it calls brunch. Normal mka or brunch calls do not apply them;
run apply-patches.sh first when using those commands. Repeat the check after
repo sync. The script does not stash, reset, or discard target changes.

## DEXPREOPT validation

Rebuild the host dex2oat and dex2oatd tools and the complete ROM. Flashing only
boot.img cannot update the precompiled files under /system. For the first test,
clear only Dalvik/ART cache in recovery to avoid reusing the old relocated
image; preserve application data and internal storage.

This fixes a verified image-writer defect. Whether it resolves the specific
Wi-Fi-triggered native crash still requires testing on the phone. Keep the
normal TLS and Internet validation checks enabled.
