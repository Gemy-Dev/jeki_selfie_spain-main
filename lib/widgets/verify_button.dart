import 'package:flutter/material.dart';
import 'package:jeki_selfie_spain/l10n/app_localizations.dart';
import '../providers/verification_provider.dart';
import 'verification_constants.dart';

/// Verify button widget.
/// Changes behavior based on session state (Fetch vs Verify Selfie).
class VerifyButton extends StatelessWidget {
  final VerificationProvider provider;
  final AppLocalizations l10n;
  final VoidCallback onFetch;
  final VoidCallback onVerify;

  const VerifyButton({
    super.key,
    required this.provider,
    required this.l10n,
    required this.onFetch,
    required this.onVerify,
  });

  @override
  Widget build(BuildContext context) {
    // Determine button state like extension:
    // - If no session yet, this is "Fetch" button (blue)
    // - If session exists but not expired, this is "Verify Selfie" button (green)
    // - If expired/verified, button is disabled
    final hasSession = provider.currentSession?.customerExists == true;
    final isExpired = provider.currentSession?.isExpired == true;
    final isVerified = provider.currentSession?.isVerified == true;
    final isDisabled = isExpired || provider.isLoading || isVerified;

    final String buttonLabel;
    final Color buttonColor;
    final VoidCallback? onPressed;

    if (!hasSession) {
      // Fetch CEM button
      buttonLabel = l10n.startVerification;
      buttonColor = VerificationConstants.extensionBlue;
      onPressed = provider.isLoading ? null : onFetch;
    } else {
      // Verify Selfie button (like extension's btn-success)
      buttonLabel = isVerified ? l10n.verificationPassed : l10n.verifyNow;
      buttonColor = isVerified
          ? VerificationConstants.extensionTeal
          : VerificationConstants.bootstrapSuccess;
      onPressed = isDisabled ? null : onVerify;
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.grey.shade400,
          disabledForegroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 2,
        ),
        child: provider.isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Text(
                buttonLabel,
                style: const TextStyle(
                  fontSize: VerificationConstants.buttonFontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
