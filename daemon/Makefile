THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:16.0
include $(THEOS)/makefiles/common.mk
TOOL_NAME = wifipilotd
wifipilotd_FILES = main.m WPRadio.m
wifipilotd_CFLAGS = -fobjc-arc -Wall -Wextra
wifipilotd_FRAMEWORKS = Foundation CoreFoundation
wifipilotd_CODESIGN_FLAGS = -Sentitlements.plist
wifipilotd_INSTALL_PATH = /usr/libexec
include $(THEOS_MAKE_PATH)/tool.mk
