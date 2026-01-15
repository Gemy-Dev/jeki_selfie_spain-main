import 'package:flutter/material.dart';

class CustomDialog extends StatelessWidget {
  final String title;
  final String content;
  final List<DialogAction> actions;
  final IconData? icon;
  final Color? iconColor;

  const CustomDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
    this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, color: iconColor ?? const Color(0xFF003366)),
            const SizedBox(width: 8),
          ],
          Expanded(child: Text(title)),
        ],
      ),
      content: Text(content),
      actions: actions
          .map(
            (action) => TextButton(
              onPressed: action.onPressed,
              style: TextButton.styleFrom(
                foregroundColor: action.isDestructive ? Colors.red : null,
              ),
              child: Text(action.label),
            ),
          )
          .toList(),
    );
  }
}

class DialogAction {
  final String label;
  final VoidCallback onPressed;
  final bool isDestructive;

  DialogAction({
    required this.label,
    required this.onPressed,
    this.isDestructive = false,
  });
}
