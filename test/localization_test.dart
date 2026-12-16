import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ring/l10n/generated/app_strings.dart';

void main() {
  test('generated app title matches each release catalog', () async {
    for (final language in ['en', 'ru']) {
      final locale = Locale(language);
      expect(AppStrings.supportedLocales, contains(locale));
      final strings = await AppStrings.delegate.load(locale);
      final source = await File('lib/l10n/app_$language.arb').readAsString();
      final catalog = jsonDecode(source) as Map<String, dynamic>;

      expect(strings.localeName, language);
      expect(strings.appTitle, catalog['appTitle']);
      expect(strings.appTitle, isNotEmpty);
    }
  });
}
