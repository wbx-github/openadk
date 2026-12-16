# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include $(ADK_TOPDIR)/rules.mk

PKG_NAME:=		gnupg2
PKG_VERSION:=		2.5.24
PKG_RELEASE:=		2
PKG_HASH:=		bf149d01a2b9fcc0e4589b8ae8697d3d5c557ea48ed95a3fa55dd3b1187e6039
PKG_DESCR:=		gnu privacy guard (modern)
PKG_SECTION:=		app/crypto
PKG_DEPENDS:=		libreadline libncurses libgcrypt libgpg-error libassuan
PKG_DEPENDS+=		libksba npth pinentry
PKG_BUILDDEP:=		readline ncurses libgcrypt libgpg-error libassuan
PKG_BUILDDEP+=		libksba npth
PKG_NEEDS:=		iconv
PKG_URL:=		http://www.gnupg.org/
PKG_SITES:=		https://www.gnupg.org/ftp/gcrypt/gnupg/

DISTFILES:=		gnupg-$(PKG_VERSION).tar.bz2
WRKDIST=		${WRKDIR}/gnupg-${PKG_VERSION}

PKG_SUBPKGS:=		GNUPG2 GPGV2 GNUPG2_SCDAEMON
PKGSD_GNUPG2_SCDAEMON:=	smartcard daemon for gnupg2
PKGSS_GNUPG2_SCDAEMON:=	gnupg2 pcsc-lite ccid
 
include $(ADK_TOPDIR)/mk/package.mk

$(eval $(call PKG_template,GNUPG2,gnupg2,$(PKG_VERSION)-$(PKG_RELEASE),$(PKG_DEPENDS),$(PKG_DESCR),$(PKG_SECTION)))
$(eval $(call PKG_template,GPGV2,gpgv2,$(PKG_VERSION)-$(PKG_RELEASE),$(PKG_DEPENDS),$(PKG_DESCR),$(PKG_SECTION)))
$(eval $(call PKG_template,GNUPG2_SCDAEMON,gnupg2-scdaemon,$(PKG_VERSION)-$(PKG_RELEASE),$(PKGSS_GNUPG2_SCDAEMON),$(PKGSD_GNUPG2_SCDAEMON),$(PKG_SECTION)))

CONFIGURE_ARGS+=	--disable-dirmngr \
			--disable-keyboxd \
			--disable-gpgsm \
			--disable-ccid-driver \
			--disable-bzip2 \
			--disable-exec \
			--disable-ldap \
			--disable-rpath \
			--disable-tests \
			--disable-doc

gpgv2-install:
	$(INSTALL_DIR) $(IDIR_GPGV2)/usr/bin
	$(INSTALL_BIN) $(WRKBUILD)/g10/gpgv \
		$(IDIR_GPGV2)/usr/bin

gnupg2-install:
	$(INSTALL_DIR) $(IDIR_GNUPG2)/usr/bin/
	$(INSTALL_BIN) $(WRKBUILD)/g10/gpg $(IDIR_GNUPG2)/usr/bin/
	$(INSTALL_BIN) $(WRKBUILD)/agent/gpg-agent $(IDIR_GNUPG2)/usr/bin/
	$(INSTALL_BIN) $(WRKBUILD)/tools/gpg-connect-agent $(IDIR_GNUPG2)/usr/bin/
	# we need root privileges for secure memory (locked pages)
	chmod u+s $(IDIR_GNUPG2)/usr/bin/gpg

gnupg2-scdaemon-install:
	$(INSTALL_DIR) $(IDIR_GNUPG2_SCDAEMON)/usr/libexec
	$(INSTALL_BIN) $(WRKBUILD)/scd/scdaemon \
		$(IDIR_GNUPG2_SCDAEMON)/usr/libexec

include $(ADK_TOPDIR)/mk/pkg-bottom.mk
