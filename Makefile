TARGET := iphone:clang:16.5:15.0
ARCHS := arm64 arm64e
INSTALL_TARGET_PROCESSES := TikTok

include $(THEOS)/makefiles/common.mk

TWEAK_NAME := VexTok

VexTok_FILES := Tweak.xm
VexTok_CFLAGS := -fobjc-arc
VexTok_FRAMEWORKS := UIKit Foundation
VexTok_USE_MODULES := 0

include $(THEOS_MAKE_PATH)/tweak.mk
