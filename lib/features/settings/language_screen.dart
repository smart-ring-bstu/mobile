import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../../core/widgets/components.dart';

import '../../app/app_settings_controller.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key, required this.settings});
  final AppSettingsController settings;
  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final choices = <String?, String>{
      null: s.languageSystem,
      'ru': s.languageNameRu,
      'en': s.languageNameEn,
      'ar': s.languageNameAr,
      'de': s.languageNameDe,
      'es': s.languageNameEs,
      'fr': s.languageNameFr,
      'it': s.languageNameIt,
      'ja': s.languageNameJa,
      'ko': s.languageNameKo,
      'pt': s.languageNamePt,
      'zh': s.languageNameZh,
    };
    Future<void> choose(String? code) async {
      try {
        await settings.setLocale(code == null ? null : Locale(code));
        if (context.mounted) Navigator.pop(context);
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(s.languageSaveError)));
        }
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(s.languageTitle)),
      body: AppPage(
        child: ListView(
          children: [
            for (final entry in choices.entries)
              ListTile(
                title: Text(entry.value),
                selected: settings.locale?.languageCode == entry.key,
                trailing: settings.locale?.languageCode == entry.key
                    ? const Icon(Icons.check)
                    : null,
                onTap: () => choose(entry.key),
              ),
          ],
        ),
      ),
    );
  }
}
