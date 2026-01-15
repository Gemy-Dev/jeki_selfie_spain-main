import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user_session.dart';

class StorageService {
  static const String _cemKey = 'current_cem';
  static const String _userSessionKey = 'user_session';
  static const String _verificationHistoryKey = 'verification_history';

  late SharedPreferences _prefs;
  bool _initialized = false;

  Future<void> init() async {
    if (!_initialized) {
      _prefs = await SharedPreferences.getInstance();
      _initialized = true;
    }
  }

  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await init();
    }
  }

  Future<void> saveCem(String cem) async {
    await _ensureInitialized();
    await _prefs.setString(_cemKey, cem);
  }

  Future<String?> getCem() async {
    await _ensureInitialized();
    return _prefs.getString(_cemKey);
  }

  Future<void> clearCem() async {
    await _ensureInitialized();
    await _prefs.remove(_cemKey);
  }

  Future<void> saveUserSession(UserSession session) async {
    await _ensureInitialized();
    final json = jsonEncode(session.toJson());
    await _prefs.setString(_userSessionKey, json);
  }

  Future<UserSession?> getUserSession() async {
    await _ensureInitialized();
    final json = _prefs.getString(_userSessionKey);
    if (json == null) return null;
    try {
      return UserSession.fromJson(jsonDecode(json));
    } catch (e) {
      return null;
    }
  }

  Future<void> clearUserSession() async {
    await _ensureInitialized();
    await _prefs.remove(_userSessionKey);
  }

  Future<void> addVerificationToHistory(
    Map<String, dynamic> verification,
  ) async {
    await _ensureInitialized();
    final historyJson = _prefs.getString(_verificationHistoryKey);
    List<Map<String, dynamic>> history = [];

    if (historyJson != null) {
      try {
        history = List<Map<String, dynamic>>.from(
          jsonDecode(historyJson) as List,
        );
      } catch (e) {
        history = [];
      }
    }

    history.add({
      ...verification,
      'timestamp': DateTime.now().toIso8601String(),
    });

    await _prefs.setString(_verificationHistoryKey, jsonEncode(history));
  }

  Future<List<Map<String, dynamic>>> getVerificationHistory() async {
    await _ensureInitialized();
    final historyJson = _prefs.getString(_verificationHistoryKey);
    if (historyJson == null) return [];
    try {
      return List<Map<String, dynamic>>.from(jsonDecode(historyJson) as List);
    } catch (e) {
      return [];
    }
  }

  Future<void> clearVerificationHistory() async {
    await _ensureInitialized();
    await _prefs.remove(_verificationHistoryKey);
  }

  Future<void> clearAll() async {
    await _ensureInitialized();
    await _prefs.clear();
  }
}
