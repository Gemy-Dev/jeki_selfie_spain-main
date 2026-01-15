import 'package:flutter/material.dart';
import 'verification_constants.dart';

/// Header widget for verification screen.
/// Displays logo and "THANK YOU FOR USING JEKI SELFIE" text.
class VerificationHeader extends StatelessWidget {
  const VerificationHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: VerificationConstants.headerPaddingVertical,
        horizontal: VerificationConstants.headerPaddingHorizontal,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Small logo
          Container(
            width: VerificationConstants.logoSize,
            height: VerificationConstants.logoSize,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(
                VerificationConstants.logoBorderRadius,
              ),
              boxShadow: VerificationConstants.logoShadow,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(
                VerificationConstants.logoBorderRadius,
              ),
              child: Image.asset(
                'assets/owl_beige.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Title text - Flexible to prevent overflow
          Flexible(
            child: Text(
              'THANK YOU FOR USING JEKI SELFIE',
              style: TextStyle(
                fontSize: VerificationConstants.headerFontSize,
                fontWeight: FontWeight.bold,
                color: VerificationConstants.extensionBlue,
                shadows: VerificationConstants.headerTextShadow,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}



