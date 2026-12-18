import 'package:flutter/material.dart';

import 'app_card.dart';

class AppMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;
  final IconData? icon;
  final Color? accent;
  const AppMetricTile({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.icon,
    this.accent,
  });
  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null)
          Icon(icon, color: accent ?? Theme.of(context).colorScheme.primary),
        Text(label),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          children: [
            Text(value, style: Theme.of(context).textTheme.displaySmall),
            if (unit != null) Text(unit!),
          ],
        ),
      ],
    ),
  );
}
