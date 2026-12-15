# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include $(ADK_TOPDIR)/rules.mk

PKG_NAME:=		libfido2
PKG_VERSION:=		1.17.0
PKG_RELEASE:=		1
PKG_HASH:=		c1012c8871d71b65872fd5ff1a9d6b0838a55683a03e85ba97479ce57129c736
PKG_DESCR:=		fido2/u2f security key library
PKG_SECTION:=		libs/crypto
PKG_BUILDDEP:=		cmake-host libcbor openssl zlib eudev
PKG_DEPENDS:=		libcbor libopenssl zlib libudev
PKG_URL:=		https://developers.yubico.com/libfido2/
PKG_SITES:=		https://developers.yubico.com/libfido2/Releases/
PKG_OPTS:=		dev

DISTFILES:=		$(PKG_NAME)-$(PKG_VERSION).tar.gz

PKG_SUBPKGS:=		LIBFIDO2 FIDO2_TOOLS
PKGSD_FIDO2_TOOLS:=	fido2 security key tools
PKGSC_FIDO2_TOOLS:=	app/crypto
PKGSS_FIDO2_TOOLS:=	libfido2

include $(ADK_TOPDIR)/mk/package.mk

$(eval $(call PKG_template,LIBFIDO2,libfido2,$(PKG_VERSION)-$(PKG_RELEASE),$(PKG_DEPENDS),$(PKG_DESCR),$(PKG_SECTION),$(PKG_OPTS)))
$(eval $(call PKG_template,FIDO2_TOOLS,fido2-tools,$(PKG_VERSION)-$(PKG_RELEASE),$(PKGSS_FIDO2_TOOLS),$(PKGSD_FIDO2_TOOLS),$(PKGSC_FIDO2_TOOLS)))

CONFIG_STYLE:=		cmake
CMAKE_FLAGS+=		-DCMAKE_INSTALL_LIBDIR=lib \
			-DBUILD_TESTS=OFF \
			-DBUILD_EXAMPLES=OFF \
			-DBUILD_MANPAGES=OFF \
			-DBUILD_TOOLS=ON \
			-DUSE_PCSC=OFF \
			-DUSE_HIDAPI=OFF \
			-DNFC_LINUX=ON \
			-DUDEV_RULES_DIR=/etc/udev/rules.d

ifeq ($(ADK_TARGET_BINFMT_FLAT)$(ADK_TARGET_USE_STATIC_LIBS_ONLY),)
CMAKE_FLAGS+=		-DBUILD_SHARED_LIBS=ON -DBUILD_STATIC_LIBS=OFF
else
CMAKE_FLAGS+=		-DBUILD_SHARED_LIBS=OFF -DBUILD_STATIC_LIBS=ON
endif

libfido2-install:
	$(INSTALL_DIR) $(IDIR_LIBFIDO2)/usr/lib
	$(INSTALL_DIR) $(IDIR_LIBFIDO2)/etc/udev/rules.d
	$(CP) $(WRKINST)/usr/lib/libfido2.so* \
		$(IDIR_LIBFIDO2)/usr/lib
	$(CP) $(WRKINST)/etc/udev/rules.d/70-u2f.rules \
		$(IDIR_LIBFIDO2)/etc/udev/rules.d

fido2-tools-install:
	$(INSTALL_DIR) $(IDIR_FIDO2_TOOLS)/usr/bin
	$(INSTALL_BIN) $(WRKINST)/usr/bin/fido2-{assert,cred,token} \
		$(IDIR_FIDO2_TOOLS)/usr/bin

include $(ADK_TOPDIR)/mk/pkg-bottom.mk
