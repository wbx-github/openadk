# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include ${ADK_TOPDIR}/rules.mk

PKG_NAME:=		vorbis-tools
PKG_VERSION:=		1.4.3
PKG_RELEASE:=		1
PKG_HASH:=		a1fe3ddc6777bdcebf6b797e7edfe0437954b24756ffcc8c6b816b63e0460dde
PKG_DESCR:=		ogg vorbis tools
PKG_SECTION:=		mm/audio
PKG_DEPENDS:=		libao libvorbis libvorbisenc libogg
PKG_BUILDDEP:=		libao libvorbis libogg
PKG_NEEDS:=		threads
PKG_URL:=		https://xiph.org/vorbis/
PKG_SITES:=		https://downloads.xiph.org/releases/vorbis/

DISTFILES:=		${PKG_NAME}-${PKG_VERSION}.tar.gz

include ${ADK_TOPDIR}/mk/package.mk

$(eval $(call PKG_template,VORBIS_TOOLS,vorbis-tools,${PKG_VERSION}-${PKG_RELEASE},${PKG_DEPENDS},${PKG_DESCR},${PKG_SECTION}))

CONFIGURE_ARGS+=	--without-flac \
			--without-speex \
			--without-kate \
			--without-curl

vorbis-tools-install:
	${INSTALL_DIR} ${IDIR_VORBIS_TOOLS}/usr/bin
	${INSTALL_BIN} ${WRKINST}/usr/bin/{ogg123,oggdec,oggenc,ogginfo,vcut,vorbiscomment} \
		${IDIR_VORBIS_TOOLS}/usr/bin

include ${ADK_TOPDIR}/mk/pkg-bottom.mk
