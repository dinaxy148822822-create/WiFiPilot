THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:16.0
include $(THEOS)/makefiles/common.mk
APPLICATION_NAME = WiFiPilot
WiFiPilot_FILES = main.m
WiFiPilot_CFLAGS = -fobjc-arc -Wall -Wextra
WiFiPilot_FRAMEWORKS = UIKit Foundation
WiFiPilot_CODESIGN_FLAGS = -Sentitlements.plist
WiFiPilot_RESOURCE_FILES = Info.plist
WiFiPilot_RESOURCE_DIRS = Resources
include $(THEOS_MAKE_PATH)/application.mk
