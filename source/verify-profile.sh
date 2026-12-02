#!/bin/sh
set -eu
tree="$(cd "$1" && pwd)"
for symbol in TARGET_alpine TARGET_alpine_mikrotik TARGET_alpine_mikrotik_DEVICE_mikrotik_rb4011igs_rm TARGET_ROOTFS_INITRAMFS TARGET_INITRAMFS_COMPRESSION_XZ PACKAGE_luci-ssl PACKAGE_dropbear PACKAGE_ubi-utils; do
	grep -Fx "CONFIG_$symbol=y" "$tree/.config" >/dev/null || { echo "Missing $symbol" >&2; exit 1; }
done
if grep -Ei '^CONFIG_PACKAGE_(stackovacore|linecore|wanblendr|micropython|mwan3|pbr)[^=]*=[ym]' "$tree/.config"; then exit 1; fi
if find "$tree/files" "$tree/target/linux/alpine/base-files" -print | grep -E -i 'stackova|linecore|wanblendr|rootpass|/shadow$|authorized_keys'; then exit 1; fi
if grep -R -E -i 'stackova|linecore|wanblendr' "$tree/files" "$tree/target/linux/alpine"; then exit 1; fi
dts="$tree/target/linux/alpine/files-6.18/arch/arm/boot/dts/alpine-rb4011igs-rm.dts"
for bounds in '0x0 0x1400000' '0x1400000 0x200000' '0x1600000 0x1ea00000'; do grep -F "reg = <$bounds>;" "$dts" >/dev/null; done
grep -qx 'CONFIG_MTD_NAND_ECC_SW_BCH=y' "$tree/target/linux/alpine/config-6.18"
grep -F "option device 'lan1'" "$tree/files/etc/config/network" >/dev/null
grep -F "option ipaddr '10.66.77.1'" "$tree/files/etc/config/network" >/dev/null
[ "$(grep -c '^config interface ' "$tree/files/etc/config/network")" -eq 2 ]
if [ -n "${2:-}" ]; then
	grep -E '^(luci-base|luci-mod-admin-full) ' "$2" >/dev/null
	grep -E '^dropbear ' "$2" >/dev/null
	if grep -Ei '^(stackovacore|linecore|wanblendr|micropython|mwan3|pbr)[^ ]* ' "$2"; then exit 1; fi
fi
echo 'Clean profile checks passed.'
