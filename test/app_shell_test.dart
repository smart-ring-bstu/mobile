import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ring/app/app.dart';
import 'package:smart_ring/app/bootstrap.dart';
import 'package:smart_ring/core/data/local_store.dart';
import 'package:smart_ring/features/discover/discover_screen.dart';
import 'package:smart_ring/features/family/add_member_screen.dart';
import 'package:smart_ring/features/onboarding/welcome_screen.dart';
import 'package:smart_ring/l10n/generated/app_strings.dart';

class OfflineStore extends MemoryLocalStore {
  @override
  Future<String?> read(String key) async {
    throw StateError('offline');
  }
}

SmartRingApp launch(AppBootstrap b) => SmartRingApp(
  settings: b.settings,
  family: b.family,
  simulator: b.simulator,
  repository: b.repository,
  storageError: b.storageError,
);
void main() {
  testWidgets('16: startup failure shows temporary demo and warning', (
    t,
  ) async {
    final b = await bootstrap(simulateRing: false, store: OfflineStore());
    expect(b.storageError, true);
    expect(b.family.members, hasLength(3));
    await t.pumpWidget(launch(b));
    await t.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.byType(SnackBar), findsOneWidget);
  });
  testWidgets('16: tabs retain period and profile, add action and articles', (
    t,
  ) async {
    final b = await bootstrap(simulateRing: false, store: MemoryLocalStore());
    await b.settings.setLocale(const Locale('ru'));
    await b.settings.signIn(name: 'Anna', email: '');
    await t.pumpWidget(launch(b));
    await t.pumpAndSettle();
    Future<void> tap(Finder target) async {
      await t.tap(target);
      await t.pumpAndSettle();
    }

    expect(
      t.widget<NavigationBar>(find.byType(NavigationBar)).destinations,
      hasLength(5),
    );
    await tap(find.byIcon(Icons.show_chart));
    await tap(find.text('7 дней'));
    await tap(find.byIcon(Icons.groups_outlined));
    await tap(find.text('Мария'));
    expect(b.family.selectedMemberId, '2');
    expect(find.byType(NavigationBar), findsOneWidget);
    await tap(find.byTooltip('Добавить участника').first);
    expect(find.byType(AddMemberScreen), findsOneWidget);
    await t.tap(find.byType(BackButton));
    await t.pumpAndSettle();
    await tap(find.byIcon(Icons.show_chart));
    expect(
      t.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '7 дней')).selected,
      true,
    );
    await tap(find.byIcon(Icons.auto_stories_outlined));
    await tap(
      find.descendant(
        of: find.byType(DiscoverScreen),
        matching: find.byIcon(Icons.groups_outlined),
      ),
    );
    expect(find.byType(ArticleScreen), findsOneWidget);
  });
  testWidgets('18: fallback, RTL and compact navigation without restart', (
    t,
  ) async {
    t.view.physicalSize = const Size(375, 780);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final b = await bootstrap(simulateRing: false, store: MemoryLocalStore());
    await b.settings.setLocale(const Locale('xx'));
    await b.settings.signIn(name: 'Anna', email: '');
    await t.pumpWidget(launch(b));
    await t.pumpAndSettle();
    BuildContext bar() => t.element(find.byType(NavigationBar));
    expect(AppStrings.of(bar()).localeName, 'en');
    expect(
      t.widget<NavigationBar>(find.byType(NavigationBar)).labelBehavior,
      NavigationDestinationLabelBehavior.alwaysHide,
    );
    expect(find.byTooltip('Discover'), findsOneWidget);
    await b.settings.setLocale(const Locale('ar'));
    await t.pumpAndSettle();
    expect(Directionality.of(bar()), TextDirection.rtl);
    await b.settings.setLocale(const Locale('ru'));
    await t.pumpAndSettle();
    expect(AppStrings.of(bar()).navFamily, 'Семья');
    await b.settings.setLocale(null);
    await t.pumpAndSettle();
    expect(b.settings.locale, isNull);
  });

  testWidgets('16: welcome opens demo and large text hides navigation labels', (
    t,
  ) async {
    t.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    final b = await bootstrap(simulateRing: false, store: MemoryLocalStore());
    await b.settings.setLocale(const Locale('ru'));
    await t.pumpWidget(launch(b));
    await t.pumpAndSettle();
    final demo = find.text('Открыть демоверсию');
    await t.scrollUntilVisible(demo, 160);
    await t.pumpAndSettle();
    await t.tap(demo);
    await t.pumpAndSettle();
    expect(
      t.widget<NavigationBar>(find.byType(NavigationBar)).labelBehavior,
      NavigationDestinationLabelBehavior.alwaysHide,
    );
    expect(b.settings.signedIn, true);
  });
}
