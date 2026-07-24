# Work 28/28 Pro — Sonatrach

تطبيق أندرويد بلغة **Flutter** لحساب أيام العمل والعطل وفق نظام **28/28** (قابل للتغيير: 14/14, 20/20, 30/15, أي نظام مخصص) مع تصدير رزنامة كاملة إلى **PDF**.

## ✨ المميزات الكاملة / Fonctionnalités

- 📱 **لوحة تحكم (Dashboard)**: 🟢 أنت في العمل / 🔴 أنت في العطلة + Days left + Start/End period
- 📅 **تقويم احترافي** بألوان 🟩 عمل · 🟥 عطلة · 🟨 مناسبة (مثل Google Calendar)
- ⚙️ **إعدادات مرنة**: تاريخ بداية الدورة + أيام عمل/عطلة + Presets (28/28, 14/14, 20/20, 30/15, 21/21, 7/7)
- 🔔 **إشعارات ذكية** قبل 3 أيام و يوم واحد من التغيير
- 🇩🇿 **مناسبات وطنية** + مناسبات شخصية (SQLite)
- 🌐 **دعم العربية والفرنسية** + RTL + الوضع الليلي
- 📄 **تصدير PDF احترافي** — 13 صفحة (Dashboard + 12 شهر)
- 🔖 **التذييل** في كل الشاشات وكل صفحات الـ PDF:
  > **Développé par SOUDANI.AK...INST**

## 🎨 الهوية البصرية (Sonatrach)

| اللون | الكود | الاستخدام |
|---|---|---|
| 🟧 برتقالي أساسي | `#F57C00` | عناصر رئيسية |
| 🟧 برتقالي غامق | `#E65100` | AppBar، التذييل |
| 🟨 برتقالي فاتح | `#FFB74D` | الإحصائيات |
| 🤍 أبيض | `#FFFFFF` | خلفيات، نصوص على البرتقالي |

## 📦 بيانات افتراضية

- **بداية الدورة:** 16 جويلية 2026
- **النظام:** 28 عطلة → 28 عمل
- **تطوير:** SOUDANI.AK...INST

## 🚀 البناء

```bash
flutter pub get
flutter build apk --release
```

📦 الناتج: `build/app/outputs/flutter-apk/app-release.apk`

## 🗂 بنية المشروع

```
lib/
├── main.dart
├── theme/app_theme.dart              # لوحة الألوان Sonatrach
├── models/
│   ├── shift_cycle.dart              # محرّك 28/28
│   └── event.dart                    # المناسبات الجزائرية
├── services/
│   ├── settings_service.dart         # SharedPreferences
│   ├── database_service.dart         # SQLite (المناسبات)
│   ├── notification_service.dart     # Local Notifications
│   └── pdf_service.dart              # 🎉 توليد PDF + مشاركة
├── widgets/
│   └── developer_footer.dart         # شريط التذييل
└── screens/
    ├── home_screen.dart              # BottomNavigationBar
    ├── dashboard_screen.dart         # الحالة الرئيسية + زر PDF
    ├── calendar_screen.dart          # التقويم الملون
    ├── events_screen.dart            # المناسبات
    └── settings_screen.dart          # الإعدادات + بطاقة PDF
```

## 📄 ملف PDF المُولَّد
- الصفحة 1: Dashboard (رزنامة العمل السنوية)
- الصفحات 2-13: شهر كامل لكل صفحة (من جويلية 2026 إلى جوان 2027)
- تذييل برتقالي في **كل** صفحة يحتوي على `SOUDANI.AK...INST`

## 📜 الترخيص
تطبيق خاص لـ **SONATRACH** — تطوير **SOUDANI.AK...INST**
