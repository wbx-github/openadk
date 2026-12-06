# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include $(ADK_TOPDIR)/rules.mk

PKG_NAME:=		re
PKG_VERSION:=		4.13.0
PKG_RELEASE:=		1
PKG_HASH:=		3e62b66cb833f22561ec3351647efb3c488766978d72f56de1039a7e5ddf70a9
PKG_DESCR:=		real-time communications with async IO support
PKG_SECTION:=		libs/misc
PKG_DEPENDS:=		libopenssl zlib
PKG_BUILDDEP:=		cmake-host openssl zlib
PKG_SITES:=		https://github.com/baresip/re/archive/refs/tags/
PKG_OPTS:=		dev

DISTFILES:=             v$(PKG_VERSION).tar.gz

include $(ADK_TOPDIR)/mk/package.mk

$(eval $(call PKG_template,RE,re,$(PKG_VERSION)-$(PKG_RELEASE),$(PKG_DEPENDS),$(PKG_DESCR),$(PKG_SECTION),$(PKG_OPTS)))

CONFIG_STYLE:=		cmake

re-install:
	$(INSTALL_DIR) $(IDIR_RE)/usr/lib
	$(CP) $(WRKINST)/usr/lib/libre*.so* \
		$(IDIR_RE)/usr/lib

include $(ADK_TOPDIR)/mk/pkg-bottom.mk
