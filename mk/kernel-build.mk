# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include $(ADK_TOPDIR)/rules.mk
include $(ADK_TOPDIR)/mk/$(ADK_TARGET_OS)-ver.mk
include $(ADK_TOPDIR)/mk/$(ADK_TARGET_OS).mk
include $(ADK_TOPDIR)/mk/kernel-vars.mk

ifneq ($(ADK_TARGET_OS_LINUX)$(ADK_TARGET_OS_VINTUX),)
KERNEL_MODULES_USED:=$(shell grep ^ADK_$(KERNEL_OS)_KERNEL $(ADK_TOPDIR)/.config|grep =m)
endif
ifeq ($(ADK_TARGET_$(KERNEL_OS)_KERNEL_USE_CUSTOMCONFIG),y)
KERNEL_MODULES_USED:=$(shell grep -s =m $(ADK_TOPDIR)/$(ADK_TARGET_$(KERNEL_OS)_KERNEL_CUSTOMCONFIG_PATH))
endif
# assume kernel modules when defconfig is in use
ifeq ($(ADK_TARGET_$(KERNEL_OS)_KERNEL_USE_DEFCONFIG),y)
KERNEL_MODULES_USED:=y
endif

KERNEL_FILE:=$(ADK_TARGET_KERNEL)
KERNEL_TARGET:=$(ADK_TARGET_KERNEL)
ifeq ($(ADK_TARGET_KERNEL_LINUXBIN),y)
KERNEL_FILE:=vmlinux
endif
ifeq ($(ADK_TARGET_KERNEL_ZIMAGE),y)
KERNEL_FILE:=vmlinux
endif
ifeq ($(ADK_TARGET_KERNEL_VMLINUX_EFI),y)
KERNEL_FILE:=vmlinux.efi
KERNEL_TARGET:=all
endif
ifeq ($(ADK_TARGET_KERNEL_VMLINUX_GZ),y)
KERNEL_FILE:=vmlinux
KERNEL_TARGET:=all
endif
ifeq ($(ADK_TARGET_KERNEL_BZIMAGE),y)
KERNEL_FILE:=vmlinux
KERNEL_TARGET:=all
endif
ifeq ($(ADK_TARGET_KERNEL_IMAGE),y)
KERNEL_FILE:=vmlinux
endif
ifeq ($(ADK_TARGET_KERNEL_SIMPLEIMAGE),y)
ifeq ($(ADK_TARGET_LINUX_ARCH_LM32),y)
KERNEL_FILE:=vmlinux.bin
KERNEL_TARGET:=$(ADK_TARGET_KERNEL)
endif
ifeq ($(ADK_TARGET_SYSTEM_NUMATO_MIMASA7_MINI),y)
KERNEL_FILE:=vmlinux
KERNEL_TARGET:=simpleImage.mimasa7_mini
endif
endif

ifneq ($(KERNEL_MODULES_USED),)
KERNEL_TARGET+=modules
endif

ifeq ($(ADK_RUNTIME_DEV_UDEV),y)
ADK_DEPMOD:=$(STAGING_HOST_DIR)/usr/bin/depmod
else
ADK_DEPMOD:=true
endif

$(LINUX_DIR)/.prepared: $(TOOLCHAIN_BUILD_DIR)/w-$(PKG_NAME)-$(PKG_VERSION)-$(PKG_RELEASE)/$(ADK_TARGET_OS)-$(KERNEL_FILE_VER)/.patched
	ln -sf $(TOOLCHAIN_BUILD_DIR)/w-$(PKG_NAME)-$(PKG_VERSION)-$(PKG_RELEASE)/$(ADK_TARGET_OS)-$(KERNEL_FILE_VER) $(LINUX_DIR)
	mkdir -p $(LINUX_BUILD_DIR)/kmod-control
	touch $@

ifeq ($(ADK_TARGET_$(KERNEL_OS)_KERNEL_USE_MINICONFIG),y)
$(LINUX_DIR)/.config: $(BUILD_DIR)/.kernelconfig
endif

ifeq ($(ADK_TARGET_$(KERNEL_OS)_KERNEL_USE_CUSTOMCONFIG),y)
$(ADK_TOPDIR)/$(ADK_TARGET_$(KERNEL_OS)_KERNEL_CUSTOMCONFIG_PATH):
$(LINUX_DIR)/.config: $(ADK_TOPDIR)/$(ADK_TARGET_$(KERNEL_OS)_KERNEL_CUSTOMCONFIG_PATH)
endif

$(LINUX_DIR)/.config: $(LINUX_DIR)/.prepared
	$(START_TRACE) "target/$(ADK_TARGET_ARCH)-kernel-configure.. "
	echo "-${KERNEL_RELEASE}" >${LINUX_DIR}/localversion
	# files for ADK_LINUX_KERNEL_EXTRA_FIRMWARE
	if [ -d $(ADK_TOPDIR)/target/$(ADK_TARGET_ARCH)/firmware ]; then \
		mkdir -p $(LINUX_DIR)/firmware; \
		$(CP) $(ADK_TOPDIR)/target/$(ADK_TARGET_ARCH)/firmware/* $(LINUX_DIR)/firmware/; \
	fi
ifeq ($(ADK_TARGET_$(KERNEL_OS)_KERNEL_USE_DEFCONFIG),y)
	${KERNEL_MAKE} $(ADK_TARGET_$(KERNEL_OS)_KERNEL_DEFCONFIG) $(MAKE_TRACE)
else ifeq ($(ADK_TARGET_$(KERNEL_OS)_KERNEL_USE_CUSTOMCONFIG),y)
	@if [ ! -f $(ADK_TOPDIR)/$(ADK_TARGET_$(KERNEL_OS)_KERNEL_CUSTOMCONFIG_PATH) ];then \
		echo "no kernel configuration found in $(ADK_TOPDIR)/$(ADK_TARGET_$(KERNEL_OS)_KERNEL_CUSTOMCONFIG_PATH)"; \
		exit 1; \
	fi
	${KERNEL_MAKE} KCONFIG_ALLCONFIG=$(ADK_TOPDIR)/$(ADK_TARGET_$(KERNEL_OS)_KERNEL_CUSTOMCONFIG_PATH) allnoconfig $(MAKE_TRACE)
else
	$(CP) $(BUILD_DIR)/.kernelconfig $(LINUX_DIR)/mini.config
	${KERNEL_MAKE} KCONFIG_ALLCONFIG=mini.config allnoconfig $(MAKE_TRACE)
endif
	$(CMD_TRACE) " done"
	$(END_TRACE)

$(LINUX_DIR)/$(KERNEL_FILE): $(LINUX_DIR)/.config
	$(START_TRACE) "target/$(ADK_TARGET_ARCH)-kernel-compile.. "
ifneq ($(ADK_TARGET_KERNEL_APPEND_DTB),)
ifneq ($(ADK_$(KERNEL_OS)_KERNEL_MIPS_ELF_APPENDED_DTB),)
	${KERNEL_MAKE} vmlinux dtbs $(MAKE_TRACE)
	$(TARGET_CROSS)objcopy --update-section \
		.appended_dtb=$(LINUX_DIR)/arch/mips/boot/dts/${ADK_TARGET_KERNEL_APPEND_DTB}.dtb \
		$(LINUX_DIR)/vmlinux
else
	${KERNEL_MAKE} zImage dtbs $(MAKE_TRACE)
	(cd $(LINUX_DIR)/arch/$(ADK_TARGET_ARCH)/boot && \
	 cat dts/${ADK_TARGET_KERNEL_APPEND_DTB}.dtb >> zImage)
endif
endif
	${KERNEL_MAKE}  $(KERNEL_TARGET) $(MAKE_TRACE)
	$(CMD_TRACE) " done"
	$(END_TRACE)

prepare:
compile: $(LINUX_DIR)/$(KERNEL_FILE)
install:
ifneq ($(KERNEL_MODULES_USED),)
	$(START_TRACE) "target/$(ADK_TARGET_ARCH)-kernel-modules-install.. "
	rm -rf $(LINUX_BUILD_DIR)/modules
	${KERNEL_MAKE} DEPMOD=$(ADK_DEPMOD) \
		INSTALL_MOD_PATH=$(LINUX_BUILD_DIR)/modules \
		modules_install $(MAKE_TRACE)
	$(CMD_TRACE) " done"
	$(END_TRACE)
	$(START_TRACE) "target/$(ADK_TARGET_ARCH)-kernel-modules-create-packages.. "
	rm -f ${PACKAGE_DIR}/kmod-*
	PATH='${HOST_PATH}' ${BASH} ${SCRIPT_DIR}/make-module-ipkgs.sh \
		"${ADK_TARGET_CPU_ARCH}" \
		"${KERNEL_VERSION}" \
		"${LINUX_BUILD_DIR}" \
		"${PKG_BUILD}" \
		"${PACKAGE_DIR}"
	$(CMD_TRACE) " done"
	$(END_TRACE)
	$(START_TRACE) "target/${ADK_TARGET_ARCH}-kernel-modules-install-packages.. "
	-for pkg in $(PACKAGE_DIR)/kmod-*; do \
		[[ -e "$$pkg" ]] && $(PKG_INSTALL) $$pkg; \
	done
	$(CMD_TRACE) " done"
	$(END_TRACE)
	-$(CP) $(LINUX_BUILD_DIR)/modules/lib/modules/$(KERNEL_VERSION)/modules.{order,builtin} \
		$(TARGET_DIR)/lib/modules/$(KERNEL_VERSION)/
endif

clean:
	rm -rf $(LINUX_BUILD_DIR)
	rm -f $(wildcard ${PACKAGE_DIR}/kmod-*) $(wildcard ${PACKAGE_DIR}/kernel_*)
