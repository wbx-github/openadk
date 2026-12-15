# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include $(ADK_TOPDIR)/rules.mk

PKG_NAME:=		ccid
PKG_VERSION:=		1.8.4
PKG_RELEASE:=		1
PKG_HASH:=		4ff98151a7feb828a711e2f9d68c6b6065a97c597a81c2cbbd11d7f7edcfe743
PKG_DESCR:=		generic usb ccid and iccd driver
PKG_SECTION:=		app/crypto
PKG_BUILDDEP:=		meson-host pcsc-lite
PKG_URL:=		https://ccid.apdu.fr/
PKG_SITES:=		https://ccid.apdu.fr/files/

include $(ADK_TOPDIR)/mk/package.mk

$(eval $(call PKG_template,CCID,ccid,$(PKG_VERSION)-${PKG_RELEASE},${PKG_DEPENDS},${PKG_DESCR},${PKG_SECTION}))

WRKBUILD=               $(WRKDIR)/$(PKG_NAME)-obj

CONFIG_STYLE:=		meson
BUILD_STYLE:=		meson
INSTALL_STYLE:=		meson

ccid-install:
	$(INSTALL_DIR) $(IDIR_CCID)/usr/lib/pcsc/drivers
	$(CP) $(WRKINST)/usr/lib/pcsc/drivers/* \
		$(IDIR_CCID)/usr/lib/pcsc/drivers

include ${ADK_TOPDIR}/mk/pkg-bottom.mk
