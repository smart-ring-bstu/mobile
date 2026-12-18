import 'package:flutter/material.dart';

enum AppButtonVariant { primary, outlined, text }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;
  final AppButtonVariant variant;
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = true,
    this.variant = AppButtonVariant.primary,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
    width: expanded ? double.infinity : null,
    child: switch (variant) {
      AppButtonVariant.primary => FilledButton.icon(
        onPressed: onPressed,
        icon: icon == null ? null : Icon(icon),
        label: Text(label),
      ),
      AppButtonVariant.outlined => OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon == null ? null : Icon(icon),
        label: Text(label),
      ),
      AppButtonVariant.text => TextButton.icon(
        onPressed: onPressed,
        icon: icon == null ? null : Icon(icon),
        label: Text(label),
      ),
    },
  );
}
