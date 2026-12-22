# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.
#
# See linux-ver.mk for an explanation of the kernel version variables.
# ADK_TARGET_VINTUX_KERNEL_GIT_VER needs to contain EXTRAVERSION from the
# kernel Makefile, otherwise /lib/modules/$(KERNEL_VERSION) does not match.

KERNEL_FILE_VER:=	$(ADK_TARGET_VINTUX_KERNEL_GIT)
KERNEL_RELEASE:=	1
KERNEL_VERSION:=	$(ADK_TARGET_VINTUX_KERNEL_GIT_VER)-$(KERNEL_RELEASE)
