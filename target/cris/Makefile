# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include $(ADK_TOPDIR)/rules.mk
include $(ADK_TOPDIR)/mk/kernel-build.mk
include $(ADK_TOPDIR)/mk/image.mk

KERNEL:=$(LINUX_DIR)/vmlinux
ifeq ($(ADK_TARGET_SYSTEM_FOXBOARD_LX832),y)
KERNEL:=$(LINUX_DIR)/arch/cris/boot/zImage
endif
ifeq ($(ADK_TARGET_SYSTEM_AXIS_89_DEVICE_SERVER),y)
KERNEL:=$(LINUX_DIR)/arch/cris/boot/zImage
endif
ifeq ($(ADK_TARGET_SYSTEM_QEMU_CRISV32),y)
KERNEL:=$(LINUX_DIR)/arch/cris/boot/Image
endif

ifeq ($(ADK_TARGET_SYSTEM_QEMU_CRISV10),y)
QEMU_ARGS:=-M etrax100lx -nographic -monitor none -append console=ttyS0
else
QEMU_ARGS:=-M axis-dev88 -nographic -monitor none
endif

# target helper text
ifeq ($(ADK_TARGET_FS),archive)
targethelp:
	@echo "The RootFS tarball is: $(FW_DIR)/$(ROOTFSTARBALL)"
endif

ifeq ($(ADK_TARGET_FS),initramfs)
targethelp:
	@echo 'The kernel file is: $(FW_DIR)/${TARGET_KERNEL}'
	@echo 'The initramfs image is: ${FW_DIR}/${INITRAMFS}'
ifeq ($(ADK_TARGET_SYSTEM_QEMU_CRISV10),y)
	@echo "Start qemu with following command line:"
	@echo 'qemu-system-cris ${QEMU_ARGS} -kernel $(FW_DIR)/$(TARGET_KERNEL) -initrd ${FW_DIR}/${INITRAMFS}'
endif
ifeq ($(ADK_TARGET_SYSTEM_QEMU_CRISV32),y)
	@echo "Start qemu with following command line:"
	@echo 'qemu-system-cris32 ${QEMU_ARGS} -kernel $(FW_DIR)/$(TARGET_KERNEL) -initrd ${FW_DIR}/${INITRAMFS}'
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
ifeq ($(ADK_TARGET_SYSTEM_QEMU_CRISV10),y)
	@echo "Start qemu with following command line:"
	@echo 'qemu-system-cris ${QEMU_ARGS} -kernel $(FW_DIR)/$(TARGET_KERNEL)'
endif
ifeq ($(ADK_TARGET_SYSTEM_QEMU_CRISV32),y)
	@echo "Start qemu with following command line:"
	@echo 'qemu-system-cris32 ${QEMU_ARGS} -kernel $(FW_DIR)/$(TARGET_KERNEL)'
endif
endif
ifeq ($(ADK_TARGET_FS),nfsroot)
targethelp:
	@echo 'The kernel file is: $(FW_DIR)/${TARGET_KERNEL}'
	@echo "The RootFS tarball is: $(FW_DIR)/$(ROOTFSUSERTARBALL)"
	@echo "Use following command to flash the kernel:"
	@echo "cd $(STAGING_HOST_DIR)/usr/bin && sudo ./boot_linux -F -i $(FW_DIR)/${TARGET_KERNEL}"
	@echo Do not forget to set network boot jumper, before you start the foxboard
endif
ifeq ($(ADK_TARGET_FS),squashfs)
targethelp:
	@echo "The image is: $(FW_DIR)/$(ROOTFSSQUASHFS)"
	@echo "Use following command to flash the image:"
ifeq ($(ADK_TARGET_SYSTEM_AXIS_89_DEVICE_SERVER),y)
	@echo "cd $(STAGING_HOST_DIR)/usr/bin && sudo ./boot_etraxfs -d eth0 -F -R 1M -i $(FW_DIR)/${ROOTFSSQUASHFS}"
	@echo Do not forget to set the network boot jumper, before you power on the device
else
	@echo "cd $(STAGING_HOST_DIR)/usr/bin && sudo ./boot_linux -F -i $(FW_DIR)/${ROOTFSSQUASHFS}"
	@echo Do not forget to set network boot jumper, before you start the foxboard
endif
endif
ifeq ($(ADK_TARGET_FS),jffs2)
targethelp:
	@echo "The image is: $(FW_DIR)/$(ROOTFSJFFS2)"
ifeq ($(ADK_TARGET_SYSTEM_AXIS_89_DEVICE_SERVER),y)
	@echo "Use following command to flash the image:"
	@echo "cd $(STAGING_HOST_DIR)/usr/bin && sudo ./boot_etraxfs -d eth0 -F -R 1M -i $(FW_DIR)/${ROOTFSJFFS2}"
	@echo Do not forget to set the network boot jumper, before you power on the device
endif
endif

kernel-strip:
	@cp $(KERNEL) $(BUILD_DIR)/$(TARGET_KERNEL)

# AXIS 89 NAND image: Axis boot loader + fwinfo + partition table from
# the boot block, kernel in part1, root fs in part2 (mtdblock3); the
# kernel splits the last 1 MiB off as "cfgfs"
AXIS89_MKIMG:=	python3 $(STAGING_HOST_DIR)/usr/bin/mkaxis89img.py \
		--base $(ADK_TOPDIR)/target/cris/axis-89-bootblock.bin \
		--kernel $(KERNEL) --rootfs-flags 0

kernel-install: kernel-strip
ifeq ($(ADK_TARGET_SYSTEM_AXIS_89_DEVICE_SERVER),y)
ifeq ($(ADK_TARGET_FS),squashfs)
	$(AXIS89_MKIMG) --rootfs $(BUILD_DIR)/root.squashfs \
		-o $(FW_DIR)/$(ROOTFSSQUASHFS)
else ifeq ($(ADK_TARGET_FS),jffs2)
	# writable root: 16 KiB erase blocks, no cleanmarkers (NAND OOB),
	# root partition extended to the cfgfs area and fully erased
	PATH='${HOST_PATH}' mkfs.jffs2 -Xzlib -n -l -e 16KiB -q \
		-r ${TARGET_DIR} -o $(BUILD_DIR)/root.jffs2
	$(AXIS89_MKIMG) --rootfs $(BUILD_DIR)/root.jffs2 \
		--merge-data --fill-rootfs -o $(FW_DIR)/$(ROOTFSJFFS2)
else
	$(STAGING_HOST_DIR)/usr/bin/mkfimage $(BUILD_DIR)/$(TARGET_KERNEL) $(FW_DIR)/$(TARGET_KERNEL)
endif
else
ifeq ($(ADK_TARGET_FS),squashfs)
	$(STAGING_HOST_DIR)/usr/bin/mkfimage $(KERNEL) $(KERNEL).fimage
	cat $(KERNEL).fimage $(BUILD_DIR)/root.squashfs > \
		$(BUILD_DIR)/$(ROOTFSSQUASHFS)
	dd if=$(BUILD_DIR)/$(ROOTFSSQUASHFS) of=$(FW_DIR)/$(ROOTFSSQUASHFS) bs=4194304 conv=sync
else
	$(STAGING_HOST_DIR)/usr/bin/mkfimage $(BUILD_DIR)/$(TARGET_KERNEL) $(FW_DIR)/$(TARGET_KERNEL)
endif
endif

# filesystem specific targets
ifeq ($(ADK_TARGET_FS),archive)
imageinstall: $(FW_DIR)/$(ROOTFSTARBALL) targethelp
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
ifeq ($(ADK_TARGET_FS),nfsroot)
imageinstall: kernel-install $(FW_DIR)/$(ROOTFSUSERTARBALL) targethelp
endif
ifeq ($(ADK_TARGET_FS),squashfs)
imageinstall: $(BUILD_DIR)/root.squashfs kernel-install targethelp
endif
ifeq ($(ADK_TARGET_FS),jffs2)
ifeq ($(ADK_TARGET_SYSTEM_AXIS_89_DEVICE_SERVER),y)
imageinstall: ${TARGET_DIR} kernel-install targethelp
else
imageinstall: kernel-install $(FW_DIR)/$(ROOTFSJFFS2) targethelp
endif
endif
