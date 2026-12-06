# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include $(ADK_TOPDIR)/rules.mk

PKG_NAME:=		baresip
PKG_VERSION:=		4.13.0
PKG_RELEASE:=		1
PKG_HASH:=		688dbb92844340c2dd8dab7d93aaebccb3aa433af9215bb099ca598fafc0e0a2
PKG_DESCR:=		portable and modular sip user-agent with audio and video support
PKG_SECTION:=		net/voip
PKG_DEPENDS:=		re libopenssl zlib alsa-lib libopus libvpx libffmpeg
PKG_DEPENDS+=		libpng glib libgtk3 libx11 libxext
PKG_BUILDDEP:=		cmake-host re openssl zlib alsa-lib opus libvpx ffmpeg
PKG_BUILDDEP+=		libpng glib libgtk3 libX11 libXext
PKG_SITES:=		https://github.com/baresip/baresip/archive/refs/tags/

DISTFILES:=             v$(PKG_VERSION).tar.gz

include $(ADK_TOPDIR)/mk/package.mk

$(eval $(call PKG_template,BARESIP,baresip,$(PKG_VERSION)-$(PKG_RELEASE),$(PKG_DEPENDS),$(PKG_DESCR),$(PKG_SECTION)))

CONFIG_STYLE:=		cmake

baresip-install:
	$(INSTALL_DIR) $(IDIR_BARESIP)/usr/bin
	$(INSTALL_BIN) $(WRKINST)/usr/bin/baresip \
		$(IDIR_BARESIP)/usr/bin
	$(INSTALL_DIR) $(IDIR_BARESIP)/usr/lib/baresip/modules
	$(CP) $(WRKINST)/usr/lib/baresip/modules/*.so \
		$(IDIR_BARESIP)/usr/lib/baresip/modules
	$(CP) $(WRKINST)/usr/lib/libbaresip*.so* \
		$(IDIR_BARESIP)/usr/lib
	$(INSTALL_DIR) $(IDIR_BARESIP)/usr/share/baresip
	$(CP) $(WRKINST)/usr/share/baresip/* \
		$(IDIR_BARESIP)/usr/share/baresip

include $(ADK_TOPDIR)/mk/pkg-bottom.mk
