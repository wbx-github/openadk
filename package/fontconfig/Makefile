# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include ${ADK_TOPDIR}/rules.mk

PKG_NAME:=		fontconfig
PKG_VERSION:=		2.18.3
PKG_RELEASE:=		3
PKG_HASH:=		4f7b554a38cdf78c033f666c8871f3749e14a094f65a07f630c91ed0b43d35e3
PKG_DESCR:=		library for configuring and customizing font access
PKG_SECTION:=		libs/fonts
PKG_DEPENDS:=		libfreetype libxml2
PKG_BUILDDEP:=		freetype libxml2 gperf-host util-linux
HOST_BUILDDEP:=		expat-host
PKG_NEEDS:=		locale
PKG_URL:=		http://fontconfig.org/
PKG_SITES:=		https://gitlab.freedesktop.org/api/v4/projects/890/packages/generic/$(PKG_NAME)/$(PKG_VERSION)/
PKG_OPTS:=		dev

include ${ADK_TOPDIR}/mk/host.mk
include ${ADK_TOPDIR}/mk/package.mk

$(eval $(call HOST_template,FONTCONFIG,fontconfig,${PKG_VERSION}-${PKG_RELEASE}))
$(eval $(call PKG_template,FONTCONFIG,fontconfig,${PKG_VERSION}-${PKG_RELEASE},${PKG_DEPENDS},${PKG_DESCR},${PKG_SECTION},${PKG_OPTS}))

HOST_STYLE:=		auto
CONFIGURE_ENV+=		ac_cv_va_copy=yes
CONFIGURE_ARGS+=	--enable-libxml2 \
			--disable-docs

fontconfig-install:
	${INSTALL_DIR} ${IDIR_FONTCONFIG}/usr/bin
	${INSTALL_BIN} ${WRKINST}/usr/bin/fc-* \
		${IDIR_FONTCONFIG}/usr/bin
	${INSTALL_DIR} ${IDIR_FONTCONFIG}/usr/lib ${IDIR_FONTCONFIG}/etc/fonts
	${CP} ${WRKINST}/usr/lib/libfontconfig.so* ${IDIR_FONTCONFIG}/usr/lib
	$(CP) ${WRKINST}/etc/fonts/* ${IDIR_FONTCONFIG}/etc/fonts
	# the symlinks in /etc/fonts/conf.d point to these
	${INSTALL_DIR} ${IDIR_FONTCONFIG}/usr/share/fontconfig
	$(CP) ${WRKINST}/usr/share/fontconfig/conf.avail \
		${IDIR_FONTCONFIG}/usr/share/fontconfig
ifeq (${ADK_TARGET_SYSTEM_OLPC_XO_1},y)
	${INSTALL_DIR} ${IDIR_FONTCONFIG}/etc/fonts/conf.d
	${CP} ./files/99-dpi.conf \
		${IDIR_FONTCONFIG}/etc/fonts/conf.d
endif

include ${ADK_TOPDIR}/mk/host-bottom.mk
include ${ADK_TOPDIR}/mk/pkg-bottom.mk
