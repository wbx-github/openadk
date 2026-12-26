# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include $(ADK_TOPDIR)/rules.mk

PKG_NAME:=		freeipmi
PKG_VERSION:=		1.6.20
PKG_RELEASE:=		1
PKG_HASH:=		9cc644530ee629ffb94d6fd209e7cb4a8b8ae6677f89d2dc461efed9b2e709f2
PKG_DESCR:=		in-band and out-of-band ipmi tools and libraries
PKG_SECTION:=		net/misc
PKG_DEPENDS:=		libgcrypt
PKG_BUILDDEP:=		libgcrypt
PKG_NEEDS:=		threads mmu
PKG_URL:=		https://www.gnu.org/software/freeipmi/
PKG_SITES:=		$(MASTER_SITE_GNU:=freeipmi/)

DISTFILES:=		$(PKG_NAME)-$(PKG_VERSION).tar.gz

include $(ADK_TOPDIR)/mk/package.mk

$(eval $(call PKG_template,FREEIPMI,freeipmi,$(PKG_VERSION)-$(PKG_RELEASE),$(PKG_DEPENDS),$(PKG_DESCR),$(PKG_SECTION)))

CONFIGURE_ENV+=		ac_cv_file__dev_urandom=yes \
			ac_cv_file__dev_random=yes
CONFIGURE_ARGS+=	--disable-doc \
			--disable-init-scripts \
			--with-ipmiseld-cache-dir=/var/run \
			--with-ipmi-monitoring-sdr-cache-dir=/var/run

# musl has no argp, the bundled copy relies on gnu89 inline semantics
ifeq ($(ADK_TARGET_LIB_MUSL),y)
TARGET_CFLAGS+=		-fgnu89-inline
endif

ifeq ($(ADK_TARGET_USE_STATIC_LIBS_ONLY),y)
CONFIGURE_ENV+=		GCRYPT_LIBS='-lgcrypt -lgpg-error'
MAKE_FLAGS+=		LDFLAGS="$(TARGET_LDFLAGS) -all-static"
endif

# ipckey is required for in-band access and must survive a reboot,
# so do not install it below /var
pre-configure:
	$(SED) 's#$$(localstatedir)/lib/$$(PACKAGE_NAME)#$$(datadir)/$$(PACKAGE_NAME)#g' \
		$(WRKSRC)/libfreeipmi/Makefile.in

freeipmi-install:
	$(INSTALL_DIR) $(IDIR_FREEIPMI)/etc/freeipmi
	$(CP) $(WRKINST)/etc/freeipmi/*.conf \
		$(IDIR_FREEIPMI)/etc/freeipmi
	$(INSTALL_DIR) $(IDIR_FREEIPMI)/usr/share/freeipmi
	$(INSTALL_DATA) $(WRKINST)/usr/share/freeipmi/ipckey \
		$(IDIR_FREEIPMI)/usr/share/freeipmi
	$(INSTALL_DIR) $(IDIR_FREEIPMI)/usr/sbin
	$(CP) $(WRKINST)/usr/sbin/* \
		$(IDIR_FREEIPMI)/usr/sbin
ifneq ($(ADK_TARGET_USE_STATIC_LIBS_ONLY),y)
	$(INSTALL_DIR) $(IDIR_FREEIPMI)/usr/lib
	$(CP) $(WRKINST)/usr/lib/lib{freeipmi,ipmiconsole,ipmidetect,ipmimonitoring}.so* \
		$(IDIR_FREEIPMI)/usr/lib
endif

include $(ADK_TOPDIR)/mk/pkg-bottom.mk
