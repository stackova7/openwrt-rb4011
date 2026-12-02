#!/bin/sh
set -eu
bundle="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
[ "$#" -ge 1 ] && [ "$#" -le 2 ] || { echo 'Usage: sh prepare.sh /new/work-directory [persistent|trial]' >&2; exit 2; }
[ ! -e "$1" ] || { echo 'Choose a new work directory' >&2; exit 2; }
mkdir -p "$1"
job="$(cd "$1" && pwd)"
case "$job" in *" "*) echo 'OpenWrt build directory cannot contain spaces' >&2; exit 2 ;; esac
tree="$job/openwrt"
feeds="$job/feed-sources"
mkdir -p "$tree" "$feeds"
(cd "$bundle" && sha256sum -c SHA256SUMS > /dev/null)
tar -xf "$bundle/upstream/openwrt-base-4b370c5097d6.tar" -C "$tree"
git -C "$tree" apply --reverse --check "$bundle/upstream/upstream-bump-6.18.37-27ca0a3e.patch"
git -C "$tree" apply --reverse "$bundle/upstream/upstream-bump-6.18.37-27ca0a3e.patch"
mkdir -p "$tree/dl"
cp "$bundle/upstream/linux-6.18.36.tar.xz" "$tree/dl/"
while read -r kind name source; do
	[ "$kind" = src-git ]
	commit="${source##*^}"
	mkdir "$feeds/$name"
	tar -xzf "$bundle/upstream/feeds/feed-$name-$commit.tar.gz" -C "$feeds/$name" --strip-components=1
done < "$bundle/profile/pinned-feeds.conf"
sh "$bundle/profile/stage-profile.sh" "$tree" "$feeds" "${2:-persistent}"
(
	cd "$tree"
	./scripts/feeds update -a
	./scripts/feeds install -a
	# Feed indexing may normalize .config before LuCI exists in package/feeds.
	# Seed this board's selections again now all feed packages are visible.
	cp "$bundle/profile/clean.diffconfig" "$tree/.config"
	make defconfig
)
sh "$bundle/verify-profile.sh" "$tree"
