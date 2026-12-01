# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include $(ADK_TOPDIR)/rules.mk

PKG_NAME:=		scons
PKG_VERSION:=		4.11.1
PKG_RELEASE:=		1
PKG_HASH:=		4210d1a80a62e986029208117991b6347ccaaaab37b67463a3ff31ee065dc487
PKG_DESCR:=		software construction tool
PKG_SECTION:=		dev/tools
HOST_BUILDDEP:=		python3-host python3-setuptools-host
PKG_URL:=		http://www.scons.org
PKG_SITES:=		https://files.pythonhosted.org/packages/42/b9/b7a5c88f348a0c34594d88100872c55fa1cae863ccb222c1c438341b5503/

DISTFILES:=		$(PKG_NAME)-${PKG_VERSION}.tar.gz

PKG_CFLINE_SCONS:=	depends on ADK_HOST_ONLY

#WRKDIST=		${WRKDIR}/SCons-${PKG_VERSION}

include $(ADK_TOPDIR)/mk/host.mk
include $(ADK_TOPDIR)/mk/package.mk

$(eval $(call HOST_template,SCONS,scons,$(PKG_VERSION)-${PKG_RELEASE}))

HOST_STYLE:=		manual

scons-hostinstall:
	(cd $(WRKBUILD); PATH='$(HOST_PATH)' python3 setup.py install \
		--prefix=$(STAGING_HOST_DIR)/usr)

include ${ADK_TOPDIR}/mk/host-bottom.mk
include ${ADK_TOPDIR}/mk/pkg-bottom.mk
