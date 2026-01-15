import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Custom SnackBar widget with beautiful styling for different message types
enum SnackBarType { success, error, warning, info }

class CustomSnackBar {
  /// Show a custom snack bar with the specified type and message
  static void show(
    BuildContext context, {
    required String message,
    SnackBarType type = SnackBarType.info,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    final snackBar = _buildSnackBar(
      message: message,
      type: type,
      action: action,
      duration: duration,
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  /// Show a success snack bar
  static void showSuccess(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    show(
      context,
      message: message,
      type: SnackBarType.success,
      duration: duration,
    );
  }

  /// Show an error snack bar
  static void showError(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 4),
  }) {
    show(
      context,
      message: message,
      type: SnackBarType.error,
      duration: duration,
    );
  }

  /// Show a warning snack bar
  static void showWarning(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    show(
      context,
      message: message,
      type: SnackBarType.warning,
      duration: duration,
    );
  }

  /// Show an info snack bar
  static void showInfo(
    BuildContext context, {
    required String message,
    Duration duration = const Duration(seconds: 3),
  }) {
    show(
      context,
      message: message,
      type: SnackBarType.info,
      duration: duration,
    );
  }

  /// Build the custom snack bar widget
  static SnackBar _buildSnackBar({
    required String message,
    required SnackBarType type,
    SnackBarAction? action,
    Duration duration = const Duration(seconds: 3),
  }) {
    final (backgroundColor, textColor, icon) = _getTypeStyles(type);

    return SnackBar(
      content: Row(
        children: [
          Icon(icon, color: textColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: AppTheme.bodyMedium.copyWith(
                color: textColor,
                fontWeight: FontWeight.w500,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      backgroundColor: backgroundColor,
      duration: duration,
      elevation: 8,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
      ),
      action: action,
      actionOverflowThreshold: 0.5,
    );
  }

  /// Get color and icon for each snack bar type
  static (Color backgroundColor, Color textColor, IconData icon) _getTypeStyles(
    SnackBarType type,
  ) {
    switch (type) {
      case SnackBarType.success:
        return (
          AppTheme.successColor.withValues(alpha: 0.95),
          Colors.white,
          Icons.check_circle,
        );
      case SnackBarType.error:
        return (
          AppTheme.errorColor.withValues(alpha: 0.95),
          Colors.white,
          Icons.error,
        );
      case SnackBarType.warning:
        return (
          AppTheme.warningColor.withValues(alpha: 0.95),
          Colors.black87,
          Icons.warning,
        );
      case SnackBarType.info:
        return (
          AppTheme.infoColor.withValues(alpha: 0.95),
          Colors.white,
          Icons.info,
        );
    }
  }
}

/// Custom overlay SnackBar with more control and customization
class CustomSnackBarWidget extends StatelessWidget {
  final String message;
  final SnackBarType type;
  final VoidCallback? onDismiss;
  final Widget? action;

  const CustomSnackBarWidget({
    super.key,
    required this.message,
    this.type = SnackBarType.info,
    this.onDismiss,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final (backgroundColor, textColor, icon) = CustomSnackBar._getTypeStyles(
      type,
    );

    return Dismissible(
      key: UniqueKey(),
      onDismissed: (_) => onDismiss?.call(),
      direction: DismissDirection.up,
      child: Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
          boxShadow: AppTheme.hardShadow,
        ),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          children: [
            Icon(icon, color: textColor, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: AppTheme.bodyMedium.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (action != null) ...[const SizedBox(width: 8), action!],
          ],
        ),
      ),
    );
  }
}
