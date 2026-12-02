# RB4011 OpenWrt source • Linux 6.18.36

[العربية](RELEASE.ar.md) · [Build guide](README.md) · [GitHub release](https://github.com/stackova7/openwrt-rb4011/releases/tag/rb4011-source-2026.12.03)

Ahmed Al-Muhammadi maintains this project. [Copyright © 2026 stackova](NOTICE.md)

Tag `rb4011-source-2026.12.03` identifies the source for the **wired MikroTik RB4011iGS+RM**. The build identifier is `rb4011-clean-20261130.1-4b370c5097d6`. You can build from a Git checkout or use the complete source bundle below.

| Download | Contents |
| --- | --- |
| [RB4011-OpenWrt-clean-source.zip](https://github.com/stackova7/openwrt-rb4011/releases/download/rb4011-source-2026.12.03/RB4011-OpenWrt-clean-source.zip) | Complete build-profile source, board drivers, pinned OpenWrt and Linux source, and five feed archives. Includes the original build instructions and `SHA256SUMS` for all 208 payload files. |
| [rb4011-clean-download-sources.tar](https://github.com/stackova7/openwrt-rb4011/releases/download/rb4011-source-2026.12.03/rb4011-clean-download-sources.tar) | Optional cache of 110 toolchain and package source archives used for the build. Its internal `DL-SHA256SUMS` covers every archive. |
| [SOURCE-SHA256SUMS](https://github.com/stackova7/openwrt-rb4011/releases/download/rb4011-source-2026.12.03/SOURCE-SHA256SUMS) | SHA-256 checksums for the two downloads, also tracked in [build-info/SOURCE-SHA256SUMS](build-info/SOURCE-SHA256SUMS). |

Download the three files into the same directory and verify them before extracting either archive.

```sh
sha256sum -c SOURCE-SHA256SUMS
```

For a Git checkout, put the optional archives in `release-assets/` and follow the [build guide](README.md). For a standalone build from the complete ZIP, extract it under Linux and follow the `README.md` inside. That README preserves the original build notes and source revisions.

The public release provides source and verification records. The persistent ELF, its kernel UBI and the read-only RAM-trial ELF remain local build outputs. All three passed file-level inspection. An earlier OpenWrt build ran on this model. Hardware boot and power-cycle persistence for the exact images identified by these reports remain unverified. [Package manifest](build-info/firmware.manifest) · [Persistent image report](build-info/firmware-verification.json) · [RAM-trial report](build-info/ram-trial-verification.json)
