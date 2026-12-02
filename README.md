# OpenWrt for MikroTik RB4011iGS+RM

[العربية](README.ar.md) · [Source release](https://github.com/stackova7/openwrt-rb4011/releases/tag/rb4011-source-2026.12.03)

Ahmed Al-Muhammadi maintains this project. [Facebook](https://www.facebook.com/Ahmeddev23) · [Copyright © 2026 stackova](NOTICE.md)

This community OpenWrt port targets the **wired MikroTik RB4011iGS+RM**. It includes the Alpine board and Ethernet drivers, the NAND layout and error correction, and build profiles for a persistent system and a RAM trial. The first-boot configuration provides LuCI and SSH on **Ether1**.

| Component | Configuration |
| --- | --- |
| Board | `mikrotik,rb4011igs-rm` |
| OpenWrt target | `alpine/mikrotik`, ARMv7 |
| Kernel | Linux `6.18.36` |
| Build identifier | `rb4011-clean-20261130.1-4b370c5097d6` |
| Initial management | Ether1 (`lan1`), `10.66.77.1/24`, with DHCP for the attached computer |

## Hardware and verification

An earlier OpenWrt build ran on a physical RB4011iGS+RM. The exact images described here were built and inspected on the build host. The persistent UBI contains a single file, `/kernel`, byte-for-byte identical to the standalone ELF. The RAM-trial device tree marks all six flash partitions read-only. On-board boot and persistence after power loss are still unverified for these exact images. The public release distributes source. The prebuilt images are kept locally. [Persistent image report](build-info/firmware-verification.json) · [RAM-trial report](build-info/ram-trial-verification.json)

On first boot, connect the computer directly to Ether1, obtain an address by DHCP, open LuCI at `10.66.77.1`, and set the root password. The remaining ports start unassigned. The persistent profile uses the existing UBI volume named `overlay` and stores its settings under `rb4011-clean-v1`. It falls back to RAM if that volume is unavailable. The custom RouterBOOT partition layout does not support LuCI's **Flash image** workflow.

## Build from source

Use a regular user account on Linux, Python 3 and the OpenWrt host build prerequisites. Under WSL, keep the build directory on the Linux filesystem. Choose a **new build directory with no spaces**. [OpenWrt build prerequisites](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem)

```sh
git clone --branch rb4011-source-2026.12.03 https://github.com/stackova7/openwrt-rb4011.git
cd openwrt-rb4011
repo="$(pwd -P)"
work="$HOME/rb4011-clean-build"

python3 "$repo/restore_upstream.py"
(cd "$repo/source" && sha256sum -c SHA256SUMS)
sh "$repo/source/prepare.sh" "$work" persistent
```

The restore step expands the pinned OpenWrt archive from Git and obtains Linux 6.18.36 from kernel.org when a verified local copy is unavailable. For an offline build, place the two optional release archives in `release-assets/` before running the commands above. The ZIP supplies the kernel source, and the TAR supplies the toolchain and package downloads. With the host prerequisites installed, continue in the same shell. [Release downloads and checksums](RELEASE.md)

```sh
tree="$work/openwrt"
cache="$repo/release-assets/rb4011-clean-download-sources.tar"
if [ -f "$cache" ]; then
    (cd "$tree" && tar -xf "$cache" && sha256sum -c DL-SHA256SUMS)
fi
make -C "$tree" -j4
target="$tree/bin/targets/alpine/mikrotik"
sh "$repo/source/verify-profile.sh" "$tree" "$target/openwrt-alpine-mikrotik-mikrotik_rb4011igs_rm.manifest"
mkdir -p "$work/images"
sh "$repo/source/profile/wrap-kernel.sh" "$tree" "$work/images"
```

The persistent outputs are `rb4011-clean-initramfs.elf` and `rb4011-clean-kernel.ubi` under `$work/images/`. To build the RAM trial, repeat preparation with a different new work directory and the `trial` argument, then run `make`. Use `openwrt-alpine-mikrotik-mikrotik_rb4011igs_rm-initramfs-kernel.bin` from that build's target directory as the RouterBOOT netboot ELF.

## Source and licensing

The OpenWrt base is pinned to `4b370c5097d62e7adb8bb94acdbc9b682f3bf75f`. Preparation reverses the upstream kernel-version bump in the working tree to select Linux 6.18.36. The five feeds are also pinned. The board drivers and upstream components retain their original copyright and licence notices. [Board sources](source/profile/target) · [Feed revisions](source/profile/pinned-feeds.conf) · [Original build notes and provenance](source/README.md) · [Profile licence](source/profile/LICENSE-GPL-2.0.txt)
