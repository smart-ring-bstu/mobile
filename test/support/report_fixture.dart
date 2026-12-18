import 'package:flutter/material.dart';
import 'package:smart_ring/core/data/mock_family.dart';
import 'package:smart_ring/features/family/family_controller.dart';
import 'package:smart_ring/l10n/generated/app_strings.dart';

final now = DateTime.utc(2026, 1, 1, 12);
FamilyController fixture() {
  final mock = MockFamily(now);
  return FamilyController(
    account: mock.account,
    measurements: mock.measurements,
    clock: () => now,
    syncDelay: Duration.zero,
  );
}

Widget localized(Widget child) => MaterialApp(
  locale: const Locale('ru'),
  localizationsDelegates: AppStrings.localizationsDelegates,
  supportedLocales: AppStrings.supportedLocales,
  home: Scaffold(body: child),
);
