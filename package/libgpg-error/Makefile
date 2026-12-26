# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include ${ADK_TOPDIR}/rules.mk

PKG_NAME:=		libgpg-error
PKG_VERSION:=		1.61
PKG_RELEASE:=		1
PKG_HASH:=		7a85413f2bc354f4f8aa832b718af122e48965e9e0eb9012ee659c13c6385c93
PKG_DESCR:=		helper library for common error codes and descriptions
PKG_SECTION:=		libs/misc
PKG_URL:=		http://www.gnupg.org/
PKG_SITES:=		https://www.gnupg.org/ftp/gcrypt/libgpg-error/
PKG_OPTS:=		dev
PKG_NOPARALLEL:=	1

DISTFILES:=		${PKG_NAME}-${PKG_VERSION}.tar.bz2

include ${ADK_TOPDIR}/mk/package.mk

$(eval $(call PKG_template,LIBGPG_ERROR,libgpg-error,${PKG_VERSION}-${PKG_RELEASE},${PKG_DEPENDS},${PKG_DESCR},${PKG_SECTION},${PKG_OPTS}))

ifeq ($(ADK_TARGET_ARCH_AARCH64),y)
LIBGPG_PREFIX:=		aarch64-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_ARM),y)
LIBGPG_PREFIX:=		arm-unknown-linux-gnueabi
endif
ifeq ($(ADK_TARGET_ARCH_M68K),y)
LIBGPG_PREFIX:=		m68k-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_MICROBLAZE),y)
LIBGPG_PREFIX:=		microblaze-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_MIPS),y)
LIBGPG_PREFIX:=		mips-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_MIPS64),y)
LIBGPG_PREFIX:=		mips64el-unknown-linux-gnuabi64
endif
ifeq ($(ADK_TARGET_ARCH_NIOS2),y)
LIBGPG_PREFIX:=		nios2-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_OR1K),y)
LIBGPG_PREFIX:=		or1k-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_PPC),y)
LIBGPG_PREFIX:=		powerpc-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_PPC64),y)
LIBGPG_PREFIX:=		powerpc64-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_RISCV64),y)
LIBGPG_PREFIX:=		riscv64-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_SH),y)
LIBGPG_PREFIX:=		sh4-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_SPARC),y)
LIBGPG_PREFIX:=		sparc-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_SPARC64),y)
LIBGPG_PREFIX:=		sparc64-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_UBICOM32),y)
LIBGPG_PREFIX:=		ubicom32-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_X86),y)
LIBGPG_PREFIX:=		i686-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_X86_64),y)
LIBGPG_PREFIX:=		x86_64-unknown-linux-gnu
endif
ifeq ($(ADK_TARGET_ARCH_XTENSA),y)
LIBGPG_PREFIX:=		xtensa-unknown-linux-gnu
endif

CONFIGURE_ARGS+=	--disable-tests \
			--disable-languages

post-extract:
	cd $(WRKSRC)/src/syscfg && ( \
	ln -s lock-obj-pub.$(LIBGPG_PREFIX).h \
		lock-obj-pub.$(GNU_TARGET_NAME).h ; \
	ln -s lock-obj-pub.$(LIBGPG_PREFIX).h \
		lock-obj-pub.$(ADK_TARGET_LINUXTYPE)-$(ADK_TARGET_SUFFIX).h )

libgpg-error-install:
	${INSTALL_DIR} ${IDIR_LIBGPG_ERROR}/usr/lib
	${CP} ${WRKINST}/usr/lib/libgpg-error.so* \
		${IDIR_LIBGPG_ERROR}/usr/lib

include ${ADK_TOPDIR}/mk/pkg-bottom.mk
