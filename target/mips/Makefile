# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include $(ADK_TOPDIR)/rules.mk
include $(ADK_TOPDIR)/mk/kernel-build.mk
include $(ADK_TOPDIR)/mk/image.mk

KERNEL:=$(LINUX_DIR)/$(ADK_TARGET_KERNEL)
ifeq ($(ADK_TARGET_KERNEL_UIMAGE),y)
KERNEL:=$(LINUX_DIR)/arch/mips/boot/uImage
endif
ifeq ($(ADK_TARGET_KERNEL_UIMAGEGZ),y)
KERNEL:=$(LINUX_DIR)/arch/mips/boot/uImage.gz
endif
ifeq ($(ADK_TARGET_KERNEL_UIMAGEBIN),y)
KERNEL:=$(LINUX_DIR)/arch/mips/boot/uImage.bin
endif
ifeq ($(ADK_TARGET_KERNEL_UZIMAGEBIN),y)
KERNEL:=$(LINUX_DIR)/arch/mips/boot/uzImage.bin
endif
ifeq ($(ADK_TARGET_KERNEL_VMLINUX_BIN),y)
KERNEL:=$(LINUX_DIR)/arch/mips/boot/vmlinux.bin
endif

OSTRIP:=-R .reginfo -R .notes -R .note -R .comment -R .mdebug -R .note.gnu.build-id

QEMU_ARGS:=-M malta
QEMU_ARGS+=${ADK_QEMU_ARGS}
QEMU_ARGS+=-device e1000,netdev=adk0 -netdev user,id=adk0

ifeq ($(ADK_TARGET_CPU_MIPS_MIPS32R6),y)
QEMU_ARGS+=-cpu mips32r6-generic
endif

# target helper text
ifeq ($(ADK_TARGET_FS),archive)
targethelp:
	@echo "The RootFS tarball is: $(FW_DIR)/$(ROOTFSTARBALL)"
ifeq ($(ADK_TARGET_QEMU),y)
	@echo 'The kernel file is: $(FW_DIR)/${TARGET_KERNEL}'
	@echo "Use following command to create a QEMU Image:"
	@echo "./scripts/create.sh qemu-${ADK_TARGET_CPU_ARCH}.img $(FW_DIR)/$(ROOTFSTARBALL)"
	@echo "Start qemu with following options:"
	@echo 'qemu-system-${ADK_TARGET_CPU_ARCH} ${QEMU_ARGS} -kernel $(FW_DIR)/$(TARGET_KERNEL) qemu-${ADK_TARGET_CPU_ARCH}.img'
endif
ifeq ($(ADK_TARGET_SYSTEM_MIKROTIK_RB532),y)
	@echo "Use following command to install it on CF card:"
	@echo "sudo ./scripts/install-rb532.sh /dev/sdX $(FW_DIR)/$(ROOTFSTARBALL)"
	@echo 'Or boot your Routerboard via NFS and'
	@echo 'then install kernel and filesystem via:'
	@echo 'adkinstall -c -a ${ROOTFSTARBALL}'
endif
ifeq ($(ADK_TARGET_SYSTEM_IMGTEC_CI20),y)
	@echo "Use following command to install it on SD card:"
	@echo "sudo ./scripts/install.sh $(ADK_TARGET_SYSTEM) /dev/sdX $(FW_DIR)/$(ROOTFSTARBALL)"
endif
ifeq ($(ADK_TARGET_SYSTEM_QI_NANONOTE),y)
	@echo 'The kernel file is: $(FW_DIR)/${TARGET_KERNEL}'
	@echo "Extract the RootFS tarball to the first partition of a microSD card (must be ext2)"
	@echo "and copy the kernel to /boot/uImage on it. Hold M while powering on to boot from SD."
	@echo "Flash the kernel to the NAND kernel partition (stock U-Boot reads max. 2 MiB):"
	@echo "flash_erase /dev/mtd1 0 0 && nandwrite -p /dev/mtd1 /boot/uImage"
endif
endif
ifeq ($(ADK_TARGET_FS),initramfs)
targethelp:
	@echo 'The kernel file is: $(FW_DIR)/${TARGET_KERNEL}'
	@echo 'The initramfs image is: ${FW_DIR}/${INITRAMFS}'
ifeq ($(ADK_TARGET_QEMU),y)
	@echo "Start qemu with following command line:"
	@echo 'qemu-system-${ADK_TARGET_CPU_ARCH} ${QEMU_ARGS} -kernel $(FW_DIR)/$(TARGET_KERNEL) -initrd ${FW_DIR}/${INITRAMFS}'
endif
endif
ifeq ($(ADK_TARGET_FS),initramfsarchive)
targethelp:
	@echo 'The kernel file is: $(FW_DIR)/${TARGET_KERNEL}'
	@echo "The RootFS tarball is: $(FW_DIR)/$(ROOTFSUSERTARBALL)"
endif
ifeq ($(ADK_TARGET_FS),initramfspiggyback)
targethelp:
	@echo 'The kernel+initramfs file is: $(FW_DIR)/${TARGET_KERNEL}'
ifeq ($(ADK_TARGET_QEMU),y)
	@echo "Start qemu with following command line:"
	@echo 'qemu-system-${ADK_TARGET_CPU_ARCH} ${QEMU_ARGS} -kernel $(FW_DIR)/$(TARGET_KERNEL)'
endif
endif
ifeq ($(ADK_TARGET_FS),nfsroot)
targethelp:
	@echo 'The kernel file is: $(FW_DIR)/${TARGET_KERNEL}'
	@echo 'The nfs root tarball is: ${FW_DIR}/${ROOTFSUSERTARBALL}'
endif
ifeq ($(ADK_TARGET_FS),usb)
targethelp:
	@echo 'The root tarball is: ${FW_DIR}/${ROOTFSTARBALL}'
endif
ifeq ($(ADK_TARGET_FS),genimage)
targethelp:
	@echo "The disk image is: $(FW_DIR)/sdcard.img"
ifeq ($(ADK_TARGET_QEMU),y)
	@echo 'qemu-system-${ADK_TARGET_CPU_ARCH} ${QEMU_ARGS} $(FW_DIR)/disk.img'
else
	@echo "Use following command to install it on SD card:"
	@echo 'sudo dd if=$(FW_DIR)/sdcard.img of=/dev/sdX bs=2048k'
endif
endif
ifeq ($(ADK_TARGET_FS),ubifs)
targethelp:
	@echo 'The kernel file is: $(FW_DIR)/${TARGET_KERNEL}'
ifneq ($(ADK_TARGET_WITH_YAFFS_KERNEL),)
	@echo 'Use the following command to write it to flash:'
	@echo 'nand erase /dev/mtdX && yafut -d /dev/mtdX -i /path/to/kernel -o /kernel'
	@echo 'There is also a prepared YAFFS image: $(FW_DIR)/${TARGET_KERNEL}.yaffs2'
	@echo 'This might be written to flash using standard utilities'
endif
	@echo 'The UBI image is: ${FW_DIR}/${ROOTFSUBIFS}'
	@echo 'Use the following command to write it to flash:'
	@echo 'ubiformat /dev/mtdX -f /path/to/ubi.img'
endif

kernel-strip:
ifeq ($(ADK_TARGET_KERNEL_UIMAGE)$(ADK_TARGET_KERNEL_UIMAGEBIN)$(ADK_TARGET_KERNEL_UIMAGEGZ)$(ADK_TARGET_KERNEL_UZIMAGEBIN)$(ADK_TARGET_KERNEL_VMLINUX_BIN),)
	$(TARGET_CROSS)objcopy $(OSTRIP) -S $(KERNEL) $(BUILD_DIR)/$(TARGET_KERNEL)
else
	$(CP) $(KERNEL) $(BUILD_DIR)/$(TARGET_KERNEL)
endif

ifeq ($(ADK_TARGET_LINUX_KERNEL_VERSION_6_6)$(ADK_TARGET_LINUX_KERNEL_VERSION_6_12)$(ADK_TARGET_LINUX_KERNEL_VERSION_6_18)$(ADK_TARGET_LINUX_KERNEL_VERSION_GIT)$(ADK_TARGET_VINTUX_KERNEL_VERSION_GIT),y)
VENDOR:=qca/
endif

dtb-install:
ifeq ($(ADK_TARGET_SYSTEM_DRAGINO_MS14S),y)
	${KERNEL_MAKE} $(VENDOR)ar9331_dragino_ms14.dtb $(MAKE_TRACE)
	cp $(LINUX_DIR)/arch/mips/boot/dts/$(VENDOR)ar9331_dragino_ms14.dtb ${FW_DIR}/
endif

kernel-install: kernel-strip
	$(CP) $(BUILD_DIR)/$(TARGET_KERNEL) $(FW_DIR)/${TARGET_KERNEL}
ifneq ($(ADK_TARGET_WITH_YAFFS_KERNEL),)
	PATH='${HOST_PATH}'; \
	PEB_SZ='${ADK_TARGET_FLASH_PEB_SIZE}'; \
	KNL_SZ=$$(ls -l $(FW_DIR)/${TARGET_KERNEL} | cut -d' ' -f5); \
	IMG_PEB=$$((($$KNL_SZ + $$PEB_SZ - 1) / $$PEB_SZ + 3)); \
	dd if=/dev/zero bs=$$PEB_SZ count=$$IMG_PEB | \
		tr '\000' '\377' >$(FW_DIR)/${TARGET_KERNEL}.yaffs2; \
	yafut -d $(FW_DIR)/${TARGET_KERNEL}.yaffs2 -w $(ADK_YAFUT_OPTS) \
		-i $(FW_DIR)/${TARGET_KERNEL} -E -P -S -o /kernel
endif

# filesystem specific targets
ifeq ($(ADK_TARGET_FS),archive)
ifeq ($(ADK_TARGET_SYSTEM_QI_NANONOTE),y)
imageinstall: kernel-install $(FW_DIR)/$(ROOTFSTARBALL) targethelp
else
imageinstall: $(FW_DIR)/$(ROOTFSTARBALL) targethelp
endif
endif
ifeq ($(ADK_TARGET_FS),initramfs)
imageinstall: kernel-install $(FW_DIR)/$(INITRAMFS) targethelp
endif
ifeq ($(ADK_TARGET_FS),initramfsarchive)
imageinstall: kernel-install $(FW_DIR)/$(ROOTFSUSERTARBALL) targethelp
endif
ifeq ($(ADK_TARGET_FS),initramfspiggyback)
imageinstall: createinitramfs targethelp
endif
ifeq (${ADK_TARGET_FS},genimage)
imageinstall: ${FW_DIR}/${GENIMAGE} targethelp
endif
ifeq ($(ADK_TARGET_FS),nfsroot)
imageinstall: dtb-install kernel-install $(FW_DIR)/$(ROOTFSUSERTARBALL) targethelp
endif
ifeq ($(ADK_TARGET_FS),ubifs)
imageinstall: kernel-install $(FW_DIR)/$(ROOTFSUBIFS) targethelp
endif
