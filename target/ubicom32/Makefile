# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

include $(ADK_TOPDIR)/rules.mk
include $(ADK_TOPDIR)/mk/kernel-build.mk
include $(ADK_TOPDIR)/mk/image.mk

KERNEL:=$(LINUX_DIR)/vmlinux

# target helper text
ifeq ($(ADK_TARGET_FS),archive)
targethelp:
	@echo "The RootFS tarball is: $(FW_DIR)/$(ROOTFSTARBALL)"
endif
ifeq ($(ADK_TARGET_FS),nfsroot)
targethelp:
	@echo 'The kernel file is: $(FW_DIR)/${TARGET_KERNEL}'
	@echo 'The nfs root tarball is: ${FW_DIR}/${ROOTFSUSERTARBALL}'
endif
ifeq ($(ADK_TARGET_FS),initramfs)
targethelp:
	@echo 'The kernel file is: $(FW_DIR)/${TARGET_KERNEL}'
	@echo 'The initramfs image is: ${FW_DIR}/${INITRAMFS}'
endif
ifeq ($(ADK_TARGET_FS),initramfsarchive)
targethelp:
	@echo 'The kernel file is: $(FW_DIR)/${TARGET_KERNEL}'
	@echo "The RootFS tarball is: $(FW_DIR)/$(ROOTFSUSERTARBALL)"
endif
ifeq ($(ADK_TARGET_FS),initramfspiggyback)
targethelp:
	@echo 'The kernel+initramfs file is: $(FW_DIR)/${TARGET_KERNEL}'
ifeq ($(ADK_TARGET_SYSTEM_WD_N900_CENTRAL),y)
	@echo 'The flashable firmware image is: $(FW_DIR)/$(WD_IMAGE)'
	@echo 'Flash it via TFTP (U-Boot env) or the U-Boot emergency web server'
	@echo '(hold reset while powering on, then http://192.168.1.1).'
endif
endif
ifeq ($(ADK_TARGET_FS),squashfs)
targethelp:
ifeq ($(ADK_TARGET_SYSTEM_WD_N900_CENTRAL),y)
	@echo 'The flashable firmware image (kernel + squashfs) is: $(FW_DIR)/$(WD_IMAGE)'
	@echo 'Flash it via TFTP (U-Boot env) or the U-Boot emergency web server'
	@echo '(hold reset while powering on, then http://192.168.1.1).'
else
	@echo 'The kernel file is: $(FW_DIR)/${TARGET_KERNEL}'
	@echo "The RootFS image is: $(FW_DIR)/$(ROOTFSSQUASHFS)"
endif
endif
ifeq ($(ADK_TARGET_FS),pivotroot)
targethelp:
	@echo 'The flashable firmware image (kernel + rescue system) is: $(FW_DIR)/$(WD_IMAGE)'
	@echo 'The root filesystem for the USB disk is: $(FW_DIR)/$(ROOTFSUSERTARBALL)'
	@echo 'Unpack it as root on an ext4 filesystem with the label $(ADK_TARGET_ROOTFS_LABEL).'
endif
ifeq ($(ADK_TARGET_FS),jffs2)
targethelp:
	@echo 'The kernel file is: $(FW_DIR)/${TARGET_KERNEL}'
	@echo "The RootFS image is: $(FW_DIR)/$(ROOTFSJFFS2)"
endif

# WD My Net N900 Central: flashable SEAMA image (TFTP via the U-Boot
# environment, or the U-Boot emergency web server: hold reset at power on).
# The Ultra firmware (part 0) was extracted from the stock WD firmware
# 1.07.16 with "wdseama -x stock.bin -o ultra.lzma".
# With squashfs, the root filesystem is image part 1; the kernel finds it
# inside the "upgrade" partition and mounts it from flash (ubi32-fc.c).
ifeq ($(ADK_TARGET_SYSTEM_WD_N900_CENTRAL),y)
WD_ULTRA?=	$(ADK_TOPDIR)/target/ubicom32/ultra/wd-n900-central.lzma
WD_IMAGE:=	$(ADK_TARGET_SYSTEM)-$(ADK_TARGET_FS)-seama.bin
WDSEAMA:=	$(BUILD_DIR)/wdseama
# size of the "upgrade" partition (0x80000-0xe40000)
WD_MAX_SIZE:=	14417920
ifneq ($(filter squashfs pivotroot,$(ADK_TARGET_FS)),)
WD_ROOTFS:=	$(BUILD_DIR)/root.squashfs
else
WD_ROOTFS:=	$(BUILD_DIR)/rootfs.dummy
endif

$(WDSEAMA): $(ADK_TOPDIR)/target/ubicom32/tools/wdseama.c
	$(HOST_CC) -O2 -o $@ $<

wd-image: $(WDSEAMA)
	$(TARGET_CROSS)objcopy -O binary -R .comment -R .note $(KERNEL) $(BUILD_DIR)/linux.bin
	PATH='$(HOST_PATH)' xz --format=lzma --lzma1=dict=8MiB,lc=3,lp=0,pb=2 \
		-c $(BUILD_DIR)/linux.bin > $(BUILD_DIR)/linux.lzma
	dd if=/dev/zero bs=4096 count=1 2>/dev/null | tr '\000' '\377' > $(BUILD_DIR)/rootfs.dummy
	$(WDSEAMA) -u $(WD_ULTRA) -r $(WD_ROOTFS) \
		-k $(BUILD_DIR)/linux.lzma -s $$(wc -c < $(BUILD_DIR)/linux.bin) \
		-o $(FW_DIR)/$(WD_IMAGE)
	@if [ $$(wc -c < $(FW_DIR)/$(WD_IMAGE)) -gt $(WD_MAX_SIZE) ]; then \
		echo "$(WD_IMAGE) is bigger than the upgrade partition ($(WD_MAX_SIZE) bytes)"; \
		rm -f $(FW_DIR)/$(WD_IMAGE); exit 1; \
	fi
endif

kernel-strip:
	cp $(KERNEL) $(BUILD_DIR)/$(TARGET_KERNEL)

kernel-install: kernel-strip
	cp $(BUILD_DIR)/$(TARGET_KERNEL) $(FW_DIR)/$(TARGET_KERNEL)

# filesystem specific targets
ifeq ($(ADK_TARGET_FS),archive)
imageinstall: $(FW_DIR)/$(ROOTFSTARBALL) targethelp
endif
ifeq ($(ADK_TARGET_FS),nfsroot)
imageinstall: kernel-install $(FW_DIR)/$(ROOTFSUSERTARBALL) targethelp
endif
ifeq ($(ADK_TARGET_FS),initramfs)
imageinstall: kernel-install $(FW_DIR)/$(INITRAMFS) targethelp
endif
ifeq ($(ADK_TARGET_FS),initramfsarchive)
imageinstall: kernel-install $(FW_DIR)/$(ROOTFSUSERTARBALL) targethelp
endif
ifeq ($(ADK_TARGET_FS),initramfspiggyback)
ifeq ($(ADK_TARGET_SYSTEM_WD_N900_CENTRAL),y)
wd-image: createinitramfs
imageinstall: wd-image targethelp
else
imageinstall: createinitramfs targethelp
endif
endif
ifeq ($(ADK_TARGET_FS),squashfs)
ifeq ($(ADK_TARGET_SYSTEM_WD_N900_CENTRAL),y)
wd-image: $(BUILD_DIR)/root.squashfs
imageinstall: wd-image targethelp
else
imageinstall: $(BUILD_DIR)/root.squashfs kernel-install targethelp
endif
endif
ifeq ($(ADK_TARGET_FS),pivotroot)
wd-image: $(BUILD_DIR)/root.squashfs
imageinstall: wd-image $(FW_DIR)/$(ROOTFSUSERTARBALL) targethelp
endif
ifeq ($(ADK_TARGET_FS),jffs2)
imageinstall: kernel-install $(FW_DIR)/$(ROOTFSJFFS2) targethelp
endif
