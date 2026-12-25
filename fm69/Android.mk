LOCAL_PATH := $(call my-dir)
ifneq ($(filter v1 vee3,$(TARGET_DEVICE)),)
include $(CLEAR_VARS)
LOCAL_MODULE := vee3_fm_loader
LOCAL_SRC_FILES := loader.c
LOCAL_SHARED_LIBRARIES := libcutils liblog
LOCAL_INIT_RC := fm_dl.rc
LOCAL_CFLAGS := -Wall -Wextra -Werror
include $(BUILD_EXECUTABLE)
endif
