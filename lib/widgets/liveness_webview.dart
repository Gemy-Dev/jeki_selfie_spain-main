import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/liveness_result.dart';

import '../services/proxy_service.dart';
import 'liveness_loading_overlay.dart';

/// WebView for OzLiveness verification.
/// Matches the Chrome extension's SDK injection and verification flow exactly.
/// Uses InAppWebView for advanced proxy support on Android.
class LivenessWebView extends StatefulWidget {
  final String userId;
  final String transactionId;
  final String applicationId;
  final String? ip;
  final String? userAgent;
  final Map<String, dynamic>? proxy;
  final String webViewUrl;

  /// Called when verification completes successfully with the full result.
  final Function(LivenessResult) onSuccess;

  /// Called when verification fails with error message.
  final Function(LivenessResult) onError;

  const LivenessWebView({
    super.key,
    required this.userId,
    required this.transactionId,
    required this.applicationId,
    this.ip,
    this.userAgent,
    this.proxy,
    required this.webViewUrl,
    required this.onSuccess,
    required this.onError,
  });

  @override
  State<LivenessWebView> createState() => _LivenessWebViewState();
}

class _LivenessWebViewState extends State<LivenessWebView> {
  // ignore: unused_field - stored for potential future use (page reload, etc.)
  InAppWebViewController? _controller;
  bool _isLoading = true;
  String _loadingText = 'JXLoading....';
  double _loadingSeconds = 0;
  bool _sdkInjected = false;
  bool _proxyConfigured = false;
  bool _isReady = false; // Wait for proxy before showing WebView

  // Extension colors
  static const Color extensionBlue = Color(0xFF003366);

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  /// Initialize in the correct order (like extension):
  /// 1. Request permissions
  /// 2. Configure proxy (if provided)
  /// 3. Start loading timer
  /// 4. Show WebView
  Future<void> _initialize() async {
    await _requestPermissions();
    await _configureProxy();
    _startLoadingTimer();
    if (mounted) {
      setState(() => _isReady = true);
    }
  }

  Future<void> _configureProxy() async {
    // Extension logic: if IP is provided, don't use proxy (just use X-Forwarded-For header)
    // See background.js line 816-820: if (is == true) return resolve({status: false})
    if (widget.ip != null && widget.ip!.isNotEmpty) {
      debugPrint(
        '📡 ProxyService: IP provided (${widget.ip}), using X-Forwarded-For header instead of proxy',
      );
      setState(() => _proxyConfigured = true);
      return;
    }

    if (widget.proxy != null) {
      final success = await ProxyService().configureProxyFromMap(widget.proxy);
      setState(() => _proxyConfigured = success);
    } else {
      setState(() => _proxyConfigured = true);
    }
  }

  @override
  void dispose() {
    // Clear proxy when leaving screen to avoid affecting other parts of app (if desired)
    // For now, we keep it as it simulates "VPN on" state
    super.dispose();
  }

  void _startLoadingTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 100));
      if (!mounted) return false;
      setState(() {
        _loadingSeconds += 0.1;
        if (_loadingSeconds >= 60) {
          _loadingText = '🐌🐌🐌🐌🐌🐌';
        } else if (_loadingSeconds >= 12) {
          _loadingText =
              '🐌.... ${_loadingSeconds.toStringAsFixed(2)} seconds, Refresh Please...';
        } else {
          _loadingText =
              'JXLoading.... ${_loadingSeconds.toStringAsFixed(2)} seconds';
        }
      });
      return _isLoading && _loadingSeconds < 60;
    });
  }

  // Handle message from InAppWebView (Map or String)
  void _handleInAppMessage(dynamic message) {
    if (message == null) return;
    _processMessage(message.toString());
  }

  void _processMessage(String msg) {
    debugPrint('═══════════════════════════════════════════');
    debugPrint('LivenessChannel received: $msg');
    debugPrint('═══════════════════════════════════════════');

    // Handle JSON result messages
    if (msg.startsWith('{')) {
      _handleJsonResult(msg);
      return;
    }

    // Handle status messages
    _handleStatusMessage(msg);
  }

  void _handleJsonResult(String msg) {
    try {
      final Map<String, dynamic> jsonData = jsonDecode(msg);
      debugPrint('📦 Parsed JSON Result:');
      debugPrint(const JsonEncoder.withIndent('  ').convert(jsonData));

      final result = LivenessResult.fromJson(jsonData);
      debugPrint('📊 LivenessResult: $result');

      setState(() => _isLoading = false);

      if (result.isSuccess) {
        debugPrint('✅ VERIFICATION SUCCESS');
        widget.onSuccess(result);
      } else {
        debugPrint('❌ VERIFICATION FAILED');
        widget.onError(result);
      }
    } catch (e) {
      debugPrint('❌ JSON parse error: $e');
      widget.onError(LivenessResult.error('Failed to parse result: $e'));
    }
  }

  void _handleStatusMessage(String msg) {
    if (msg == 'SDK_LOADED') {
      setState(() {
        _loadingText = 'Starting Camera...';
      });
    } else if (msg == 'VERIFYING') {
      setState(() {
        _loadingText = 'Verifying...';
      });
    } else if (msg.startsWith('ERROR:')) {
      setState(() => _isLoading = false);
      final errorMsg = msg.replaceFirst('ERROR:', '').trim();
      widget.onError(LivenessResult.error(errorMsg));
    } else if (msg.startsWith('DEBUG:')) {
      debugPrint('🔍 DEBUG: ${msg.replaceFirst('DEBUG:', '').trim()}');
    }
  }

  String _buildJavaScriptLogic(
    String userId,
    String transactionId,
    String cem,
    String ip,
  ) {
    // This logic matches the extension exactly
    return '''
(function() {
  try {
    // Define channel for InAppWebView
    const LivenessChannel = {
      postMessage: function(msg) {
        if (window.flutter_inappwebview && window.flutter_inappwebview.callHandler) {
          window.flutter_inappwebview.callHandler('LivenessChannel', msg);
        } else {
          console.log("LivenessChannel not found");
        }
      }
    };

    // Clear the body (like extension)
    document.body.innerHTML = '';
    
    // Create loader (like extension)
    const loader = document.createElement('div');
    loader.id = 'loader';
    Object.assign(loader.style, {
      position: 'fixed',
      top: '30%',
      left: '50%',
      transform: 'translate(-50%, -50%)',
      fontSize: '30px',
      fontWeight: 'bold',
      textAlign: 'center',
      zIndex: '9999'
    });
    loader.textContent = 'JXLoading....';
    document.body.appendChild(loader);
    
    // Loading timer (like extension)
    const startTime = performance.now();
    let stopped = false;
    function updateLoader() {
      if (stopped || !loader) return;
      const elapsed = (performance.now() - startTime) / 1000;
      if (elapsed >= 60) {
        stopped = true;
        loader.textContent = '🐌🐌🐌🐌🐌🐌';
      } else if (elapsed >= 12) {
        loader.textContent = '🐌.... ' + elapsed.toFixed(2) + ' seconds, Refresh Please...';
        loader.style.color = 'red';
        requestAnimationFrame(updateLoader);
      } else {
        loader.textContent = 'JXLoading.... ' + elapsed.toFixed(2) + ' seconds';
        requestAnimationFrame(updateLoader);
      }
    }
    updateLoader();
    
    // Add Bootstrap CSS (like extension)
    const bootstrapLink = document.createElement('link');
    bootstrapLink.rel = 'stylesheet';
    bootstrapLink.href = 'https://cdn.jsdelivr.net/npm/bootstrap@3.3.7/dist/css/bootstrap.min.css';
    document.head.appendChild(bootstrapLink);
    
    // Load jQuery first (like extension) - needed for OzLiveness SDK
    const jqueryScript = document.createElement('script');
    jqueryScript.src = 'https://cdnjs.cloudflare.com/ajax/libs/jquery/3.7.1/jquery.min.js';
    jqueryScript.onload = function() {
      console.log('✅ jQuery loaded successfully.');
      LivenessChannel.postMessage('DEBUG: jQuery loaded');
      
      // Change URL to livenessrequest (like extension)
      history.pushState({}, '', '/MAR/appointment/livenessrequest');
      
      // Load OzForensics SDK (like extension)
      console.log('📥 Injecting OzForensics SDK...');
      LivenessChannel.postMessage('DEBUG: Loading OzForensics SDK');
      
      const ozScript = document.createElement('script');
      ozScript.src = 'https://web-sdk.spain.prod.ozforensics.com/blsinternational/plugin_liveness.php';
      ozScript.crossOrigin = 'anonymous';
      ozScript.onload = function() {
        console.log('SDK loaded.');
        LivenessChannel.postMessage('SDK_LOADED');
        
        // Wait for OzLiveness to be available (like extension)
        const checkInterval = setInterval(function() {
          if (typeof OzLiveness !== 'undefined') {
            clearInterval(checkInterval);
            startLivenessVerification();
          }
        }, 300);
        
        // Timeout after 13 seconds (like extension's 0x32c8 = 13000ms)
        setTimeout(function() {
          clearInterval(checkInterval);
        }, 13000);
      };
      ozScript.onerror = function() {
        console.error('Failed to load SDK.');
        LivenessChannel.postMessage('ERROR: Failed to load OzForensics SDK');
      };
      document.head.appendChild(ozScript);
    };
    document.head.appendChild(jqueryScript);
    
    function startLivenessVerification() {
      const loader = document.getElementById('loader');
      if (loader) {
        setTimeout(function() {
          loader.textContent = '';
        }, 1000);
      }
      
      LivenessChannel.postMessage('DEBUG: Starting OzLiveness.open()');
      
      // Open OzLiveness (exactly like extension)
      OzLiveness.open({
        lang: 'en',
        meta: {
          user_id: '$userId',
          transaction_id: '$transactionId'
        },
        overlay_options: false,
        action: ['video_selfie_blank'],
        on_complete: function(result) {
          console.log('📦 OzLiveness on_complete result:', result);
          LivenessChannel.postMessage('DEBUG: on_complete called');
          
          if (window._livenessCompleted) {
            console.log('⚠️ Already completed, ignoring duplicate');
            return;
          }
          window._livenessCompleted = true;
          
          const loaderEl = document.getElementById('loader');
          if (loaderEl) loaderEl.remove();
          
          let checkStatusBtn = document.getElementById('checkStatus') || document.createElement('button');
          if (!checkStatusBtn.id) {
            checkStatusBtn.id = 'checkStatus';
            const btnContainer = document.createElement('div');
            Object.assign(btnContainer.style, {
              marginTop: '50px',
              display: 'flex',
              justifyContent: 'center'
            });
            btnContainer.appendChild(checkStatusBtn);
            document.body.appendChild(btnContainer);
          }
          
          const resultForFlutter = {
            ...result,
            livenessId: result.id,
            userId: '$userId',
            transactionId: '$transactionId',
            cem: '$cem',
            ip: '$ip',
            needsServerVerification: true
          };
          
          const isLivenessSuccess = (
            result.analyses?.quality?.resolution === 'success' ||
            result.state === 'finished'
          );
          
          resultForFlutter.isSuccess = isLivenessSuccess;
          
          if (isLivenessSuccess) {
            checkStatusBtn.className = 'btn btn-success';
            checkStatusBtn.textContent = 'Selfie is Passed...';
          } else {
            checkStatusBtn.className = 'btn btn-danger';
            checkStatusBtn.textContent = 'Error: Selfie is Declined...';
            checkStatusBtn.onclick = function() { window.location.reload(); };
          }
          
          // Send to Flutter
          LivenessChannel.postMessage(JSON.stringify(resultForFlutter));
        }
      });
    }
  } catch (e) {
    console.error('Injection error:', e);
    // Use try-catch for postMessage available check
    try {
      if (window.flutter_inappwebview) {
        window.flutter_inappwebview.callHandler('LivenessChannel', 'ERROR: ' + e.message);
      }
    } catch (_) {}
  }
})();
''';
  }

  Future<void> _requestPermissions() async {
    await Permission.camera.request();
    await Permission.microphone.request();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Liveness Verification'),
        backgroundColor: extensionBlue,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        children: [
          // Wait for proxy configuration before loading WebView (like extension's 500ms delay)
          if (!_isReady)
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Configuring connection...'),
                ],
              ),
            )
          else
            InAppWebView(
            initialUrlRequest: URLRequest(
              url: WebUri(
               widget.webViewUrl,
              ),
              headers: widget.ip != null
                  ? {'X-Forwarded-For': widget.ip!.trim()}
                  : null,
            ),
            initialSettings: InAppWebViewSettings(
              javaScriptEnabled: true,
              mediaPlaybackRequiresUserGesture: false,
              allowsInlineMediaPlayback: true,
              userAgent:
                  widget.userAgent ??
                  'Mozilla/5.0 (Linux; Android 10; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
              // Add other robust settings
              domStorageEnabled: true,
              databaseEnabled: true,
              clearCache: true,
              safeBrowsingEnabled: false,
            ),
            onReceivedHttpAuthRequest: (controller, challenge) async {
              debugPrint(
                '🔐 Received HTTP Auth Request: ${challenge.protectionSpace.host}:${challenge.protectionSpace.port} (${challenge.protectionSpace.realm})',
              );
              if (widget.proxy != null &&
                  widget.proxy!['username'] != null &&
                  widget.proxy!['password'] != null) {
                debugPrint(
                  '🔑 Providing proxy credentials for ${widget.proxy!['username']}',
                );
                return HttpAuthResponse(
                  username: widget.proxy!['username'],
                  password: widget.proxy!['password'],
                  action: HttpAuthResponseAction.PROCEED,
                );
              }
              debugPrint(
                '⚠️ No proxy credentials available, cancelling auth request',
              );
              // On iOS we can't inspect trigger type easily, but usually proxy auth comes from the proxy host
              return HttpAuthResponse(action: HttpAuthResponseAction.CANCEL);
            },
            onWebViewCreated: (controller) {
              _controller = controller;

              // Register JS handler
              controller.addJavaScriptHandler(
                handlerName: 'LivenessChannel',
                callback: (args) {
                  if (args.isNotEmpty) {
                    _handleInAppMessage(args.first);
                  }
                },
              );
            },
            onLoadStart: (controller, url) {
              setState(() => _isLoading = true);
              if (url.toString().contains('awswaf.com')) {
                debugPrint('🛡️ AWS WAF Challenge started');
              } else {
                debugPrint('📄 Page started: $url');
              }
            },
            onLoadStop: (controller, url) {
              // Check if URL matches the selected server URL and SDK not yet injected
              final urlString = url.toString();
              final shouldInject = (urlString.contains('doorstepservice') ||
                      urlString.contains('blsspainmorocco') ||
                      urlString.startsWith(widget.webViewUrl)) &&
                  !_sdkInjected;
              
              if (shouldInject) {
                _sdkInjected = true;

                final jsLogic = _buildJavaScriptLogic(
                  widget.userId,
                  widget.transactionId,
                  widget.applicationId,
                  widget.ip ?? '',
                );

                controller.evaluateJavascript(source: jsLogic);

                setState(() => _isLoading = false);
              }
            },
            onReceivedError: (controller, request, error) {
              debugPrint('WebView Error: ${error.description}');
            },
            onPermissionRequest: (controller, request) async {
              return PermissionResponse(
                resources: request.resources,
                action: PermissionResponseAction.GRANT,
              );
            },
          ),
          if (_isLoading)
            LivenessLoadingOverlay(
              loadingText: _loadingText,
              isError: _loadingSeconds >= 12,
            ),
          if (widget.proxy != null)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _proxyConfigured
                        ? Colors.green.withValues(alpha: 0.8)
                        : Colors.orange.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _proxyConfigured
                            ? Icons.vpn_lock
                            : Icons.vpn_lock_outlined,
                        color: Colors.white,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _proxyConfigured
                            ? 'VPN Active: ${widget.proxy!['host']}'
                            : 'Configuring VPN...',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
