# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include $(ADK_TOPDIR)/rules.mk

PKG_NAME:=		yaft-drm
PKG_VERSION:=		9758afb1f405313fff75a9445d1ef41f9b6eb4ed
PKG_GIT:=		hash
PKG_RELEASE:=		1
PKG_DESCR:=		yet another framebuffer terminal (drm/kms)
PKG_SECTION:=		sys/misc
PKG_DEPENDS:=		libdrm
PKG_BUILDDEP:=		libdrm ncurses-host
PKG_URL:=		https://github.com/gprocunier/yaft-drm
PKG_SITES:=		https://github.com/gprocunier/yaft-drm.git

DISTFILES:=		$(PKG_NAME)-$(PKG_VERSION).tar.gz

include $(ADK_TOPDIR)/mk/package.mk

$(eval $(call PKG_template,YAFT_DRM,yaft-drm,$(PKG_VERSION)-$(PKG_RELEASE),$(PKG_DEPENDS),$(PKG_DESCR),$(PKG_SECTION)))

CONFIG_STYLE:=		manual
BUILD_STYLE:=		manual
INSTALL_STYLE:=		manual

# upstream's makefile builds the font converter with the target
# compiler and runs it, so compile directly with the bundled
# pre-converted terminus font (8x16)
do-build:
	cp $(WRKBUILD)/glyph_terminus.h $(WRKBUILD)/glyph.h
	$(TARGET_CC) $(TARGET_CPPFLAGS) $(TARGET_CFLAGS) \
		-std=c99 -D_GNU_SOURCE -DUSE_DRM \
		-I$(STAGING_TARGET_DIR)/usr/include/libdrm \
		-o $(WRKBUILD)/yaft-drm $(WRKBUILD)/yaft.c \
		$(TARGET_LDFLAGS) -ldrm
	$(STAGING_HOST_DIR)/usr/bin/tic -o $(WRKBUILD)/terminfo \
		$(WRKBUILD)/info/yaft.src

do-install:
	$(INSTALL_DIR) $(IDIR_YAFT_DRM)/usr/bin
	$(INSTALL_BIN) $(WRKBUILD)/yaft-drm $(IDIR_YAFT_DRM)/usr/bin
	$(INSTALL_DIR) $(IDIR_YAFT_DRM)/usr/share/terminfo
	$(CP) $(WRKBUILD)/terminfo/* $(IDIR_YAFT_DRM)/usr/share/terminfo

include $(ADK_TOPDIR)/mk/pkg-bottom.mk
