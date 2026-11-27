THEOS_PACKAGE_SCHEME = rootless
ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:16.0
include $(THEOS)/makefiles/common.mk
SUBPROJECTS += daemon app
include $(THEOS_MAKE_PATH)/aggregate.mk

after-stage::
	chmod 0755 $(THEOS_STAGING_DIR)/DEBIAN/postinst $(THEOS_STAGING_DIR)/DEBIAN/prerm
