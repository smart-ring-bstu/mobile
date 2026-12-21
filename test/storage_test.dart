import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ring/core/data/family_repository.dart';
import 'package:smart_ring/core/data/local_store.dart';
import 'package:smart_ring/core/data/app_settings_store.dart';
import 'package:smart_ring/core/models/app_settings.dart';
import 'package:smart_ring/features/family/family_controller.dart';

import 'support/report_fixture.dart';

void main() {
  testWidgets('S1 debounce, flush, JSON round trip and schema fallback', (
    t,
  ) async {
    final family = fixture(), store = MemoryLocalStore();
    final repo = FamilyRepository(store: store, family: family)..attach();
    family.selectMember('2');
    family.changeBattery('2', -5);
    await t.pump(const Duration(milliseconds: 299));
    expect(await repo.load(), isNull);
    await t.pump(const Duration(milliseconds: 1));
    final saved = (await repo.load())!;
    expect(jsonEncode(saved), jsonEncode(family.toSnapshot()));
    family.setConnection('2', false);
    await repo.dispose();
    final restored = FamilyController.fromSnapshot((await repo.load())!);
    expect(restored.selectedMember.ring!.batteryLevel, 59);
    expect(restored.selectedMember.ring!.isConnected, false);
    final map = jsonDecode(jsonEncode(saved));
    map['measurements']['2'].add({'invalid': true});
    await store.write(FamilyRepository.key, jsonEncode(map));
    expect((await repo.load())!.measurements['2'], hasLength(119));
    for (final raw in [
      'bad',
      '{"schemaVersion":2}',
      jsonEncode(map..['schemaVersion'] = 2),
    ]) {
      await store.write(FamilyRepository.key, raw);
      expect(await repo.load(), isNull);
    }
    final settings = AppSettingsStore(store);
    const prefs = AppSettings(
      dark: true,
      localeTag: 'en',
      signedIn: true,
      displayName: 'A',
      email: 'a@example.org',
    );
    await settings.save(prefs);
    expect((await settings.load()).toJson(), prefs.toJson());
    restored.dispose();
    family.dispose();
  });
}
