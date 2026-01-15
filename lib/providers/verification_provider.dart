import 'package:flutter/foundation.dart';
import '../models/verification_response.dart';
import '../models/user_session.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../services/camera_service.dart';

/// Server selection enum
enum ServerLocation {
  spain,
  portugal,
}

/// Provider for verification state management.
/// Mirrors the Chrome extension's background.js logic.
class VerificationProvider extends ChangeNotifier {
  final ApiService _apiService;
  final StorageService _storageService;
  final CameraService _cameraService;

  UserSession? _currentSession;
  VerificationResponse? _lastVerificationResponse;
  bool _isLoading = false;
  String? _errorMessage;
  String? _capturedImagePath;
  String? _capturedImageBase64;
  List<Map<String, dynamic>> _verificationHistory = [];
  ServerLocation _selectedServer = ServerLocation.spain;

  VerificationProvider({
    required ApiService apiService,
    required StorageService storageService,
    required CameraService cameraService,
  }) : _apiService = apiService,
       _storageService = storageService,
       _cameraService = cameraService;

  // Getters
  UserSession? get currentSession => _currentSession;
  VerificationResponse? get lastVerificationResponse =>
      _lastVerificationResponse;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get capturedImagePath => _capturedImagePath;
  String? get capturedImageBase64 => _capturedImageBase64;
  List<Map<String, dynamic>> get verificationHistory => _verificationHistory;
  ServerLocation get selectedServer => _selectedServer;
  
  /// Get current server base URL
  String get currentServerUrl {
    switch (_selectedServer) {
      case ServerLocation.spain:
        return ApiService.baseUrlSpain;
      case ServerLocation.portugal:
        return ApiService.baseUrlPortugal;
    }
  }
  
  /// Get current server WebView URL
  String get currentWebViewUrl {
    switch (_selectedServer) {
      case ServerLocation.spain:
        return ApiService.baseUrlSpain;
      case ServerLocation.portugal:
        return ApiService.baseUrlPortugal;
    }
  }
  
  /// Update selected server
  void setSelectedServer(ServerLocation server) {
    if (_selectedServer != server) {
      _selectedServer = server;
      _apiService.setBaseUrl(currentServerUrl);
      // Reset current session when server changes
      _currentSession = null;
      _lastVerificationResponse = null;
      notifyListeners();
    }
  }

  Future<void> init() async {
    _currentSession = await _storageService.getUserSession();
    _verificationHistory = await _storageService.getVerificationHistory();
    notifyListeners();
  }

  /// Fetches customer data by application ID (cem).
  /// Mirrors extension's "fetchCem" action.
  Future<bool> setApplicationId(String applicationId) async {
    _isLoading = true;
    _errorMessage = null;
    _currentSession = null;
    notifyListeners();

    try {
      final response = await _apiService.fetchCem(applicationId);

      // Check if customer exists (has srn)
      if (response.customerExists) {
        _currentSession = UserSession(
          applicationId: applicationId,
          cem: applicationId,
          srn: response.srn,
          name: response.name,
          userId: response.userId,
          transactionId: response.transactionId,
          ip: response.ip,
          userAgent: response.userAgent,
          proxy: response.proxy, // Add proxy from response
          isExpired: response.isExpired,
          isVerified:
              response.isExpired, // If expired, it means already verified
        );
        await _storageService.saveUserSession(_currentSession!);
        _lastVerificationResponse = response;
        return true;
      } else {
        // Customer doesn't exist
        _errorMessage = response.errorMessage ?? 'Customer doesn\'t Exist';
        _currentSession = null;
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error: ${e.toString()}';
      _currentSession = null;
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> captureImage() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final imageData = await _cameraService.captureFromCamera();
      if (imageData != null) {
        _capturedImagePath = imageData['path'];
        _capturedImageBase64 = imageData['base64'];
      }
    } catch (e) {
      _errorMessage = 'Error capturing image: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> pickImageFromGallery() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final imageData = await _cameraService.pickFromGallery();
      if (imageData != null) {
        _capturedImagePath = imageData['path'];
        _capturedImageBase64 = imageData['base64'];
      }
    } catch (e) {
      _errorMessage = 'Error picking image: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Verifies selfie with OzLiveness result.
  /// Called after WebView verification completes.
  /// [ip] - Optional IP address to set in X-Forwarded-For header
  Future<bool> verifySelfie(
    Map<String, dynamic> ozLivenessResult, {
    String? ip,
  }) async {
    if (_currentSession == null ||
        _currentSession!.userId == null ||
        _currentSession!.transactionId == null) {
      _errorMessage = 'Missing session data. Please fetch CEM first.';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Use provided IP or fallback to session IP
      final effectiveIp = ip ?? _currentSession!.ip;
      debugPrint('📡 verifySelfie using IP: $effectiveIp');

      final response = await _apiService.verifySelfie(
        applicationId: _currentSession!.applicationId,
        userId: _currentSession!.userId!,
        transactionId: _currentSession!.transactionId!,
        ozLivenessResult: ozLivenessResult,
        ip: effectiveIp,
      );

      _lastVerificationResponse = response;

      // Check success based on extension logic:
      // analyses.quality.resolution === 'success' || state === 'finished'
      final bool isSuccess = _checkVerificationSuccess(
        response,
        ozLivenessResult,
      );

      if (isSuccess) {
        _currentSession = _currentSession!.copyWith(isVerified: true);
        await _storageService.saveUserSession(_currentSession!);
        await _storageService.addVerificationToHistory({
          'applicationId': _currentSession!.applicationId,
          'srn': response.srn ?? _currentSession!.srn,
          'name': response.name ?? _currentSession!.name,
          'verified': true,
          'timestamp': DateTime.now().toIso8601String(),
        });
        _verificationHistory = await _storageService.getVerificationHistory();
        return true;
      } else {
        _errorMessage = response.errorMessage ?? 'Verification failed';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Checks verification success based on extension logic.
  bool _checkVerificationSuccess(
    VerificationResponse response,
    Map<String, dynamic> ozResult,
  ) {
    // Extension checks: analyses?.quality?.resolution === 'success' || state === 'finished'
    final analyses = ozResult['analyses'] ?? response.analyses;
    if (analyses != null) {
      final quality = analyses['quality'];
      if (quality != null && quality['resolution'] == 'success') {
        return true;
      }
    }

    final state = ozResult['state'] ?? response.state;
    if (state == 'finished') {
      return true;
    }

    // Also consider it success if no error message
    return response.errorMessage == null && !response.isDuplicate;
  }

  /// Marks verification as successful (called from WebView on success).
  Future<void> markAsVerified(VerificationResponse response) async {
    _lastVerificationResponse = response;
    if (_currentSession != null) {
      _currentSession = _currentSession!.copyWith(isVerified: true);
      await _storageService.saveUserSession(_currentSession!);
      await _storageService.addVerificationToHistory({
        'applicationId': _currentSession!.applicationId,
        'srn': _currentSession!.srn,
        'name': _currentSession!.name,
        'verified': true,
        'timestamp': DateTime.now().toIso8601String(),
      });
      _verificationHistory = await _storageService.getVerificationHistory();
    }
    notifyListeners();
  }

  void clearImage() {
    _capturedImagePath = null;
    _capturedImageBase64 = null;
    notifyListeners();
  }

  /// Resets all state. Mirrors extension's "resetCem" action.
  Future<void> reset() async {
    _currentSession = null;
    _lastVerificationResponse = null;
    _capturedImagePath = null;
    _capturedImageBase64 = null;
    _errorMessage = null;
    await _storageService.clearUserSession();
    await _storageService.clearCem();
    notifyListeners();
  }

  Future<void> clearHistory() async {
    await _storageService.clearVerificationHistory();
    _verificationHistory = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
