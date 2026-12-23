LOCAL_PATH := $(call my-dir)

ifeq ($(TARGET_BOARD_PLATFORM),msm7x27a)

# VP9 decoder of FFmpeg 4.4.6, see README.md
include $(CLEAR_VARS)
LOCAL_MODULE := libffvp9
LOCAL_SRC_FILES := \
    vp9ff.c \
    src/libavcodec/allcodecs.c \
    src/libavcodec/avcodec.c \
    src/libavcodec/avpacket.c \
    src/libavcodec/bitstream_filters.c \
    src/libavcodec/bsf.c \
    src/libavcodec/codec_desc.c \
    src/libavcodec/codec_par.c \
    src/libavcodec/decode.c \
    src/libavcodec/encode.c \
    src/libavcodec/mathtables.c \
    src/libavcodec/null_bsf.c \
    src/libavcodec/options.c \
    src/libavcodec/profiles.c \
    src/libavcodec/utils.c \
    src/libavcodec/videodsp.c \
    src/libavcodec/arm/videodsp_armv5te.S \
    src/libavcodec/arm/videodsp_init_arm.c \
    src/libavcodec/arm/videodsp_init_armv5te.c \
    src/libavcodec/vp56rac.c \
    src/libavcodec/vp9.c \
    src/libavcodec/vp9_superframe_split_bsf.c \
    src/libavcodec/vp9block.c \
    src/libavcodec/vp9data.c \
    src/libavcodec/vp9dsp.c \
    src/libavcodec/vp9dsp_10bpp.c \
    src/libavcodec/vp9dsp_12bpp.c \
    src/libavcodec/vp9dsp_8bpp.c \
    src/libavcodec/arm/vp9dsp_init_10bpp_arm.c \
    src/libavcodec/arm/vp9dsp_init_12bpp_arm.c \
    src/libavcodec/arm/vp9dsp_init_arm.c \
    src/libavcodec/arm/vp9itxfm_16bpp_neon.S \
    src/libavcodec/arm/vp9itxfm_neon.S \
    src/libavcodec/vp9lpf.c \
    src/libavcodec/arm/vp9lpf_16bpp_neon.S \
    src/libavcodec/arm/vp9lpf_neon.S \
    src/libavcodec/arm/vp9mc4_neon.c \
    src/libavcodec/arm/vp9mc_16bpp_neon.S \
    src/libavcodec/arm/vp9mc_neon.S \
    src/libavcodec/vp9mvs.c \
    src/libavcodec/vp9prob.c \
    src/libavcodec/vp9recon.c \
    src/libavutil/arm/cpu.c \
    src/libavutil/avstring.c \
    src/libavutil/bprint.c \
    src/libavutil/buffer.c \
    src/libavutil/channel_layout.c \
    src/libavutil/cpu.c \
    src/libavutil/dict.c \
    src/libavutil/error.c \
    src/libavutil/eval.c \
    src/libavutil/fifo.c \
    src/libavutil/file_open.c \
    src/libavutil/frame.c \
    src/libavutil/hwcontext.c \
    src/libavutil/imgutils.c \
    src/libavutil/log.c \
    src/libavutil/mathematics.c \
    src/libavutil/mem.c \
    src/libavutil/opt.c \
    src/libavutil/parseutils.c \
    src/libavutil/pixdesc.c \
    src/libavutil/random_seed.c \
    src/libavutil/rational.c \
    src/libavutil/reverse.c \
    src/libavutil/samplefmt.c \
    src/libavutil/sha.c \
    src/libavutil/time.c \
    src/libavutil/utils.c \
    src/libavutil/video_enc_params.c
LOCAL_C_INCLUDES := $(LOCAL_PATH)/config $(LOCAL_PATH)/src
LOCAL_EXPORT_C_INCLUDE_DIRS := $(LOCAL_PATH)
# The NEON sources are for the GNU assembler
LOCAL_CLANG := false
LOCAL_ARM_MODE := arm
LOCAL_ARM_NEON := true
LOCAL_CFLAGS := -DHAVE_AV_CONFIG_H -D_GNU_SOURCE -O3 -mcpu=cortex-a5 -mfpu=neon \
    -fomit-frame-pointer -fno-math-errno -fno-signed-zeros -fno-tree-vectorize \
    -fvisibility=hidden -w
LOCAL_CONLYFLAGS := -std=gnu11
include $(BUILD_STATIC_LIBRARY)

# Speed test: decodes an .ivf file with libvpx or with libffvp9
include $(CLEAR_VARS)
LOCAL_MODULE := vp9bench
LOCAL_MODULE_TAGS := optional
LOCAL_SRC_FILES := bench.c
LOCAL_C_INCLUDES := external/libvpx/libvpx
LOCAL_STATIC_LIBRARIES := libffvp9 libvpx
LOCAL_SHARED_LIBRARIES := liblog libm
LOCAL_CFLAGS := -O2 -Wall
include $(BUILD_EXECUTABLE)

endif
