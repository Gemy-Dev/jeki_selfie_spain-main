import 'package:flutter/material.dart';

/// Constants for verification screen UI.
/// Matches Chrome extension colors and styling.
class VerificationConstants {
  // Extension colors
  static const Color extensionTeal = Color(0xFF28766C);
  static const Color extensionRed = Color(0xFFDC3545);
  static const Color extensionBlue = Color(0xFF003366);
  static const Color bootstrapSuccess = Color(0xFF28A745);

  // Spacing
  static const double cardMaxWidth = 400.0;
  static const double cardPadding = 24.0;
  static const double cardBorderRadius = 12.0;
  static const double headerPaddingVertical = 25.0;
  static const double headerPaddingHorizontal = 16.0;
  static const double logoSize = 48.0;
  static const double logoBorderRadius = 6.0;

  // Text sizes
  static const double headerFontSize = 16.0;
  static const double srnFontSize = 18.0;
  static const double buttonFontSize = 16.0;

  // Shadows
  static List<BoxShadow> get logoShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.3),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.2),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ];

  static List<Shadow> get headerTextShadow => [
        Shadow(
          color: Colors.black.withValues(alpha: 0.25),
          blurRadius: 5,
          offset: const Offset(0, 2),
        ),
      ];
}



