import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';

class AppAppearanceTile extends StatelessWidget {
  final bool dark;
  final ValueChanged<bool> onChanged;
  const AppAppearanceTile({
    super.key,
    required this.dark,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) => SwitchListTile(
    title: Text(AppStrings.of(context).settingsAppearance),
    subtitle: Text(
      dark
          ? AppStrings.of(context).settingsDark
          : AppStrings.of(context).settingsLight,
    ),
    value: dark,
    onChanged: onChanged,
  );
}
