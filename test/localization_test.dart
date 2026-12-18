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

  test('18: matching keys, eleven languages and ICU plural forms', () async {
    final en =
        jsonDecode(await File('lib/l10n/app_en.arb').readAsString()) as Map;
    final ru =
        jsonDecode(await File('lib/l10n/app_ru.arb').readAsString()) as Map;
    expect(en.keys.toSet(), ru.keys.toSet());
    expect(AppStrings.supportedLocales, hasLength(11));
    final r = await AppStrings.delegate.load(const Locale('ru'));
    final e = await AppStrings.delegate.load(const Locale('en'));
    expect(r.measurementsCount(1), '1 измерение');
    expect(r.measurementsCount(2), '2 измерения');
    expect(r.measurementsCount(5), '5 измерений');
    expect(r.measurementsCount(21), '21 измерение');
    expect(e.familyMembersCount(1), '1 member');
    expect(e.familyMembersCount(3), '3 members');
    expect(e.homeGreeting('Alex'), contains('Alex'));
    for (final locale in AppStrings.supportedLocales) {
      final strings = await AppStrings.delegate.load(locale);
      expect(strings.languageNativeName, isNotEmpty);
    }
  });
}
