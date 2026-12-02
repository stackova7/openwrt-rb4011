# إصدار سورس OpenWrt للـ RB4011 مع Linux 6.18.36

[English](RELEASE.md) · [دليل البناء](README.ar.md) · [صفحة الإصدار في GitHub](https://github.com/stackova7/openwrt-rb4011/releases/tag/rb4011-source-2026.12.03)

يتولى Ahmed Al-Muhammadi صيانة المشروع. [حقوق النشر © 2026 stackova](NOTICE.md)

تحدّد العلامة `rb4011-source-2026.12.03` نسخة السورس المخصّصة للراوتر **MikroTik RB4011iGS+RM السلكي**. معرّف البناء هو `rb4011-clean-20261130.1-4b370c5097d6`. يمكنك البناء من نسخة Git أو استخدام حزمة السورس الكاملة أدناه.

| التنزيل | المحتوى |
| --- | --- |
| [RB4011-OpenWrt-clean-source.zip](https://github.com/stackova7/openwrt-rb4011/releases/download/rb4011-source-2026.12.03/RB4011-OpenWrt-clean-source.zip) | السورس الكامل لملف إعداد البناء وتعريفات اللوحة وقاعدة OpenWrt ونواة Linux بإصداريهما المحدّدين، وأرشيفات مستودعات الحزم الخمسة. يتضمن تعليمات البناء الأصلية وقائمة `SHA256SUMS` لبصمات الملفات الـ208. |
| [rb4011-clean-download-sources.tar](https://github.com/stackova7/openwrt-rb4011/releases/download/rb4011-source-2026.12.03/rb4011-clean-download-sources.tar) | تنزيلة اختيارية تضم 110 أرشيفات لسورس أدوات الترجمة والحزم المستخدمة في البناء. تشمل قائمة `DL-SHA256SUMS` الداخلية كل الأرشيفات. |
| [SOURCE-SHA256SUMS](https://github.com/stackova7/openwrt-rb4011/releases/download/rb4011-source-2026.12.03/SOURCE-SHA256SUMS) | بصمتا SHA-256 للتنزيلين، ويمكن الرجوع إليهما أيضاً في [build-info/SOURCE-SHA256SUMS](build-info/SOURCE-SHA256SUMS). |

نزِّل الملفات الثلاثة في مجلد واحد، وتحقّق من البصمتين قبل فك ضغط أيّ من الأرشيفين.

```sh
sha256sum -c SOURCE-SHA256SUMS
```

إذا استنسخت المستودع باستخدام Git، فضع الأرشيفين الاختياريين في `release-assets/` واتبع [دليل البناء](README.ar.md). وللبناء مباشرة من حزمة ZIP الكاملة، فكّها على Linux واتبع ملف `README.md` الموجود فيها. يحتفظ هذا الملف بملاحظات البناء الأصلية ومراجعات السورس المستخدمة.

يتضمن الإصدار العام السورس وسجلات التحقّق. يُحتفَظ محلياً بملف ELF للبناء الدائم، وصورة UBI التي تحتويه، وملف ELF لتجربة RAM ذات الفلاش المقروء فقط. اجتازت الصور الثلاث فحص الملفات. سبق تشغيل بناء آخر من OpenWrt على هذا الطراز. أمّا إقلاع الصور المحدّدة في هذه التقارير على الجهاز واحتفاظ النسخة الدائمة بالإعدادات بعد فصل الكهرباء فلم يُتحقّق منهما بعد. [قائمة الحزم](build-info/firmware.manifest) · [تقرير الصورة الدائمة](build-info/firmware-verification.json) · [تقرير تجربة RAM](build-info/ram-trial-verification.json)
