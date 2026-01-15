import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/verification_response.dart';

/// API service for communicating with the JEKI server.
/// Matches the Chrome extension's fetch logic.
class ApiService {
  static const String baseUrlSpain =
      'https://jeki-server-bf57c4cb602a.herokuapp.com';
  static const String baseUrlPortugal =
      'https://www.blsspainmorocco.net/MAR/bls/doorstepservice';
  
  static const int maxRetries = 3;
  // Extension fetchCem uses retryDelay: 0x4b0 (1200ms)
  static const int fetchCemRetryDelayMs = 1200;

  final http.Client _client;
  String _baseUrl;

  ApiService({
    http.Client? client,
    String? baseUrl,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? baseUrlSpain;

  /// Get current base URL
  String get baseUrl => _baseUrl;

  /// Update base URL
  void setBaseUrl(String url) {
    _baseUrl = url;
  }

  /// Fetches customer data by application ID (cem).
  /// Matches extension's fetchCem action.
  Future<VerificationResponse> fetchCem(String applicationId) async {
    // Extension uses retryDelay: 0x4b0 (1200ms) and up to 7 retries
    // See background.js lines 661-678
    return _retryRequest(
      () => _fetchCemRequest(applicationId),
      maxRetries: 7, // Extension uses retry > 6 check (up to 7 retries)
      delayMs: fetchCemRetryDelayMs,
    );
  }

  Future<VerificationResponse> _fetchCemRequest(String applicationId) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$baseUrl/api/applications/fetchCem'),
            headers: {
              'Content-Type':
                  'application/x-www-form-urlencoded; charset=UTF-8',
              'X-Requested-With': 'XMLHttpRequest',
              'User-Agent':
                  'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            },
            body: {'cem': applicationId},
          )
          .timeout(const Duration(seconds: 30));

      debugPrint('fetchCem response: ${response.statusCode}');
      debugPrint('fetchCem response: ${response.body}');
      debugPrint('fetchCem response: ${response.headers}');
      debugPrint('fetchCem response: ${response.request}');
      debugPrint('fetchCem response: ${response.reasonPhrase}');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return VerificationResponse.fromJson(json);
      } else if (response.statusCode == 404) {
        return VerificationResponse(errorMessage: 'Customer doesn\'t Exist');
      } else if (response.statusCode == 400) {
        // Handle 400 "User not running" or other semantic errors
        try {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          return VerificationResponse(
            errorMessage: json['message'] ?? 'Bad Request',
          );
        } catch (_) {
          return VerificationResponse(
            errorMessage: 'Bad Request: ${response.body}',
          );
        }
      } else {
        throw Exception('Failed to fetch CEM: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching CEM: $e');
      throw Exception('Error fetching CEM: $e');
    }
  }

  /// Verifies selfie with OzLiveness result.
  /// Called after WebView verification completes.
  /// [ip] - Optional IP address to set in X-Forwarded-For header (like extension)
  Future<VerificationResponse> verifySelfie({
    required String applicationId,
    required String userId,
    required String transactionId,
    required Map<String, dynamic> ozLivenessResult,
    String? ip,
  }) async {
    // Extension uses: timeout: 0x7d0 (2000ms), retries: 0x3 (3), retryInterval: 0x7d0 (2000ms)
    return _retryRequest(
      () => _verifySelfieRequest(
        applicationId: applicationId,
        userId: userId,
        transactionId: transactionId,
        ozLivenessResult: ozLivenessResult,
        ip: ip,
      ),
      maxRetries: 3,
      delayMs: 2000, // Match extension's retryInterval: 0x7d0
    );
  }

  Future<VerificationResponse> _verifySelfieRequest({
    required String applicationId,
    required String userId,
    required String transactionId,
    required Map<String, dynamic> ozLivenessResult,
    String? ip,
  }) async {
    try {
      // Ensure livenessId is present (server expects this field name)
      // OzLiveness SDK returns 'id', map it to 'livenessId'
      final String? livenessId =
          ozLivenessResult['livenessId'] as String? ??
          ozLivenessResult['id'] as String?;

      // Merge all data (like extension: {...n, userId, transactionId, cem})
      final Map<String, dynamic> data = {
        ...ozLivenessResult,
        'livenessId': livenessId, // Server expects this field
        'userId': userId,
        'transactionId': transactionId,
        'cem': applicationId,
      };

      debugPrint('═══════════════════════════════════════════');
      debugPrint('📤 API POST to /api/applications/verify:');
      debugPrint('   livenessId: $livenessId');
      debugPrint('   userId: $userId');
      debugPrint('   transactionId: $transactionId');
      debugPrint('   cem: $applicationId');
      debugPrint('   state: ${ozLivenessResult['state']}');
      debugPrint('   analyses: ${ozLivenessResult['analyses']}');
      debugPrint('   IP (X-Forwarded-For): $ip');
      debugPrint('═══════════════════════════════════════════');

      // Flatten for x-www-form-urlencoded
      final flatData = _toFormData(data);
      debugPrint('Flattened form data: $flatData');

      // Build headers - include X-Forwarded-For if IP is available
      // This is the KEY difference from WebView: Flutter can set this header!
      final headers = <String, String>{
        'Content-Type': 'application/x-www-form-urlencoded; charset=UTF-8',
        'X-Requested-With': 'XMLHttpRequest',
      };

      if (ip != null && ip.trim().isNotEmpty) {
        headers['X-Forwarded-For'] = ip.trim();
        debugPrint('📡 Added X-Forwarded-For header: ${ip.trim()}');
      }

      // Extension uses 2000ms timeout (0x7d0) with 3 retries at 2000ms interval
      // See background.js lines 428-430: timeout: 0x7d0, retries: 0x3, retryInterval: 0x7d0
      final response = await _client
          .post(
            Uri.parse('$baseUrl/api/applications/verify'),
            headers: headers,
            body: flatData,
          )
          .timeout(const Duration(milliseconds: 2000));

      debugPrint('═══════════════════════════════════════════');
      debugPrint('📥 Server response: ${response.statusCode}');
      debugPrint('   Body: ${response.body}');
      debugPrint('═══════════════════════════════════════════');

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return VerificationResponse.fromJson(json);
      } else if (response.statusCode == 400) {
        // Try to parse error message from response
        try {
          final json = jsonDecode(response.body) as Map<String, dynamic>;
          return VerificationResponse(
            errorMessage:
                json['message'] ?? 'Invalid request or duplicate verification',
            isDuplicate: true,
          );
        } catch (_) {
          return VerificationResponse(
            errorMessage: 'Invalid request: ${response.body}',
            isDuplicate: true,
          );
        }
      } else {
        throw Exception(
          'Failed to verify selfie: ${response.statusCode} - ${response.body}',
        );
      }
    } catch (e) {
      debugPrint('Error verifying selfie: $e');
      throw Exception('Error verifying selfie: $e');
    }
  }

  /// Flattens a nested map into a single level map with bracket notation keys,
  /// suitable for x-www-form-urlencoded submission (similar to jQuery.param).
  Map<String, String> _toFormData(Map<String, dynamic> data) {
    final Map<String, String> result = {};

    void recurse(dynamic current, String prefix) {
      if (current is Map) {
        current.forEach((key, value) {
          recurse(value, prefix.isEmpty ? key : '$prefix[$key]');
        });
      } else if (current is List) {
        for (var i = 0; i < current.length; i++) {
          recurse(current[i], '$prefix[$i]');
        }
      } else {
        result[prefix] = current.toString();
      }
    }

    recurse(data, '');
    return result;
  }

  Future<T> _retryRequest<T>(
    Future<T> Function() request, {
    int maxRetries = 3,
    int delayMs = 1000,
  }) async {
    int attempt = 0;
    Exception? lastException;

    while (attempt < maxRetries) {
      try {
        return await request();
      } catch (e) {
        lastException = Exception(e);
        attempt++;
        if (attempt < maxRetries) {
          await Future.delayed(Duration(milliseconds: delayMs * attempt));
        }
      }
    }

    throw lastException ?? Exception('Max retries exceeded');
  }

  void dispose() {
    _client.close();
  }
}
