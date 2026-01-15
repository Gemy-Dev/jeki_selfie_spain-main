# JEKI SELFIE - التوثيق التقني الكامل

## 📋 جدول المحتويات
1. نظرة عامة على التطبيق
2. البنية المعمارية
3. الخدمات والمزودات
4. الشاشات وواجهات المستخدم
5. نماذج البيانات
6. دوال API
7. إدارة الحالة
8. مثال عملي شامل

---

## 1. نظرة عامة على التطبيق 🎯

### الغرض:
تطبيق Flutter يوفر منصة آمنة وموثوقة للتحقق من هوية المستخدمين من خلال:
- **التحقق من الحياة (Liveness Verification)** - التأكد من أن الشخص حي وليس صورة/قناع
- **التقاط الصور الآمنة** - التقاط صور سيلفي عالية الجودة
- **إدارة الجلسات** - تتبع معلومات المستخدم والتحقق
- **سجل التحقق** - الاحتفاظ بسجل كامل لجميع محاولات التحقق

### المتطلبات الرئيسية:
- ✅ دعم الكاميرا والصور
- ✅ الاتصال الآمن بـ API
- ✅ معالجة الأخطاء والإعادة التلقائية
- ✅ التخزين المحلي الآمن
- ✅ واجهة مستخدم عربية سهلة الاستخدام

---

## 2. البنية المعمارية 🏗️

```
┌─────────────────────────────────────────────────────┐
│         Presentation Layer (UI)                     │
│  ┌────────────────────────────────────────────┐   │
│  │ Screens (Welcome, Verification, History)  │   │
│  │ Widgets (TextField, Dialog, Loading)      │   │
│  └────────────────────────────────────────────┘   │
└────────────────┬────────────────────────────────────┘
                 │
┌────────────────┴────────────────────────────────────┐
│         State Management Layer                      │
│  ┌────────────────────────────────────────────┐   │
│  │ VerificationProvider (Provider Package)   │   │
│  │ - Current Session                         │   │
│  │ - Verification State                      │   │
│  │ - History Management                      │   │
│  └────────────────────────────────────────────┘   │
└────────────────┬────────────────────────────────────┘
                 │
┌────────────────┴────────────────────────────────────┐
│         Business Logic Layer                        │
│  ┌────────────────────────────────────────────┐   │
│  │ API Service       - Server Communication  │   │
│  │ Camera Service    - Image Capture         │   │
│  │ Storage Service   - Local Data Storage    │   │
│  └────────────────────────────────────────────┘   │
└────────────────┬────────────────────────────────────┘
                 │
┌────────────────┴────────────────────────────────────┐
│         Data Layer                                  │
│  ┌────────────────────────────────────────────┐   │
│  │ Models                                    │   │
│  │ - VerificationResponse                    │   │
│  │ - UserSession                             │   │
│  │ - SharedPreferences Storage               │   │
│  └────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────┘
```

### أنماط التصميم المستخدمة:
- **Provider Pattern**: لإدارة الحالة
- **Singleton Pattern**: للخدمات
- **Repository Pattern**: للوصول إلى البيانات
- **Builder Pattern**: لبناء الواجهات

---

## 3. الخدمات والمزودات 🔧

### 3.1 ApiService - خدمة الاتصال بـ API

```dart
class ApiService {
  // الثابت
  static const String baseUrl = 'https://jeki-server-...';
  static const int maxRetries = 3;
  static const int retryDelayMs = 1000;

  // الدوال الرئيسية
  Future<VerificationResponse> fetchCem(String applicationId)
  Future<VerificationResponse> verifySelfie(...)
  Future<T> _retryRequest<T>(...)
}
```

**الميزات:**
- إعادة محاولة تلقاية عند الفشل (3 مرات)
- تأخير متزايد بين المحاولات
- معالجة شاملة للأخطاء
- مهلة زمنية (Timeout) 30 ثانية للطلبات العادية و 60 ثانية للصور

**الطلبات:**

#### 1. fetchCem (GET معلومات المستخدم)
```
POST /verify-cem
Body: {
  "applicationId": "APP_ID_123"
}

Response:
{
  "srn": "123456789",
  "name": "أحمد محمد",
  "duplicate": false,
  "error": null
}
```

#### 2. verifySelfie (التحقق من الصورة)
```
POST /verify-selfie
Body: {
  "applicationId": "APP_ID_123",
  "image": "base64_encoded_image",
  "imageName": "selfie.jpg"
}

Response:
{
  "srn": "123456789",
  "name": "أحمد محمد",
  "duplicate": false,
  "verified": true
}
```

### 3.2 CameraService - خدمة الكاميرا

```dart
class CameraService {
  final ImagePicker _imagePicker = ImagePicker();

  // الدوال الرئيسية
  Future<Map<String, String>?> captureFromCamera()
  Future<Map<String, String>?> pickFromGallery()
  Future<List<int>> _compressImage(List<int> imageBytes)
  bool isValidImageSize(List<int> imageBytes)
  String getImageMimeType(String fileName)
}
```

**الميزات:**
- التقاط صور من الكاميرا
- اختيار صور من المعرض
- معالجة وضغط الصور تلقائياً
- تحويل إلى Base64 للإرسال
- التحقق من حجم الملف (أقصى 5MB)

**نموذج الإخراج:**
```dart
{
  'path': '/path/to/image.jpg',
  'base64': 'iVBORw0KGgoAAAANS...',
  'fileName': 'image.jpg'
}
```

### 3.3 StorageService - خدمة التخزين المحلي

```dart
class StorageService {
  // الثابت
  static const String _cemKey = 'current_cem';
  static const String _userSessionKey = 'user_session';
  static const String _verificationHistoryKey = 'verification_history';

  // الدوال الرئيسية
  Future<void> saveCem(String cem)
  Future<String?> getCem()
  Future<void> clearCem()
  Future<void> saveUserSession(UserSession session)
  Future<UserSession?> getUserSession()
  Future<void> clearUserSession()
  Future<void> addVerificationToHistory(Map<String, dynamic> verification)
  Future<List<Map<String, dynamic>>> getVerificationHistory()
  Future<void> clearVerificationHistory()
  Future<void> clearAll()
}
```

**الميزات:**
- حفظ واسترجاع معرف الـ CEM الحالي
- إدارة جلسات المستخدم
- سجل التحقق الكامل مع الطوابع الزمنية
- مسح آمن للبيانات

**نموذج البيانات المخزنة:**
```json
{
  "current_cem": "APP_ID_123",
  "user_session": {
    "applicationId": "APP_ID_123",
    "cem": "APP_ID_123",
    "srn": "123456789",
    "name": "أحمد محمد",
    "isVerified": true,
    "createdAt": "2024-01-04T10:30:00.000Z"
  },
  "verification_history": [
    {
      "applicationId": "APP_ID_123",
      "srn": "123456789",
      "name": "أحمد محمد",
      "verified": true,
      "timestamp": "2024-01-04T10:30:00.000Z"
    }
  ]
}
```

### 3.4 VerificationProvider - مزود الحالة

```dart
class VerificationProvider extends ChangeNotifier {
  // الخصائص الخاصة
  UserSession? _currentSession;
  VerificationResponse? _lastVerificationResponse;
  bool _isLoading = false;
  String? _errorMessage;
  String? _capturedImagePath;
  String? _capturedImageBase64;
  List<Map<String, dynamic>> _verificationHistory = [];

  // الدوال الرئيسية
  Future<void> init()
  Future<void> setApplicationId(String applicationId)
  Future<void> captureImage()
  Future<void> pickImageFromGallery()
  Future<bool> verifySelfie()
  void clearImage()
  Future<void> reset()
  Future<void> clearHistory()
}
```

**التدفق الرئيسي:**
1. `init()` - تحميل البيانات المحفوظة
2. `setApplicationId()` - التحقق من معرف التطبيق
3. `captureImage()` أو `pickImageFromGallery()` - التقاط الصورة
4. `verifySelfie()` - التحقق النهائي
5. `reset()` - مسح جميع البيانات

---

## 4. الشاشات وواجهات المستخدم 📱

### 4.1 Welcome Screen - الشاشة الرئيسية

```dart
class WelcomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // عناصر الواجهة:
    // 1. الشعار والعنوان
    // 2. وصف التطبيق
    // 3. زر "ابدأ التحقق"
    // 4. زر "سجل التحقق"
  }
}
```

**التصميم:**
- خلفية متدرجة بألوان أزرق داكن
- شعار في صندوق أبيض مستدير
- نصوص باللغة العربية
- أزرار ملونة مع رموز

### 4.2 Verification Screen - شاشة التحقق

```dart
class VerificationScreen extends StatefulWidget {
  // Stepper بـ 3 خطوات:
  // 1. Step 0: إدخال معرف التطبيق
  // 2. Step 1: التقاط صورة السيلفي
  // 3. Step 2: تأكيد والتحقق النهائي
}
```

**الخطوة 1: معرف التطبيق**
- حقل إدخال نص
- عرض حالة التحقق (نجح/فشل)
- عرض معلومات المستخدم

**الخطوة 2: صورة السيلفي**
- زر التقاط من الكاميرا
- زر الاختيار من المعرض
- معاينة الصورة المختارة
- إمكانية إعادة الالتقاط

**الخطوة 3: التأكيد**
- ملخص المعلومات
- معاينة الصورة النهائية
- زر الإنهاء

### 4.3 History Screen - شاشة السجل

```dart
class HistoryScreen extends StatelessWidget {
  // قائمة بجميع عمليات التحقق
  // مع معلومات:
  // - الاسم
  // - المعرف
  // - التاريخ والوقت
  // - SRN
}
```

**الميزات:**
- بطاقات جميلة لكل عملية تحقق
- ترتيب من الأحدث للأقدم
- حذف السجل الكامل
- تنسيق التواريخ الذكي (اليوم، أمس، تاريخ محدد)

---

## 5. نماذج البيانات 📊

### 5.1 UserSession - جلسة المستخدم

```dart
class UserSession {
  final String applicationId;      // معرف التطبيق
  final String? cem;               // معرف الـ CEM
  final String? srn;               // رقم السجل الوطني
  final String? name;              // اسم المستخدم
  final DateTime createdAt;        // وقت إنشاء الجلسة
  bool isVerified;                 // حالة التحقق

  // دالة للمقارنة والنسخ
  UserSession copyWith({...})
}
```

### 5.2 VerificationResponse - استجابة التحقق

```dart
class VerificationResponse {
  final String? srn;               // رقم السجل الوطني
  final String? name;              // اسم المستخدم
  final bool isVerified;           // نجاح التحقق
  final bool isDuplicate;          // تم التحقق سابقاً
  final String? errorMessage;      // رسالة الخطأ

  factory VerificationResponse.fromJson(Map<String, dynamic> json)
}
```

---

## 6. دوال API 🔌

### 6.1 معالجة الأخطاء والإعادة

```dart
Future<T> _retryRequest<T>(
  Future<T> Function() request,
  {int maxRetries = 3, int delayMs = 1000}
) async {
  int attempt = 0;
  Exception? lastException;

  while (attempt < maxRetries) {
    try {
      return await request();
    } catch (e) {
      lastException = Exception(e);
      attempt++;
      if (attempt < maxRetries) {
        // تأخير متزايد: 1s, 2s, 3s
        await Future.delayed(
          Duration(milliseconds: delayMs * attempt)
        );
      }
    }
  }

  throw lastException ?? Exception('Max retries exceeded');
}
```

### 6.2 عملية التحقق الكاملة

```
1. المستخدم يدخل معرف التطبيق
   ↓
2. fetchCem() - التحقق من وجود المستخدم
   ├─ نجح: حفظ البيانات، الانتقال للخطوة التالية
   └─ فشل: عرض رسالة خطأ
   ↓
3. التقاط صورة السيلفي
   ├─ من الكاميرا
   └─ من المعرض
   ↓
4. معالجة الصورة
   ├─ ضغط الصورة
   ├─ تحويل إلى Base64
   └─ التحقق من الحجم
   ↓
5. verifySelfie() - التحقق النهائي
   ├─ نجح: حفظ في السجل، رسالة نجاح
   ├─ فشل (duplicate): رسالة بأن الصورة تم التحقق منها سابقاً
   └─ خطأ: رسالة الخطأ
```

---

## 7. إدارة الحالة 🔄

### 7.1 تدفق الحالة

```
┌─────────────────┐
│   Initial       │
│  (Not Loaded)   │
└────────┬────────┘
         │ init()
┌────────▼────────┐
│  Idle           │
│  (Ready)        │
└────────┬────────┘
         │ setApplicationId()
┌────────▼────────┐
│  Verifying User │
│  (Loading)      │
└────────┬────────┘
         │
    ┌────┴────┐
    │ Success │ Failure
    │         │
┌───▼──┐  ┌──▼───┐
│ User │  │Error │
│Found │  │State │
└───┬──┘  └──────┘
    │ captureImage()
┌───▼──────────────┐
│ Image Captured   │
└───┬──────────────┘
    │ verifySelfie()
┌───▼──────────────┐
│ Verifying Image  │
│ (Loading)        │
└───┬──────────────┘
    │
┌───┴────────────┐
│ Success/Failure│
└────────────────┘
```

### 7.2 التعامل مع الأخطاء

```dart
// في UI
if (provider.errorMessage != null) {
  showErrorDialog(provider.errorMessage!);
}

// في Provider
try {
  // عملية
} catch (e) {
  _errorMessage = 'Error: ${e.toString()}';
  notifyListeners();
}
```

---

## 8. مثال عملي شامل 💡

### استخدام كامل للتطبيق

```dart
void main() async {
  // 1. تهيئة التخزين
  WidgetsFlutterBinding.ensureInitialized();
  final storageService = StorageService();
  await storageService.init();
  
  runApp(const MyApp());
}

// في الشاشة
class VerificationScreenExample {
  void handleVerification(BuildContext context) async {
    final provider = context.read<VerificationProvider>();
    
    // الخطوة 1: التحقق من معرف التطبيق
    await provider.setApplicationId('APP_ID_123');
    
    if (provider.errorMessage != null) {
      _showError(provider.errorMessage!);
      return;
    }
    
    // الخطوة 2: التقاط الصورة
    await provider.captureImage();
    
    if (provider.capturedImageBase64 == null) {
      _showError('لم تلتقط صورة');
      return;
    }
    
    // الخطوة 3: التحقق النهائي
    final success = await provider.verifySelfie();
    
    if (success) {
      _showSuccess('تم التحقق بنجاح!');
      // الانتقال للشاشة التالية
    } else {
      _showError(provider.errorMessage!);
    }
  }
}
```

---

## 9. الشروط المسبقة والمتطلبات ✅

### على الجهاز:
- [ ] Android API 21+
- [ ] iOS 11.0+
- [ ] اتصال إنترنت

### على المشروع:
- [ ] Flutter 3.10.3+
- [ ] Dart 3.0+
- [ ] جميع المعتمديات مثبتة

### الأذونات:
- [ ] CAMERA - التقاط الصور
- [ ] READ_EXTERNAL_STORAGE - قراءة الصور
- [ ] WRITE_EXTERNAL_STORAGE - حفظ الصور
- [ ] INTERNET - الاتصال بـ API

---

## 10. استكشاف الأخطاء 🐛

### مشكلة: لا يعمل زر الكاميرا
**الحل:**
```dart
// تأكد من الأذونات
// في AndroidManifest.xml
<uses-permission android:name="android.permission.CAMERA" />

// في Info.plist (iOS)
<key>NSCameraUsageDescription</key>
```

### مشكلة: الاتصال بـ API يفشل
**الحل:**
```dart
// تحقق من الاتصال بالإنترنت
// تحقق من رابط API
// تحقق من firewall/proxy
```

### مشكلة: الصور كبيرة جداً
**الحل:**
```dart
// الضغط يعمل تلقائياً في CameraService
// الحد الأقصى 5MB
// جودة JPEG 85%
```

---

## الخلاصة 🎉

تم بناء تطبيق **JEKI SELFIE** بكامل المميزات:
- ✅ واجهة مستخدم احترافية عربية
- ✅ خدمات موثوقة وآمنة
- ✅ إدارة حالة متقدمة
- ✅ معالجة أخطاء شاملة
- ✅ تخزين محلي آمن
- ✅ معالجة صور فعالة

**الإصدار:** 3.0.1
**اللغة:** Dart / Flutter
**النمط المعماري:** Clean Architecture + Provider
