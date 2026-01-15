import 'package:flutter/material.dart';
import 'package:jeki_selfie_spain/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../providers/verification_provider.dart';
import 'verification_constants.dart';
import 'srn_display.dart';
import 'application_id_input.dart';
import 'verify_button.dart';
import 'reset_button.dart';

/// Main card container for verification form.
class VerificationMainCard extends StatelessWidget {
  final TextEditingController applicationIdController;
  final AppLocalizations l10n;
  final VoidCallback onFetch;
  final VoidCallback onVerify;
  final VoidCallback onReset;

  const VerificationMainCard({
    super.key,
    required this.applicationIdController,
    required this.l10n,
    required this.onFetch,
    required this.onVerify,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<VerificationProvider>(
      builder: (context, provider, child) {
        final isDisabled =
            provider.currentSession?.isExpired == true ||
            provider.currentSession?.isVerified == true;

        return Container(
          constraints: const BoxConstraints(
            maxWidth: VerificationConstants.cardMaxWidth,
          ),
          padding: const EdgeInsets.all(VerificationConstants.cardPadding),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.95),
            borderRadius: BorderRadius.circular(
              VerificationConstants.cardBorderRadius,
            ),
            boxShadow: VerificationConstants.cardShadow,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // SRN Display
              SrnDisplay(
                errorMessage: provider.errorMessage,
                session: provider.currentSession,
                l10n: l10n,
              ),
              const SizedBox(height: 16),

              // Application ID Input
              ApplicationIdInput(
                controller: applicationIdController,
                isDisabled: isDisabled,
                l10n: l10n,
              ),
              const SizedBox(height: 16),

              // Server Selection Dropdown
              Container(width: double.infinity,
              decoration: BoxDecoration(
                color: const Color.fromARGB(255, 255, 217, 135),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
                child: DropdownMenuFormField<ServerLocation>(
                  expandedInsets: const EdgeInsets.symmetric(horizontal: 0),
                  initialSelection: provider.selectedServer,
                  label: const Text('Server Location'),
                  dropdownMenuEntries: const [
                    DropdownMenuEntry<ServerLocation>(
                      value: ServerLocation.spain,
                      label: 'Spain',
                    ),
                    DropdownMenuEntry<ServerLocation>(
                      value: ServerLocation.portugal,
                      label: 'Portugal',
                    ),
                  ],
                  onSelected: (ServerLocation? server) {
                    if (server != null) {
                      provider.setSelectedServer(server);
                    }
                  },
                ),
              ),
              SizedBox(height: 16),

              // Verify Selfie Button
              if (!isDisabled) ...[
                VerifyButton(
                  provider: provider,
                  l10n: l10n,
                  onFetch: onFetch,
                  onVerify: onVerify,
                ),
                const SizedBox(height: 12),
              ],

              // Reset Button
              ResetButton(onPressed: onReset),
              const SizedBox(height: 10),

              // Version indicator
            ],
          ),
        );
      },
    );
  }
}
