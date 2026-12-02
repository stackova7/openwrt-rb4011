#!/bin/sh
set -eu
profile="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
tree="$(cd "$1" && pwd)"
feeds="$(cd "$2" && pwd)"
mode="${3:-persistent}"
case "$mode" in persistent|trial) ;; *) echo 'Select persistent or trial' >&2; exit 2 ;; esac
[ -s "$tree/rules.mk" ]
grep -qx 'LINUX_VERSION-6.18 = .36' "$tree/target/linux/generic/kernel-6.18"
for dir in "$tree/target/linux/alpine" "$tree/files"; do
	[ ! -e "$dir" ] || { echo "Use a new tree. Path already exists: $dir" >&2; exit 2; }
done
mkdir -p "$tree/target/linux/alpine" "$tree/files"
cp -a "$profile/target/." "$tree/target/linux/alpine/"
cp -a "$profile/files/." "$tree/files/"
chmod 0755 "$tree/files/etc/uci-defaults/09-rb4011-management" "$tree/target/linux/alpine/base-files/etc/board.d/02_network"
chmod 0644 "$tree/files/lib/preinit/68_rb4011_persistence" "$tree/files/etc/config/network"
cp "$profile/clean.diffconfig" "$tree/.config"
cp "$profile/version" "$profile/version.date" "$tree/"
if [ "$mode" = trial ]; then
	: > "$tree/files/etc/rb4011-ram-trial"
	# Protect kernel and data in the DT for this trial; all other partitions already read-only.
	board="$tree/target/linux/alpine/files-6.18/arch/arm/boot/dts/alpine-rb4011igs-rm.dts"
	sed -i -e '/reg = <0x0 0x1400000>;/a\			read-only;' -e '/reg = <0x1600000 0x1ea00000>;/a\			read-only;' "$board"
fi
: > "$tree/feeds.conf"
while read -r kind name source; do
	[ "$kind" = src-git ] && [ -d "$feeds/$name" ]
	printf 'src-link %s %s\n' "$name" "$feeds/$name" >> "$tree/feeds.conf"
done < "$profile/pinned-feeds.conf"
echo "Prepared RB4011 $mode profile at $tree."
