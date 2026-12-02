define Device/mikrotik_rb4011igs_rm
	DEVICE_VENDOR := MikroTik
	DEVICE_MODEL := RouterBOARD 4011iGS+RM
	SOC := al21400
	DEVICE_DTS := alpine-rb4011igs-rm
	SUPPORTED_DEVICES := mikrotik,rb4011igs-rm
	KERNEL_NAME := vmlinux
	KERNEL_INITRAMFS := kernel-bin | append-dtb-elf
	KERNEL := kernel-bin | append-dtb-elf
	IMAGES :=
	DEVICE_PACKAGES := ubi-utils -yafut -nand-utils -uboot-envtools \
		-kmod-swconfig -swconfig
endef
TARGET_DEVICES += mikrotik_rb4011igs_rm
