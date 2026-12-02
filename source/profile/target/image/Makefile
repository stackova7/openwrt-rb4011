include $(TOPDIR)/rules.mk
include $(INCLUDE_DIR)/image.mk

define Device/Default
	PROFILES := Default
	DEVICE_DTS = alpine-$(lastword $(subst _, ,$(1)))
	KERNEL_DEPENDS = $$(wildcard $(DTS_DIR)/$$(DEVICE_DTS).dts)
	KERNEL_LOADADDR := 0x80208000
	# RouterBOOT reads the ELF from a kernel UBI built by wrap-kernel.sh.
	IMAGES :=
endef

include $(SUBTARGET).mk

$(eval $(call BuildImage))
