import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';

class AppBrand extends StatelessWidget {
  final bool compact;
  final Color? textColor;
  const AppBrand({super.key, this.compact = false, this.textColor});
  @override
  Widget build(BuildContext context) => Text(
    AppStrings.of(context).appTitle,
    style: TextStyle(
      letterSpacing: 2,
      fontWeight: FontWeight.bold,
      fontSize: compact ? 18 : 24,
      color: textColor,
    ),
  );
}
