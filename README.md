# OpenWrt for MikroTik RB4011iGS+RM

نسخة مستقلة من مشروع OpenWrt للراوتر السلكي **MikroTik RB4011iGS+RM**. تضم تعريفات اللوحة ومنافذ الشبكة وNAND، وإعدادات LuCI وSSH، ووصفة بناء صورتَي التشغيل الدائم والتجربة في الذاكرة. هذه نقطة أساس يمكن الرجوع إليها قبل تخصيص أي تطبيق.

| الخاصية | القيمة |
| --- | --- |
| اللوحة | `mikrotik,rb4011igs-rm` |
| هدف OpenWrt | `alpine/mikrotik`، معالج ARMv7 |
| النواة | Linux `6.18.36` |
| إصدار البناء | `rb4011-clean-20261130.1-4b370c5097d6` |
| إدارة البناء النظيف | صِل الكمبيوتر بمنفذ **Ether1** (`lan1`). يحصل الكمبيوتر على عنوان عبر DHCP وتتوفر LuCI على `10.66.77.1`. عيّن كلمة مرور `root` من الاتصال المباشر عند الإعداد الأول. |

هذا إصدار مجتمعي مخصّص لهذا الطراز. فُحصت صور هذا الإصدار على كمبيوتر البناء. تطابقت النواة داخل صورة UBI مع ملف ELF، وأظهر فحص صورة تجربة RAM أن أقسام الفلاش الستة للقراءة فقط. اختبار الإقلاع على الراوتر والحفظ بعد فصل الكهرباء ما زال مطلوباً **لهذه الصور بعينها**. يستخدم إصدار NAND تخطيط RouterBOOT خاصاً، ولا يدعم التثبيت أو الترقية من زر **Flash image** في LuCI.

## محتويات المشروع

| المسار | المحتوى |
| --- | --- |
| [source/profile/target](source/profile/target) | شجرة تعريفات اللوحة، درايفرات Alpine وملفات DTS وتصحيحات النواة. |
| [source/profile](source/profile) | إعدادات البناء والشبكة والتخزين، تثبيت إصدارات الحزم وسكربت إخراج صورة UBI. |
| [source/upstream](source/upstream) و[vendor](vendor) | أرشيفات السورس لخمسة مستودعات حزم بإصدارات محددة، وتعديل إصدار النواة، وأرشيف قاعدة OpenWrt المضغوط. |
| [source/SHA256SUMS](source/SHA256SUMS) | بصمات الملفات الأصلية لحزمة السورس، بما فيها النواة. |
| [build-info](build-info) | قائمة حزم البناء ونتائج فحص الصور وبصمات ملفات الإصدار. |
| `release-assets/` | مجلد محلي للنسخة الاحتياطية الكاملة ومرفقات GitHub Release. قائمة الملفات في [دليل الإصدار](RELEASE.md). |

## تحضير السورس وبناؤه

استخدم Linux بحساب مستخدم عادي مع Python 3 ومتطلبات بناء OpenWrt. على WSL، اختر مجلد بناء **داخل نظام ملفات Linux** بمسار خالٍ من المسافات. مجلد المستودع نفسه يمكن أن يحتوي مسافات. [متطلبات بناء OpenWrt](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem)

نفّذ من جذر المستودع. يستعيد الأمر الأول أرشيف OpenWrt من النسخة المضغوطة الموجودة في Git. يستخدم أرشيف النواة المحلي إن توفر، أو يستخرجه من حزمة السورس الموجودة في `release-assets/`، أو ينزّله من kernel.org. تُفحص البصمة قبل الاستخدام.

```sh
repo="$(pwd -P)"
python3 "$repo/restore_upstream.py"
(cd "$repo/source" && sha256sum -c SHA256SUMS)
work="$HOME/rb4011-clean-build"
sh "$repo/source/prepare.sh" "$work" persistent
```

يجب أن يكون `$work` مساراً جديداً. إذا احتفظت بحزمة تنزيلات هذا الإصدار وتريد استعمال النسخ المحفوظة للحزم وأدوات الترجمة، نفّذ الخطوة الاختيارية التالية قبل `make`. ثم تحقّق من كل ملف داخلها.

```sh
(cd "$work/openwrt" && tar -xf "$repo/release-assets/rb4011-clean-download-sources.tar" && sha256sum -c DL-SHA256SUMS)
```

أكمل البناء وتحقق من قائمة حزم الصورة.

```sh
make -C "$work/openwrt" -j4
manifest="$work/openwrt/bin/targets/alpine/mikrotik/openwrt-alpine-mikrotik-mikrotik_rb4011igs_rm.manifest"
sh "$repo/source/verify-profile.sh" "$work/openwrt" "$manifest"
mkdir -p "$work/images"
sh "$repo/source/profile/wrap-kernel.sh" "$work/openwrt" "$work/images"
```

لصورة التجربة، اختر مسار بناء جديداً واستخدم `trial` في `prepare.sh`، ثم نفّذ `make`. ملف الإقلاع للتجربة هو `bin/targets/alpine/mikrotik/openwrt-alpine-mikrotik-mikrotik_rb4011igs_rm-initramfs-kernel.bin` داخل شجرة OpenWrt الناتجة. يتضمن الملف ELF الذي يستعمله RouterBOOT للإقلاع من الشبكة. احتفظ باسم يميّزه عن ملف التشغيل الدائم. [تفاصيل التخزين والبناء الأصلي](source/README.md)

## أصول الكود والتراخيص

قاعدة OpenWrt عند المراجعة `4b370c5097d62e7adb8bb94acdbc9b682f3bf75f`. يعيد سكربت التحضير تغيير إصدار النواة في شجرة البناء إلى 6.18.36 ويطبق تعريفات Alpine. تحدد قائمة المستودعات مراجعة كل feed. تحتفظ مكوّنات OpenWrt والنواة وتعريفات Annapurna Labs وملفات اللوحة بإشعارات النسب وشروط الترخيص الواردة في ملفاتها. [قاعدة OpenWrt](https://github.com/openwrt/openwrt/tree/4b370c5097d62e7adb8bb94acdbc9b682f3bf75f) · [مراجعات الحزم](source/profile/pinned-feeds.conf) · [نص الترخيص المرفق بالملف التعريفي](source/profile/LICENSE-GPL-2.0.txt)
