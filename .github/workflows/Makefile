ARCHS = arm64
TARGET = iphone:clang:latest:14.0
include $(THEOS)/makefiles/common.mk

TWEAK_NAME = SRMenu
SRMenu_FILES = Tweak.xm
SRMenu_CFLAGS = -fobjc-arc -Wno-deprecated-declarations -Wno-unused-function -Wno-unused-variable
SRMenu_FRAMEWORKS = UIKit Foundation WebKit QuartzCore CoreGraphics

include $(THEOS_MAKE_PATH)/tweak.mk
