import 'dart:async';
import 'package:flutter/material.dart';
import 'package:jeki_selfie_spain/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/verification_provider.dart';
import '../models/liveness_result.dart';
import '../widgets/custom_snack_bar.dart';
import '../widgets/liveness_webview.dart';
import '../widgets/verification_header.dart';
import '../widgets/verification_main_card.dart';
import '../services/deep_link_service.dart';

/// Verification screen that matches the Chrome extension UI exactly.
class VerificationScreen extends StatefulWidget {
  const VerificationScreen({super.key});

  @override
  State<VerificationScreen> createState() => _VerificationScreenState();
}

class _VerificationScreenState extends State<VerificationScreen> {
  late TextEditingController _applicationIdController;
  StreamSubscription<String?>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    _applicationIdController = TextEditingController(
      text: '68e98eea88e97a9b76f43179',
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _listenToDeepLinks();
    });
  }

  void _listenToDeepLinks() {
    final deepLinkService = context.read<DeepLinkService>();
    _linkSubscription = deepLinkService.linkStream.listen((uuid) {
      if (uuid != null && mounted) {
        _applicationIdController.text = uuid;
        _fetchApplication();
      }
    });
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    _applicationIdController.dispose();
    super.dispose();
  }

  void _showErrorDialog(String message) {
    CustomSnackBar.showError(context, message: message);
  }

   

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: Container(
        // Owl beige background like extension
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/owl_beige.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header: Logo + "THANK YOU FOR USING JEKI SELFIE"
              const VerificationHeader(),

              // Main content
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: VerificationMainCard(
                      applicationIdController: _applicationIdController,
                      l10n: l10n,
                      onFetch: _fetchApplication,
                      onVerify: () => _launchVerification(context),
                      onReset: _resetApplication,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _fetchApplication() async {
    final appId = _applicationIdController.text.trim();
    if (appId.isEmpty) {
      _showErrorDialog(AppLocalizations.of(context)!.enterApplicationId);
      return;
    }

    // Dismiss keyboard
    FocusScope.of(context).unfocus();

    final success = await Provider.of<VerificationProvider>(
      context,
      listen: false,
    ).setApplicationId(appId);

    if (success && mounted) {
      _launchVerification(context);
    }
  }

  Future<void> _resetApplication() async {
    final provider = Provider.of<VerificationProvider>(context, listen: false);
    await provider.reset();
    _applicationIdController.clear();
  }

  void _launchVerification(BuildContext context) {
    final provider = Provider.of<VerificationProvider>(context, listen: false);

    if (provider.currentSession == null) return;
    final l10n = AppLocalizations.of(context)!;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => LivenessWebView(
          userId: provider.currentSession!.userId ?? '',
          transactionId: provider.currentSession!.transactionId ?? '',
          applicationId: provider.currentSession!.applicationId,
          ip: provider.currentSession!.ip,
          userAgent: provider.currentSession!.userAgent,
          proxy: provider.currentSession!.proxy,
          webViewUrl: provider.currentWebViewUrl,
          onSuccess: (LivenessResult result) =>
              _handleVerificationSuccess(context, provider, result, l10n),
          onError: (LivenessResult result) =>
              _handleVerificationError(context, result, l10n),
        ),
      ),
    );
  }

  Future<void> _handleVerificationSuccess(
    BuildContext context,
    VerificationProvider provider,
    LivenessResult result,
    AppLocalizations l10n,
  ) async {
    // Print full result for debugging
    debugPrint('═══════════════════════════════════════════');
    debugPrint(
      '📦 RECEIVED FROM WEBVIEW - Sending to server with IP header...',
    );
    debugPrint('   ID (livenessId): ${result.id}');
    debugPrint('   State: ${result.state}');
    debugPrint('   UserId: ${result.userId}');
    debugPrint('   TransactionId: ${result.transactionId}');
    debugPrint('   Quality Passed: ${result.qualityPassed}');
    debugPrint('   Liveness Passed: ${result.livenessPassed}');
    debugPrint('   Analyses: ${result.analyses}');
    debugPrint('   IP (X-Forwarded-For): ${provider.currentSession?.ip}');
    debugPrint('   Raw Response: ${result.rawResponse}');
    debugPrint('═══════════════════════════════════════════');

    // NOW send to server from Flutter with X-Forwarded-For header
    // This is the KEY change - WebView can't set this header, but Flutter can!
    final success = await provider.verifySelfie(
      result.rawResponse,
      ip: provider.currentSession?.ip,
    );

    if (success) {
      debugPrint('═══════════════════════════════════════════');
      debugPrint('✅ SERVER VERIFICATION SUCCESS');
      debugPrint('═══════════════════════════════════════════');

      // DON'T close WebView - let user continue to payment page on BLS website
      // The JavaScript will update the button to "Selfie is Passed..."
      // based on the success status we determined (state === 'finished')
      // BLS website will redirect to payment page automatically
      // User can click back/close button when done with payment
    } else {
      debugPrint('═══════════════════════════════════════════');
      debugPrint('❌ SERVER VERIFICATION FAILED: ${provider.errorMessage}');
      debugPrint('═══════════════════════════════════════════');

      // Show error to user but don't close WebView - they can retry
      if (mounted) {
        _showErrorDialog(provider.errorMessage ?? l10n.verificationFailed);
      }
    }
  }

  void _handleVerificationError(
    BuildContext context,
    LivenessResult result,
    AppLocalizations l10n,
  ) {
    // Print full error result for debugging
    debugPrint('═══════════════════════════════════════════');
    debugPrint('❌ VERIFICATION FAILED - Full Result:');
    debugPrint('   Error: ${result.errorMessage}');
    debugPrint('   ID: ${result.id}');
    debugPrint('   State: ${result.state}');
    debugPrint('   Analyses: ${result.analyses}');
    debugPrint('   Raw Response: ${result.rawResponse}');
    debugPrint('═══════════════════════════════════════════');

    Navigator.pop(context); // Close WebView on error
    _showErrorDialog(
      '${l10n.verificationFailed}\n'
      '${result.errorMessage ?? "Unknown error"}\n'
      'State: ${result.state ?? "N/A"}',
    );
  }
}
