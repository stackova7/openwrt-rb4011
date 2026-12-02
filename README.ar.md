# OpenWrt للراوتر MikroTik RB4011iGS+RM

[English](README.md) · [إصدار السورس](https://github.com/stackova7/openwrt-rb4011/releases/tag/rb4011-source-2026.12.03)

يتولى Ahmed Al-Muhammadi صيانة المشروع. [فيسبوك](https://www.facebook.com/Ahmeddev23) · [حقوق النشر © 2026 stackova](NOTICE.md)

هذا المشروع إصدار مجتمعي من OpenWrt مخصّص لطراز **MikroTik RB4011iGS+RM السلكي**. يضم تعريفات لوحة Alpine ومنافذ Ethernet، وتخطيط ذاكرة NAND وآلية تصحيح أخطائها، وملفّي إعداد لبناء نظام دائم أو نسخة تجريبية تعمل من الذاكرة. عند الإقلاع الأول تتاح واجهتا LuCI وSSH عبر **Ether1**.

| المكوّن | الإعداد |
| --- | --- |
| معرّف اللوحة | `mikrotik,rb4011igs-rm` |
| هدف OpenWrt | `alpine/mikrotik`، بمعمارية ARMv7 |
| النواة | Linux `6.18.36` |
| معرّف البناء | `rb4011-clean-20261130.1-4b370c5097d6` |
| منفذ الإدارة عند الإعداد الأول | Ether1، واسمه في النظام `lan1`، وعنوانه `10.66.77.1/24`. يحصل الكمبيوتر المتصل به على عنوان عبر DHCP. |

## العتاد ونتائج التحقق

عمل بناء سابق من OpenWrt على جهاز RB4011iGS+RM فعلي. أمّا صور هذا الإصدار فبُنيت وفُحصت على كمبيوتر البناء. تحتوي صورة UBI الدائمة على ملف واحد هو `/kernel`، وطابق ملف ELF المستقل بايتاً ببايت. وفي صورة تجربة RAM، تعرّف شجرة العتاد أقسام الفلاش الستة للقراءة فقط. ما زال إقلاع هذه الصور بعينها على اللوحة واحتفاظ النسخة الدائمة بالإعدادات بعد فصل الكهرباء بحاجة إلى اختبار. الإصدار المنشور يضم السورس، وتُحفظ الصور المبنية محلياً. [تقرير الصورة الدائمة](build-info/firmware-verification.json) · [تقرير تجربة RAM](build-info/ram-trial-verification.json)

عند الإقلاع الأول، صِل الكمبيوتر مباشرة بمنفذ Ether1، واضبطه ليحصل على عنوان عبر DHCP، ثم افتح LuCI على `10.66.77.1` وعيّن كلمة مرور `root`. تبدأ بقية المنافذ من دون تعيين. تستخدم النسخة الدائمة وحدة UBI الموجودة باسم `overlay`، وتحفظ إعداداتها في مجلد `rb4011-clean-v1`. إذا تعذّر الوصول إلى هذه الوحدة، تعمل النسخة من الذاكرة مؤقتاً. لا يدعم تخطيط أقسام RouterBOOT المخصّص التثبيت عبر خيار **Flash image** في LuCI.

## البناء من السورس

استخدم حساب مستخدم عادي على Linux مع Python 3 ومتطلبات بناء OpenWrt. عند استخدام WSL، ضع مجلد البناء داخل نظام ملفات Linux. اختر **مساراً جديداً لمجلد البناء لا يحتوي على مسافات**. [متطلبات بناء OpenWrt](https://openwrt.org/docs/guide-developer/toolchain/install-buildsystem)

```sh
git clone --branch rb4011-source-2026.12.03 https://github.com/stackova7/openwrt-rb4011.git
cd openwrt-rb4011
repo="$(pwd -P)"
work="$HOME/rb4011-clean-build"

python3 "$repo/restore_upstream.py"
(cd "$repo/source" && sha256sum -c SHA256SUMS)
sh "$repo/source/prepare.sh" "$work" persistent
```

يفكّ سكربت الاستعادة ضغط أرشيف OpenWrt المثبّت في Git، ويجلب سورس Linux 6.18.36 من kernel.org عند غياب نسخة محلية مطابقة للبصمة. للبناء دون إنترنت، ضع أرشيفَي الإصدار الاختياريين في `release-assets/` قبل تنفيذ أوامر الاستعادة أعلاه. يوفّر ملف ZIP سورس النواة، ويوفّر ملف TAR تنزيلات أدوات الترجمة والحزم. بعد تثبيت متطلبات البناء، تابع من جلسة الطرفية نفسها. [تنزيلات الإصدار وبصماتها](RELEASE.ar.md)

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

ينتج البناء الدائم الملفين `rb4011-clean-initramfs.elf` و`rb4011-clean-kernel.ubi` داخل `$work/images/`. لبناء نسخة تجربة RAM، أعد خطوة التحضير في مسار جديد مختلف واختر `trial`، ثم شغّل `make`. ملف ELF الذي يستخدمه RouterBOOT للإقلاع الشبكي هو `openwrt-alpine-mikrotik-mikrotik_rb4011igs_rm-initramfs-kernel.bin` في مجلد الهدف لذلك البناء.

## أصول السورس والتراخيص

ثُبّتت قاعدة OpenWrt عند المراجعة `4b370c5097d62e7adb8bb94acdbc9b682f3bf75f`. يعكس سكربت التحضير تحديث إصدار النواة في شجرة العمل لاختيار Linux 6.18.36. وثُبّتت مراجعات مستودعات الحزم الخمسة أيضاً. تحتفظ تعريفات اللوحة ومكوّنات المشاريع الأصلية بإشعارات حقوق النشر وتراخيصها. [سورس اللوحة](source/profile/target) · [مراجعات مستودعات الحزم](source/profile/pinned-feeds.conf) · [ملاحظات البناء الأصلي ومصادره](source/README.md) · [ترخيص ملف إعداد اللوحة](source/profile/LICENSE-GPL-2.0.txt)
