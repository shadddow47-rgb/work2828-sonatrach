# 📱 بناء ملف APK — 3 طرق

هذا الدليل يشرح 3 طرق مختلفة لبناء ملف APK قابل للتثبيت على Android.

**التطبيق:** Work 28/28 Pro — Sonatrach
**التطوير:** SOUDANI.AK...INST

---

## 🌟 الطريقة 1 (الأسهل): GitHub Actions — سحابي مجاني

**الوقت:** 10 دقائق فقط | **متطلبات:** حساب GitHub فقط | **لا حاجة لتثبيت شيء على جهازك**

راجع الملف: **[`.github/workflows/README.md`](.github/workflows/README.md)** للتفاصيل الكاملة.

### الخطوات باختصار:
1. أنشئ حساب على https://github.com
2. أنشئ repository جديد باسم `work2828-sonatrach`
3. ارفع كل ملفات المشروع (اسحب-وأفلت)
4. اذهب لتبويب **Actions** وانتظر انتهاء البناء (10 دقائق)
5. حمّل ملف `app-release.apk` من قسم **Artifacts**

---

## 🖥️ الطريقة 2: بناء محلي على جهازك

**الوقت:** 5 دقائق (بعد تثبيت Flutter مرة واحدة) | **متطلبات:** Flutter SDK + Android SDK

### تثبيت Flutter (لمرة واحدة):
- **Windows:** https://docs.flutter.dev/get-started/install/windows
- **Mac:** `brew install --cask flutter`
- **Linux:** `sudo snap install flutter --classic`

### بناء APK:
```bash
# فك ضغط المشروع
unzip work2828_sonatrach_with_pdf.zip
cd work2828

# اقبل تراخيص Android
flutter doctor --android-licenses

# ثبّت الحزم
flutter pub get

# ابنِ الـ APK
flutter build apk --release

# الملف الناتج:
# build/app/outputs/flutter-apk/app-release.apk
```

---

## ☁️ الطريقة 3: Codemagic — سحابي مع 500 دقيقة مجانية/شهر

**الوقت:** 15 دقيقة | **متطلبات:** حساب GitHub + Codemagic (مجاني)

### الخطوات:
1. ارفع المشروع لـ GitHub (كما في الطريقة 1)
2. سجّل مجاناً على https://codemagic.io
3. اضغط **Add application** → اختر repository المشروع
4. اختر **Flutter App** → **Android**
5. اضغط **Start new build**
6. حمّل ملف APK من صفحة النتيجة

---

## 📱 تثبيت APK على الهاتف

بغض النظر عن الطريقة المستخدمة:

1. انقل ملف `app-release.apk` إلى هاتف Android عبر:
   - USB
   - Google Drive
   - Bluetooth
   - Email لنفسك

2. على الهاتف، افتح مدير الملفات وابحث عن `app-release.apk`

3. **إذا ظهرت رسالة "تثبيت من مصادر مجهولة"**:
   - الإعدادات → الأمان → السماح بالتثبيت من مصادر مجهولة
   - أو (في الأندرويد الحديث): Files app → السماح بتثبيت التطبيقات من هذا المصدر

4. اضغط **تثبيت**

5. افتح تطبيق **Work 28/28** من درج التطبيقات 🎉

---

## ✅ التحقق بعد التثبيت

عند فتح التطبيق يجب أن ترى:
- ✅ شعار **SONATRACH** في الأعلى (برتقالي)
- ✅ الحالة الحالية 🟢 عمل / 🔴 عطلة + عدد الأيام
- ✅ زر **تصدير PDF** برتقالي (أسفل يمين الشاشة)
- ✅ التذييل **Développé par SOUDANI.AK...INST** في كل شاشة
- ✅ 4 تبويبات: الرئيسية / التقويم / المناسبات / الإعدادات

---

**© 2026 SONATRACH · Développé par SOUDANI.AK...INST**
