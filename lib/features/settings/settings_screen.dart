import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../../core/widgets/components.dart';
import '../../app/routes.dart';
import '../../app/app_settings_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.settings});
  final AppSettingsController settings;
  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    void open(String route) => Navigator.pushNamed(context, route);
    return Scaffold(
      appBar: AppBar(title: Text(s.settingsTitle)),
      body: AppPage(
        child: ListView(
          children: [
            AppTile(
              title: s.settingsProfile,
              leading: const Icon(Icons.person_outline),
              onTap: () => open(AppRoutes.profile),
            ),
            AppTile(
              title: s.settingsRing,
              leading: const Icon(Icons.watch_outlined),
              onTap: () => open(AppRoutes.ring),
            ),
            AppAppearanceTile(
              dark: settings.value.dark,
              onChanged: (v) => settings.setDark(v),
            ),
            AppTile(
              title: s.settingsLanguage,
              leading: const Icon(Icons.language),
              subtitle: settings.locale == null
                  ? s.languageSystem
                  : s.languageNativeName,
              onTap: () => open(AppRoutes.language),
            ),
            AppTile(
              title: s.settingsHelp,
              leading: const Icon(Icons.help_outline),
              onTap: () =>
                  Navigator.pushNamed(context, AppRoutes.article, arguments: 0),
            ),
            ExpansionTile(
              title: Text(s.settingsPrivacy),
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(s.settingsPrivacyText),
                ),
              ],
            ),
            AppButton(
              label: s.settingsSignOut,
              variant: AppButtonVariant.text,
              onPressed: () async {
                await settings.signOut();
                if (context.mounted) {
                  Navigator.popUntil(context, (r) => r.isFirst);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
