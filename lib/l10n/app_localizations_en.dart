// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'JEKI SELFIE Spain';

  @override
  String get welcomeTitle => 'Welcome to JEKI SELFIE';

  @override
  String get welcomeSubtitle => 'Liveness verification system for Spain';

  @override
  String get enterApplicationId => 'Enter Application ID';

  @override
  String get startVerification => 'Start Verification';

  @override
  String get viewHistory => 'View History';

  @override
  String get verificationHistory => 'Verification History';

  @override
  String get noHistory => 'No history yet';

  @override
  String get clearHistory => 'Clear History';

  @override
  String get applicationId => 'Application ID';

  @override
  String get customerNotFound => 'Customer doesn\'t Exist';

  @override
  String get userNotRunning => 'User not running';

  @override
  String get badRequest => 'Bad Request';

  @override
  String get unknownError => 'Unknown Error';

  @override
  String get selfieVerification => 'Selfie Verification';

  @override
  String get captureSelfie => 'Capture Selfie';

  @override
  String get verifyNow => 'Verify Selfie';

  @override
  String get verificationPassed => 'Selfie is Passed';

  @override
  String get verificationFailed => 'Selfie is Declined';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get retry => 'Retry';

  @override
  String get reset => 'Reset';

  @override
  String get thankYouMessage => 'THANK YOU FOR USING JEKI SELFIE';

  @override
  String get deleteHistory => 'Delete History';

  @override
  String get deleteConfirm =>
      'Are you sure you want to delete all verification records?';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get deletedSuccess => 'History deleted';
}
