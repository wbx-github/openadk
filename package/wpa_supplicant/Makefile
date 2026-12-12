# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include ${ADK_TOPDIR}/rules.mk

PKG_NAME:=		wpa_supplicant
PKG_VERSION:=		2.12.2
PKG_RELEASE:=		1
PKG_HASH:=		69355cba5418b1beefbb0ab1dee8516ad863b19abab942b22535b6cd113012c5
PKG_DESCR:=		wpa supplicant
PKG_SECTION:=		net/wifi
PKG_DEPENDS:=		libnl
PKG_BUILDDEP:=		libnl
PKG_NEEDS:=		threads
PKG_URL:=		http://hostap.epitest.fi/wpa_supplicant/
PKG_SITES:=		http://w1.fi/releases/

DISTFILES:=		${PKG_NAME}-${PKG_VERSION}.tar.gz

PKG_DFLT_WPA_SUPPLICANT:=	y if ADK_TARGET_WITH_WIFI

WRKSRC=			${WRKDIST}/${PKG_NAME}

PKG_FLAVOURS_WPA_SUPPLICANT:=	WITH_DBUS
PKGFD_WITH_DBUS:=		enable D-Bus control interface (needed by connman)
PKGFS_WITH_DBUS:=		dbus
PKGFB_WITH_DBUS:=		dbus
PKGFX_WITH_DBUS:=		y

PKG_CHOICES_WPA_SUPPLICANT:=	WITH_OPENSSL WITH_GNUTLS WITH_INTERNAL
PKGCD_WITH_OPENSSL:=		use openssl for crypto
PKGCS_WITH_OPENSSL:=		libopenssl
PKGCB_WITH_OPENSSL:=		openssl
PKGCD_WITH_GNUTLS:=		use gnutls for crypto
PKGCS_WITH_GNUTLS:=		libgnutls
PKGCB_WITH_GNUTLS:=		gnutls
PKGCD_WITH_INTERNAL:=		use internal crypto library

include ${ADK_TOPDIR}/mk/package.mk

$(eval $(call PKG_template,WPA_SUPPLICANT,wpa-supplicant,${PKG_VERSION}-${PKG_RELEASE},${PKG_DEPENDS},${PKG_DESCR},${PKG_SECTION}))

TARGET_CFLAGS+=		-I$(STAGING_TARGET_DIR)/usr/include/libnl3

CONFIG_STYLE:=          manual
INSTALL_STYLE:=         manual

MAKE_FLAGS+=		CPPFLAGS='${TARGET_CPPFLAGS}' \
			LDFLAGS='${TARGET_LDFLAGS}' \
			OPT_FLAGS='${TARGET_CFLAGS}' \
			KERNEL=${LINUX_DIR}

do-configure:
	${CP} ./files/config ${WRKBUILD}/.config
ifneq (${ADK_PACKAGE_WPA_SUPPLICANT_WITH_GNUTLS},)
	${SED} "s#openssl#gnutls#" ${WRKBUILD}/.config
endif
ifneq (${ADK_PACKAGE_WPA_SUPPLICANT_WITH_INTERNAL},)
	${SED} "s#openssl#internal#" ${WRKBUILD}/.config
	# SAE (WPA3) needs elliptic curve crypto, which the internal
	# crypto library does not provide
	${SED} "s#^CONFIG_SAE=y#\# CONFIG_SAE is not set#" ${WRKBUILD}/.config
endif
ifeq (${ADK_PACKAGE_WPA_SUPPLICANT_WITH_DBUS},)
	${SED} "s#^CONFIG_CTRL_IFACE_DBUS_NEW=y#\# CONFIG_CTRL_IFACE_DBUS_NEW is not set#" ${WRKBUILD}/.config
endif

do-install:
ifneq (${ADK_PACKAGE_WPA_SUPPLICANT_WITH_DBUS},)
	$(INSTALL_DIR) $(IDIR_WPA_SUPPLICANT)/etc/dbus-1/system.d
	$(CP) $(WRKBUILD)/dbus/dbus-wpa_supplicant.conf \
		$(IDIR_WPA_SUPPLICANT)/etc/dbus-1/system.d
endif
	${INSTALL_DIR} ${IDIR_WPA_SUPPLICANT}/usr/sbin
	${INSTALL_BIN} ${WRKBUILD}/wpa_cli \
		${IDIR_WPA_SUPPLICANT}/usr/sbin/
	${INSTALL_BIN} ${WRKBUILD}/wpa_passphrase \
		${IDIR_WPA_SUPPLICANT}/usr/sbin/
	${INSTALL_BIN} ${WRKBUILD}/wpa_supplicant \
		${IDIR_WPA_SUPPLICANT}/usr/sbin/

include ${ADK_TOPDIR}/mk/pkg-bottom.mk
