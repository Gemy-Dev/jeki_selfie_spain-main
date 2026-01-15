import 'package:flutter/material.dart';

/// Loading overlay for liveness verification.
/// Shows loading text and progress indicator.
class LivenessLoadingOverlay extends StatelessWidget {
  final String loadingText;
  final bool isError;

  const LivenessLoadingOverlay({
    super.key,
    required this.loadingText,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              loadingText,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isError
                    ? const Color(0xFFDC3545) // extensionRed
                    : const Color(0xFF003366), // extensionBlue
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(
              color: Color(0xFF003366), // extensionBlue
            ),
          ],
        ),
      ),
    );
  }
}



