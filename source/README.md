# OpenWrt للراوتر MikroTik RB4011iGS+RM
     
**الإصدار rb4011-clean-20261130.1-4b370c5097d6** مبني على OpenWrt مع واجهة LuCI القياسية وإدارة SSH. منفذ الإدارة الوحيد بعد الإقلاع هو **ether1**، واسمه الداخلي **lan1**، وعنوانه **10.66.77.1/24**. يحصل الكمبيوتر المتصل بهذا المنفذ على عنوان من DHCP. بقية المنافذ غير مخصصة. لا يحمل ملف النظام كلمة مرور مالك مسبقة. عيّن كلمة مرور root من اتصال مباشر بمنفذ الإدارة عند الإعداد الأول. لا توجد سياسة موازنة خطوط مضمنة في هذه النسخة.

## Source and stages

The archive contains the pinned OpenWrt source, official Linux 6.18.36 source, five pinned OpenWrt feeds, and the complete RB4011 target, board drivers, boot scripts and system configuration for this profile. It excludes the former vendor application's packages and binaries. The generic OpenWrt feeds contain many optional packages that are not selected in the clean image. Additional package/toolchain tarballs normally download during a build. Original component licences are included with their sources.

Use an ordinary user on a native Linux filesystem. On WSL, the build directory should be under the Linux home directory. A full OpenWrt build requires the normal host toolchain and roughly tens of gigabytes of free space. Installing the standard OpenWrt prerequisites and running make are separate from configuring or writing a physical router.

```sh
# Start in an empty directory containing the extracted source archive.
bundle="$(pwd -P)"
sha256sum -c SHA256SUMS
sh prepare.sh "$HOME/rb4011-clean-build" persistent
tree="$HOME/rb4011-clean-build/openwrt"
make -C "$tree" -j4
manifest="$tree/bin/targets/alpine/mikrotik/openwrt-alpine-mikrotik-mikrotik_rb4011igs_rm.manifest"
sh "$bundle/verify-profile.sh" "$tree" "$manifest"
mkdir -p "$HOME/rb4011-clean-images"
sh "$bundle/profile/wrap-kernel.sh" "$tree" "$HOME/rb4011-clean-images"
```

The result contains an ARM ELF initramfs and a kernel UBI suitable for this board's existing 20 MiB kernel partition. Ordinary LuCI sysupgrade images are unsupported by this custom RouterBOOT layout. Preparing and building these files performs no device installation. To build a RAM trial instead, change the new work directory and use `trial` in place of `persistent`. The trial disables the persistent overlay and marks both kernel and data read-only in its device tree. Do not install a trial image as the permanent operating system. Leave a running system intact until its deployment has been planned separately.

## التخزين والإقلاع

تقسيم NAND يحتفظ بحدود الصورة الأصلية. قسم النواة 20 MiB، والقسم المحجوز 2 MiB، وقسم البيانات 490 MiB. تعريف الذاكرة يحتفظ بتصحيح أخطاء NAND البرمجي BCH-8/512. الأقسام الخاصة بـRouterBOOT وإعداداته محمية بالقراءة فقط.

عند تشغيل النسخة الدائمة، يبحث النظام عن وحدة **overlay** الموجودة أصلاً داخل قسم البيانات **ubi** ويستخدم مجلداً مستقلاً اسمه **rb4011-clean-v1** لطبقات الكتابة. يترك المجلدات القديمة في مكانها ولا يدمج ملفاتها في نظام التشغيل الجديد. بهذه الطريقة تبقى تغييرات الإعدادات والحزم تحت المسارات المدارة بعد إعادة التشغيل. إذا لم تكن الوحدة متاحة، يعرض الجهاز تنبيهاً في الـConsole ويعمل مؤقتاً من RAM. يمكن التحقق على الراوتر بعد الإقلاع باستخدام `grep ' /etc overlay ' /proc/mounts`.

للحفاظ على كلمة مرور مالك سبق اعتمادها، يمكن للمالك الموثَّق أن يجهز ملف root داخل `rb4011-clean-v1/etc.upper/` في خطوة الترحيل، أو يعيّن كلمة مرور جديدة من منفذ الإدارة. ملفات مفاتيح المستخدم وبيانات اعتماده ليست جزءاً من الحزمة.

## Provenance

- OpenWrt base archive with Git PAX commit `4b370c5097d62e7adb8bb94acdbc9b682f3bf75f`. The original archive remains intact. It selects Linux 6.18.37, so preparation reverses the three-file upstream change `27ca0a3eefbfa09834681c06400ca06aa9f258d1` in the working tree. All three reversed Git blobs were checked against the upstream pre-update version. [OpenWrt kernel update](https://github.com/openwrt/openwrt/commit/27ca0a3eefbfa09834681c06400ca06aa9f258d1)
- Linux 6.18.36 source SHA-256 `fbab86c9f471c81075b280cca30bd85d790c060063a1245859b6344b07c9c44e`. [Kernel.org source](https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.18.36.tar.xz)
- Feed commits are listed in `profile/pinned-feeds.conf`. Each archived feed contains a Git PAX identifier matching its configured commit.
- The community Alpine target retains Annapurna Labs’ NAND and Ethernet sources with their original copyright and licence notices, the MikroTik board device tree, and the recovered software BCH NAND fix. New board defaults, storage scripts and packaging are provided here as source. This is a custom board port.
