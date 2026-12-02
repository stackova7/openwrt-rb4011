#!/bin/sh
# Build an offline UBI image of the kernel partition. Runs on the build host.
set -eu
tree="$(cd "$1" && pwd)"
outdir="$(cd "$2" && pwd)"
elf="$tree/bin/targets/alpine/mikrotik/openwrt-alpine-mikrotik-mikrotik_rb4011igs_rm-initramfs-kernel.bin"
bindir="$tree/staging_dir/host/bin"
[ -s "$elf" ] && [ -x "$bindir/mkfs.ubifs" ] && [ -x "$bindir/ubinize" ]
temp="$(mktemp -d)"
trap 'rm -rf "$temp"' EXIT
mkdir "$temp/root"
cp "$elf" "$temp/root/kernel"
"$bindir/mkfs.ubifs" -m 2048 -e 124KiB -c 3968 -x none -r "$temp/root" "$temp/kernel.ubifs"
TOPDIR="$tree" PATH="$bindir:$PATH" sh "$tree/scripts/ubinize-image.sh" --kernel "$temp/kernel.ubifs" "$temp/kernel.ubi" -p 128KiB -m 2048
[ "$(wc -c < "$temp/kernel.ubi")" -le 20971520 ] || { echo 'Kernel UBI exceeds the 20-MiB partition' >&2; exit 1; }
cp "$temp/kernel.ubi" "$outdir/rb4011-clean-kernel.ubi"
cp "$elf" "$outdir/rb4011-clean-initramfs.elf"
(cd "$outdir" && sha256sum rb4011-clean-kernel.ubi rb4011-clean-initramfs.elf > SHA256SUMS)
