# دليل التكامل مع API - JEKI SELFIE

## 📡 معلومات الخادم

### عنوان الخادم الرئيسي
```
https://jeki-server-bf57c4cb602a.herokuapp.com
```

### الخوادم البديلة
```
https://www.blsspainmorocco.net/MAR/bls/doorstepservice
```

---

## 🔐 المصادقة والأمان

### رؤوس الطلب (Headers)
```
Content-Type: application/json
Accept: application/json
User-Agent: JEKI-SELFIE-APP/3.0.1
```

### مهلة الطلب (Timeout)
- **طلبات عادية:** 30 ثانية
- **طلبات الصور:** 60 ثانية

### معايير إعادة المحاولة
- **عدد المحاولات:** 3
- **التأخير الأول:** 1000 ملي ثانية
- **زيادة التأخير:** خطية (1s, 2s, 3s)

---

## 📋 نقاط النهاية (Endpoints)

### 1. التحقق من معرف التطبيق

#### الطلب
```http
POST /verify-cem HTTP/1.1
Host: jeki-server-bf57c4cb602a.herokuapp.com
Content-Type: application/json

{
  "applicationId": "APP_123456"
}
```

#### الاستجابة الناجحة (200 OK)
```json
{
  "srn": "1234567890",
  "name": "أحمد محمد علي",
  "duplicate": false,
  "error": null
}
```

#### استجابة الخطأ (404 Not Found)
```json
{
  "error": "Customer doesn't Exist",
  "srn": null,
  "name": null
}
```

#### معاني الحقول:
| الحقل | النوع | الوصف |
|------|------|-------|
| `srn` | String | رقم السجل الوطني للمستخدم |
| `name` | String | اسم المستخدم الكامل |
| `duplicate` | Boolean | هل تم التحقق من هذا المستخدم سابقاً |
| `error` | String | رسالة الخطأ إن وجدت |

#### أمثلة الكود
```dart
// في ApiService
Future<VerificationResponse> fetchCem(String applicationId) async {
  return _retryRequest(
    () => _fetchCemRequest(applicationId),
    maxRetries: 3,
    delayMs: 1000,
  );
}

// في VerificationProvider
await provider.setApplicationId('APP_123456');
if (provider.lastVerificationResponse?.isVerified ?? false) {
  print('المستخدم: ${provider.lastVerificationResponse?.name}');
}
```

---

### 2. التحقق من الصورة (Selfie)

#### الطلب
```http
POST /verify-selfie HTTP/1.1
Host: jeki-server-bf57c4cb602a.herokuapp.com
Content-Type: application/json

{
  "applicationId": "APP_123456",
  "image": "iVBORw0KGgoAAAANSUhEUgAAAA...",
  "imageName": "selfie_2024_01_04.jpg"
}
```

#### الاستجابة الناجحة (200 OK)
```json
{
  "srn": "1234567890",
  "name": "أحمد محمد علي",
  "verified": true,
  "duplicate": false,
  "message": "Verification successful"
}
```

#### استجابة التحقق المكرر (400 Bad Request)
```json
{
  "error": "Duplicate verification attempt",
  "duplicate": true,
  "verified": false
}
```

#### معاني الحقول:
| الحقل | النوع | الوصف |
|------|------|-------|
| `srn` | String | رقم السجل الوطني |
| `name` | String | اسم المستخدم |
| `verified` | Boolean | نجاح التحقق |
| `duplicate` | Boolean | محاولة تحقق مكررة |
| `message` | String | رسالة إضافية |

#### متطلبات الصورة:
- **الصيغة:** JPEG أو PNG
- **الحد الأقصى للحجم:** 5MB
- **الدقة الموصى بها:** 1920x1080 فأقل
- **جودة JPEG:** 85%
- **الشكل:** صورة شخص (وجه واضح)

#### أمثلة الكود
```dart
// في ApiService
Future<VerificationResponse> verifySelfie({
  required String applicationId,
  required String imagePath,
  required String imageBase64,
}) async {
  return _retryRequest(
    () => _verifySelfieRequest(
      applicationId: applicationId,
      imagePath: imagePath,
      imageBase64: imageBase64,
    ),
    maxRetries: 3,
    delayMs: 1000,
  );
}

// في VerificationProvider
final success = await provider.verifySelfie();
if (success) {
  await _storageService.addVerificationToHistory({
    'applicationId': applicationId,
    'srn': response.srn,
    'name': response.name,
    'verified': true,
  });
}
```

---

## 🔄 حالات الاستجابة

### حالات النجاح

| الحالة | الكود | الوصف |
|-------|------|-------|
| تحقق ناجح | 200 | التحقق تم بنجاح |
| تحقق معلق | 202 | التحقق قيد المراجعة |

### حالات الخطأ

| الحالة | الكود | الإجراء |
|-------|------|--------|
| طلب غير صحيح | 400 | تحقق من صحة البيانات |
| غير مصرح | 401 | تحقق من التوكن |
| محظور | 403 | تحقق من الأذونات |
| غير موجود | 404 | تحقق من المعرف |
| خطأ خادم | 500 | أعد المحاولة |
| خدمة غير متاحة | 503 | أعد المحاولة لاحقاً |

---

## 🚀 تسلسل الطلبات

### عملية التحقق الكاملة

```
┌─────────────────────────────────────────────┐
│ 1. المستخدم يدخل معرف التطبيق              │
└──────────────┬──────────────────────────────┘
               │
┌──────────────▼──────────────────────────────┐
│ 2. POST /verify-cem                         │
│    {applicationId: "APP_123"}                │
└──────────────┬──────────────────────────────┘
               │
               ├─ نجح ✓ → حفظ البيانات
               └─ فشل ✗ → إعادة محاولة
               │
┌──────────────▼──────────────────────────────┐
│ 3. المستخدم يلتقط صورة سيلفي                │
└──────────────┬──────────────────────────────┘
               │
┌──────────────▼──────────────────────────────┐
│ 4. معالجة الصورة:                           │
│    - ضغط الصورة                             │
│    - تحويل إلى Base64                       │
│    - التحقق من الحجم                        │
└──────────────┬──────────────────────────────┘
               │
┌──────────────▼──────────────────────────────┐
│ 5. POST /verify-selfie                      │
│    {                                         │
│      applicationId: "APP_123",               │
│      image: "base64_string",                 │
│      imageName: "selfie.jpg"                 │
│    }                                         │
└──────────────┬──────────────────────────────┘
               │
               ├─ نجح ✓ → حفظ في السجل
               ├─ مكرر ✗ → تحذير
               └─ فشل ✗ → إعادة محاولة
               │
┌──────────────▼──────────────────────────────┐
│ 6. عرض النتيجة للمستخدم                     │
└──────────────────────────────────────────────┘
```

---

## 💾 التخزين المحلي

### البيانات المحفوظة بعد التحقق الناجح

```json
{
  "currentSession": {
    "applicationId": "APP_123",
    "cem": "APP_123",
    "srn": "1234567890",
    "name": "أحمد محمد علي",
    "isVerified": true,
    "createdAt": "2024-01-04T10:30:00.000Z"
  },
  "verificationHistory": [
    {
      "applicationId": "APP_123",
      "srn": "1234567890",
      "name": "أحمد محمد علي",
      "verified": true,
      "timestamp": "2024-01-04T10:30:00.000Z"
    }
  ]
}
```

### إدارة البيانات

```dart
// حفظ
await storageService.saveUserSession(session);
await storageService.addVerificationToHistory(data);

// استرجاع
final session = await storageService.getUserSession();
final history = await storageService.getVerificationHistory();

// حذف
await storageService.clearUserSession();
await storageService.clearVerificationHistory();
await storageService.clearAll();
```

---

## 🧪 اختبار API

### استخدام cURL

```bash
# اختبار التحقق من المعرف
curl -X POST https://jeki-server-bf57c4cb602a.herokuapp.com/verify-cem \
  -H "Content-Type: application/json" \
  -d '{"applicationId":"APP_123456"}'

# اختبار التحقق من الصورة
curl -X POST https://jeki-server-bf57c4cb602a.herokuapp.com/verify-selfie \
  -H "Content-Type: application/json" \
  -d '{
    "applicationId":"APP_123456",
    "image":"iVBORw0KGgo...",
    "imageName":"selfie.jpg"
  }'
```

### استخدام Postman

1. **إنشاء مجموعة:** JEKI SELFIE API
2. **إضافة الطلبات:**
   - POST /verify-cem
   - POST /verify-selfie
3. **تعيين متغيرات البيئة:**
   - `base_url`: https://jeki-server-bf57c4cb602a.herokuapp.com
   - `app_id`: APP_123456

---

## ⚠️ معالجة الأخطاء الشائعة

### خطأ: "Customer doesn't Exist"
```dart
// المشكلة: معرف التطبيق غير صحيح
// الحل: تحقق من المعرف المدخل
```

### خطأ: "Duplicate verification attempt"
```dart
// المشكلة: هذا المستخدم تم التحقق منه سابقاً
// الحل: أخبر المستخدم أن الصورة تم التحقق منها
```

### خطأ: "Connection timeout"
```dart
// المشكلة: الخادم لا يستجيب
// الحل: التطبيق سيحاول مرة أخرى تلقائياً 3 مرات
```

### خطأ: "Image too large"
```dart
// المشكلة: حجم الصورة أكبر من 5MB
// الحل: الضغط يعمل تلقائياً في التطبيق
```

---

## 📊 مراقبة الأداء

### متوسط أوقات الاستجابة المتوقعة

| العملية | الوقت الموصى به | الحد الأقصى |
|--------|-----------------|-----------|
| fetchCem | 2-3 ثانية | 30 ثانية |
| verifySelfie | 5-10 ثوان | 60 ثانية |
| إعادة محاولة | 3 × الوقت | - |

### تتبع الأخطاء

```dart
// في LoggerService (للتطوير المستقبلي)
Future<void> logError(String endpoint, Exception error) async {
  final timestamp = DateTime.now().toIso8601String();
  final errorData = {
    'timestamp': timestamp,
    'endpoint': endpoint,
    'error': error.toString(),
  };
  // حفظ في ملف log أو إرسال للخادم
}
```

---

## 🔄 عملية التحديث والصيانة

### إصدار جديد من API
```
الخطوات:
1. تحديث baseUrl في ApiService
2. تحديث نماذج البيانات إن لزم
3. اختبار جميع الطلبات
4. تحديث التوثيق
5. نشر نسخة جديدة من التطبيق
```

---

## 📞 دعم API

### للأسئلة والمشاكل:
- **البريد الإلكتروني:** support@jeki.com
- **الهاتف:** +34 (Spain Support)
- **ساعات العمل:** 9 صباحاً - 6 مساءً (التوقيت الإسباني)

---

## 📄 المراجع والموارد

- [Flutter HTTP Package](https://pub.dev/packages/http)
- [Image Picker](https://pub.dev/packages/image_picker)
- [Shared Preferences](https://pub.dev/packages/shared_preferences)
- [Provider State Management](https://pub.dev/packages/provider)

---

**الإصدار:** 3.0.1
**آخر تحديث:** يناير 2024
