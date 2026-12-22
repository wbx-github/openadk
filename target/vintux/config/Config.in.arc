# This file is part of the OpenADK project. OpenADK is copyrighted
# material, please see the LICENCE file in the top-level directory.

config ADK_VINTUX_KERNEL_ISA_ARCOMPACT
	bool
	depends on ADK_TARGET_ARCH_ARC
	default y if ADK_TARGET_CPU_ARC_ARC700

config ADK_VINTUX_KERNEL_ARC_CPU_770
	bool
	depends on ADK_TARGET_ARCH_ARC
	default y if ADK_TARGET_CPU_ARC_ARC700

config ADK_VINTUX_KERNEL_ISA_ARCV2
	bool
	depends on ADK_TARGET_ARCH_ARC
	default y if ADK_TARGET_CPU_ARC_ARCHS

config ADK_VINTUX_KERNEL_ARC_BUILTIN_DTB_NAME
	string
	depends on ADK_TARGET_ARCH_ARC
	default "hsdk" if ADK_TARGET_CPU_ARC_ARCHS && ADK_TARGET_SYSTEM_SYNOPSYS_HSDK
	default "haps_hs" if ADK_TARGET_CPU_ARC_ARCHS && ADK_TARGET_SYSTEM_SYNOPSYS_NSIM
	default "haps_hs" if ADK_TARGET_CPU_ARC_ARCHS && ADK_TARGET_SYSTEM_QEMU_ARC
	default "nsim_700" if ADK_TARGET_CPU_ARC_ARC700
	
config ADK_VINTUX_KERNEL_BUILTIN_DTB_NAME
	string
	depends on ADK_TARGET_ARCH_ARC
	default "hsdk" if ADK_TARGET_CPU_ARC_ARCHS && ADK_TARGET_SYSTEM_SYNOPSYS_HSDK
	default "haps_hs" if ADK_TARGET_CPU_ARC_ARCHS && ADK_TARGET_SYSTEM_SYNOPSYS_NSIM
	default "haps_hs" if ADK_TARGET_CPU_ARC_ARCHS && ADK_TARGET_SYSTEM_QEMU_ARC
	default "nsim_700" if ADK_TARGET_CPU_ARC_ARC700

