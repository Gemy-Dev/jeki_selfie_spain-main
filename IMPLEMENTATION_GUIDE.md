# تطبيق JEKI SELFIE - التحقق من الحياة (Liveness Verification)

## وصف المشروع 📱

**JEKI SELFIE** هو تطبيق Flutter متقدم للتحقق من هوية المستخدمين من خلال:
- ✅ التقاط صور سيلفي آمنة
- ✅ التحقق من الحياة (Liveness Verification)
- ✅ إدارة جلسات المستخدم
- ✅ سجل التحقق الكامل
- ✅ إعادة المحاولة التلقائية عند فشل الاتصال

---

## الميزات الرئيسية 🌟

### 1. **الشاشة الرئيسية (Welcome Screen)**
- واجهة ترحيبية أنيقة مع شعار التطبيق
- خيارات للبدء بالتحقق أو مراجعة السجل
- تصميم متجاوب مع لغة عربية

### 2. **شاشة التحقق (Verification Screen)**
#### الخطوة 1: إدخال معرف التطبيق
- إدخال معرف التطبيق (Application ID)
- التحقق الفوري من بيانات المستخدم
- عرض معلومات المستخدم (الاسم، SRN)

#### الخطوة 2: التقاط صورة السيلفي
- الوصول إلى كاميرا الجهاز
- التقاط صورة مباشرة أو اختيار من المعرض
- معالجة وضغط الصور تلقائياً
- عرض معاينة للصورة المختارة

#### الخطوة 3: تأكيد التحقق
- عرض ملخص البيانات
- التحقق النهائي من الصورة
- رسالة نجاح أو خطأ

### 3. **سجل التحقق (History Screen)**
- عرض جميع عمليات التحقق السابقة
- معلومات مفصلة عن كل عملية (التاريخ، الاسم، SRN)
- إمكانية حذف السجل
- تنسيق التواريخ بشكل سهل الفهم

---

## البنية المعمارية 🏗️

```
lib/
├── main.dart                 # نقطة الدخول الرئيسية
├── models/
│   ├── verification_response.dart  # نموذج استجابة التحقق
│   └── user_session.dart           # نموذج جلسة المستخدم
├── services/
│   ├── api_service.dart            # خدمة الاتصال بـ API
│   ├── camera_service.dart         # خدمة الكاميرا والصور
│   └── storage_service.dart        # خدمة التخزين المحلي
├── providers/
│   └── verification_provider.dart   # مزود حالة التطبيق
├── screens/
│   ├── welcome_screen.dart         # الشاشة الرئيسية
│   ├── verification_screen.dart    # شاشة التحقق
│   └── history_screen.dart         # شاشة السجل
└── widgets/
    ├── custom_text_field.dart      # عنصر حقل الإدخال
    ├── loading_dialog.dart         # حوار التحميل
    └── custom_dialog.dart          # حوار مخصص
```

---

## المكتبات المستخدمة 📚

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  image_picker: ^1.0.0          # التقاط وانتقاء الصور
  camera: ^0.10.5               # الوصول إلى الكاميرا
  http: ^1.1.0                  # طلبات HTTP
  shared_preferences: ^2.2.0    # التخزين المحلي
  provider: ^6.0.0              # إدارة الحالة
  flutter_dotenv: ^5.1.0        # متغيرات البيئة
  uuid: ^4.0.0                  # إنشاء معرفات فريدة
  image: ^4.1.0                 # معالجة الصور
```

---

## دليل الاستخدام 🚀

### التثبيت والإعداد

1. **استنساخ المشروع:**
```bash
cd /Users/gamalabdelnasser/Projects/jeki_selfie_spain
```

2. **تثبيت المعتمديات:**
```bash
flutter pub get
```

3. **تشغيل التطبيق:**
```bash
flutter run
```

### خطوات الاستخدام

1. **الشاشة الرئيسية:**
   - انقر على "ابدأ التحقق" للبدء
   - أو اختر "سجل التحقق" لمراجعة السجل

2. **شاشة التحقق:**
   - أدخل معرف التطبيق الخاص بك
   - انقر "التالي"
   - التقط صورة سيلفي واضحة
   - انقر "التالي"
   - راجع البيانات وانقر "انهاء"

3. **السجل:**
   - اعرض جميع عمليات التحقق
   - احذف السجل بالضغط على أيقونة السلة

---

## المتطلبات والأذونات 🔐

### متطلبات Android
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.INTERNET" />
```

### متطلبات iOS
```xml
<key>NSCameraUsageDescription</key>
<string>هذا التطبيق يحتاج الوصول للكاميرا</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>هذا التطبيق يحتاج الوصول لمكتبة الصور</string>
```

---

## أمثلة الكود 💻

### استخدام API Service
```dart
final apiService = ApiService();
final response = await apiService.fetchCem('APP_ID_123');

if (response.isVerified) {
  print('المستخدم: ${response.name}');
  print('SRN: ${response.srn}');
}
```

### استخدام Camera Service
```dart
final cameraService = CameraService();

// التقاط من الكاميرا
final imageData = await cameraService.captureFromCamera();

// أو اختيار من المعرض
final imageData = await cameraService.pickFromGallery();

// معالجة الصورة
final base64 = imageData['base64'];
```

### استخدام Storage Service
```dart
final storageService = StorageService();

// حفظ جلسة
await storageService.saveUserSession(session);

// استرجاع جلسة
final session = await storageService.getUserSession();

// حذف جميع البيانات
await storageService.clearAll();
```

### استخدام Verification Provider
```dart
final provider = context.read<VerificationProvider>();

// إدخال معرف التطبيق
await provider.setApplicationId('APP_ID_123');

// التقاط صورة
await provider.captureImage();

// التحقق من الصورة
final success = await provider.verifySelfie();
```

---

## الميزات المتقدمة 🔧

### إعادة المحاولة التلقائية
```dart
// محاولة 3 مرات مع تأخير متزايد
return _retryRequest(
  () => fetchCem(applicationId),
  maxRetries: 3,
  delayMs: 1000,
);
```

### معالجة الصور
- ضغط تلقائي للصور الكبيرة
- تغيير حجم إلى 1920x1920 كحد أقصى
- جودة JPEG 85%
- التحقق من حجم الملف (أقصى 5MB)

### التخزين المحلي
- حفظ جلسة المستخدم الحالية
- سجل التحقق الكامل
- تخزين آمن مع SharedPreferences

---

## معالجة الأخطاء 🛡️

التطبيق يتعامل مع جميع أنواع الأخطاء:
- فشل الاتصال بالإنترنت
- مهلة الطلب (Timeout)
- أخطاء API
- أخطاء الكاميرا
- مشاكل التخزين

---

## المساهمة والتطوير 🤝

للمساهمة في تطوير التطبيق:

1. انسخ المشروع
2. أنشئ فرع جديد (`git checkout -b feature/AmazingFeature`)
3. قم بالتغييرات وأضفها (`git add .`)
4. أنشئ التزام (`git commit -m 'Add some AmazingFeature'`)
5. ادفع إلى الفرع (`git push origin feature/AmazingFeature`)

---

## الترخيص 📜

هذا المشروع مرخص تحت رخصة JEKI.

---

## الدعم والمساعدة 💬

للحصول على الدعم:
- البريد الإلكتروني: JEKI SAMI
- الهاتف: +34 (Spain Support)

---

## ملاحظات مهمة ⚠️

1. **الأذونات:** تأكد من منح جميع الأذونات المطلوبة
2. **الاتصال:** يتطلب التطبيق اتصال إنترنت فعال
3. **الكاميرا:** تأكد من أن الكاميرا تعمل بشكل صحيح
4. **التخزين:** يحتاج التطبيق إلى مساحة تخزين كافية

---

**تم تطويره بـ ❤️ باستخدام Flutter وDart**

إصدار 3.0.1
