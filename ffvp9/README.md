# libffvp9

The VP9 decoder of FFmpeg 4.4.6 (LGPL 2.1 or later, see COPYING.LGPLv2.1), only the
files that it needs. SoftVPX in frameworks/av uses it instead of libvpx on MSM7x27A,
because it needs less CPU time on one Cortex-A5. With `fast` 0 the pictures are the
same as those of libvpx, bit by bit.

Differences from FFmpeg:

- src/libavcodec/arm/vp9mc4_neon.c, vp9mc4.h: shorter interpolation filters.
- src/libavcodec/vp9.c, vp9dec.h: `fast`, described in vp9ff.h.

config/ was generated with the arm-linux-androideabi-4.9 compiler of this tree:

    configure --arch=arm --cpu=cortex-a5 --target-os=android --enable-cross-compile \
        --enable-pic --disable-thumb --disable-pthreads --disable-memory-poisoning \
        --disable-everything --enable-decoder=vp9 --enable-bsf=vp9_superframe_split \
        --disable-autodetect --disable-debug --extra-cflags='-marm -mfpu=neon -mfloat-abi=softfp'

Properties, read when a video is opened: `media.vp9dec.fast` (0 to 2, default 2 with one
CPU core) and `media.vp9dec.screen` (larger side of the screen; pictures that fill it at
half size are halved, 0 turns that off).

`vp9bench` compares the speed with that of libvpx.
