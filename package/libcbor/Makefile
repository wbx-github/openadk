# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include $(ADK_TOPDIR)/rules.mk

PKG_NAME:=		libcbor
PKG_VERSION:=		0.15.1
PKG_RELEASE:=		1
PKG_HASH:=		c91d9ecbb5c85a019a0529350e5fc6c9b93375f39ae16b337059ca4fa520bc53
PKG_DESCR:=		cbor protocol implementation
PKG_SECTION:=		libs/data
PKG_BUILDDEP:=		cmake-host
PKG_URL:=		https://github.com/PJK/libcbor
PKG_SITES:=		https://github.com/PJK/libcbor/archive/refs/tags/
PKG_OPTS:=		dev

DISTFILES:=		v$(PKG_VERSION).tar.gz
WRKDIST=		$(WRKDIR)/$(PKG_NAME)-$(PKG_VERSION)

include $(ADK_TOPDIR)/mk/package.mk

$(eval $(call PKG_template,LIBCBOR,libcbor,$(PKG_VERSION)-$(PKG_RELEASE),$(PKG_DEPENDS),$(PKG_DESCR),$(PKG_SECTION),$(PKG_OPTS)))

CONFIG_STYLE:=		cmake
CMAKE_FLAGS+=		-DCMAKE_INSTALL_LIBDIR=lib \
			-DWITH_EXAMPLES=OFF \
			-DWITH_TESTS=OFF \
			-DSANITIZE=OFF

ifeq ($(ADK_TARGET_BINFMT_FLAT)$(ADK_TARGET_USE_STATIC_LIBS_ONLY),)
CMAKE_FLAGS+=		-DBUILD_SHARED_LIBS=ON
else
CMAKE_FLAGS+=		-DBUILD_SHARED_LIBS=OFF
endif

libcbor-install:
	$(INSTALL_DIR) $(IDIR_LIBCBOR)/usr/lib
	$(CP) $(WRKINST)/usr/lib/libcbor.so* \
		$(IDIR_LIBCBOR)/usr/lib

include $(ADK_TOPDIR)/mk/pkg-bottom.mk
