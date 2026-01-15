// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'جيكي سيلفي إسبانيا';

  @override
  String get welcomeTitle => 'مرحباً بك في جيكي سيلفي';

  @override
  String get welcomeSubtitle => 'نظام التحقق من الحيوية للجوازات الإسبانية';

  @override
  String get enterApplicationId => 'أدخل رقم الطلب';

  @override
  String get startVerification => 'بدء التحقق';

  @override
  String get viewHistory => 'سجل التحقق';

  @override
  String get verificationHistory => 'سجل عمليات التحقق';

  @override
  String get noHistory => 'لا يوجد سجل حتى الآن';

  @override
  String get clearHistory => 'مسح السجل';

  @override
  String get applicationId => 'رقم الطلب';

  @override
  String get customerNotFound => 'العميل غير موجود';

  @override
  String get userNotRunning => 'المستخدم غير مفعل';

  @override
  String get badRequest => 'طلب غير صحيح';

  @override
  String get unknownError => 'خطأ غير معروف';

  @override
  String get selfieVerification => 'التحقق من الصورة الشخصية';

  @override
  String get captureSelfie => 'التقط صورة سيلفي';

  @override
  String get verifyNow => 'التحقق من السيلفي';

  @override
  String get verificationPassed => 'تم التحقق من السيلفي بنجاح';

  @override
  String get verificationFailed => 'تم رفض السيلفي';

  @override
  String get error => 'خطأ';

  @override
  String get success => 'نجاح';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get reset => 'إعادة تعيين';

  @override
  String get thankYouMessage => 'شكراً لاستخدامك جيكي سيلفي';

  @override
  String get deleteHistory => 'حذف السجل';

  @override
  String get deleteConfirm => 'هل أنت متأكد من رغبتك في حذف جميع سجلات التحقق؟';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get deletedSuccess => 'تم حذف السجل';
}
