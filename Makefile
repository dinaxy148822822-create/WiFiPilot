THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:16.0
include $(THEOS)/makefiles/common.mk
SUBPROJECTS += daemon app
include $(THEOS_MAKE_PATH)/aggregate.mk

before-all::
	chmod 0755 layout/DEBIAN/postinst layout/DEBIAN/prerm
