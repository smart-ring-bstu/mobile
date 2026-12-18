import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ring/app/app.dart';
import 'package:smart_ring/app/session.dart';
import 'package:smart_ring/core/data/app_settings_store.dart';
import 'package:smart_ring/core/data/local_store.dart';
import 'package:smart_ring/core/models/app_settings.dart';
import 'package:smart_ring/features/ring/ring_screen.dart';

import 'support/report_fixture.dart';

void main() {
  testWidgets('S1, S9 saved session, settings and ring on mobile', (t) async {
    t.view.physicalSize = const Size(360, 760);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final store = AppSettingsStore(MemoryLocalStore());
    await store.save(const AppSettings(signedIn: true, localeTag: 'ru'));
    final session = Session(await store.load(), store, fixture());
    await t.pumpWidget(SmartRingApp(session: session));
    await t.pumpAndSettle();
    await t.tap(find.byIcon(Icons.settings_outlined));
    await t.pumpAndSettle();
    await t.tap(find.byType(Switch));
    await t.pumpAndSettle();
    expect((await store.load()).dark, isTrue);
    await t.tap(find.byIcon(Icons.language));
    await t.pumpAndSettle();
    await t.tap(find.text('English').last);
    await t.pumpAndSettle();
    expect((await store.load()).localeTag, 'en');
    await t.tap(find.text('Ring'));
    await t.pumpAndSettle();
    expect(find.byType(RingScreen), findsOneWidget);
    expect(find.text('Test mode'), findsOneWidget);
    await t.pumpWidget(const SizedBox.shrink());
  });
}
