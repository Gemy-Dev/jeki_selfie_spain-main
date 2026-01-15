import 'package:flutter/material.dart';
import 'verification_constants.dart';

/// Reset button widget.
class ResetButton extends StatelessWidget {
  final VoidCallback onPressed;

  const ResetButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: VerificationConstants.extensionBlue,
          side: const BorderSide(color: VerificationConstants.extensionBlue),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text(
          'Reset',
          style: TextStyle(
            fontSize: VerificationConstants.buttonFontSize,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}



