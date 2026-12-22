import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ring/app/app.dart';
import 'package:smart_ring/app/app_settings_controller.dart';
import 'package:smart_ring/app/app_shell.dart';
import 'package:smart_ring/core/data/app_settings_store.dart';
import 'package:smart_ring/core/data/family_repository.dart';
import 'package:smart_ring/core/data/local_store.dart';
import 'package:smart_ring/features/onboarding/welcome_screen.dart';
import 'package:smart_ring/l10n/generated/app_strings.dart';

import 'support/report_fixture.dart';

class _FailingStore extends MemoryLocalStore {
  @override
  Future<void> write(String key, String value) async =>
      throw StateError('offline');
}

Future<AppStrings> launch(
  WidgetTester t,
  LocalStore store, {
  String language = 'ru',
}) async {
  final settings = AppSettingsController(AppSettingsStore(store));
  await settings.load();
  await t.pumpWidget(SmartRingApp(settings: settings, family: fixture()));
  await t.pumpAndSettle();
  if (settings.locale == null && store is! _FailingStore) {
    await settings.setLocale(Locale(language));
    await t.pumpAndSettle();
  }
  return AppStrings.of(t.element(find.byType(Scaffold).first));
}

Future<void> tap(WidgetTester t, Finder f) async {
  if (f.evaluate().isEmpty) {
    await t.scrollUntilVisible(f, 140);
  }
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

void main() {
  testWidgets('Welcome offers demo and sign in without registration', (
    t,
  ) async {
    final s = await launch(t, MemoryLocalStore());
    expect(find.text(s.authRegister), findsNothing);
    expect(find.text(s.onboardingSignIn), findsOneWidget);
    expect(find.text(s.onboardingOpenDemo), findsOneWidget);
    expect(find.text(s.commonDemoInfo), findsOneWidget);
  });

  testWidgets('Demo survives restart and settings logout returns to Welcome', (
    t,
  ) async {
    final store = MemoryLocalStore();
    final s = await launch(t, store);
    final family = t.widget<SmartRingApp>(find.byType(SmartRingApp)).family!;
    await FamilyRepository(store: store, family: family).save();
    final snapshot = await store.read(FamilyRepository.key);
    expect(snapshot, isNotNull);
    await tap(t, find.text(s.onboardingOpenDemo));
    expect(find.byType(AppShell), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
    await launch(t, store);
    expect(find.byType(AppShell), findsOneWidget);
    await tap(t, find.byTooltip(s.settingsButton));
    await tap(t, find.text(s.settingsSignOut));
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect((await AppSettingsStore(store).load()).signedIn, isFalse);
    expect(await store.read(FamilyRepository.key), snapshot);
  });

  for (final language in ['ru', 'en']) {
    testWidgets(
      'Validate email and exact demo PIN without storing PIN ($language)',
      (t) async {
        final store = MemoryLocalStore();
        final s = await launch(t, store, language: language);
        await tap(t, find.text(s.onboardingSignIn));
        expect(find.text(s.onboardingDemoPin), findsOneWidget);
        expect(find.text(s.authPassword), findsNothing);
        final fields = find.byType(TextFormField);
        expect(fields, findsNWidgets(2));
        await t.enterText(fields.first, 'invalid');
        await t.enterText(fields.last, '1234');
        await tap(t, find.text(s.onboardingSignIn));
        expect(find.text(s.onboardingInvalidEmail), findsOneWidget);
        await t.enterText(fields.first, ' alex@example.com ');
        for (final pin in ['000', '00000', '1234', 'abcd']) {
          await t.enterText(fields.last, pin);
          await tap(t, find.text(s.onboardingSignIn));
          expect(find.byType(AppShell), findsNothing);
          expect(find.text(s.onboardingRequired), findsOneWidget);
        }
        await t.enterText(fields.last, '0000');
        await tap(t, find.text(s.onboardingSignIn));
        expect(find.byType(AppShell), findsOneWidget);
        expect(
          (await AppSettingsStore(store).load()).email,
          'alex@example.com',
        );
        expect(await store.read(AppSettingsStore.key), isNot(contains('0000')));
        expect(
          t.state<NavigatorState>(find.byType(Navigator)).canPop(),
          isFalse,
        );
      },
    );
  }

  testWidgets('Welcome switches theme, supports large text and a keyboard', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(340, 700);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final store = MemoryLocalStore();
    final s = await launch(t, store);
    await tap(t, find.byTooltip(s.settingsDark));
    expect((await AppSettingsStore(store).load()).dark, isTrue);
    await tap(t, find.text(s.onboardingSignIn));
    t.view.viewInsets = const FakeViewPadding(bottom: 300);
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextFormField).last, '0000');
    await tap(t, find.text(s.onboardingOpenDemo));
    t.view.resetViewInsets();
    await t.pumpAndSettle();
    expect(find.byType(AppShell), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Failed theme save keeps the original theme', (t) async {
    final s = await launch(t, _FailingStore());
    await tap(t, find.byTooltip(s.settingsDark));
    expect(
      find.text('${s.settingsAppearance} · ${s.commonRetry}'),
      findsOneWidget,
    );
    expect(find.byTooltip(s.settingsDark), findsOneWidget);
  });

  testWidgets('Failed demo save keeps Welcome visible', (t) async {
    final s = await launch(t, _FailingStore());
    await tap(t, find.text(s.onboardingOpenDemo));
    expect(find.text(s.authFailed), findsOneWidget);
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });
}
