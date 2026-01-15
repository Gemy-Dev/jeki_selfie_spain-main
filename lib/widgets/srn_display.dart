import 'package:flutter/material.dart';
import 'package:jeki_selfie_spain/l10n/app_localizations.dart';
import '../models/user_session.dart';
import 'verification_constants.dart';

/// Widget to display SRN (Service Reference Number) or error message.
/// Matches Chrome extension's SRN display behavior.
class SrnDisplay extends StatelessWidget {
  final String? errorMessage;
  final UserSession? session;
  final AppLocalizations l10n;

  const SrnDisplay({
    super.key,
    this.errorMessage,
    this.session,
    required this.l10n,
  });

  String _localizeErrorMessage(String error, AppLocalizations l10n) {
    if (error.contains('Customer doesn\'t Exist')) return l10n.customerNotFound;
    if (error.contains('User not running')) return l10n.userNotRunning;
    if (error.contains('Bad Request')) return l10n.badRequest;
    return error;
  }

  @override
  Widget build(BuildContext context) {
    if (errorMessage != null) {
      // Error state - like extension's "Customer doesn't Exist"
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          _localizeErrorMessage(errorMessage!, l10n),
          style: const TextStyle(
            fontSize: VerificationConstants.srnFontSize,
            fontWeight: FontWeight.bold,
            color: VerificationConstants.extensionRed,
          ),
          textAlign: TextAlign.center,
        ),
      );
    }

    if (session != null && session!.customerExists) {
      // Show SRN like extension: "SRN: XXXXXX" with teal color
      // If expired, add red asterisk like extension
      final isExpired = session!.isExpired;
      final isVerified = session!.isVerified;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: const TextStyle(fontSize: VerificationConstants.srnFontSize),
            children: [
              TextSpan(
                text: 'SRN: ${session!.srn?.toUpperCase() ?? ""}',
                style: TextStyle(
                  color: (isExpired || isVerified)
                      ? VerificationConstants.extensionRed
                      : VerificationConstants.extensionTeal,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (isExpired || isVerified)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(
                    color: VerificationConstants.extensionRed,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              if (isExpired || isVerified)
                TextSpan(
                  text: '\n(${l10n.verificationPassed})',
                  style: const TextStyle(
                    color: VerificationConstants.extensionTeal,
                    fontWeight: FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    // Empty state
    return const SizedBox(height: 24);
  }
}



