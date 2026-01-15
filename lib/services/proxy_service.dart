import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

/// Model for proxy configuration
class ProxyConfig {
  final String host;
  final int port;
  final String? username;
  final String? password;

  const ProxyConfig({
    required this.host,
    required this.port,
    this.username,
    this.password,
  });

  /// Parse proxy from server format: host:port:username:password
  factory ProxyConfig.fromString(String proxyString) {
    final parts = proxyString.split(':');
    if (parts.length < 2) {
      throw FormatException('Invalid proxy format: $proxyString');
    }
    return ProxyConfig(
      host: parts[0],
      port: int.parse(parts[1]),
      username: parts.length > 2 ? parts[2] : null,
      password: parts.length > 3 ? parts[3] : null,
    );
  }

  /// Parse proxy from Map format
  factory ProxyConfig.fromMap(Map<String, dynamic> map) {
    return ProxyConfig(
      host: map['host'] as String,
      port: int.tryParse(map['port'].toString()) ?? 0,
      username: map['username'] as String?,
      password: map['password'] as String?,
    );
  }

  /// Get proxy URL in format: http://username:password@host:port
  String get proxyUrl {
    final auth = username != null && password != null
        ? '$username:$password@'
        : '';
    return 'http://$auth$host:$port';
  }

  /// Get proxy rule for InAppWebView ProxyController
  String get proxyRule => '$host:$port';

  @override
  String toString() =>
      'ProxyConfig(host: $host, port: $port, username: $username)';
}

/// Service to manage proxy configuration for WebView
/// Uses InAppWebView's ProxyController on Android
class ProxyService {
  static final ProxyService _instance = ProxyService._internal();
  factory ProxyService() => _instance;
  ProxyService._internal();

  ProxyConfig? _currentConfig;
  bool _isConfigured = false;

  ProxyConfig? get currentConfig => _currentConfig;
  bool get isConfigured => _isConfigured;

  /// Configure system proxy from server data
  /// Returns true if proxy was configured successfully
  ///
  /// On Android: Uses ProxyController to set proxy for all WebView traffic
  /// On iOS: Returns false (no direct WebView proxy support)
  Future<bool> configureProxy(ProxyConfig config) async {
    _currentConfig = config;

    if (!Platform.isAndroid) {
      debugPrint(
        '⚠️ ProxyService: iOS does not support WebView proxy configuration',
      );
      return false;
    }

    try {
      // Check if ProxyController feature is supported
      final proxyController = ProxyController.instance();

      // Clear any existing proxy override
      await proxyController.clearProxyOverride();

      debugPrint('📡 ProxyService: Configuring proxy ${config.proxyRule}');

      // Set proxy rules for all HTTP/HTTPS traffic
      await proxyController.setProxyOverride(
        settings: ProxySettings(
          proxyRules: [
            // Direct proxy for all URLs
            ProxyRule(url: config.proxyRule),
          ],
          // Bypass proxy for localhost (useful for debugging)
          bypassRules: ['localhost', '127.0.0.1'],
        ),
      );

      _isConfigured = true;
      debugPrint('✅ ProxyService: Proxy configured successfully');
      return true;
    } catch (e) {
      debugPrint('❌ ProxyService: Failed to configure proxy: $e');
      _isConfigured = false;
      return false;
    }
  }

  /// Configure proxy from Map (server response format)
  Future<bool> configureProxyFromMap(Map<String, dynamic>? proxyMap) async {
    if (proxyMap == null) {
      debugPrint(
        'ℹ️ ProxyService: No proxy configuration provided (using direct connection)',
      );
      await clearProxy();
      return true;
    }

    try {
      final config = ProxyConfig.fromMap(proxyMap);
      return configureProxy(config);
    } catch (e) {
      debugPrint('❌ ProxyService: Failed to parse proxy config: $e');
      return false;
    }
  }

  /// Clear proxy configuration
  Future<void> clearProxy() async {
    if (Platform.isAndroid) {
      try {
        final proxyController = ProxyController.instance();
        await proxyController.clearProxyOverride();
        debugPrint('🗑️ ProxyService: Proxy cleared');
      } catch (e) {
        debugPrint('❌ ProxyService: Failed to clear proxy: $e');
      }
    }
    _currentConfig = null;
    _isConfigured = false;
  }

  /// Get headers to include in requests (useful for iOS fallback)
  Map<String, String> getProxyHeaders() {
    if (_currentConfig != null) {
      return {'X-Forwarded-For': _currentConfig!.host};
    }
    return {};
  }
}
