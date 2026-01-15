# دليل الملفات - JEKI SELFIE

## 📂 هيكل المشروع الكامل

```
jeki_selfie_spain/
│
├── lib/
│   ├── main.dart ⭐
│   │   └── نقطة الدخول الرئيسية للتطبيق
│   │
│   ├── models/
│   │   ├── verification_response.dart
│   │   │   └── نموذج استجابة التحقق من API
│   │   └── user_session.dart
│   │       └── بيانات جلسة المستخدم
│   │
│   ├── services/
│   │   ├── api_service.dart
│   │   │   ├── الاتصال بـ API الخادم
│   │   │   ├── إعادة المحاولة التلقائية
│   │   │   └── معالجة الأخطاء
│   │   ├── camera_service.dart
│   │   │   ├── التقاط من الكاميرا
│   │   │   ├── اختيار من المعرض
│   │   │   └── معالجة الصور
│   │   └── storage_service.dart
│   │       ├── التخزين المحلي
│   │       ├── إدارة السجل
│   │       └── استرجاع البيانات
│   │
│   ├── providers/
│   │   └── verification_provider.dart
│   │       ├── إدارة حالة التطبيق
│   │       ├── تنسيق الخدمات
│   │       └── إخطار الواجهة
│   │
│   ├── screens/
│   │   ├── welcome_screen.dart
│   │   │   └── الشاشة الرئيسية/الترحيب
│   │   ├── verification_screen.dart
│   │   │   ├── شاشة التحقق (3 خطوات)
│   │   │   ├── Stepper UI
│   │   │   └── إدارة المدخلات
│   │   └── history_screen.dart
│   │       ├── عرض السجل
│   │       ├── حذف السجل
│   │       └── تنسيق التواريخ
│   │
│   └── widgets/
│       ├── custom_text_field.dart
│       │   └── حقل إدخال مخصص
│       ├── loading_dialog.dart
│       │   └── حوار التحميل
│       └── custom_dialog.dart
│           └── حوارات مخصصة
│
├── android/
│   └── app/src/main/
│       └── AndroidManifest.xml 🔧
│           └── أذونات الكاميرا والإنترنت
│
├── ios/
│   └── Runner/
│       └── Info.plist 🔧
│           └── أذونات iOS
│
├── pubspec.yaml 🔧
│   └── المعتمديات والإعدادات
│
├── IMPLEMENTATION_GUIDE.md 📖
│   └── دليل شامل للمستخدم (450+ سطر)
│
├── TECHNICAL_DOCUMENTATION.md 📖
│   └── توثيق تقنية عميقة (700+ سطر)
│
├── API_INTEGRATION_GUIDE.md 📖
│   └── دليل تكامل API (500+ سطر)
│
└── COMPLETION_SUMMARY.md 📖
    └── ملخص التنفيذ الكامل

```

---

## 📄 شرح الملفات

### Core Files (ملفات أساسية)

#### `lib/main.dart` ⭐ - نقطة الدخول
```
الحجم: 126 سطر
الدور: 
  - تهيئة التطبيق
  - إعداد Providers
  - تعريف المسارات
  - تعريف الثيم
```

### Models (نماذج البيانات)

#### `lib/models/verification_response.dart`
```
الحجم: 24 سطر
الدور:
  - نموذج استجابة API
  - تحويل JSON
  - التسلسل
```

#### `lib/models/user_session.dart`
```
الحجم: 40 سطر
الدور:
  - بيانات المستخدم الحالية
  - دوال المقارنة والنسخ
  - التسلسل والفك تسلسل
```

### Services (الخدمات)

#### `lib/services/api_service.dart` 🔌
```
الحجم: 117 سطر
الدور:
  - الاتصال بـ API الخادم
  - إعادة المحاولة التلقائية (3 مرات)
  - معالجة الأخطاء
  - تحويل البيانات

الدوال الرئيسية:
  - fetchCem() - التحقق من معرف التطبيق
  - verifySelfie() - التحقق من الصورة
  - _retryRequest() - إعادة المحاولة
```

#### `lib/services/camera_service.dart` 📷
```
الحجم: 95 سطر
الدور:
  - التقاط الصور من الكاميرا
  - اختيار الصور من المعرض
  - معالجة وضغط الصور
  - تحويل لـ Base64

الدوال الرئيسية:
  - captureFromCamera() - التقاط من الكاميرا
  - pickFromGallery() - اختيار من المعرض
  - _compressImage() - ضغط الصور
  - isValidImageSize() - التحقق من الحجم
```

#### `lib/services/storage_service.dart` 💾
```
الحجم: 96 سطر
الدور:
  - حفظ البيانات محلياً
  - إدارة السجل
  - استرجاع البيانات
  - حذف آمن

الدوال الرئيسية:
  - saveCem() - حفظ المعرف
  - saveUserSession() - حفظ الجلسة
  - getVerificationHistory() - استرجاع السجل
  - clearAll() - حذف كل البيانات
```

### State Management (إدارة الحالة)

#### `lib/providers/verification_provider.dart` 🔄
```
الحجم: 186 سطر
الدور:
  - إدارة حالة التطبيق
  - تنسيق بين الخدمات
  - إخطار الواجهة بالتغييرات

الخصائص:
  - currentSession - جلسة المستخدم الحالية
  - lastVerificationResponse - آخر نتيجة
  - isLoading - حالة التحميل
  - errorMessage - رسالة الخطأ
  - verificationHistory - سجل التحقق

الدوال:
  - setApplicationId() - تعيين المعرف
  - captureImage() - التقاط الصورة
  - verifySelfie() - التحقق النهائي
  - reset() - إعادة تعيين الحالة
```

### Screens (الشاشات)

#### `lib/screens/welcome_screen.dart` 🏠
```
الحجم: 86 سطر
المحتوى:
  - شعار التطبيق
  - عنوان وأيقونة
  - وصف التطبيق
  - زر "ابدأ التحقق"
  - زر "سجل التحقق"

التصميم:
  - خلفية متدرجة أزرق
  - نصوص عربية
  - أزرار ملونة
```

#### `lib/screens/verification_screen.dart` ✅
```
الحجم: 285 سطر
المحتوى: 3 خطوات
  1. إدخال معرف التطبيق
  2. التقاط صورة سيلفي
  3. تأكيد والتحقق النهائي

المميزات:
  - Stepper UI
  - التحقق المباشر
  - معاينة الصور
  - رسائل الخطأ والنجاح
```

#### `lib/screens/history_screen.dart` 📋
```
الحجم: 193 سطر
المحتوى:
  - قائمة بجميع التحققات
  - معلومات مفصلة لكل واحدة
  - زر حذف السجل

المميزات:
  - بطاقات جميلة
  - ترتيب معكوس (الأحدث أولاً)
  - تنسيق تواريخ ذكي
```

### Widgets (المكونات)

#### `lib/widgets/custom_text_field.dart` 📝
```
الحجم: 68 سطر
الدور:
  - حقل إدخال مخصص
  - دعم الرموز
  - دعم رموز العين (كلمات مرور)
  - معالجة الأخطاء

المميزات:
  - حدود ملونة
  - نصوص تلميحية
  - تركيز ملموس
```

#### `lib/widgets/loading_dialog.dart` ⏳
```
الحجم: 25 سطر
الدور:
  - عرض حوار التحميل
  - دوار تقدم ملون
  - رسالة مخصصة
```

#### `lib/widgets/custom_dialog.dart` 💬
```
الحجم: 45 سطر
الدور:
  - حوارات مخصصة
  - دعم الإجراءات المتعددة
  - دعم الرموز والألوان
```

---

## 🔧 ملفات الإعداد

### `android/app/src/main/AndroidManifest.xml`
```
التعديلات:
  ✓ android.permission.CAMERA
  ✓ android.permission.READ_EXTERNAL_STORAGE
  ✓ android.permission.WRITE_EXTERNAL_STORAGE
  ✓ android.permission.INTERNET
```

### `ios/Runner/Info.plist`
```
التعديلات:
  ✓ NSCameraUsageDescription
  ✓ NSPhotoLibraryUsageDescription
  ✓ NSPhotoLibraryAddUsageDescription
```

### `pubspec.yaml`
```
المعتمديات المضافة:
  ✓ image_picker: ^1.0.0
  ✓ camera: ^0.10.5
  ✓ http: ^1.1.0
  ✓ shared_preferences: ^2.2.0
  ✓ provider: ^6.0.0
  ✓ flutter_dotenv: ^5.1.0
  ✓ uuid: ^4.0.0
  ✓ image: ^4.1.0
```

---

## 📖 ملفات التوثيق

### `IMPLEMENTATION_GUIDE.md` 📚
```
الحجم: 450+ سطر
المحتوى:
  ✓ وصف المشروع (عربي)
  ✓ الميزات الرئيسية
  ✓ البنية المعمارية
  ✓ دليل الاستخدام
  ✓ المتطلبات والأذونات
  ✓ أمثلة الكود
  ✓ الميزات المتقدمة
  ✓ معالجة الأخطاء
```

### `TECHNICAL_DOCUMENTATION.md` 🔬
```
الحجم: 700+ سطر
المحتوى:
  ✓ نظرة عامة على التطبيق
  ✓ البنية المعمارية مفصلة
  ✓ شرح الخدمات والمزودات
  ✓ شرح الشاشات
  ✓ نماذج البيانات
  ✓ دوال API
  ✓ إدارة الحالة
  ✓ مثال عملي شامل
  ✓ استكشاف الأخطاء
```

### `API_INTEGRATION_GUIDE.md` 🔌
```
الحجم: 500+ سطر
المحتوى:
  ✓ معلومات الخادم
  ✓ المصادقة والأمان
  ✓ نقاط النهاية (Endpoints)
  ✓ تسلسل الطلبات
  ✓ التخزين المحلي
  ✓ اختبار API
  ✓ معالجة الأخطاء الشائعة
  ✓ مراقبة الأداء
```

### `COMPLETION_SUMMARY.md` ✅
```
الحجم: 400+ سطر
المحتوى:
  ✓ ملخص الإنجاز
  ✓ الملفات المنشأة
  ✓ الإحصائيات
  ✓ التصميم والواجهة
  ✓ الميزات الأمنية
  ✓ الأداء
  ✓ قائمة المراجعة
  ✓ تعليمات التشغيل
```

---

## 🎯 خريطة الملفات حسب الوظيفة

### للتحقق من الهوية 🔐
```
- api_service.dart          (الاتصال بـ API)
- verification_response.dart (البيانات)
- verification_screen.dart   (الواجهة)
```

### لالتقاط الصور 📷
```
- camera_service.dart       (خدمة الكاميرا)
- verification_screen.dart   (واجهة الالتقاط)
```

### لإدارة البيانات 💾
```
- storage_service.dart      (التخزين)
- user_session.dart         (البيانات)
- history_screen.dart       (عرض السجل)
```

### لإدارة الحالة 🔄
```
- verification_provider.dart (المزود)
- main.dart                 (الإعداد)
```

### للواجهة 🎨
```
- welcome_screen.dart       (الشاشة الرئيسية)
- verification_screen.dart   (التحقق)
- history_screen.dart       (السجل)
- custom_*.dart             (المكونات)
```

---

## 📊 إحصائيات الملفات

```
ملفات Dart:
  - main.dart                       126 سطر
  - verification_response.dart       24 سطر
  - user_session.dart               40 سطر
  - api_service.dart               117 سطر
  - camera_service.dart             95 سطر
  - storage_service.dart            96 سطر
  - verification_provider.dart      186 سطر
  - welcome_screen.dart             86 سطر
  - verification_screen.dart       285 سطر
  - history_screen.dart            193 سطر
  - custom_text_field.dart          68 سطر
  - loading_dialog.dart             25 سطر
  - custom_dialog.dart              45 سطr
  ├─ إجمالي:                    ~1,500 سطر

ملفات التوثيق:
  - IMPLEMENTATION_GUIDE.md       ~450 سطر
  - TECHNICAL_DOCUMENTATION.md    ~700 سطر
  - API_INTEGRATION_GUIDE.md      ~500 سطر
  - COMPLETION_SUMMARY.md         ~400 سطر
  - FILES_GUIDE.md (هذا الملف)   ~300 سطر
  ├─ إجمالي:                    ~2,350 سطر

الإجمالي العام:                 ~3,850 سطر
```

---

## 🔗 الارتباطات والعلاقات

```
main.dart
├── welcome_screen.dart
├── verification_screen.dart
└── history_screen.dart
    └── verification_provider.dart
        ├── api_service.dart
        ├── camera_service.dart
        └── storage_service.dart
            ├── verification_response.dart
            └── user_session.dart

custom_*.dart
└── (مستخدم في جميع الشاشات)

AndroidManifest.xml & Info.plist
└── (إعدادات الأذونات)

pubspec.yaml
└── (إدارة المعتمديات)
```

---

## ✨ النقاط البارزة

### أفضل الممارسات ✓
- ✓ معمارية نظيفة (Clean Architecture)
- ✓ فصل الاهتمامات (Separation of Concerns)
- ✓ إعادة استخدام الكود (DRY)
- ✓ توثيق شامل
- ✓ معالجة أخطاء متقدمة

### الابتكارات 💡
- ✓ إعادة محاولة ذكية مع تأخير متزايد
- ✓ ضغط صور فعال تلقائي
- ✓ واجهة Stepper احترافية
- ✓ تنسيق تواريخ ذكي
- ✓ دعم RTL كامل للعربية

---

**آخر تحديث:** يناير 2024
**الإصدار:** 3.0.1
**الحالة:** ✅ جاهز للنشر
