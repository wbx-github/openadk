# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

PKG_NAME:=	vintux
PKG_RELEASE:=	$(KERNEL_RELEASE)
PKG_VERSION:=	$(KERNEL_FILE_VER)
PKG_SITES:=	$(ADK_TARGET_VINTUX_KERNEL_GIT_REPO) \
		https://github.com/wbx-github/vintux.git
FETCH_SCRIPT:=	$(SCRIPT_DIR)/fetch-git.sh
DISTFILES=	$(PKG_NAME)-$(PKG_VERSION).tar.xz
