import 'package:flutter/material.dart';
import 'package:jeki_selfie_spain/l10n/app_localizations.dart';
import 'verification_constants.dart';

/// Application ID input field.
/// Matches Chrome extension's input behavior.
class ApplicationIdInput extends StatelessWidget {
  final TextEditingController controller;
  final bool isDisabled;
  final AppLocalizations l10n;

  const ApplicationIdInput({
    super.key,
    required this.controller,
    required this.isDisabled,
    required this.l10n,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      enabled: !isDisabled,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        hintText: l10n.enterApplicationId,
        filled: true,
        fillColor: isDisabled ? Colors.grey.shade200 : Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: VerificationConstants.extensionBlue,
            width: 2,
          ),
        ),
      ),
      textAlign: TextAlign.center,
      onTap: () {
        // Select all text on focus like extension
        controller.selection = TextSelection(
          baseOffset: 0,
          extentOffset: controller.text.length,
        );
      },
    );
  }
}



