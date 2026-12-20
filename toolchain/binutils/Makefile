# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include $(ADK_TOPDIR)/rules.mk
include Makefile.inc
include ../rules.mk
include ${ADK_TOPDIR}/mk/buildhlp.mk

ifeq ($(ADK_TOOLCHAIN_WITH_SSP),y)
CONFOPTS+=		--enable-libssp
else
CONFOPTS+=		--disable-libssp
endif

ifeq ($(ADK_TOOLCHAIN_WITH_LTO),y)
CONFOPTS+=		--enable-lto --enable-plugins
else
CONFOPTS+=		--disable-lto --disable-plugins
endif

ifeq ($(ADK_TARGET_ARCH_ARC),y)
CONFOPTS+=		--enable-lto --enable-plugins
endif

ifeq ($(ADK_TARGET_ARCH_X86_64)$(ADK_TARGET_CPU_CF),)
CONFOPTS+=		--disable-multilib
else
CONFOPTS+=		--enable-multilib
endif

ifeq (${ADK_MAKE_PARALLEL},y)
BINUTILS_MAKEOPTS+=	-j${ADK_MAKE_JOBS}
endif

# binutils 2.19.1 predates the C99/C23 defaults of current host
# compilers (gcc >= 14 turns implicit declarations into errors).
# CFLAGS must also be given on the make command line, otherwise a
# CFLAGS inherited via MAKEFLAGS overrides it in the subdirectories.
ifeq ($(ADK_TOOLCHAIN_BINUTILS_UBICOM32),y)
BINUTILS_ENV+=		CFLAGS='$(HOST_CFLAGS) -std=gnu89'
BINUTILS_MAKEOPTS+=	CFLAGS='$(HOST_CFLAGS) -std=gnu89'
BINUTILS_INSTOPTS+=	CFLAGS='$(HOST_CFLAGS) -std=gnu89'
endif

# gcc 4.4 for ubicom32 emits no .note.GNU-stack, and FDPIC binaries
# carry an RWX PT_GNU_STACK by design; silence the per-link warnings
ifeq ($(ADK_TARGET_ARCH_UBICOM32)$(ADK_TOOLCHAIN_BINUTILS_2_47),yy)
CONFOPTS+=		--disable-warn-execstack --disable-warn-rwx-segments
endif

$(WRKBUILD)/.configured:
ifeq ($(ADK_TARGET_ARCH_XTENSA),y)
ifeq ($(ADK_TARGET_ABI),)
	tar xf $(ADK_TOPDIR)/target/xtensa/overlay/xtensa_$(ADK_TARGET_CPU_TYPE).tar \
		--strip-components=1 -C $(WRKSRC) binutils
else
	tar xf $(ADK_TOPDIR)/target/xtensa/overlay/xtensa_$(ADK_TARGET_CPU_TYPE)_$(ADK_TARGET_ABI).tar \
		--strip-components=1 -C $(WRKSRC) binutils
endif
endif
	(cd $(WRKBUILD); PATH='$(HOST_PATH)' $(BINUTILS_ENV) \
		MAKEINFO=true \
		M4='${STAGING_HOST_DIR}/usr/bin/m4' \
		$(WRKBUILD)/configure \
		--prefix=$(TOOLCHAIN_DIR)/usr \
		--target=$(GNU_TARGET_NAME) \
		--with-sysroot='$${prefix}/${STAGING_HOST2TARGET}' \
		--disable-dependency-tracking \
		--disable-libtool-lock \
		--disable-nls \
		--disable-sim \
		--disable-gdb \
		--enable-obsolete \
		--disable-werror \
		--disable-gprof \
		--enable-gprofng=no \
		--disable-install-libiberty \
		${CONFOPTS} \
	);
	PATH='$(HOST_PATH)' $(MAKE) ${BINUTILS_MAKEOPTS} MAKEINFO=true -C $(WRKBUILD) configure-host
	touch $@

$(WRKBUILD)/.compiled: $(WRKBUILD)/.configured
	PATH='$(HOST_PATH)' V=1 $(MAKE) ${BINUTILS_MAKEOPTS} LDFLAGS='$(HOST_STATIC_LDFLAGS)' MAKEINFO=true -C $(WRKBUILD) all
	touch $@

$(WRKBUILD)/.installed: $(WRKBUILD)/.compiled
	PATH='$(HOST_PATH)' $(MAKE) ${BINUTILS_INSTOPTS} MAKEINFO=true -C $(WRKBUILD) install
ifeq ($(ADK_TARGET_ARCH_KVX)$(ADK_TARGET_ARCH_H8300)$(ADK_TARGET_ARCH_NDS32)$(ADK_TARGET_ARCH_SH),y)
	$(INSTALL_DIR) $(STAGING_TARGET_DIR)/usr/lib/ldscripts
	$(CP) $(WRKBUILD)/ld/ldscripts/* $(STAGING_TARGET_DIR)/usr/lib/ldscripts/
endif
ifeq (ADK_TOOLCHAIN_BINUTILS_AVR32),)
	(cd $(TOOLCHAIN_DIR)/usr/bin && \
		ln -sf $(GNU_TARGET_NAME)-ld.bfd $(GNU_TARGET_NAME)-ld)
endif
	touch $@

include ${ADK_TOPDIR}/mk/toolchain.mk
